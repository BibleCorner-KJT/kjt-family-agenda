// What belongs to a day. The same answers for the screens and for the printed page.
import 'church.dart';
import 'data.dart';
import 'family.dart';
import 'lists.dart';
import 'names.dart';
import 'words.dart';

/// Everything that is in the same order everywhere: by time, what has no time last.
int byTime(Item a, Item b) {
  String k(Item e) => '${e.s('time').isEmpty ? '99' : e.s('time')}${_age(e)}';
  return k(a).compareTo(k(b));
}

extension DayOfFamily on Family {
  List<Item> eventsOn(DateTime d, {Box? box}) => [for (final e in (box ?? main).of('event')) if (isOn(e, d)) e]..sort((a, b) {
        String k(Item e) => '${timesOn(e, d).$1.isEmpty ? '99' : timesOn(e, d).$1}${_age(e)}';
        return k(a).compareTo(k(b));
      });

  /// The church day, with what this family keeps differently in its parish.
  ChurchDay church(DateTime d, {Item? from}) {
    final s = from ?? settings, c = churchDay(d, old: s?.s('calendar') == 'old'), own = s?.s('fast:${dayKey(d)}') ?? '';
    return own.isEmpty ? c : ChurchDay(c.name, c.great, Fast.values.firstWhere((f) => f.name == own, orElse: () => c.fast), own: true);
  }

  /// Homework that is due up to this day and not finished, and what was finished for this very day.
  List<Item> homeworkFor(Box b, DateTime d) => [
        for (final h in b.of('homework'))
          if (h.s('due') == dayKey(d) || !h.b('done') && h.s('due').compareTo(dayKey(d)) < 0) h,
      ]..sort((a, b) => a.s('due').compareTo(b.s('due')));

  List<Item> tasksOn(Box b, DateTime d, String group) =>
      [for (final t in b.of('task')) if (t.s('group') == group && t.n('days', 127) >> (d.weekday - 1) & 1 == 1) t]..sort(_byAge);

  /// Homework that has to go into the bag for this day.
  List<Item> packOn(Box b, DateTime d) => [for (final h in b.of('homework')) if (h.b('pack') && h.s('due') == dayKey(d)) h]..sort(_byAge);

  bool hasStar(Box b, Item h) => b.items['star:${h.id}']?.gone == false;
  int starsOf(Box b) => b.of('star').fold(0, (n, s) => n + s.n('n', 1));
  List<Item> asksOf(Box b) => [for (final a in b.of('ask')) if (a.s('state').isEmpty) a]..sort(_byAge);

  /// Every place that the family saved; shops are places too.
  List<Item> get places => main.of('shop').toList()..sort(_byAge);
  List<Item> get shops => [for (final p in places) if (isShop(p)) p];

  /// The places where the family goes most often come first.
  List<Item> get usualPlaces {
    final n = <String, int>{};
    for (final e in main.of('event')) {
      if (e.s('at').isNotEmpty) n[e.s('at')] = (n[e.s('at')] ?? 0) + 1;
    }
    for (final i in main.items.values) {
      if (i.kind == 'buy' && i.s('shop').isNotEmpty) n[i.s('shop')] = (n[i.s('shop')] ?? 0) + i.n('times');
    }
    final l = places, at = {for (final (i, p) in l.indexed) p.id: i};
    return l..sort((a, b) => (n[a.id] ?? 0) != (n[b.id] ?? 0) ? (n[b.id] ?? 0) - (n[a.id] ?? 0) : at[a.id]! - at[b.id]!);
  }

  /// What a person may leave out of sight: with [onlyMine] only what this grown-up does, and what is for all.
  bool mine(Iterable<String> who) => !onlyMine || using.isEmpty || who.every((w) => w.isEmpty) || who.contains(using);
  bool waits(Item i, DateTime now) => i.s('until').compareTo(dayKey(now)) > 0;

