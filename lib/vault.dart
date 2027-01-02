// The saved family is locked on the device itself. Whoever opens the file sees nothing.
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'locks.dart';

/// Keeps the key for the files in one folder. On Android the key itself is locked by the chip of the phone, on Windows by the login;
/// on Linux and Mac it lies next to the file, in a folder that only this login can read.
class Vault {
  final Directory dir;
  Vault(this.dir);

  /// Locks and opens a short text with a key that never leaves the phone. Null where there is none.
  static Future<String?> Function(String)? wrap, unwrap;

  static const _mark = 'KJTF1';
  File get file => File('${dir.path}/family.key');
  Uint8List? _key;

  /// The key of this device; [make] makes one when there is none yet. Throws when it is there but does not open.
  Future<Uint8List> key({bool make = false}) async {
    if (_key != null) return _key!;
    if (await file.exists()) {
      try {
        return _key = await _read();
      } catch (_) {
        if (!make) rethrow;
        // A new family begins. The old key is kept with the old file, for a later try.
        await file.rename('${file.path}.old');
      }
    }
    if (!make) throw const FormatException('no key');
    final k = randomBytes(32);
    String? w;
    try {
      w = await wrap?.call(b64(k));
    } catch (_) {}
    for (final t in [if (w != null) 'a:$w', 'k:${b64(k)}']) {
      // Written, read again and compared before anything is locked with it.
      final n = File('${file.path}.new');
      await n.writeAsString(t, flush: true);
      await n.rename(file.path);
      try {
        if (b64(await _read()) == b64(k)) return _key = k;
      } catch (_) {}
    }
    throw const FileSystemException('no key');
  }

  Future<Uint8List> _read() async {
    final t = (await file.readAsString()).trim(), k = t.startsWith('a:') ? await unwrap?.call(t.substring(2)) : t.startsWith('k:') ? t.substring(2) : null;
    if (k == null) throw const FormatException('key');
    final b = unb(k);
    if (b.length != 32) throw const FormatException('key');
    return b;
  }

  void forget() => _key = null;

  static bool locked(List<int> b) => b.length > 5 && latin1.decode(b.sublist(0, 5)) == _mark;

  Future<Uint8List> lock(String t) async {
    final k = await key(make: true), z = gzip.encode(utf8.encode(t));
    final b = z.length > 150000 ? await Isolate.run(() => lockBytes(k, z, about: _mark)) : await lockBytes(k, z, about: _mark);
    return Uint8List.fromList([...latin1.encode(_mark), ...b]);
  }

  /// Also reads what earlier versions wrote without a lock.
  Future<String> open(List<int> b) async {
    if (!locked(b)) return utf8.decode(b);
    final k = await key(), x = b.sublist(5);
    return utf8.decode(gzip.decode(x.length > 150000 ? await Isolate.run(() => openBytes(k, x, about: _mark)) : await openBytes(k, x, about: _mark)));
  }
}
