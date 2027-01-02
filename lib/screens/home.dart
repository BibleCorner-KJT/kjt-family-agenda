import 'package:flutter/material.dart';

import '../data.dart';
import '../day.dart';
import '../lists.dart';
import '../look.dart';
import '../names.dart';
import '../words.dart';
import 'paper.dart';
import 'places.dart';
import 'shopping.dart';
import 'today.dart';

const needKinds = {'broken': ('To fix', Icons.build_outlined), 'due': ('To do', Icons.checklist)};

/// What the home needs: to buy, by shop, and below it what has to be fixed or done.
class HomePage extends Screen {
  const HomePage({super.key});
  @override
  Widget view(BuildContext context) {
    final now = clock(), today = dayKey(now), asks = [for (final k in fam.kids) for (final a in fam.asksOf(fam.boxOf(k)!)) (k, a)];
    final asleep = [for (final i in fam.main.of('buy')) if (fam.waits(i, now)) i]..sort((a, b) => a.s('until').compareTo(b.s('until')));
    final lists = [for (final s in [...fam.shops, null]) if (fam.toBuy(now, shop: s?.id ?? '') case final l when l.isNotEmpty) (s, l)];
    final got = [for (final (_, l) in lists) for (final i in l) if (i.b('cart')) i];
    final l = fam.needs(), late = [for (final n in l) if (n.s('due').isNotEmpty && n.s('due').compareTo(today) <= 0) n], rest = [for (final n in l) if (!late.contains(n)) n];
    final done = fam.needs(done: true).where((n) => n.s('when').compareTo(dayKey(plus(now, -60))) > 0).toList()..sort((a, b) => b.s('when').compareTo(a.s('when')));
    final places = fam.usualPlaces;
    return Page1(tr('Home'), add: (tr('Add'), () => addAnything(context)), actions: [BarIcon(Icons.print_outlined, tr('Print'), () => open(context, const PaperPage(what: 'shop'))), const WhoDot()],
        bottom: got.isEmpty ? null : Big(tr('Finished: {0}', [got.length]), () => say(tr('Finished!'), undo: fam.finishShopping(got, now)), height: 62), [
      const SyncLine(),
      if (late.isNotEmpty) ...[Head(tr('Due today or earlier'), pic: pic('Hardware shop')), Few(2, [for (final n in late) Rows([NeedLine(n)])], (n) => tr('{0} more', [n]))],
      Head(tr('To buy'), pic: pic('Groceries'), more: tr('See all'), tap: () => open(context, const AddGoods())),
      const QuickAdd(),
      if (lists.isEmpty) Empty(tr('Nothing to buy.')),
      for (final (s, l) in lists)
        Rows([
          Line(s == null ? tr('Any shop') : label(s), lead: s == null ? pic('Another shop') : placePic(s), right: '${l.where((i) => !i.b('cart')).length}', end: s == null ? Icon(Icons.chevron_right, color: soft) : shopWho(s), tap: () => open(context, ShopPage(s?.id ?? ''))),
          for (final i in l.take(l.length > 7 ? 5 : 7)) GoodLine(i),
          if (l.length > 7) Line(tr('{0} more', [l.length - 5]), lead: Icon(Icons.more_horiz, color: brand), tap: () => open(context, ShopPage(s?.id ?? ''))),
        ]),
      if (asleep.isNotEmpty)
        Few(0, [
          Rows([for (final i in asleep) Line(label(i), pic: picOf(i, other: 'basket'), sub: '${fam.shopName(i.s('shop'))}, ${nearDay(readDay(i.s('until')) ?? now, now)}', right: tr('Now'), rightColor: brand, tap: () => fam.step(() => fam.put(fam.mainId, 'buy', {'until': ''}, id: i.id)))]),
          const SizedBox(),
        ], (_) => tr('Comes back by itself: {0}', [asleep.length])),
      const SizedBox(height: 10),
      for (final (k, a) in asks) AskCard(k, a),
      Head(tr('Shops and places'), pic: pic('Another shop'), more: places.length > 6 ? tr('See all') : null, tap: () => open(context, const Places())),
      if (places.isEmpty) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(tr('Save each shop or place once. Then every shop has its own list, and a tap is enough to plan a place.'), style: TextStyle(color: soft))),
      Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Wrap(spacing: 8, runSpacing: 8, children: [
          for (final p in places.take(6)) PlaceChip.of(p, () => open(context, PlacePage(p.id)), color: card),
          PlaceChip(Icon(Icons.add, color: brand, size: 28), tr('New shop or place'), () => editPlace(context), color: card),
        ]),
      ),
      Head(tr('To fix or do'), pic: pic('Hardware shop'), more: tr('Add'), tap: () => editNeed(context)),
      if (l.isEmpty) Empty(tr('All is well at home.')),
      if (late.isNotEmpty && rest.isEmpty) Empty(tr('Nothing more; what is due stands on top.')),
      if (rest.isNotEmpty) Rows([for (final n in rest) NeedLine(n)]),
      if (done.isNotEmpty)
        Few(0, [
          Rows([
            for (final n in done.take(30))
              Line(label(n), pic: picOf(n), struck: true, sub: readDay(n.s('when')) == null ? '' : nearDay(readDay(n.s('when'))!, now),
                  // One time of something that repeats stays in the history; only a single thing can be opened again.
                  lead: n.b('log') ? Padding(padding: const EdgeInsets.all(10), child: Icon(Icons.check, color: good)) : Tick(true, label(n), () => fam.step(() => fam.put(fam.mainId, 'need', {'done': false}, id: n.id)))),
          ]),
          const SizedBox(),
        ], (_) => tr('Finished lately: {0}', [done.length])),
    ]);
  }
}

