// The family on this device: what it knows, how it is kept, and how it is shared.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cryptography/cryptography.dart' show Hmac, Pbkdf2, SecretKey;
import 'package:flutter/foundation.dart';

import 'data.dart';
import 'day.dart' show DayOfFamily;
import 'lists.dart' show bills;
import 'locks.dart';
import 'vault.dart';

/// The permanent address of the website side.
/// Only a trial build can be given another one.
const syncAddress = String.fromEnvironment('KJT_TRY_SYNC', defaultValue: 'https://knowingjesus.today/wp-json/kjt-family/v1/sync');

typedef Post = Future<(int, Map)> Function(Map body);

/// One connection is kept for the questions that follow each other; opening it anew takes longer than the question.
HttpClient? _wire;

/// After a phone has slept, or moved to another network, the old connection hangs without a word.
void hangUp() {
  _wire?.close(force: true);
  _wire = null;
}

Future<(int, Map)> postTo(String url, Map body) async {
  final http = _wire ??= HttpClient()
    ..connectionTimeout = const Duration(seconds: 12)
    ..idleTimeout = const Duration(seconds: 6)
    ..userAgent = 'KJT-Family-Agenda';
  try {
    final q = await http.postUrl(Uri.parse(url)).timeout(const Duration(seconds: 15));
    q.headers.contentType = ContentType('application', 'json', charset: 'utf-8');
    q.followRedirects = false;
    q.add(utf8.encode(jsonEncode(body)));
    final r = await q.close().timeout(const Duration(seconds: 30));
    final t = await r.transform(utf8.decoder).join().timeout(const Duration(seconds: 30));
    Object? j;
    try {
      j = jsonDecode(t);
    } catch (_) {}
    return (r.statusCode, j is Map ? j : const {});
  } catch (_) {
    if (identical(http, _wire)) hangUp();
    rethrow;
  }
}

/// Why a saved file does not open: 'file', 'version', 'code' or 'damaged'.
class FileError implements Exception {
  final String why;
  const FileError(this.why);
  @override
  String toString() => 'FileError $why';
}

/// What one action changed, so that exactly this can be taken back.
class Act {
  /// Box, kind, id: field, value before, the moment that this action wrote, and the moment before.
  final Map<(String, String, String), Map<String, (Object?, String, String)>> _old = {};
  final Set<(String, String, String)> _new = {};
  bool get isEmpty => _old.isEmpty;
}

class SyncError implements Exception {
  final int code;
  final String word;
  const SyncError(this.code, this.word);
  @override
  String toString() => 'SyncError $code $word';
}

/// The same thing was changed on two phones while one was without internet. The newest stands; [other] can be brought back.
class Clash {
  final String box, kind, id, field;
  final Object? other;
  const Clash(this.box, this.kind, this.id, this.field, this.other);
  Map toJson() => {'b': box, 'k': kind, 'i': id, 'f': field, 'v': other};
  factory Clash.from(Map j) => Clash('${j['b']}', '${j['k']}', '${j['i']}', '${j['f']}', j['v']);
}

enum SyncState { off, working, fine, offline, notYet, removed, trouble }

class Family extends ChangeNotifier {
  /// Where it is kept; null only in tests.
  final Directory? dir;
  final Post post;
  Family(this.dir, {Post? post}) : post = post ?? ((b) => postTo(syncAddress, b));

  late Identity me;

  /// 'parent', 'child' or empty before the first start.
  String role = '';
  String mainId = '', myBox = '';
  final Map<String, Box> boxes = {};

  /// On a parent's phone: the child who is using it now.
  String kidNow = '';

  /// This phone was lent to a child. Only the PIN ends it, also when the child is taken out of the family meanwhile.
  bool lent = false;

  /// The grown-up who uses this device now, and whether only their own things are shown.
  String using = '';
  bool onlyMine = false;

  /// Everyone at home uses this device: after some minutes it asks again who is there.
  bool everyone = false;
  int minutes = 5;

  /// Several people use this device.
  bool get sharedDevice => parent ? everyone : boxes.length > 1;

  /// Only on this device: printed pages with addresses and notes, and reminders with their names on the locked screen.
  bool paperAll = false, remindAll = false;

  /// On a device of several children: it asks which of them is there.
  bool _ask0 = false;

  /// Nobody has said yet who is there.
  bool get asking => parent ? lent && (person(kidNow)?.gone ?? true) : _ask0 && boxes.length > 1;

  /// What was changed on two phones at once.
  final List<Clash> clashes = [];

  /// The day of the last comparison with the other phones for each box, and of the last repair.
  final Map<String, String> compared = {}, mended = {}, told = {};

  /// Only on this device: the size of paper, the day of the last saved file, and reminders (event: minutes before).
  String paper = '', lastBackup = '';
  Map<String, int> remind = {};

  /// Something could not be written to this device yet.
  bool unsaved = false;

  /// There is a family on this device, but it cannot be read.
  bool unreadable = false;

  /// Files outside this folder that may hold something of the family (set by the app).
  Future<void> Function()? alsoClean;
  Map pin = {};
  String language = 'auto', lastShop = '';
  bool autoUpdate = true;
  int bigger = 0;

  /// The colours of this device, and when: 0 as the phone, 1 light, 2 dark.
  String look = '';
  int shade = 0;

  // Sharing.
  bool shared = false;
  final Map<String, Map<String, (String, String)>> rings = {};
  final Map<String, String> trust = {};
  final Map<String, int> since = {}, snapped = {};
  final Map<String, List<Map>> outbox = {}, unread = {};
  final Set<String> there = {}, wantSnap = {};
  int shift = 0;
  DateTime? lastGood;
  SyncState state = SyncState.off;

  Box get main => boxes[mainId]!;
  bool get parent => role == 'parent';
  bool get ready => role.isNotEmpty;

  // ---------------------------------------------------------------- what is in it

  List<Item> get people => parent ? (main.of('person').toList()..sort((a, b) => a.s('t0').compareTo(b.s('t0')))) : const [];
  List<Item> get kids => [for (final p in people) if (p.b('child')) p];
  Item? person(String id) => parent ? main.items[id] : null;
  Box? boxOf(Item kid) => boxes[kid.s('box')];
  Item? get settings => parent ? main.items['settings'] : boxes[myBox]?.items['profile'];
  bool get christian => settings?.b('christian') ?? false;
  bool get oldCalendar => settings?.s('calendar') == 'old';

  /// The days of school, Monday is 1.
  int get schoolDays => settings?.n('school', 31) ?? 31;

  // ---------------------------------------------------------------- changing

  String _last = '';

  /// The moment of a change; always later than every change seen so far.
  String stamp() {
    final now = DateTime.now().millisecondsSinceEpoch + shift * 1000, tail = me.id.substring(0, 8);
    var ms = now, n = 0;
    if (_last.isNotEmpty) {
      final a = _last.split(':'), l = int.tryParse(a[0]) ?? 0;
      // A clock that is far ahead on another phone does not pull this one along for ever.
      if (l >= now && l < now + 86400000 * 2) {
        ms = l;
        n = (int.tryParse(a[1]) ?? 0) + 1;
        if (n > 99999) {
          ms++;
          n = 0;
        }
      }
    }
    return _last = '${'$ms'.padLeft(14, '0')}:${'$n'.padLeft(5, '0')}:$tail';
  }

  void _seen(String t) {
    if (t.compareTo(_last) > 0) _last = t;
  }

  Act? _step;
  final List<Act> _steps = [];

  /// Writes fields of a thing. A new thing gets a new number.
  String put(String box, String kind, Map<String, Object?> f, {String? id}) {
    final b = boxes[box], i = id ?? newId().substring(0, 20);
    // The child was taken out of the family while a page was open.
    if (b == null) return i;
    final old = b.items[i];
    final change = {for (final e in f.entries) if (old == null || !old.f.containsKey(e.key) || !_same(old[e.key], e.value)) e.key: e.value};
    if (change.isEmpty) return i;
    final op = <String, Object?>{'i': i, 'k': kind, 't': stamp(), 'f': change};
    if (_step case final s?) {
      final at = (box, kind, i), had = s._old[at] ??= {};
      if (old == null) s._new.add(at);
      for (final k in change.keys) {
        had[k] = (had.containsKey(k) ? had[k]!.$1 : old?[k], '${op['t']}', had.containsKey(k) ? had[k]!.$3 : old?.f[k]?.$2 ?? '');
      }
    }
    b.apply(op);
    if (shared) _queue(box, op);
    changed();
    return i;
  }