  /// What is on the list now, for one shop or for all. An empty shop stands for what belongs to no shop.
  List<Item> toBuy(DateTime now, {String? shop}) {
    final known = {for (final s in main.of('shop')) s.id};
    return [for (final i in main.of('buy')) if (!waits(i, now) && (shop == null || (known.contains(i.s('shop')) ? i.s('shop') : '') == shop)) i]..sort(_byAge);
  }

  /// What still has to be bought: not what lies in the trolley already.
  List<Item> left(DateTime now, {String? shop}) => [for (final i in toBuy(now, shop: shop)) if (!i.b('cart')) i];

  /// The shops of exactly this later day.
  List<(Item?, List<Item>)> shopsOn(DateTime d) => [for (final s in shops) if (s.s('day') == dayKey(d)) (s, toBuy(d, shop: s.id))];

  /// Homework, and things of the home that are due on this very day.
  List<(Item, Item)> workOn(DateTime d) => [for (final k in kids) for (final h in boxOf(k)!.of('homework')) if (h.s('due') == dayKey(d)) (k, h)];
  /// [open]: also what has no day; it is to be done all the same.
  List<Item> needsOn(DateTime d, {bool late = false, bool open = false}) => [for (final n in needs()) if (n.s('due') == dayKey(d) || open && n.s('due').isEmpty || late && n.s('due').isNotEmpty && n.s('due').compareTo(dayKey(d)) < 0) n];

  /// The shops with something on their list. A shop that was given a day waits for that day.
  List<(Item?, List<Item>)> shopsToVisit(DateTime d) => [
        for (final s in [...shops, null])
          if ((s?.s('day') ?? '').compareTo(dayKey(d)) <= 0)
            if (toBuy(d, shop: s?.id ?? '') case final l when l.isNotEmpty) (s, l),
      ];

  List<Item> needs({bool done = false}) => [for (final n in main.of('need')) if (n.b('done') == done) n]
    ..sort((a, b) => '${a.s('due').isEmpty ? '9' : a.s('due')}${_age(a)}'.compareTo('${b.s('due').isEmpty ? '9' : b.s('due')}${_age(b)}'));

  /// The next school day for which the bag is packed: from two o'clock on not today any more.
  DateTime bagDay(DateTime now, {int? school}) {
    final s = school ?? schoolDays;
    var d = now.hour >= 14 ? plus(dayOf(now), 1) : dayOf(now);
    for (var i = 0; i < 7 && s & 127 != 0 && s >> (d.weekday - 1) & 1 == 0; i++) {
      d = plus(d, 1);
    }
    return d;
  }

  /// Birthdays and, in Christian mode, name days of the coming days.
  List<(DateTime, String)> joys(DateTime now, {int within = 14}) => [
        for (final p in people)
          for (final (f, say) in [('bday', 'Birthday of {0}'), if (christian) ('nday', 'Name day of {0}')])
            if (nextDate(p.s(f), now) case final d? when daysBetween(now, d) <= within) (d, tr(say, [p.s('name')])),
      ]..sort((a, b) => a.$1.compareTo(b.$1));

  String nameOf(String id) => person(id)?.gone == false ? person(id)!.s('name') : '';
  String whoText(Item e) => e.l('who').isEmpty ? tr('Everyone') : namesOf(e);

  /// Everyone who does it, by name; empty when nobody was chosen.
  String namesOf(Item i) => [for (final w in whoOf(i)) nameOf(w)].where((n) => n.isNotEmpty).join(', ');

  /// The one of the family whose name stands in these words: "Fix Luke's cabinet", "shoes for Mary".
  Item? namedIn(String text) {
    final t = text.toLowerCase();
    for (final p in people) {
      final n = RegExp.escape(p.s('name').trim().toLowerCase());
      if (n.isEmpty) continue;
      // A single letter or a word like Art must really belong to somebody: Art's desk, for Art.
      if (RegExp('(^|[\\s,])$n[\'’]s?(?=[\\s,.]|\$)|(^|\\s)(for|pour|para|de|ل|لـ)\\s*$n(?=[\\s,.]|\$)', unicode: true).hasMatch(t)) return p;
    }
    return null;
  }

