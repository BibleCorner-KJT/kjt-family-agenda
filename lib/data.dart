// The things of a family and how changes from several phones come together.
// Every change says: this thing, these fields, this moment. The newest wins, field by field.

typedef Op = Map<String, Object?>;

/// Today; set in tests.
DateTime Function() clock = DateTime.now;

class Item {
  final String id, kind;

  /// Field: value and the moment it was written.
  final Map<String, (Object?, String)> f;
  Item(this.id, this.kind, [Map<String, (Object?, String)>? f]) : f = f ?? {};

  Object? operator [](String k) => f[k]?.$1;
  String s(String k) => this[k] is String ? this[k] as String : '';
  int n(String k, [int or = 0]) => this[k] is num ? (this[k] as num).toInt() : or;
  bool b(String k) => this[k] == true;
  List<String> l(String k) => this[k] is List ? [for (final x in this[k] as List) '$x'] : const [];
  bool get gone => b('x');
}

/// One locked box. [child] is the person it belongs to; empty for the parents' box.
class Box {
  final String id;
  String child;
  final Map<String, Item> items = {};
  Box(this.id, this.child);

  Iterable<Item> of(String kind) => items.values.where((i) => i.kind == kind && !i.gone);

  /// True when something changed.
  bool apply(Op o) {
    final id = o['i'], kind = o['k'], t = o['t'], f = o['f'];
    if (id is! String || kind is! String || t is! String || f is! Map) return false;
    final i = items[id] ??= Item(id, kind);
    if (i.kind != kind) return false;
    var any = false;
    for (final e in f.entries) {
      final k = '${e.key}', old = i.f[k];
      // The same moment on two phones cannot happen, because it ends with the phone's number.
      if (old == null || t.compareTo(old.$2) > 0) {
        i.f[k] = (e.value, t);
        any = true;
      }
    }
    return any;
  }

  /// Everything as changes, fields of the same moment together.
  List<Op> all() => [
        for (final i in items.values)
          for (final t in {for (final v in i.f.values) v.$2})
            {'i': i.id, 'k': i.kind, 't': t, 'f': {for (final e in i.f.entries) if (e.value.$2 == t) e.key: e.value.$1}},
      ];

  /// Ticks older than three months are not kept.
  void tidy(DateTime now) {
    final before = 'd:${dayKey(DateTime(now.year, now.month, now.day - 92))}';
    for (final i in items.values) {
      if (i.kind == 'task' || i.kind == 'event') i.f.removeWhere((k, _) => k.startsWith('d:') && k.compareTo(before) < 0);
    }
  }
}

/// What a child's phone may change. The parents' phones leave out everything else, whatever that phone says.
Op? childMay(Op o, Box box) {
  final f = o['f'], have = box.items[o['i']];
  if (f is! Map) return null;
  final ok = switch (o['k']) {
    'task' when have != null => (String k) => k.startsWith('d:'),
    // A child may write down homework and kind deeds, and change or remove only its own.
    'homework' => (String k) => have != null && (k == 'done' || k == 'packed') || (have == null || have.s('by') == 'child') && const {'title', 'g', 'due', 'pack', 'done', 'packed', 'x'}.contains(k),
    'deed' => (String k) => have != null && (k == 'done' || k == 'day') || (have == null || have.s('by') == 'child') && const {'title', 'g', 'day', 'done', 'x'}.contains(k),
    'ask' => (String k) => k == 'text' || k == 'day' || (k == 'x' && have != null),
    _ => (String k) => false,
  };
  final g = {for (final e in f.entries) if (ok('${e.key}')) '${e.key}': e.value};
  // Whoever the phone says wrote it: here it was the child.
  if (have == null && g.isNotEmpty && (o['k'] == 'homework' || o['k'] == 'deed')) g['by'] = 'child';
  return g.isEmpty ? null : {...o, 'f': g};
}

String two(int n) => '$n'.padLeft(2, '0');
String dayKey(DateTime d) => '${d.year}-${two(d.month)}-${two(d.day)}';
DateTime dayOf(DateTime d) => DateTime(d.year, d.month, d.day);
DateTime? readDay(String s) => s.length == 10 ? DateTime.tryParse(s) : null;
int daysBetween(DateTime a, DateTime b) => DateTime.utc(b.year, b.month, b.day).difference(DateTime.utc(a.year, a.month, a.day)).inDays;
DateTime plus(DateTime d, int n) => DateTime(d.year, d.month, d.day + n);

/// Whether something of [first] with this repeat falls on [d].
bool falls(String first, String rep, DateTime d) {
  final a = readDay(first);
  if (a == null) return false;
  final n = daysBetween(a, d);
  if (n < 0) return false;
  final last = DateTime(d.year, d.month + 1, 0).day, day = a.day > last ? last : a.day;
  return switch (rep) {
    'week' => n % 7 == 0,
    'month' => d.day == day,
    'year' => d.month == a.month && d.day == day,
    _ => n == 0,
  };
}

/// The next day of a repeat, [d] included. A first day far ahead is found too.
DateTime? nextFall(String first, String rep, DateTime d, {List<String> skip = const []}) {
  final a = readDay(first);
  if (a == null) return null;
  final from = a.isAfter(d) ? a : dayOf(d);
  for (var i = 0; i < (rep.isEmpty ? 1 : 800); i++) {
    if (falls(first, rep, plus(from, i)) && !skip.contains(dayKey(plus(from, i)))) return plus(from, i);
  }
  return null;
}

/// Whether this event is on this day; single days of a series can be left out.
bool isOn(Item e, DateTime d) => falls(e.s('day'), e.s('rep'), d) && !e.l('skip').contains(dayKey(d));

/// The next time a birthday such as 02-22 comes, today included.
DateTime? nextDate(String md, DateTime now) {
  final p = md.split('-').map(int.tryParse).toList();
  if (p.length != 2 || p[0] == null || p[1] == null) return null;
  final t = dayOf(now);
  for (final y in [t.year, t.year + 1]) {
    // A birthday on 29 February is kept on the 28th in other years.
    final last = DateTime(y, p[0]! + 1, 0).day, d = DateTime(y, p[0]!, p[1]! > last ? last : p[1]!);
    if (!d.isBefore(t)) return d;
  }
  return null;
}