  static bool _same(Object? a, Object? b) => a is List && b is List ? listEquals(a, b) : a == b;

  void _queue(String box, Op op) {
    final l = outbox[box] ??= [];
    if (l.isEmpty || l.last['frozen'] == true || (l.last['o'] as List).length >= 60) l.add({'id': newId(), 'o': <Object?>[]});
    (l.last['o'] as List).add(op);
  }

  /// Everything done inside can be taken back with [undo].
  Act step(void Function() work) {
    // A step inside a step belongs to the outer one.
    if (_step case final s?) {
      work();
      return s;
    }
    final s = _step = Act();
    try {
      work();
    } finally {
      if (!s.isEmpty) _steps.add(s);
      if (_steps.length > 20) _steps.removeAt(0);
      _step = null;
    }
    return s;
  }

  /// Takes back this action, or the last one. What somebody changed after it stays as it is.
  void undo([Act? which]) {
    final s = which ?? _steps.lastOrNull;
    if (s == null || !_steps.remove(s)) return;
    for (final e in s._old.entries) {
      final (b, k, i) = e.key;
      final it = boxes[b]?.items[i];
      if (it == null) continue;
      if (s._new.contains(e.key)) {
        if (it.f.entries.every((f) => e.value[f.key]?.$2 == f.value.$2)) put(b, k, {'x': true}, id: i);
      } else {
        final back = {for (final f in e.value.entries) if (it.f[f.key]?.$2 == f.value.$2) f.key: f.value.$1};
        if (back.isEmpty) continue;
        put(b, k, back, id: i);
        // An earlier action owns these fields again, so it can be taken back as well.
        for (final earlier in _steps) {
          final had = earlier._old[e.key];
          for (final f in back.keys) {
            if (had?[f] case final x? when x.$2 == e.value[f]!.$3) had![f] = (x.$1, it.f[f]!.$2, x.$3);
          }
        }
      }
    }
  }

  // Things that also live in a child's box are written in both places here.

  String savePerson(Map<String, Object?> f, {String? id}) {
    final isNew = id == null;
    final i = put(mainId, 'person', {...f, if (isNew) 't0': stamp()}, id: id);
    final p = main.items[i]!;
    if (p.b('child') && p.s('box').isEmpty) {
      final box = newId();
      _newKey(box);
      put(mainId, 'person', {'box': box}, id: i);
      boxes[box] = Box(box, i);
    }
    _profile(p);
    if (isNew && p.b('child')) {
      for (final e in main.of('event')) {
        _copyEvent(e);
      }
    }
    return i;
  }

  void _profile(Item p) {
    final b = boxOf(p);
    if (b == null || p.gone) return;
    put(b.id, 'profile', {
      'name': p.s('name'), 'color': p.n('color'), 'christian': christian, 'calendar': settings?.s('calendar') ?? '', 'school': schoolDays,
      for (final e in settings?.f.entries ?? const <MapEntry<String, (Object?, String)>>[]) if (e.key.startsWith('fast:')) e.key: e.value.$1,
    }, id: 'profile');
  }

  void saveSettings(Map<String, Object?> f) {
    put(mainId, 'settings', f, id: 'settings');
    kids.forEach(_profile);
  }

  String saveEvent(Map<String, Object?> f, {String? id}) {
    final i = put(mainId, 'event', f, id: id);
    _copyEvent(main.items[i]!);
    return i;
  }

  /// A child gets a copy only of what concerns them.
  void _copyEvent(Item e) {
    for (final k in kids) {
      final b = boxOf(k)!, who = e.l('who');
      // The work of the parents stays with the parents, unless they want to show it.
      if (!e.gone && (who.isEmpty ? e.s('type') != 'work' || e.b('show') : who.contains(k.id))) {
        put(b.id, 'event', {for (final x in ['title', 'day', 'time', 'rep', 'type']) x: e.s(x), for (final x in ['g', 'end', 'place']) if (e.s(x).isNotEmpty || b.items[e.id]?.f.containsKey(x) == true) x: e.s(x), if (e.l('skip').isNotEmpty) 'skip': e.l('skip'), if (e.n('days') > 0 || b.items[e.id]?.f.containsKey('days') == true) 'days': e.n('days'), if (e.l('times').isNotEmpty || b.items[e.id]?.f.containsKey('times') == true) 'times': e.l('times'), 'all': who.isEmpty, 'x': false}, id: e.id);
      } else if (b.items[e.id] case final c? when !c.gone) {
        put(b.id, 'event', {'x': true}, id: e.id);
      }
    }
  }

  void _newKey(String box) {
    final kid = newId().substring(0, 8), key = b64(randomBytes(32)), t = stamp();
    (rings[box] ??= {})[kid] = (key, t);
    if (box != mainId) put(mainId, 'key', {'box': box, 'key': key, 't': t}, id: kid);
  }

  void _readMain() {
    for (final i in main.items.values) {
      if (i.kind == 'key' && i['key'] is String) (rings[i.s('box')] ??= {})[i.id] = (i.s('key'), i.s('t'));
      if (i.kind == 'person' && i.s('box').isNotEmpty) {
        if (i.gone) {
          boxes.remove(i.s('box'));
          outbox.remove(i.s('box'));
          if (kidNow == i.id) kidNow = '';
          remind.remove(i.id);
        } else {
          boxes.putIfAbsent(i.s('box'), () => Box(i.s('box'), i.id));
        }
      }
    }
  }

  // ---------------------------------------------------------------- beginning and keeping

  /// [setup] writes the first things; all of it is kept at once.
  Future<void> start({required bool christian, String calendar = 'new', void Function()? setup}) async {
    await _empty();
    role = 'parent';
    mainId = newId();
    boxes[mainId] = Box(mainId, '');
    _newKey(mainId);
    trust[me.id] = me.pub;
    put(mainId, 'settings', {'christian': christian, 'calendar': calendar}, id: 'settings');
    setup?.call();
    unreadable = false;
    await saveNow();
    notifyListeners();
  }

  Future<void> _empty() async {
    me = await Identity.fresh();
    role = mainId = myBox = kidNow = _last = lastShop = lastBackup = '';
    lent = false;
    remind = {};
    pin = {};
    using = '';
    onlyMine = everyone = _ask0 = paperAll = remindAll = false;
    minutes = 5;
    clashes.clear();
    shared = false;
    state = SyncState.off;
    _sent.clear();
    added.clear();
    for (final m in [boxes, rings, trust, since, snapped, outbox, unread, compared, mended, told, ahead]) {
      m.clear();
    }
    there.clear();
    wantSnap.clear();
    _steps.clear();
    stuck = 0;
    lastGood = null;
  }

  /// Counts up when the family of this device changes: late answers for the former one are thrown away.
  int _epoch = 0;

