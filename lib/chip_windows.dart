// The lock of Windows itself: only this login on this computer can open what it locked.
import 'dart:convert';
import 'dart:ffi';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';

final class _Blob extends Struct {
  @Uint32()
  external int size;
  external Pointer<Uint8> data;
}

typedef _C = Int32 Function(Pointer<_Blob>, Pointer<Void>, Pointer<Void>, Pointer<Void>, Pointer<Void>, Uint32, Pointer<_Blob>);
typedef _Dart = int Function(Pointer<_Blob>, Pointer<Void>, Pointer<Void>, Pointer<Void>, Pointer<Void>, int, Pointer<_Blob>);

Uint8List? _call(String name, List<int> b) {
  final f = DynamicLibrary.open('crypt32.dll').lookupFunction<_C, _Dart>(name);
  final free = DynamicLibrary.open('kernel32.dll').lookupFunction<Pointer<Void> Function(Pointer<Void>), Pointer<Void> Function(Pointer<Void>)>('LocalFree');
  return using((a) {
    final i = a<_Blob>(), o = a<_Blob>(), d = a<Uint8>(b.length);
    d.asTypedList(b.length).setAll(0, b);
    i.ref
      ..size = b.length
      ..data = d;
    // 1: never ask with a window.
    final ok = f(i, nullptr, nullptr, nullptr, nullptr, 1, o) != 0;
    d.asTypedList(b.length).fillRange(0, b.length, 0);
    if (!ok) return null;
    final x = o.ref.data.asTypedList(o.ref.size), r = Uint8List.fromList(x);
    x.fillRange(0, x.length, 0);
    free(o.ref.data.cast());
    return r;
  });
}

String? protect(String t) {
  final b = _call('CryptProtectData', utf8.encode(t));
  return b == null ? null : base64Url.encode(b);
}

String? unprotect(String t) {
  final b = _call('CryptUnprotectData', base64Url.decode(t));
  return b == null ? null : utf8.decode(b);
}