  /// "shoes for Mary": the thing, and for whom.
  (String, String) splitFor(String text) {
    for (final p in people) {
      final m = p.s('name').trim().isEmpty ? null : RegExp('^(.+?)\\s+(?:for|pour|para|لـ?)\\s*${RegExp.escape(p.s('name').trim())}\$', caseSensitive: false, unicode: true).firstMatch(text.trim());
      if (m != null) return (m[1]!, p.s('name'));
    }
    return (text, '');
  }

  /// A chore that several children do together has the same number in each box: who ticks it, ticks it for all.
  void tickTask(Box b, Item t, String key, bool on) {
    put(b.id, 'task', {key: on}, id: t.id);
    if (t.b('team')) _teams();
  }

  /// What one child of a team ticked is ticked for the others; the newest counts.
  void shareTicks() => _teams();
  void _teams() {
    final from = 'd:${dayKey(plus(clock(), -3))}';
    for (final b in boxes.values.toList()) {
      for (final t in b.of('task').toList()) {
        if (!t.b('team')) continue;
        for (final e in t.f.entries.toList()) {
          if (!e.key.startsWith('d:') || e.key.compareTo(from) < 0) continue;
          for (final o in boxes.values.toList()) {
            final x = o.id == b.id ? null : o.items[t.id];
            if (x == null || x.gone || !x.b('team')) continue;
            final have = x.f[e.key];
            if (have == null ? e.value.$1 == true : have.$1 != e.value.$1 && have.$2.compareTo(e.value.$2) < 0) put(o.id, 'task', {e.key: e.value.$1}, id: t.id);
          }
        }
      }
    }
  }

  String shopName(String id) => main.items[id]?.gone == false ? label(main.items[id]!) : tr('Any shop');

  /// Two things of one person at the same time.
  Item? clash(DateTime d, String time, String end, List<String> who, {String not = ''}) {
    if (time.isEmpty) return null;
    int m(String t) => int.parse(t.substring(0, 2)) * 60 + int.parse(t.substring(3));
    final a = m(time), b = end.isEmpty ? a + 60 : m(end);
    for (final e in eventsOn(d)) {
      final (from, to) = timesOn(e, d);
      if (e.id == not || from.isEmpty) continue;
      final x = m(from), y = to.isEmpty ? x + 60 : m(to), w = e.l('who');
      if (x < b && a < y && who.isNotEmpty && w.isNotEmpty && who.any(w.contains)) return e;
    }
    return null;
  }

  /// Bought: usual things come back by themselves, the others leave the list.
  Act finishShopping(Iterable<Item> bought, DateTime now) => step(() {
        for (final i in bought.toList()) {
          final every = i.n('every'), times = {'times': i.n('times') + 1, 'last': i.s('qty'), if (i.n('times') > 0 || i.f.containsKey('usual')) 'usual': i.s('last') == i.s('qty') ? i.s('qty') : ''};
          if (i.s('rep') == 'month') {
            // Always the same day of the month: bought on the 31st, it comes back on 28 February and on 31 March.
            final first = i.s('first').isEmpty ? dayKey(now) : i.s('first');
            put(mainId, 'buy', {...times, 'cart': false, 'first': first, 'until': dayKey(nextFall(first, 'month', plus(now, 1))!)}, id: i.id);
          } else {
            put(mainId, 'buy', every > 0 ? {...times, 'cart': false, 'until': dayKey(plus(now, every))} : {...times, 'x': true, 'cart': false, 'bought': dayKey(now)}, id: i.id);
          }
        }
        // The day that a shop was given is over once it was visited.
        for (final s in {for (final i in bought) i.s('shop')}) {
          if (main.items[s] case final x? when x.s('day').isNotEmpty) put(mainId, 'shop', {'day': ''}, id: x.id);
        }
      });