  /// Takes the whole family off this device. False when a file could not be deleted.
  Future<bool> forget() async {
    _epoch++;
    _saving?.cancel();
    _soon?.cancel();
    _saving = _soon = null;
    for (var i = 0; i < 20 && _busy; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    final ok = await _wipe();
    notifyListeners();
    return ok;
  }

  /// Nothing of the former family may stay, also when the app is stopped in the middle.
  Future<bool> _wipe() async {
    state = SyncState.off;
    final ok = await (_write = _write.then((_) async {
      await _empty();
      return _clean();
    }));
    await saveNow();
    return ok;
  }

  List<File> get _files => [for (final n in ['family.json.old', 'family.json.new', 'damaged.json', 'damaged-old.json', 'family.json', 'family.key', 'family.key.new', 'family.key.old']) File('${dir!.path}/$n')];
  late final Vault vault = Vault(dir!);
  File get _mark => File('${dir!.path}/reset');

  Future<bool> _clean() async {
    if (dir == null) return true;
    var ok = true;
    try {
      // As long as this mark lies here, nothing old is read again.
      await _mark.writeAsString('reset', flush: true);
    } catch (_) {}
    // Without its key a file is worth nothing, even if it cannot be deleted.
    vault.forget();
    for (final f in _files) {
      try {
        if (await f.exists()) await f.delete();
      } catch (_) {
        ok = false;
      }
    }
    try {
      await alsoClean?.call();
    } catch (_) {
      ok = false;
    }
    _sound = false;
    if (ok) {
      try {
        if (await _mark.exists()) await _mark.delete();
      } catch (_) {}
    }
    return ok;
  }

  File get _file => File('${dir!.path}/family.json');
  Timer? _saving, _soon, _retry;

  /// How long after a change it is sent; what is typed or ticked quickly goes together.
  Duration sendAfter = const Duration(milliseconds: 400);

  void changed() {
    notifyListeners();
    if (dir == null) return;
    _saving ??= Timer(const Duration(milliseconds: 400), saveNow);
    if (shared && !_busy) {
      _soon?.cancel();
      _soon = Timer(sendAfter, () => sync(show: false));
    }
  }

  Future<bool> _write = Future.value(true);

  /// The file that lies there now is known to be good, so it may become the previous copy.
  bool _sound = false;

  /// True when everything is on this device. A failure never stops the next try.
  Future<bool> saveNow() {
    _saving?.cancel();
    _saving = null;
    if (dir == null) return Future.value(true);
    return _write = _write.then((_) => _save());
  }

  /// Files of earlier versions without a lock still lie here.
  bool _bare = false;

  /// The new file is good and locked: now no open copy stays behind. What was damaged is kept, but locked too.
  Future<void> _lockOld() async {
    await _file.copy('${_file.path}.old');
    for (final n in ['damaged.json', 'damaged-old.json']) {
      final f = File('${dir!.path}/$n');
      if (!await f.exists()) continue;
      final b = await f.readAsBytes();
      if (!Vault.locked(b)) await f.writeAsBytes(await vault.lock(latin1.decode(b)), flush: true);
    }
    _bare = false;
  }

  Future<bool> _save() async {
    try {
      // First next to it, then in its place, so a sudden stop never leaves half a file.
      final n = File('${_file.path}.new'), t = jsonEncode(toJson());
      await n.writeAsBytes(await vault.lock(t), flush: true);
      if (await vault.open(await n.readAsBytes()) != t) throw const FileSystemException('not the same');
      if (_sound && !_bare && await _file.exists()) await _file.copy('${_file.path}.old');
      for (var i = 0;; i++) {
        try {
          await n.rename(_file.path);
          break;
        } on FileSystemException {
          // On Windows a virus scanner may hold a new file for a moment.
          if (!Platform.isWindows || i > 4) rethrow;
          await Future<void>.delayed(const Duration(milliseconds: 200));
        }
      }
      _sound = true;
      if (_bare) await _lockOld();
      _retry?.cancel();
      if (unsaved) {
        unsaved = false;
        notifyListeners();
      }
      return true;
    } catch (_) {
      _retry?.cancel();
      _retry = Timer(const Duration(seconds: 20), saveNow);
      if (!unsaved) {
        unsaved = true;
        notifyListeners();
      }
      return false;
    }
  }

  @override
  void dispose() {
    for (final t in [_saving, _soon, _retry]) {
      t?.cancel();
    }
    super.dispose();
  }

  Map toJson() => {
        'v': 1, 'me': me.toJson(), 'role': role, 'main': mainId, 'box': myBox, 'kid': kidNow, 'lent': lent, 'pin': pin, 'paper': paper, 'saved': lastBackup, 'remind': remind, 'lang': language,
        'min': minutes, 'pall': paperAll, 'rall': remindAll, 'who': using, 'mine': onlyMine, 'all': everyone, 'ask': _ask0, 'clash': [for (final c in clashes) c.toJson()], 'same': compared, 'mend': mended, 'told': told, 'ahead': ahead, 'tell': telling, 'asked': askedTell,
        'shop': lastShop, 'auto': autoUpdate, 'big': bigger, 'look': look, 'shade': shade, 'on': shared, 'last': _last, 'shift': shift, 'removed': state == SyncState.removed,
        'boxes': [for (final b in boxes.values) {'id': b.id, 'child': b.child, 'o': b.all()}],
        'rings': {for (final e in rings.entries) e.key: {for (final k in e.value.entries) k.key: [k.value.$1, k.value.$2]}},
        'trust': trust, 'since': since, 'snapped': snapped, 'out': outbox, 'unread': unread, 'there': [...there], 'snap': [...wantSnap],
      };

  Future<void> load() async {
    me = await Identity.fresh();
    if (dir == null) return;
    if (Platform.isLinux || Platform.isMacOS) {
      // Nobody else on this computer may read it.
      try {
        await Process.run('chmod', ['700', dir!.path]);
      } catch (_) {}
    }
    unreadable = false;
    if (await _mark.exists()) {
      // Deleting was interrupted: finish it, and never bring the old family back.
      await _clean();
      return;
    }
    var any = false;
    for (final f in [_file, File('${_file.path}.old')]) {
      try {
        if (!await f.exists()) continue;
        any = true;
        final b = await f.readAsBytes();
        await _read(jsonDecode(await vault.open(b)) as Map);
        // After a repair the damaged file must not take the place of the good copy.
        _sound = f.path == _file.path;
        for (final x in _files) {
          if (x.path.endsWith('.key') || x.path.contains('.key.') || x.path.endsWith('.new') || !await x.exists()) continue;
          if (!Vault.locked(await x.readAsBytes())) _bare = true;
        }
        if (_bare) await saveNow();
        return;
      } catch (_) {
        await _empty();
        try {
          await f.copy('${dir!.path}/${f.path == _file.path ? 'damaged' : 'damaged-old'}.json');
        } catch (_) {}
      }
    }
    unreadable = any;
  }

  Future<void> _read(Map j) async {
    me = await Identity.fromJson(j['me'] as Map);
    role = '${j['role']}';
    mainId = '${j['main']}';
    myBox = '${j['box']}';
    kidNow = '${j['kid'] ?? ''}';
    lent = j['lent'] == true || kidNow.isNotEmpty;
    paper = '${j['paper'] ?? ''}';
    lastBackup = '${j['saved'] ?? ''}';
    remind = {for (final e in (j['remind'] as Map? ?? {}).entries) '${e.key}': (e.value as num).toInt()};
    pin = j['pin'] as Map? ?? {};
    using = '${j['who'] ?? ''}';
    minutes = j['min'] as int? ?? 5;
    paperAll = j['pall'] == true;
    remindAll = j['rall'] == true;
    telling = j['tell'] != false;
    askedTell = j['asked'] == true;
    onlyMine = j['mine'] == true;
    everyone = j['all'] == true;
    _ask0 = j['ask'] == true;
    clashes.addAll([for (final c in j['clash'] as List? ?? const []) Clash.from(c as Map)]);
    compared.addAll((j['same'] as Map? ?? {}).cast());
    ahead.addAll((j['ahead'] as Map? ?? {}).cast());
    mended.addAll((j['mend'] as Map? ?? {}).cast());
    told.addAll((j['told'] as Map? ?? {}).cast());
    language = '${j['lang'] ?? 'auto'}';
    lastShop = '${j['shop'] ?? ''}';
    autoUpdate = j['auto'] != false;
    bigger = j['big'] as int? ?? 0;
    look = j['look'] as String? ?? '';
    shade = j['shade'] as int? ?? 0;
    shared = j['on'] == true;
    _last = '${j['last'] ?? ''}';
    shift = j['shift'] as int? ?? 0;
    state = j['removed'] == true ? SyncState.removed : shared ? SyncState.offline : SyncState.off;
    for (final b in j['boxes'] as List) {
      final x = Box('${b['id']}', '${b['child']}');
      for (final o in b['o'] as List) {
        x.apply((o as Map).cast());
      }
      x.tidy(clock());
      boxes[x.id] = x;
    }
    for (final e in (j['rings'] as Map).entries) {
      rings['${e.key}'] = {for (final k in (e.value as Map).entries) '${k.key}': ('${k.value[0]}', '${k.value[1]}')};
    }
    trust.addAll((j['trust'] as Map).cast());
    since.addAll((j['since'] as Map).cast());
    snapped.addAll((j['snapped'] as Map).cast());
    for (final (n, m) in [('out', outbox), ('unread', unread)]) {
      for (final e in (j[n] as Map).entries) {
        m['${e.key}'] = [for (final x in e.value as List) x as Map];
      }
    }
    there.addAll([for (final x in j['there'] as List) '$x']);
    wantSnap.addAll([for (final x in j['snap'] as List) '$x']);
    _newer();
  }

  /// What earlier versions wrote is brought into the form of this one. On every phone the same, so it can be done twice.
  void _newer() {
    if (!parent) return;
    for (final k in kids) {
      final b = boxOf(k);
      if (b == null) continue;
      for (final w in b.of('wish').toList()) {
        // Wishes are ideas for the parents now, and leave the child's page.
        put(mainId, 'gift', {'title': w.s('title'), 'when': w.s('when'), 'for': k.id, 'idea': true}, id: w.id);
        put(b.id, 'wish', {'x': true}, id: w.id);
      }
    }
    for (final w in main.of('wish').toList()) {
      put(mainId, 'gift', {'title': w.s('title'), 'when': w.s('when'), 'for': w.s('for'), 'idea': true, 'bought': w.b('bought')}, id: 'g${w.id}');
      put(mainId, 'wish', {'x': true}, id: w.id);
    }
    // Money belongs into another app: bills stay as single tasks.
    for (final n in main.of('need').toList()) {
      if (bills.contains(n.s('g').isEmpty ? n.s('title') : n.s('g')) && n.s('rep').isNotEmpty) put(mainId, 'need', {'rep': ''}, id: n.id);
    }
  }

  // ---------------------------------------------------------------- the PIN between child and parent

  Future<List<int>> _pinHash(String p, List<int> salt) async => (await Pbkdf2(macAlgorithm: Hmac.sha256(), iterations: 60000, bits: 256)
          .deriveKey(secretKey: SecretKey(utf8.encode(p)), nonce: salt))
      .extractBytes();

  Future<void> setPin(String p) async {
    final salt = randomBytes(16);
    pin = {'s': b64(salt), 'h': b64(await _pinHash(p, salt))};
    changed();
  }

  /// How long to wait before the next try, after too many wrong ones.
  Duration get pinWait {
    final t = pin['until'] as int? ?? 0, d = t - DateTime.now().millisecondsSinceEpoch;
    return d > 0 ? Duration(milliseconds: d) : Duration.zero;
  }

  /// Before the phone is handed over this has to be on the device, or a restart would open the parents' side.
  Future<bool> lend(Item kid) async {
    kidNow = kid.id;
    lent = true;
    if (!await saveNow()) {
      kidNow = '';
      lent = false;
      return false;
    }
    notifyListeners();
    return true;
  }

  /// Asks again who is there. Nothing of the family is shown until then.
  Future<void> leave() async {
    if (parent ? pin.isEmpty || asking : boxes.length < 2) return;
    if (parent) {
      kidNow = '';
      lent = true;
    } else {
      _ask0 = true;
    }
    await saveNow();
    notifyListeners();
  }

  /// On a device of several children: this one is there now.
  void come(String box) {
    myBox = box;
    _ask0 = false;
    changed();
  }

  Future<bool> tryPin(String p) async {
    if (pinWait > Duration.zero) return false;
    if (b64(await _pinHash(p, unb('${pin['s']}'))) == pin['h']) {
      pin = {'s': pin['s'], 'h': pin['h']};
      kidNow = '';
      lent = false;
      changed();
      return true;
    }
    final n = (pin['wrong'] as int? ?? 0) + 1;
    pin = {...pin, 'wrong': n, if (n >= 5) 'until': DateTime.now().add(Duration(minutes: n >= 10 ? 15 : 1)).millisecondsSinceEpoch};
    changed();
    return false;
  }

  // ---------------------------------------------------------------- talking to the website

  /// Waiting times; shorter in tests.
  double pace = 1;

  Future<Map> _ask(String op, Map p, {Identity? as}) async {
    if (op != 'pull') _dirty = true;
    final who = as ?? me, text = jsonEncode(p), epoch = _epoch, twice = const {'pull', 'push', 'snapshot', 'env.ack', 'slot.get'}.contains(op);
    var busy = 0, cut = false;
    for (var again = 0;; again++) {
      final t = DateTime.now().millisecondsSinceEpoch ~/ 1000 + shift, n = newId();
      final open = op.startsWith('slot.');
      late final int code;
      late final Map r;
      try {
        (code, r) = await post({
          'op': op, 'p': text,
          if (!open) ...{'d': who.id, 't': t, 'n': n, 's': await who.sign('KJTFA1\n$op\n${who.id}\n$t\n$n\n$text')},
        });
      } on IOException {
        // The kept connection was closed in the meantime: once more with a new one.
        if (!twice || cut || epoch != _epoch) rethrow;
        cut = true;
        again--;
        continue;
      }
      if (epoch != _epoch) throw const SyncError(0, 'stopped');
      if (code == 200 && r['ok'] == true) return r;
      // The web host is overloaded for a moment. These questions can be asked twice without harm.
      if (code >= 500 && busy < 3 && twice) {
        await Future<void>.delayed(Duration(milliseconds: const [700, 2000, 5000][busy++]) * pace);
        if (epoch != _epoch) throw const SyncError(0, 'stopped');
        continue;
      }
      if (r['error'] == 'clock' && r['time'] is int && again == busy) {
        shift = (r['time'] as int) - DateTime.now().millisecondsSinceEpoch ~/ 1000;
        continue;
      }
      if (r['error'] == 'removed' && as == null) await _wasRemoved('${r['notice'] ?? ''}');
      throw SyncError(code, '${r['error'] ?? 'none'}');
    }
  }

  Future<void> _wasRemoved(String notice) async {
    shared = false;
    state = SyncState.removed;
    try {
      final j = jsonDecode(utf8.decode(unb(notice))) as Map, p = trust['${j['by']}'];
      // Only a parent of this family can make this phone forget everything; the website cannot.
      if (p != null && await checkSign(p, 'removed\n${me.id}', '${j['s']}')) {
        _epoch++;
        _saving?.cancel();
        _saving = null;
        await _wipe();
        state = SyncState.removed;
      }
    } catch (_) {}
    await saveNow();
    notifyListeners();
  }

  String _keyNow(String box) {
    final r = rings[box]!.entries.toList()..sort((a, b) => a.value.$2.compareTo(b.value.$2));
    return r.last.key;
  }

  Future<String> _lock(String box, String use, Object what) async {
    final kid = _keyNow(box);
    final b = await lockBytes(unb(rings[box]![kid]!.$1), gzip.encode(utf8.encode(jsonEncode(what))), about: '$use:$box');
    return '$kid${b64(b)}';
  }

  /// Null when the key is not here yet.
  Future<Map?> _open(String box, String use, String blob) async {
    if (blob.length < 9) return const {};
    final k = rings[box]?[blob.substring(0, 8)];
    if (k == null) return null;
    try {
      return jsonDecode(utf8.decode(gzip.decode(await openBytes(unb(k.$1), unb(blob.substring(8)), about: '$use:$box')))) as Map;
    } catch (_) {
      return const {};
    }
  }

  Future<String> _entry(String box, String id, List ops) async {
    final o = jsonEncode(ops);
    return _lock(box, 'entry', {'d': me.id, 'o': o, 's': await me.sign('entry\n$box\n$id\n$o')});
  }

  /// False when it has to wait for a key.
  Future<bool> _take(String box, String id, String blob, {bool inOrder = false, int seq = 0, bool tell = false}) async {
    final j = await _open(box, 'entry', blob);
    if (j == null) return false;
    final o = j['o'], b = boxes[box];
    if (o is! String || b == null) return true;
    final d = '${j['d']}', text = 'entry\n$box\n$id\n$o', p = trust[d];
    final byParent = p != null && await checkSign(p, text, '${j['s']}');
    if (!byParent && box == mainId) return true;
    if (!byParent && parent) {
      // Only a phone that a parent gave to this child may write here.
      final dev = main.items[d];
      // Its introduction may still be on the way.
      if (dev == null) return (unread[box]?.length ?? 0) > 200;
      if (dev.gone || !dev.s('for').split(',').contains(b.child) || !await checkSign(dev.s('pub'), text, '${j['s']}')) return true;
    }
    for (final x in jsonDecode(o) as List) {
      final op = (x as Map).cast<String, Object?>(), ok = byParent ? op : childMay(op, b);
      if (ok == null) continue;
      if (ok['k'] == 'check') {
        if (byParent && d != me.id && inOrder) await _compare(b, ok['f'] as Map);
        continue;
      }
      _seen('${ok['t']}');
      if (d != me.id && parent) _clash(b, ok, seq);
      final had = b.items[ok['i']], was = had != null && !had.gone;
      b.apply(ok);
      if (tell && !was && d != me.id) _note0(b, '${ok['i']}', d);
    }
    return true;
  }

  static const _words = {'title', 'qty', 'time', 'end', 'day', 'due', 'place', 'why', 'shop', 'who', 'addr', 'phone', 'name', 'bday', 'nday'};

  /// Something here that was not sent yet, and the same from another phone: both are kept, the older one to choose from.
  void _clash(Box b, Op op, int seq) {
    // Of two that were sent at the same moment only the second one asks.
    final i = b.items[op['i']], f = op['f'] as Map, mine = [for (final e in outbox[b.id] ?? const []) e['o'] as List, for (final (n, o) in _sent[b.id] ?? const <(int, List)>[]) if (n > seq) o];
    // The copy of a plan in a child's box follows the plan itself.
    if (i == null || i.gone || mine.isEmpty || b.id != mainId && i.kind == 'event') return;
    for (final k in f.keys) {
      final have = i.f[k];
      if (!_words.contains(k) || have == null) continue;
      final same = have.$1 is String && f[k] is String ? (have.$1! as String).toLowerCase() == (f[k] as String).toLowerCase() : _same(have.$1, f[k]);
      if (same || !mine.any((e) => e.any((o) => o is Map && o['i'] == i.id && (o['f'] as Map).containsKey(k)))) continue;
      final other = '${op['t']}'.compareTo(have.$2) > 0 ? have.$1 : f[k];
      if (other == null || other == '') continue;
      clashes
        ..removeWhere((c) => c.id == i.id && c.field == k)
        ..add(Clash(b.id, i.kind, i.id, '$k', other));
      if (clashes.length > 20) clashes.removeAt(0);
    }
  }

  /// Ends a question about two changes. [other] brings the older one back.
  void settle(Clash c, {bool other = false}) {
    clashes.remove(c);
    if (other) step(() => c.kind == 'event' && c.box == mainId ? saveEvent({c.field: c.other}, id: c.id) : put(c.box, c.kind, {c.field: c.other}, id: c.id));
    changed();
  }

  /// One short number for everything in a box. Ticks that are older than two months do not count, because they are not kept for ever.
  Future<String> _sum(Box b, String day) {
    final from = 'd:${dayKey(plus(DateTime.parse(day), -60))}';
    final l = [
      for (final i in b.items.values)
        for (final e in i.f.entries)
          if (!e.key.startsWith('d:') || e.key.compareTo(from) >= 0) '${i.id} ${e.key} ${e.value.$2}',
    ]..sort();
    return macOf(const [1], l.join('\n'));
  }

  /// Another phone says what it holds. If this one holds something else, it reads everything again and sends what the others lack.
  Future<void> _compare(Box b, Map f) async {
    if ((outbox[b.id] ?? const []).isNotEmpty || (unread[b.id] ?? const []).isNotEmpty || (ahead[b.id] ?? 0) > (since[b.id] ?? 0) || '${f['n']}' != '${since[b.id] ?? 0}') return;
    final today = dayKey(DateTime.now());
    if (await _sum(b, '${f['day']}') == f['h']) {
      compared[b.id] = today;
      return;
    }
    if (mended[b.id] == today) return;
    mended[b.id] = today;
    _mend.add(b.id);
  }

  final Set<String> _mend = {};

  /// Once a day every parent's phone says what it holds.
  Future<void> _tell() async {
    final day = dayKey(DateTime.now());
    if (devices.where((d) => !d.b('paper')).length < 2) return;
    for (final b in boxes.values.toList()) {
      if (told[b.id] == day || (ahead[b.id] ?? 0) > (since[b.id] ?? 0) || !there.contains(b.id) || (outbox[b.id] ?? const []).isNotEmpty || (unread[b.id] ?? const []).isNotEmpty || b.items.isEmpty) continue;
      final n = since[b.id] ?? 0, h = await _sum(b, day), id = newId();
      // Something new was written in this moment: another time.
      if ((outbox[b.id] ?? const []).isNotEmpty) continue;
      await _ask('push', {'box': b.id, 'entries': [{'id': id, 'blob': await _entry(b.id, id, [{'i': 'check', 'k': 'check', 't': stamp(), 'f': {'n': n, 'h': h, 'day': day}}])}]});
      told[b.id] = day;
    }
  }

  /// Reads a box again from the beginning; a parent's phone then also sends all it has. Nothing is lost by this, because the newest of every field wins.
  Future<void> _mendNow() async {
    for (final id in _mend.toList()) {
      _mend.remove(id);
      since.remove(id);
      snapped.remove(id);
      await _pull();
      if (!parent || boxes[id] == null) continue;
      for (final o in boxes[id]!.all()) {
        _queue(id, o);
      }
      _again = true;
    }
  }

  Future<void> _takeSnapshot(String box, Map s, {bool tell = false}) async {
    final j = await _open(box, 'snapshot', '${s['blob']}'), b = boxes[box];
    if (j == null || b == null) return;
    final o = j['o'], p = trust['${j['d']}'];
    if (o is! String || p == null || !await checkSign(p, 'snapshot\n$box\n$o', '${j['s']}')) return;
    final had = {for (final i in b.items.values) if (!i.gone) i.id};
    for (final x in jsonDecode(o) as List) {
      final op = (x as Map).cast<String, Object?>();
      _seen('${op['t']}');
      b.apply(op);
    }
    if (!tell) return;
    for (final i in b.items.values.toList()) {
      if (!had.contains(i.id)) _note0(b, i.id, '');
    }
  }

  /// A note for one device: whom to trust, and its keys. Signed by a parent.
  Future<Map> _note(Identity by, String to, String xpub, List<String> keysOf, {List<int>? mac}) async {
    final body = jsonEncode({
      'main': mainId, 'trust': trust,
      'rings': {for (final b in keysOf) if (rings[b] != null) b: {for (final k in rings[b]!.entries) k.key: [k.value.$1, k.value.$2]}},
    });
    final j = {'by': by.id, 'body': body, 's': await by.sign('note\n$to\n$body'), if (mac != null) 'mac': await macOf(mac, body)};
    return {'to': to, 'blob': b64(await sealFor(xpub, utf8.encode(jsonEncode(j))))};
  }

  Future<bool> _takeNote(Identity who, String blob, {List<int>? mac}) async {
    try {
      final j = jsonDecode(utf8.decode(await who.open(unb(blob)))) as Map, body = '${j['body']}';
      final p = trust['${j['by']}'];
      final ok = p != null && await checkSign(p, 'note\n${who.id}\n$body', '${j['s']}') ||
          mac != null && j['mac'] != null && await macOf(mac, body) == j['mac'];
      if (!ok) return false;
      final b = jsonDecode(body) as Map;
      if (mainId.isEmpty) mainId = '${b['main']}';
      trust
        ..clear()
        ..addAll((b['trust'] as Map).cast());
      for (final e in (b['rings'] as Map).entries) {
        (rings['${e.key}'] ??= {}).addAll({for (final k in (e.value as Map).entries) '${k.key}': ('${k.value[0]}', '${k.value[1]}')});
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  /// All devices of the family, this one and the paper code too.
  List<Item> get devices => parent ? main.of('device').toList() : const [];

  Future<List<Map>> _noteAll(Identity by, {Set<String> not = const {}}) async => [
        for (final d in devices)
          if (d.id != me.id && !not.contains(d.id)) await _note(by, d.id, d.s('xpub'), d.s('for').isEmpty ? [mainId] : [for (final k in d.s('for').split(',')) person(k)?.s('box') ?? '']),
      ];

  bool _busy = false, _again = false;
  Completer<void>? _running;

  Future<T> _alone<T>(Future<T> Function() work) async {
    while (_busy) {
      await (_running ??= Completer()).future;
    }
    _busy = true;
    try {
      return await work();
    } finally {
      _busy = false;
      final r = _running;
      _running = null;
      r?.complete();
    }
  }

  /// Brings this phone and the family together. Never throws.
  /// Something came in or went out that has to be written down here.
  bool _dirty = false;

  /// For the quiet looks in between: when the last one ended, how long it took, and how many failed in a row.
  DateTime lastTry = DateTime(2000);
  Duration took = Duration.zero;
  int fails = 0;
  bool get busy => _busy;

  /// [show]: somebody asked for it and sees that it works. Otherwise nothing on the page moves, unless there is news.
  Future<void> sync({bool show = true}) async {
    _soon?.cancel();
    if (!shared) return;
    if (_busy) {
      _again = true;
      return;
    }
    final was = state, epoch = _epoch, begin = DateTime.now();
    if (show) {
      state = SyncState.working;
      notifyListeners();
    }
    void failed(SyncState s) {
      fails++;
      // One question without an answer is no reason to worry anybody; the next one comes soon.
      state = show || fails > 1 || was == SyncState.working ? s : was;
    }

    var fine = false;
    try {
      await _alone(() async {
        do {
          _again = false;
          await _round();
        } while (_again);
      });
      state = stuck > 0 ? SyncState.trouble : SyncState.fine;
      fine = stuck == 0;
      fails = 0;
      lastGood = DateTime.now();
    } on SyncError catch (e) {
      if (epoch != _epoch && state != SyncState.removed) return;
      if (state != SyncState.removed) failed(e.code == 404 && e.word != 'unknown' ? SyncState.notYet : SyncState.trouble);
    } catch (_) {
      if (epoch != _epoch) return;
      failed(SyncState.offline);
    }
    lastTry = DateTime.now();
    took = lastTry.difference(begin);
    final fresh = _dirty;
    if (fresh || _saving != null) {
      _dirty = false;
      await saveNow();
    }
    if (show || fresh || state != was) notifyListeners();
    if (!shared || dir == null) return;
    // What was changed while this was running goes at once. What did not work is tried again soon.
    if (fine ? waiting > 0 : true) {
      _soon?.cancel();
      _soon = Timer(fine || _again ? sendAfter : const Duration(seconds: 20), () => sync(show: false));
    }
    _again = false;
  }

  /// Changes that the website did not accept; they stay here.
  int stuck = 0;

  /// Changes that are only on this device so far.
  int get waiting => outbox.values.fold(0, (n, l) => n + l.fold(0, (m, e) => m + (e['o'] as List).length));

  /// What others put in since the last look: the box, the thing, and the device it came from.
  final List<(String, String, String)> added = [];

  /// Called when something is in [added].
  void Function()? onNews;

  /// Whether this device tells it, and whether Android was asked for that already.
  bool telling = true, askedTell = false;

  static const _tells = {'event', 'homework', 'ask', 'need', 'buy', 'shop'};
  void _note0(Box b, String id, String by) {
    final i = b.items[id];
    if (i == null || i.gone || !_tells.contains(i.kind) || i.b('done')) return;
    // A plan that stands in a child's box as well is told once.
    if (parent && b.id != mainId && i.kind == 'event') return;
    if (!added.any((a) => a.$1 == b.id && a.$2 == id)) added.add((b.id, id, by));
  }

  /// What was sent just now, with its number: until the others' changes are read, two changes of the same thing are still noticed.
  final Map<String, List<(int, List)>> _sent = {};

  /// The highest number that was sent from here. As long as less was read, this phone holds more than the others knew, and is not compared.
  final Map<String, int> ahead = {};

  /// Sends what was changed here. True when something went out.
  Future<bool> _send({bool known = false}) async {
    var out = false;
    stuck = 0;
    for (final box in [...outbox.keys]) {
      if (known && !there.contains(box)) continue;
      final l = outbox[box]!;
      while (l.isNotEmpty) {
        final part = l.take(20).toList();
        for (final e in part) {
          e['frozen'] = true;
        }
        try {
          final r = await _ask('push', {'box': box, 'entries': [for (final e in part) {'id': e['id'], 'blob': await _entry(box, '${e['id']}', e['o'] as List)}]}), n = r['seqs'];
          for (final e in part) {
            if (n is! Map || n[e['id']] is! int) continue;
            final m = n[e['id']] as int;
            (_sent[box] ??= []).add((m, e['o'] as List));
            if (m > (ahead[box] ?? 0)) ahead[box] = m;
          }
          out = true;
        } on SyncError catch (e) {
          if (e.word != 'rights') rethrow;
          // Only when the child really was taken out is there nothing left to send. Otherwise it is kept and tried again.
          if (!boxes.containsKey(box)) {
            l.clear();
          } else {
            stuck += l.fold(0, (n, e) => n + (e['o'] as List).length);
          }
          break;
        }
        l.removeRange(0, part.length);
      }
      if (l.isEmpty) outbox.remove(box);
    }
    return out;
  }

  /// As few questions as possible, because the website may be slow: a change goes out with the first one, news comes with the second.
  Future<void> _round() async {
    await _send(known: true);
    await _pull();
    if (parent) {
      for (final k in kids) {
        final b = k.s('box');
        if (b.isEmpty || there.contains(b)) continue;
        try {
          await _ask('box.add', {'box': b});
        } on SyncError catch (e) {
          if (e.word != 'exists') rethrow;
        }
        there.add(b);
        // Everything in a new box goes up at once, as one picture.
        outbox.remove(b);
        wantSnap.add(b);
      }
    }
    if (parent) shareTicks();
    final more = await _send();
    if (parent) {
      for (final b in boxes.keys) {
        if (there.contains(b) && (since[b] ?? 0) - (snapped[b] ?? 0) > 300) wantSnap.add(b);
      }
      for (final b in [...wantSnap]) {
        await _snapshot(b);
      }
    }
    if (more) await _pull();
    if (_mend.isNotEmpty) return _mendNow();
    if (parent) await _tell();
  }

  Future<void> _snapshot(String box) async {
    if (!boxes.containsKey(box)) {
      wantSnap.remove(box);
      return;
    }
    for (var i = 0; i < 4; i++) {
      final id = newId();
      final r = await _ask('push', {'box': box, 'entries': [{'id': id, 'blob': await _entry(box, id, const [])}]});
      final n = (r['seqs'] as Map)[id] as int;
      await _pull();
      if ((since[box] ?? 0) < n) continue;
      // What was read up to here is in the picture; nothing newer is thrown away.
      final upto = since[box]!, o = jsonEncode(boxes[box]!.all());
      try {
        await _ask('snapshot', {'box': box, 'upto': upto, 'blob': await _lock(box, 'snapshot', {'d': me.id, 'o': o, 's': await me.sign('snapshot\n$box\n$o')})});
        snapped[box] = upto;
      } on SyncError catch (e) {
        if (e.word != 'stale') rethrow;
      }
      wantSnap.remove(box);
      return;
    }
  }

  Future<void> _pull() async {
    var news = false;
    // What is read for the first time is no news: a phone that joins is not told everything.
    final old = {...since.keys};
    for (var more = true; more;) {
      more = false;
      final r = await _ask('pull', {'since': since});
      final env = r['envelopes'] as List;
      for (final e in env) {
        await _takeNote(me, '${e['blob']}');
      }
      final got = (r['boxes'] as Map).cast<String, Object?>();
      // The parents' box first: it holds the keys of the others.
      for (final id in [...got.keys]..sort((a, b) => a == mainId ? -1 : b == mainId ? 1 : a.compareTo(b))) {
        if (there.add(id)) _dirty = true;
        if (!boxes.containsKey(id)) continue;
        final g = got[id] as Map;
        if (g['snapshot'] is Map || (g['entries'] as List).isNotEmpty) news = _dirty = true;
        if (g['snapshot'] case final Map s) {
          await _takeSnapshot(id, s, tell: old.contains(id));
          since[id] = snapped[id] = s['upto'] as int;
        }
        final wait = unread.remove(id) ?? [];
        for (final e in [...wait, ...(g['entries'] as List)]) {
          if (!await _take(id, '${e['id']}', '${e['blob']}', inOrder: e['seq'] is int, seq: e['seq'] is int ? e['seq'] as int : 0, tell: old.contains(id))) (unread[id] ??= []).add({'id': e['id'], 'blob': e['blob']});
          if (e['seq'] is int) since[id] = e['seq'] as int;
        }
        if (g['more'] == true) more = true;
        if (id == mainId) {
          final n = boxes.length;
          _readMain();
          // A new child: read that box in the next turn.
          if (boxes.length > n) more = true;
        }
      }
      if (env.isNotEmpty) {
        news = true;
        await saveNow();
        await _ask('env.ack', {'upto': env.last['n']});
      }
    }
    _sent.clear();
    if (news) notifyListeners();
    if (added.isNotEmpty) onNews?.call();
  }

  void _addDevice(Identity? i, String id, String pub, String xpub, String name, {String forKid = '', bool paper = false}) => put(
      mainId, 'device', {'pub': i?.pub ?? pub, 'xpub': i?.xpub ?? xpub, 'name': name, 'for': forKid, 'paper': paper, 'since': dayKey(DateTime.now())},
      id: i?.id ?? id);

  /// Starts sharing. Gives back the code for the paper.
  Future<String> turnOn(String name) => _alone(() async {
        final secret = randomBytes(20), paper = await Identity.fromCode(secret);
        trust[paper.id] = paper.pub;
        final ids = [mainId, for (final k in kids) k.s('box')];
        Future<void> make() async => _ask('family.create', {
            'device': {'id': me.id, 'pub': me.pub},
            'recovery': {'id': paper.id, 'pub': paper.pub},
            'boxes': ids,
            'envelopes': [await _note(me, paper.id, paper.xpub, [mainId], mac: await derive(secret, 'recovery mac', 32))],
          });
        try {
          try {
            await make();
          } on SyncError catch (e) {
            // An earlier try worked, but its answer was lost: what it left there is thrown away first.
            if (e.word != 'exists') rethrow;
            await _ask('family.delete', const {});
            await make();
          }
        } catch (_) {
          trust.remove(paper.id);
          rethrow;
        }
        shared = true;
        state = SyncState.fine;
        there.addAll(ids);
        wantSnap.addAll(ids);
        _addDevice(me, '', '', '', name);
        _addDevice(paper, '', '', '', 'paper', paper: true);
        await saveNow();
        return codeOf(secret);
      }).whenComplete(sync);

  /// A new code for the paper; the old one stops working.
  Future<String> newPaper() => _alone(() async {
        await _pull();
        final secret = randomBytes(20), paper = await Identity.fromCode(secret);
        final old = [for (final d in devices) if (d.b('paper')) d];
        final before = Map.of(trust);
        for (final d in old) {
          trust.remove(d.id);
        }
        trust[paper.id] = paper.pub;
        try {
          await _ask('device.add', {
            'id': paper.id, 'pub': paper.pub, 'admin': true, 'recovery': true,
            'envelopes': [
              await _note(me, paper.id, paper.xpub, [mainId], mac: await derive(secret, 'recovery mac', 32)),
              ...await _noteAll(me, not: {for (final d in old) d.id}),
            ],
          });
        } catch (_) {
          trust
            ..clear()
            ..addAll(before);
          rethrow;
        }
        for (final d in old) {
          put(mainId, 'device', {'x': true}, id: d.id);
        }
        _addDevice(paper, '', '', '', 'paper', paper: true);
        await saveNow();
        return codeOf(secret);
      }).whenComplete(sync);

  // Joining. The new phone shows a code; a parent's phone reads it.

  Future<(String, Uint8List)> _slot(Uint8List code) async => (hex(await derive(code, 'slot', 32)), await derive(code, 'slot key', 32));

  /// On the new phone: puts its public keys in the slot of this code.
  Future<void> offer(Uint8List code) async {
    final (slot, key) = await _slot(code);
    await _ask('slot.put', {
      'slot': slot, 'side': 'a',
      'blob': b64(await lockBytes(key, utf8.encode(jsonEncode({'id': me.id, 'pub': me.pub, 'x': me.xpub})), about: 'a')),
    });
  }

  /// On the new phone: true when a parent has let it in.
  Future<bool> letIn(Uint8List code) async {
    final (slot, key) = await _slot(code);
    final r = await _ask('slot.get', {'slot': slot, 'side': 'b'});
    if (r['blob'] is! String) return false;
    final j = jsonDecode(utf8.decode(await me.open(await openBytes(key, unb(r['blob'] as String), about: 'b')))) as Map;
    final keep = me;
    await _empty();
    unreadable = false;
    me = keep;
    role = j['role'] == 'child' ? 'child' : 'parent';
    if (role == 'parent' && j['all'] == true && j['pin'] is Map) {
      // A device for everyone starts with the question who is there.
      everyone = lent = true;
      pin = j['pin'] as Map;
    }
    trust.addAll((j['trust'] as Map).cast());
    for (final e in (j['rings'] as Map).entries) {
      rings['${e.key}'] = {for (final k in (e.value as Map).entries) '${k.key}': ('${k.value[0]}', '${k.value[1]}')};
    }
    if (role == 'parent') {
      mainId = '${j['box']}';
      boxes[mainId] = Box(mainId, '');
    } else {
      myBox = '${j['box']}';
      boxes[myBox] = Box(myBox, '${j['kid']}');
      for (final e in (j['more'] as Map? ?? const {}).entries) {
        boxes['${e.key}'] = Box('${e.key}', '${e.value}');
      }
      _ask0 = boxes.length > 1;
    }
    shared = true;
    state = SyncState.offline;
    await saveNow();
    await sync();
    return true;
  }

  /// On a parent's phone. [kid] is empty for another parent; several children who share a device stand there with commas. [all]: a device for everyone.
  Future<void> welcome(Uint8List code, {required String name, String kid = '', bool all = false}) => _alone(() async {
        await _round();
        final (slot, key) = await _slot(code);
        final r = await _ask('slot.get', {'slot': slot, 'side': 'a'});
        if (r['blob'] is! String) throw const SyncError(404, 'no code');
        final n = jsonDecode(utf8.decode(await openBytes(key, unb(r['blob'] as String), about: 'a'))) as Map;
        final id = '${n['id']}', pub = '${n['pub']}', x = '${n['x']}', who = kid.isEmpty ? const <String>[] : kid.split(','), box = kid.isEmpty ? mainId : person(who.first)!.s('box'), all0 = [if (kid.isEmpty) mainId, for (final k in who) person(k)!.s('box')];
        if (kid.isEmpty) trust[id] = pub;
        try {
          await _ask('device.add', {
            'id': id, 'pub': pub, 'admin': kid.isEmpty, if (kid.isNotEmpty) 'boxes': all0,
            'envelopes': kid.isEmpty ? await _noteAll(me) : [],
          });
        } catch (e) {
          // Let in already, only the answer was lost.
          if (!(e is SyncError && e.word == 'exists' && main.items[id] == null)) {
            trust.remove(id);
            rethrow;
          }
        }
        _addDevice(null, id, pub, x, name, forKid: kid);
        // The paper code never travels, and neither does anything about the other children.
        final give = jsonEncode({
          'role': kid.isEmpty ? 'parent' : 'child', 'box': box, 'kid': who.firstOrNull ?? '', 'trust': trust,
          if (who.length > 1) 'more': {for (final k in who.skip(1)) person(k)!.s('box'): k}, if (all && kid.isEmpty) ...{'all': true, 'pin': {'s': pin['s'], 'h': pin['h']}},
          'rings': {for (final b in all0) b: {for (final k in rings[b]!.entries) k.key: [k.value.$1, k.value.$2]}},
        });
        await _ask('slot.put', {'slot': slot, 'side': 'b', 'blob': b64(await lockBytes(key, await sealFor(x, utf8.encode(give)), about: 'b'))});
        await saveNow();
      }).whenComplete(sync);

  /// Takes a phone out: the website closes the door and every lock it knew is changed.
  Future<void> removeDevice(String id) => _alone(() async {
        await _round();
        final d = main.items[id]!, kid = d.s('for');
        final keepTrust = Map.of(trust), keepRings = {for (final e in rings.entries) e.key: Map.of(e.value)};
        trust.remove(id);
        final change = kid.isEmpty ? [mainId, for (final k in kids) k.s('box')] : [for (final k in kid.split(',')) if (rings.containsKey(person(k)?.s('box'))) person(k)!.s('box')];
        final fresh = <String, (String, String, String)>{};
        for (final b in change) {
          final k = (newId().substring(0, 8), b64(randomBytes(32)), stamp());
          fresh[b] = k;
          rings[b]![k.$1] = (k.$2, k.$3);
        }
        try {
          await _ask('device.remove', {
            'id': id,
            'notice': b64(utf8.encode(jsonEncode({'by': me.id, 's': await me.sign('removed\n$id')}))),
            'envelopes': await _noteAll(me, not: {id}),
          });
        } catch (e) {
          // Out already, only the answer was lost: then it goes on.
          if (!(e is SyncError && e.word == 'unknown')) {
            trust
              ..clear()
              ..addAll(keepTrust);
            rings
              ..clear()
              ..addAll(keepRings);
            rethrow;
          }
        }
        for (final e in fresh.entries) {
          if (e.key != mainId) put(mainId, 'key', {'box': e.key, 'key': e.value.$2, 't': e.value.$3}, id: e.value.$1);
        }
        put(mainId, 'device', {'x': true}, id: id);
        wantSnap.addAll(change.where(there.contains));
        await saveNow();
      }).whenComplete(sync);

  Future<void> removePerson(String id) async {
    final p = main.items[id]!;
    if (shared) {
      for (final d in [for (final d in devices) if (id.isNotEmpty && d.s('for').split(',').contains(id)) d.id]) {
        await removeDevice(d);
      }
      if (there.contains(p.s('box'))) {
        await _alone(() => _ask('box.remove', {'box': p.s('box')}));
        there.remove(p.s('box'));
      }
    }
    put(mainId, 'person', {'x': true}, id: id);
    for (final e in main.of('event').toList()) {
      final who = e.l('who');
      if (who.contains(id)) {
        put(mainId, 'event', who.length == 1 ? {'x': true} : {'who': [for (final w in who) if (w != id) w]}, id: e.id);
      }
    }
    for (final e in main.of('gift').toList()) {
      if (e.s('for') == id) put(mainId, 'gift', {'x': true}, id: e.id);
    }
    if (using == id) using = '';
    _readMain();
    changed();
  }

  /// All phones are lost: the paper opens the family on this one.
  Future<void> recover(Uint8List code, String name) => _alone(() async {
        final paper = await Identity.fromCode(code), mac = await derive(code, 'recovery mac', 32);
        final r = await _ask('pull', const {'since': {}}, as: paper);
        await _empty();
        try {
          for (final e in r['envelopes'] as List) {
            await _takeNote(paper, '${e['blob']}', mac: mac);
          }
          if (mainId.isEmpty) throw const SyncError(404, 'empty');
          role = 'parent';
          boxes[mainId] = Box(mainId, '');
          // The new phone is let in by the paper, then reads everything itself.
          trust[me.id] = me.pub;
          await _ask('device.add', {'id': me.id, 'pub': me.pub, 'admin': true, 'envelopes': []}, as: paper);
          shared = true;
          await _pull();
          final notes = await _noteAll(paper);
          if (notes.isNotEmpty) await _ask('env.put', {'envelopes': notes}, as: paper);
          _addDevice(me, '', '', '', name);
          await saveNow();
        } catch (_) {
          await _empty();
          rethrow;
        }
      }).whenComplete(sync);

  Future<void> deleteOnline() => _alone(() async {
        await _ask('family.delete', const {});
        _localOnly();
        for (final d in devices) {
          put(mainId, 'device', {'x': true}, id: d.id);
        }
        await saveNow();
        notifyListeners();
      });

  void _localOnly() {
    shared = false;
    state = SyncState.off;
    _sent.clear();
    for (final m in [since, snapped, outbox, unread, compared, mended, told, ahead]) {
      m.clear();
    }
    clashes.clear();
    there.clear();
    wantSnap.clear();
    trust
      ..clear()
      ..[me.id] = me.pub;
    // A family that was deleted online starts again with new boxes.
    _newNumbers();
  }

  void _newNumbers() {
    final b = main, old = mainId;
    mainId = newId();
    boxes.remove(old);
    final n = Box(mainId, '');
    n.items.addAll(b.items);
    n.items.removeWhere((_, i) => i.kind == 'key');
    boxes[mainId] = n;
    rings.clear();
    _newKey(mainId);
    for (final k in kids) {
      final o = boxes.remove(k.s('box')), id = newId();
      boxes[id] = Box(id, k.id)..items.addAll(o?.items ?? {});
      _newKey(id);
      put(mainId, 'person', {'box': id}, id: k.id);
    }
  }

  // ---------------------------------------------------------------- a locked copy in a file

  Future<(Uint8List, String)> backup() async {
    final code = randomBytes(20);
    final j = {'v': 1, 'main': mainId, 'boxes': [for (final b in boxes.values) {'id': b.id, 'child': b.child, 'o': b.all()}]};
    final b = await lockBytes(await derive(code, 'backup', 32), gzip.encode(utf8.encode(jsonEncode(j))));
    return (Uint8List.fromList([...ascii.encode('KJTFAB1\n'), ...b]), codeOf(code));
  }

  /// Reads a saved file completely, without touching the family on this device.
  Future<(String, List<Box>)> readBackup(Uint8List file, Uint8List code) async {
    final m = file.length < 40 ? '' : ascii.decode(file.sublist(0, 8), allowInvalid: true);
    if (!m.startsWith('KJTFAB')) throw const FileError('file');
    if (m != 'KJTFAB1\n') throw const FileError('version');
    final List<int> b;
    try {
      b = await openBytes(await derive(code, 'backup', 32), file.sublist(8));
    } catch (_) {
      throw const FileError('code');
    }
    try {
      final j = jsonDecode(utf8.decode(gzip.decode(b))) as Map, l = <Box>[];
      if (j['v'] != 1) throw const FileError('version');
      for (final b in j['boxes'] as List) {
        final x = Box('${b['id']}', '${b['child']}');
        for (final o in b['o'] as List) {
          x.apply((o as Map).cast());
        }
        l.add(x);
      }
      final main = '${j['main']}';
      if (!l.any((b) => b.id == main)) throw const FileError('damaged');
      return (main, l);
    } on FileError {
      rethrow;
    } catch (_) {
      throw const FileError('damaged');
    }
  }

  Future<void> restore(Uint8List file, Uint8List code) async {
    final (main, l) = await readBackup(file, code);
    _epoch++;
    await _empty();
    unreadable = false;
    role = 'parent';
    mainId = main;
    for (final x in l) {
      for (final i in x.items.values) {
        for (final v in i.f.values) {
          _seen(v.$2);
        }
      }
      boxes[x.id] = x;
    }
    for (final d in devices) {
      put(mainId, 'device', {'x': true}, id: d.id);
    }
    trust[me.id] = me.pub;
    _newNumbers();
    _newer();
    await saveNow();
    notifyListeners();
  }
}