class NeedLine extends StatelessWidget {
  final Item n;
  const NeedLine(this.n, {super.key});
  @override
  Widget build(BuildContext context) {
    final now = clock(), who = fam.namesOf(n), buy = fam.main.items[n.s('buy')];
    return Line(label(n), pic: picOf(n),
        sub: [
          [if (who.isNotEmpty) who, if (readDay(n.s('due')) case final d?) nearDay(d, now), if (n.s('rep').isNotEmpty) n.n('days') > 0 ? dayNames(n.n('days')) : tr(repeatName(n.s('rep')))].join(', '),
          if (fam.nameOf(n.s('for')).isNotEmpty) tr('for {0}', [fam.nameOf(n.s('for'))]),
          if (buy != null && !buy.gone) tr('On the shopping list'),
        ].where((s) => s.isNotEmpty).join('\n'),
        right: n.s('due').isNotEmpty && n.s('due').compareTo(dayKey(now)) < 0 ? tr('late') : '', rightColor: warn,
        lead: Tick(false, label(n), () {
          final s = fam.finishNeed(n, now);
          say(n.s('rep').isEmpty ? tr('Finished!') : tr('Finished! Next time: {0}', [nearDay(readDay(n.s('due')) ?? now, now)]), undo: s);
        }),
        end: WhoTap(whoOf(n), (w) => fam.step(() => fam.put(fam.mainId, 'need', putWho(w, had: n), id: n.id))),
        tap: () => editNeed(context, n: n));
  }
}

/// "Mon, Thu"
String dayNames(int days) => days & 127 == 127 ? tr('Every day') : [for (var i = 0; i < 7; i++) if (days >> i & 1 == 1) weekday(i + 1)].join(', ');

/// Seven buttons for something that comes every week, on one day or on several. 0 stands for the day it begins with.
List<Widget> weekDays(DateTime first, int days, void Function(int) set) {
  final own = 1 << (first.weekday - 1), now = days == 0 ? own : days;
  return [
    Head(tr('On which days? Several are possible.')),
    Pick([for (var i = 0; i < 7; i++) (i, weekday(i + 1))], (i) => now >> i & 1 == 1, (i) {
      final to = now ^ 1 << i;
      if (to != 0) set(to == own ? 0 : to);
    }),
  ];
}

String repeatName(String r) => switch (r) { 'week' => 'Every week', 'month' => 'Every month', 'year' => 'Every year', _ => 'Once' };