  /// Done. A bill that comes every month moves on by one month; earlier ones that were missed are not skipped.
  Act finishNeed(Item n, DateTime now) => step(() {
        final due = n.s('due'), rep = n.s('rep');
        if (rep.isEmpty || due.isEmpty) {
          put(mainId, 'need', {'done': true, 'when': dayKey(now)}, id: n.id);
          return;
        }
        // The day it began with is kept: 31 January, 28 February, 31 March.
        final first = n.s('first').isEmpty ? due : n.s('first');
        put(mainId, 'need', {'first': first, 'due': dayKey(nextFall(first, rep, plus(DateTime.parse(due), 1), days: n.n('days'))!)}, id: n.id);
        put(mainId, 'need', {'title': n.s('title'), 'g': n.s('g'), 'type': n.s('type'), 'due': due, 'rep': '', 'done': true, 'log': true, 'when': dayKey(now), 'x': false}, id: '${n.id}:$due');
      });

  /// This thing on any list that is open now, or asleep.
  Item? onList(String title, {String? shop, bool asleep = true, DateTime? now}) {
    final k = keyOf(title);
    for (final i in main.of('buy')) {
      if (keyOfItem(i) == k && (shop == null || i.s('shop') == shop) && (asleep || !waits(i, now!))) return i;
    }
    return null;
  }

  /// Where this thing was last bought, or else the shop that fits best: meat goes to the butcher. Nothing fits: any shop.
  String shopFor(String title) {
    final k = keyOf(title), known = {for (final s in shops) s.id};
    Item? last;
    for (final i in main.items.values) {
      if (i.kind == 'buy' && known.contains(i.s('shop')) && keyOfItem(i) == k && (last == null || _newest(i).compareTo(_newest(last)) > 0)) last = i;
    }
    if (last != null) return last.s('shop');
    final g = groupOf(k), fit = [for (final s in shops) if (g != null && sells(s).contains(g)) s]..sort((a, b) => sells(a).length - sells(b).length);
    return fit.firstOrNull?.id ?? (shops.length == 1 ? shops.single.id : '');
  }

  /// The amount that was bought the last two times.
  String usualOf(String title) {
    final k = keyOf(title);
    Item? last;
    for (final i in main.items.values) {
      if (i.kind == 'buy' && i.s('usual').isNotEmpty && keyOfItem(i) == k && (last == null || _newest(i).compareTo(_newest(last)) > 0)) last = i;
    }
    return last?.s('usual') ?? '';
  }

  /// One more or one fewer. Fewer than one takes it off the list.
  Act stepGood(Item i, int by) => step(() {
        final q = stepped(i.s('qty'), by);
        put(mainId, 'buy', q == null ? {'x': true, 'cart': false} : {'qty': q}, id: i.id);
      });

  /// Puts a thing on a list, once. True when it was there already; then nothing of it changes.
  (Item, bool) addToShopping(String title, {String? shop, String qty = '', int every = 0, String rep = '', String why = ''}) {
    final now = clock();
    // Without a shop it is enough that it is on any list.
    final have = shop != null ? onList(title, shop: shop) : onList(title, asleep: false, now: now) ?? onList(title), s = shop ?? shopFor(title);
    if (have case final i?) {
      if (!waits(i, now)) return (i, true);
      // It waited to come back: now it is needed earlier.
      put(mainId, 'buy', {'until': '', 'cart': false, if (qty.isNotEmpty) 'qty': qty}, id: i.id);
      return (i, false);
    }
    if (qty.isEmpty) qty = usualOf(title);
    // Two parents who add the same thing for the same shop without internet write the same record.
    final same = 'buy:$s:${keyOf(title)}', taken = main.items[same]?.gone == false;
    final id = put(mainId, 'buy', {
      ...named(title), 'shop': s, 'qty': qty, 'every': every, 'cart': false, 'until': '', 'x': false,
      if (rep.isNotEmpty || main.items[same] != null) 'rep': rep, if (main.items[same] != null) 'first': '', if (why.isNotEmpty || main.items[same] != null) 'why': why, if (main.items[same] != null) ...putWho(const [], had: main.items[same]),
    }, id: taken ? null : same);
    return (main.items[id]!, false);
  }

