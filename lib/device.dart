// What each kind of device does in its own way. A new system gets its answers here.
import 'dart:async';
import 'dart:io';

import 'package:dbus/dbus.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';

import 'chip_windows.dart';

class Device {
  static const _c = MethodChannel('today.knowingjesus/agenda');
  static bool get hasCamera => Platform.isAndroid;

  /// Opens the print window of the phone, or the page in the PDF viewer of the computer.
  static Future<bool> printPdf(Uint8List pdf, String name, {bool letter = false}) async {
    final f = File('${(await temp()).path}/$name.pdf');
    await f.writeAsBytes(pdf, flush: true);
    // Android and Mac have a print window of their own; on Linux and Windows the page opens in the PDF viewer.
    // Android deletes the page when printing ends; elsewhere nobody says when, so it goes after ten minutes, and at every start.
    if (!Platform.isAndroid) Timer(const Duration(minutes: 10), () => clean().catchError((_) {}));
    if (Platform.isAndroid || Platform.isMacOS) return await _c.invokeMethod<bool>('print', {'path': f.path, 'name': name, 'letter': letter}) ?? true;
    return launchUrl(f.uri);
  }

  static Future<bool> save(Uint8List b, String name, String mime) async {
    if (Platform.isAndroid) return await _c.invokeMethod<bool>('save', {'bytes': b, 'name': name, 'mime': mime}) ?? false;
    final at = await getSaveLocation(suggestedName: name);
    if (at == null) return false;
    await File(at.path).writeAsBytes(b, flush: true);
    return true;
  }

  /// A folder for what is needed only for a while. Windows has one for all programs, so there the app makes its own in it.
  static Future<Directory> temp() async {
    final d = await getTemporaryDirectory();
    return (Platform.isWindows ? Directory('${d.path}/KJT Family Agenda') : d).create(recursive: true);
  }

  /// Pages that were printed are not left lying about.
  static Future<void> clean() async {
    final d = await temp();
    await for (final f in d.list()) {
      if (f is File && RegExp(r'[\\/]family-[a-z]+\.pdf$').hasMatch(f.path)) await f.delete();
    }
  }

  /// Keeps the app out of sight in the list of open apps: on a shared device, and while something secret is open.
  static Future<void> hide(bool on) {
    _shared = on;
    return _hide();
  }

  static Future<void> secret(bool on) {
    _secret += on ? 1 : -1;
    return _hide();
  }

  static bool _shared = false;
  static int _secret = 0;
  static Future<void> _hide() async {
    try {
      if (Platform.isAndroid) await _c.invokeMethod('hide', _shared || _secret > 0);
    } catch (_) {}
  }

  /// The key store of Android, and the lock of this login on Windows. Elsewhere there is none that works everywhere.
  static Future<String?> wrap(String t) async => Platform.isAndroid ? await _c.invokeMethod<String>('wrap', t) : Platform.isWindows ? protect(t) : null;
  static Future<String?> unwrap(String t) async => Platform.isAndroid ? await _c.invokeMethod<String>('unwrap', t) : Platform.isWindows ? unprotect(t) : null;

  /// True when the internet costs money or is counted now.
  static Future<bool> metered() async {
    try {
      return Platform.isAndroid && (await _c.invokeMethod<bool>('metered') ?? false);
    } catch (_) {
      return false;
    }
  }

  static bool get canRemind => Platform.isAndroid;
  /// Asks the person if need be, and waits for the answer.
  static Future<bool> mayRemind() => _yes('mayRemind');

  /// Whether Android shows reminders of this app now; asks nobody.
  static Future<bool> reminds() => _yes('reminds');
  static Future<void> remindSettings() => _yes('remindSettings');

  /// True when the list is planned.
  static Future<bool> remind(String list) => _yes('remind', list);
  static Future<bool> _yes(String what, [String? with_]) async {
    try {
      return canRemind && (await _c.invokeMethod<bool>(what, with_) ?? false);
    } catch (_) {
      return false;
    }
  }

