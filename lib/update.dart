// New versions. Only the public project page of the app is asked, and nothing about the family or the phone is sent.
import 'dart:convert';
import 'dart:io';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

import 'device.dart';
import 'locks.dart';
import 'look.dart';
import 'version.dart';
import 'words.dart';

/// Everything new comes from here. The two names can only be set while building, for a trial; a real version never has them.
const _from = String.fromEnvironment('KJT_TRY_FROM', defaultValue: 'https://raw.githubusercontent.com/BibleCorner-KJT/kjt-family-agenda/');
const updateAddress = '${_from}releases/latest.json';

/// The public half of the key for Windows: a new version without this signature is never started. Android and Linux check their own.
const _windowsKey = String.fromEnvironment('KJT_TRY_KEY', defaultValue: 'z81IuF7HwpKHrRFbNoJptNhC4mKZ5vE1xKbdo6UwlNU');
Future<bool> signed(String version, String sum, String sig, {String key = _windowsKey}) => checkSign(key, 'KJTFA-WINDOWS\n$version\n$sum', sig);

bool newer(String a, String b) {
  List<int> n(String s) => [for (final p in s.split('.')) int.tryParse(p) ?? 0, 0, 0, 0];
  final x = n(a), y = n(b);
  for (var i = 0; i < 3; i++) {
    if (x[i] != y[i]) return x[i] > y[i];
  }
  return false;
}

class Updater extends ChangeNotifier {
  /// A newer version, either ready on this device or waiting for Wi-Fi or a tap.
  String version = '';
  bool loading = false;

  /// How big the new file is, for who pays for the internet.
  int mb = 0;
  String _path = '', _url = '', _sum = '', _next = '';
  bool _busy = false;
  DateTime _asked = DateTime(2000);

  /// What the last look by hand found: nothing yet, 'asking', 'fine', 'soon' (the system brings it), 'offline'.
  String answer = '';

  /// Linux has put the new version in place already; it opens with the next start.
  bool restart = false;
  void waits() {
    restart = true;
    notifyListeners();
  }

  void _say(String a) {
    answer = a;
    notifyListeners();
  }

  /// Asks for the number of the newest version: a few hundred letters, at the start and then every few hours. [now]: somebody pressed the button.
  Future<void> look({bool now = false}) async {
    if (_busy || _path.isNotEmpty) return;
    // Linux is updated by the system. By itself the app asks nothing there.
    if (!now && (!fam.autoUpdate || Platform.isLinux || _url.isEmpty && DateTime.now().difference(_asked).inHours < 4)) return;
    _busy = true;
    if (now) _say('asking');
    final http = HttpClient()..connectionTimeout = const Duration(seconds: 15);
    try {
      if (_url.isEmpty) {
        final r = await (await http.getUrl(Uri.parse(updateAddress))).close();
        if (r.statusCode != 200) return _say('offline');
        final j = jsonDecode(await r.transform(utf8.decoder).join()) as Map, a = j[Platform.isLinux ? 'linux' : Platform.isMacOS ? 'mac' : Platform.isWindows ? 'windows' : 'android'];
        _asked = DateTime.now();
        if (a is! Map) return;
        final v = '${a['version']}', url = '${a['url']}';
        if (!newer(v, appVersion)) return _say('fine');
        if (Platform.isLinux) return _say('soon');
        if (!url.startsWith(_from)) return;
        if (Platform.isWindows && !await signed(v, '${a['sha256']}', '${a['sig']}')) return;
        _url = url;
        _sum = '${a['sha256']}';
        mb = (a['mb'] as num? ?? 0).toInt();
        if (Platform.isMacOS) {
          // The Mac shows the new file to the person; it may not replace itself without an Apple account.
          _path = url;
          return ready(v);
        }
        _next = v;
      }
      // Where the internet is counted, the big file waits for a tap.
      if (await Device.metered()) return ready(_next);
    } catch (_) {
      // Without internet there is nothing to do; the next start looks again.
      return _say('offline');
    } finally {
      http.close(force: true);
      _busy = false;
    }
    if (!await _load() && now) _say('offline');
  }

  Future<File> _file() async => File('${(await Device.temp()).path}/${Platform.isWindows ? 'new-version.exe' : 'update.apk'}');

  Future<bool> _good(File f) async {
    if (!await f.exists()) return false;
    final h = Sha256().newHashSink();
    await f.openRead().forEach(h.add);
    h.close();
    return hex((await h.hash()).bytes) == _sum;
  }

  /// The big file. What was loaded before is used again; a broken one is thrown away.
  Future<bool> _load() async {
    if (_busy || _url.isEmpty) return false;
    _busy = true;
    final http = HttpClient()..connectionTimeout = const Duration(seconds: 15);
    final f = await _file(), part = File('${f.path}.part');
    try {
      if (!await _good(f)) {
        final d = await (await http.getUrl(Uri.parse(_url))).close();
        if (d.statusCode != 200) return false;
        await d.pipe(part.openWrite());
        if (!await _good(part)) return false;
        await part.rename(f.path);
      }
      _path = f.path;
      ready(_next);
      return true;
    } catch (_) {
      return false;
    } finally {
      http.close(force: true);
      _busy = false;
      try {
        if (await part.exists()) await part.delete();
      } catch (_) {}
    }
  }

  /// Android checks that the new version carries the same key as this one.
  Future<void> install() async {
    if (_path.isEmpty) {
      loading = true;
      notifyListeners();
      final ok = await _load();
      loading = false;
      notifyListeners();
      if (!ok) return say(tr('The new version could not be loaded. Nothing was changed. Please try again later.'));
    }
    if (Platform.isMacOS) {
      await launchUrl(Uri.parse(_path));
    } else if (Platform.isWindows) {
      if (!await fam.saveNow()) return;
      // The installer closes this window, puts the new version in place and opens it.
      if (await _setup(['/SILENT', '/OPEN=1'])) exit(0);
      say(tr('The new version could not be loaded. Nothing was changed. Please try again later.'));
    } else {
      await Device.install(_path);
    }
  }

  /// Starts the installer of Windows, after looking at the file once more.
  Future<bool> _setup(List<String> how) async {
    try {
      if (!await _good(File(_path))) return false;
      await Process.start(_path, [...how, '/SUPPRESSMSGBOXES', '/NORESTART', '/CLOSEAPPLICATIONS'], mode: ProcessStartMode.detached);
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Windows: the app is being closed, the best moment for the new version. Nothing is asked and nothing is shown.
  Future<void> closing() async {
    if (await fam.saveNow() && _path.isNotEmpty) await _setup(['/VERYSILENT']);
  }

  /// When the app is put away: install without a question, if the phone allows it.
  Future<void> putAway() async {
    try {
      if (_path.isNotEmpty && await Device.quiet() && await fam.saveNow()) await install();
    } catch (_) {}
  }

  void ready(String v) {
    version = v;
    answer = '';
    notifyListeners();
  }
}

final updater = Updater();
