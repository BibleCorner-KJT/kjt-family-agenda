// Everything that locks, signs and unlocks. Nothing leaves the device without passing here.
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

final _aes = AesGcm.with256bits(), _ed = Ed25519(), _x = X25519(), _sure = Random.secure();

Uint8List randomBytes(int n) => Uint8List.fromList([for (var i = 0; i < n; i++) _sure.nextInt(256)]);
String hex(List<int> b) => [for (final x in b) x.toRadixString(16).padLeft(2, '0')].join();
String newId() => hex(randomBytes(16));
String b64(List<int> b) => base64Url.encode(b).replaceAll('=', '');
Uint8List unb(String s) => base64Url.decode(s.padRight((s.length + 3) ~/ 4 * 4, '='));

Future<Uint8List> derive(List<int> from, String use, int length, {List<int> salt = const []}) async {
  final k = await Hkdf(hmac: Hmac.sha256(), outputLength: length)
      .deriveKey(secretKey: SecretKey(from), nonce: salt, info: utf8.encode('KJTFA1 $use'));
  return Uint8List.fromList(await k.extractBytes());
}

Future<Uint8List> lockBytes(List<int> key, List<int> plain, {String about = ''}) async {
  final b = await _aes.encrypt(plain, secretKey: SecretKey(key), nonce: randomBytes(12), aad: utf8.encode(about));
  return Uint8List.fromList([...b.nonce, ...b.cipherText, ...b.mac.bytes]);
}

/// Throws when the key is wrong or a single bit was changed.
Future<Uint8List> openBytes(List<int> key, List<int> b, {String about = ''}) async {
  if (b.length < 28) throw const FormatException('short');
  final box = SecretBox(b.sublist(12, b.length - 16), nonce: b.sublist(0, 12), mac: Mac(b.sublist(b.length - 16)));
  return Uint8List.fromList(await _aes.decrypt(box, secretKey: SecretKey(key), aad: utf8.encode(about)));
}

Future<String> macOf(List<int> key, String s) async =>
    b64((await Hmac.sha256().calculateMac(utf8.encode(s), secretKey: SecretKey(key))).bytes);

Future<bool> checkSign(String pub, String text, String sig) async {
  try {
    return await _ed.verify(utf8.encode(text),
        signature: Signature(unb(sig), publicKey: SimplePublicKey(unb(pub), type: KeyPairType.ed25519)));
  } catch (_) {
    return false;
  }
}

/// Who a device is: a number, a key to sign and a key to receive.
class Identity {
  final String id;
  final Uint8List _sign, _get;
  String pub = '', xpub = '';
  Identity._(this.id, this._sign, this._get);

  static Future<Identity> of(String id, List<int> sign, List<int> get) async {
    final i = Identity._(id, Uint8List.fromList(sign), Uint8List.fromList(get));
    i.pub = b64((await (await _ed.newKeyPairFromSeed(i._sign)).extractPublicKey()).bytes);
    i.xpub = b64((await (await _x.newKeyPairFromSeed(i._get)).extractPublicKey()).bytes);
    return i;
  }

  static Future<Identity> fresh() => of(newId(), randomBytes(32), randomBytes(32));

  /// The identity that lives only on the printed paper.
  static Future<Identity> fromCode(Uint8List code) async =>
      of(hex(await derive(code, 'recovery id', 16)), await derive(code, 'recovery sign', 32), await derive(code, 'recovery get', 32));

  Map<String, String> toJson() => {'id': id, 's': b64(_sign), 'g': b64(_get)};
  static Future<Identity> fromJson(Map j) => of('${j['id']}', unb('${j['s']}'), unb('${j['g']}'));

  Future<String> sign(String text) async =>
      b64((await _ed.sign(utf8.encode(text), keyPair: await _ed.newKeyPairFromSeed(_sign))).bytes);

  Future<Uint8List> open(List<int> b) async {
    if (b.length < 60) throw const FormatException('short');
    final from = b.sublist(0, 32);
    final s = await _x.sharedSecretKey(
        keyPair: await _x.newKeyPairFromSeed(_get), remotePublicKey: SimplePublicKey(from, type: KeyPairType.x25519));
    return openBytes(await derive(await s.extractBytes(), 'seal', 32, salt: [...from, ...unb(xpub)]), b.sublist(32));
  }
}

/// Locks something so that only the owner of [xpub] can open it.
Future<Uint8List> sealFor(String xpub, List<int> plain) async {
  final once = await _x.newKeyPairFromSeed(randomBytes(32)), mine = (await once.extractPublicKey()).bytes;
  final s = await _x.sharedSecretKey(keyPair: once, remotePublicKey: SimplePublicKey(unb(xpub), type: KeyPairType.x25519));
  final key = await derive(await s.extractBytes(), 'seal', 32, salt: [...mine, ...unb(xpub)]);
  return Uint8List.fromList([...mine, ...await lockBytes(key, plain)]);
}

// Codes for paper and for scanning: 20 random bytes as 32 letters, without letters that look alike.
const _letters = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
String codeOf(List<int> b) {
  var bits = 0, n = 0;
  final o = StringBuffer();
  for (final x in b) {
    bits = bits << 8 | x;
    n += 8;
    while (n >= 5) {
      n -= 5;
      o.write(_letters[bits >> n & 31]);
      bits &= (1 << n) - 1;
    }
  }
  return '$o';
}

/// Null when it is not a complete code. Spaces, dashes and small letters are fine.
Uint8List? readCode(String s) {
  s = s.toUpperCase().replaceFirst('KJTFA1:', '').replaceAll('0', 'O').replaceAll(RegExp(r'[\s\-–]'), '');
  if (s.length != 32) return null;
  var bits = 0, n = 0;
  final o = <int>[];
  for (final c in s.split('')) {
    final v = _letters.indexOf(c);
    if (v < 0) return null;
    bits = bits << 5 | v;
    n += 5;
    if (n >= 8) {
      n -= 8;
      o.add(bits >> n & 255);
      bits &= (1 << n) - 1;
    }
  }
  return Uint8List.fromList(o);
}

String prettyCode(String c) => [for (var i = 0; i < c.length; i += 4) c.substring(i, min(i + 4, c.length))].join(' ');