  /// A message of the phone or the computer itself. [short] is all that a locked screen shows.
  static Future<void> tell(String title, String text, String short, String group, {bool all = false}) async {
    try {
      if (Platform.isAndroid) await _c.invokeMethod('tell', {'title': title, 'text': text, 'short': short, 'group': group, 'all': all});
      if (!Platform.isLinux) return;
      final bus = DBusClient.session();
      try {
        await DBusRemoteObject(bus, name: 'org.freedesktop.portal.Desktop', path: DBusObjectPath('/org/freedesktop/portal/desktop')).callMethod('org.freedesktop.portal.Notification', 'AddNotification',
            [DBusString('news'), DBusDict.stringVariant({'title': DBusString(title), 'body': DBusString(text)})], replySignature: DBusSignature(''));
      } finally {
        await bus.close();
      }
    } catch (_) {}
  }

  /// Android looks for news now and then, also when the app is closed.
  static Future<void> watch(bool on) async {
    try {
      if (Platform.isAndroid) await _c.invokeMethod('watch', on);
    } catch (_) {}
  }

  /// Android asks the open app to look, or tells it that all is done behind a closed one.
  static void onLook(Future<void> Function() look) => _c.setMethodCallHandler((c) async {
        if (c.method == 'look') await look();
        return null;
      });
  static Future<void> done() async {
    try {
      await _c.invokeMethod('done');
    } catch (_) {}
  }

  /// Hands a telephone number or an address to the phone itself: to its telephone or its maps. Only after a tap.
  static bool get canCall => Platform.isAndroid;
  static Future<bool> go(String link) async {
    try {
      if (Platform.isAndroid) return await _c.invokeMethod<bool>('go', link) ?? false;
      if (Platform.isWindows) return await launchUrl(Uri.parse(link));
      return (await Process.run(Platform.isMacOS ? 'open' : 'xdg-open', [link])).exitCode == 0;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> call(String number) => go('tel:${Uri.encodeComponent(number)}');
  /// Windows has no maps of its own any more; there the browser opens OpenStreetMap, which has no ads.
  static Future<bool> map(String place) => go(Platform.isWindows ? 'https://www.openstreetmap.org/search?query=${Uri.encodeQueryComponent(place)}' : Platform.isMacOS ? 'maps://?q=${Uri.encodeQueryComponent(place)}' : 'geo:0,0?q=${Uri.encodeComponent(place)}');

  static Future<Uint8List?> open() async => (await openFile())?.readAsBytes();

  /// True when this phone lets the app update itself without a question.
  static Future<bool> quiet() async => Platform.isAndroid && (await _c.invokeMethod<bool>('quiet') ?? false);
  static Future<void> install(String path) => _c.invokeMethod('install', path);

  /// On Linux the app asks the system for its own updates, and gets them while it runs.
  static Future<void> linuxUpdates(void Function() ready) async {
    if (!Platform.isLinux || !Platform.environment.containsKey('FLATPAK_ID')) return;
    const n = 'org.freedesktop.portal.Flatpak', m = '$n.UpdateMonitor';
    try {
      final c = DBusClient.session();
      final r = await DBusRemoteObject(c, name: n, path: DBusObjectPath('/org/freedesktop/portal/Flatpak'))
          .callMethod(n, 'CreateUpdateMonitor', [DBusDict.stringVariant({})], replySignature: DBusSignature('o'));
      final o = DBusRemoteObject(c, name: n, path: r.returnValues.first as DBusObjectPath);
      DBusRemoteObjectSignalStream(object: o, interface: m, name: 'UpdateAvailable').listen((_) async {
        try {
          await o.callMethod(m, 'Update', [const DBusString(''), DBusDict.stringVariant({})]);
        } catch (_) {}
      });
      DBusRemoteObjectSignalStream(object: o, interface: m, name: 'Progress').listen((s) {
        final d = (s.values.first as DBusDict).asStringVariantDict();
        if (d['status']?.asUint32() == 2) ready();
      });
    } catch (_) {
      // Without this portal the software centre updates the app.
    }
  }
}