Future<void> editNeed(BuildContext context, {Item? n, DateTime? day}) {
  final title = TextEditingController(text: n == null ? '' : label(n));
  var type = needKinds.containsKey(n?.s('type')) ? n!.s('type') : n == null ? 'broken' : 'due', rep = n?.s('rep') ?? '', days = n?.n('days') ?? 0, whom = n?.s('for') ?? '', asked = n != null;
  final who = n == null ? <String>[] : whoOf(n);
  var due = readDay(n?.s('due') ?? '') ?? day;
  Map<String, Object?> fields() => {
        if (n == null || title.text.trim() != label(n)) ...named(title.text), 'type': type, 'due': due == null ? '' : dayKey(due!), 'rep': due == null ? '' : rep,
        // A new day is a new beginning for the repeat.
        if (n != null && n.s('first').isNotEmpty && (due == null || dayKey(due!) != n.s('due'))) 'first': '',
        ...putWho(who, had: n), if (n == null) 'done': false,
        if (days > 0 || n != null && n.f.containsKey('days')) 'days': rep == 'week' && due != null ? days : 0, if (whom.isNotEmpty || n != null && n.f.containsKey('for')) 'for': whom,
      };
  return sheet(context, n == null ? tr('What has to be fixed or done?') : label(n), foot: (c, set) => Big.green(tr('Save'), title.text.trim().isEmpty ? null : () {
    fam.step(() => fam.put(fam.mainId, 'need', fields(), id: n?.id));
    Navigator.pop(c);
  }), (c, set) {
    final buy = fam.main.items[n?.s('buy') ?? ''], listed = buy != null && !buy.gone, ok = title.text.trim().isNotEmpty;
    return [
      TextField(controller: title, textCapitalization: TextCapitalization.sentences, decoration: InputDecoration(hintText: tr('What?')), onChanged: (t) => set(() {
            // "Fix Luke's cabinet" is for Luke. One tap takes it away again.
            if (!asked) whom = fam.namedIn(t)?.id ?? '';
          })),
      if (fam.person(whom) case final p? when !p.gone)
        Padding(padding: const EdgeInsets.only(top: 8), child: Rows([Line(tr('for {0}', [p.s('name')]), lead: Dot.of(p), end: IconButton(icon: Icon(Icons.close, color: soft), tooltip: tr('Not for {0}', [p.s('name')]), onPressed: () => set(() {
              whom = '';
              asked = true;
            })))])),
      if (n == null && title.text.isEmpty) ...[const SizedBox(height: 10), PickFew([for (final h in homeNeeds) (h, tr(h))], (_) => false, (h) => set(() {
            title.text = tr(h);
            type = const {'Tap drips', 'Light does not work', 'Change a light bulb'}.contains(h) ? 'broken' : 'due';
          }), pics: true)],
      if (n != null) PictureLine(title.text, () => set(() {})),
      const SizedBox(height: 12),
      Pick([for (final k in needKinds.entries) (k.key, tr(k.value.$1))], (k) => k == type, (k) => set(() => type = k)),
      const SizedBox(height: 8),
      Big.plain(due == null ? tr('No date') : nearDay(due!, clock()), () async {
        final d = await askDay(c, due ?? dayOf(clock()));
        if (d != null) set(() => due = dayOf(d));
      }, icon: Icons.calendar_today_outlined),
      if (due != null) ...[const SizedBox(height: 6), Pick([for (final r in ['', 'week', 'month', 'year']) (r, tr(repeatName(r)))], (r) => r == rep, (r) => set(() => rep = r)), if (rep == 'week') ...weekDays(due!, days, (d) => set(() => days = d))],
      ...whoDoes(who, set),
      const SizedBox(height: 12),
      if (listed)
        Rows([Line(tr('On the shopping list'), sub: fam.shopName(buy.s('shop')), lead: Icon(Icons.shopping_basket_outlined, color: brand), end: Icon(Icons.chevron_right, color: soft), tap: () {
          Navigator.pop(c);
          if (nav.currentContext case final x?) editGood(x, buy);
        })])
      else
        Big(tr('Put on the shopping list'), !ok ? null : () {
          // Something that was only missing moves to the list. A repair stays here and knows what was ordered.
          final move = n?.s('type') == 'missing' && due == null;
          final s = fam.step(() {
            final i = fam.addToShopping(title.text.trim(), shop: fam.shopFor(title.text)).$1;
            if (!move) {
              fam.put(fam.mainId, 'need', {...fields(), 'buy': i.id}, id: n?.id);
            } else if (n != null) {
              fam.put(fam.mainId, 'need', {'x': true}, id: n.id);
            }
          });
          Navigator.pop(c);
          say(tr('On the shopping list'), undo: s);
        }, icon: Icons.shopping_basket_outlined),
      if (n != null)
        Big.plain(tr('Delete'), () {
          final s = fam.step(() => fam.put(fam.mainId, 'need', {'x': true}, id: n.id));
          Navigator.pop(c);
          say(tr('Deleted'), undo: s);
        }),
    ];
  });
}