  /// To another shop. What is there already is not put there twice.
  void moveToShop(Item i, String shop) {
    final there = onList(i.s('title'), shop: shop);
    if (there == null || there.id == i.id) {
      put(mainId, 'buy', {'shop': shop}, id: i.id);
    } else {
      put(mainId, 'buy', {if (there.s('qty').isEmpty) 'qty': i.s('qty'), if (waits(there, clock()) && !waits(i, clock())) 'until': ''}, id: there.id);
      put(mainId, 'buy', {'x': true}, id: i.id);
    }
  }

  /// What the family buys most, then what was on the lists lately; not what is on them now.
  List<String> recent(DateTime now, {int n = 8}) {
    final on = {for (final i in toBuy(now)) keyOfItem(i)}, all = [for (final i in main.items.values) if (i.kind == 'buy' && i.s('title').isNotEmpty) i]..sort((a, b) => a.n('times') != b.n('times') ? b.n('times') - a.n('times') : _newest(b).compareTo(_newest(a)));
    final l = <String, String>{};
    for (final i in all) {
      if (!on.contains(keyOfItem(i))) l.putIfAbsent(keyOfItem(i), () => label(i));
      if (l.length == n) break;
    }
    return l.values.toList();
  }

  /// Lists that the family saved to put them on the shopping list again with one tap.
  List<Item> get favs => main.of('fav').toList()..sort((a, b) => a.s('title').toLowerCase().compareTo(b.s('title').toLowerCase()));

  /// One thing of such a list is kept as "amount, tab, name"; of a ready-made thing it is the name that never changes.
  static String favOf(String title, String qty) => '$qty\t${presetOf(title) ?? title.trim()}';
  static (String, String) favGood(String s) => (tr(nowCalled[s.split('\t').last] ?? s.split('\t').last), s.contains('\t') ? s.split('\t').first : '');
  Act useFav(Item f, {String? shop}) => step(() {
        for (final (t, q) in f.l('goods').map(favGood)) {
          addToShopping(t, shop: shop, qty: q);
        }
      });

  /// Groups that this family never buys from.
  Set<String> get hidden => {for (final g in settings?.l('hide') ?? const <String>[]) groupNow[g] ?? g};

  /// Weights are offered in pounds.
  bool get pounds => settings?.s('weight') == 'lb';

  /// A routine or a chore, once for this child and group. True when it was there already.
  (Item?, bool) addTask(Box b, String group, String title, int days) {
    final k = keyOf(title);
    for (final t in b.of('task')) {
      if (t.s('group') == group && keyOfItem(t) == k) return (t, true);
    }
    return (b.items[put(b.id, 'task', {...named(title), 'group': group, 'days': days})], false);
  }

  /// A new school week: bags that followed the old one follow the new one.
  void setSchoolDays(int days) => step(() {
        final old = schoolDays;
        saveSettings({'school': days});
        for (final k in kids) {
          final b = boxOf(k)!;
          for (final t in b.of('task').toList()) {
            if (t.s('group') == 'bag' && t.n('days', 127) == old) put(b.id, 'task', {'days': days}, id: t.id);
          }
        }
      });
}

String _age(Item i) => i.f['title']?.$2 ?? i.f['text']?.$2 ?? '';
String _newest(Item i) => i.f.values.fold('', (a, v) => v.$2.compareTo(a) > 0 ? v.$2 : a);

/// In the order in which they were first written; a new name keeps its place well enough.
int _byAge(Item a, Item b) => _age(a).compareTo(_age(b));

/// Groceries of the group a name belongs to, for the picture.
String? groupOf(String id) {
  for (final (g, l) in goods) {
    if (l.contains(id)) return g;
  }
  return null;
}
