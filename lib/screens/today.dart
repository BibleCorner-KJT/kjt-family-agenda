import 'package:flutter/material.dart';

import '../church.dart';
import '../data.dart';
import '../day.dart';
import '../device.dart';
import '../family.dart';
import '../lists.dart' as lists;
import '../look.dart';
import '../names.dart';
import '../remind.dart';
import '../update.dart';
import '../version.dart';
import '../words.dart';
import 'home.dart';
import 'kids.dart';
import 'paper.dart';
import 'places.dart';
import 'settings.dart';
import 'shopping.dart';
import 'who.dart';

/// Three looks at the same plans: today, seven days, or a month.
class Agenda extends StatefulWidget {
  final void Function(int) go;
  const Agenda(this.go, {super.key});
  @override
  State<Agenda> createState() => _AgendaState();
}

class _AgendaState extends State<Agenda> with Live {
  /// 0 today, 1 week, 2 month.
  int view = 0;

  /// How many weeks away the open week is, and the day that is open in the month.
  int weeks = 0;
  DateTime? chosen;

  void show(DateTime d) => setState(() {
        chosen = d;
        view = 2;
      });

  @override
  Widget build(BuildContext context) {
    final today = dayOf(clock()), from = plus(today, weeks * 7), open_ = chosen ?? today;
    final grown = [for (final p in fam.people) if (!p.b('child')) p], me = fam.person(fam.using), choice = me != null && !me.gone && grown.length > 1;
    return Page1(tr('Agenda'), add: (tr('Add'), () => addAnything(context, day: view == 2 && open_ != today ? open_ : null)), actions: [
      BarIcon(Icons.print_outlined, tr('Print'), () => open(context, PaperPage(week: view == 1, what: view == 2 ? 'month' : '', day: view == 1 ? from : view == 2 ? open_ : today))),
      const WhoDot(),
    ], [
      const SyncLine(),
      Parts([tr('Today'), tr('Week'), tr('Month')], view, (i) => setState(() {
            view = i;
            weeks = 0;
            chosen = null;
          })),
      if (view == 0 && fam.christian) ChurchLine(today),
      if (choice)
        Padding(padding: const EdgeInsets.only(bottom: 8), child: Pick([(false, tr('Whole family')), (true, tr('My things'))], (m) => m == fam.onlyMine, (m) {
          fam.onlyMine = m;
          fam.changed();
        })),
      if (view == 0) ..._today(today, choice),
      if (view == 1) ..._week(from, today),
      if (view == 2) ..._month(open_, today),
    ]);
  }

  List<Widget> _today(DateTime day, bool choice) {
    final now = clock();
    final asks = [for (final k in fam.kids) for (final a in fam.asksOf(fam.boxOf(k)!)) (k, a)], joys = fam.joys(now);
    return [
      for (final c in fam.clashes.toList()) ClashCard(c),
      ..._day(day, tr('Appointments and places'), choice),
      const SizedBox(height: 6),
      Few(2, [for (final (k, a) in asks) AskCard(k, a)], (n) => tr('{0} more questions', [n])),
      Few(1, [
        for (final (d, s) in joys)
          Padding(padding: const EdgeInsets.only(bottom: 6), child: Hint(daysBetween(now, d) == 0 ? '$s: ${tr('Today')}!' : '$s: ${nearDay(d, now)}', icon: Icons.cake_outlined, color: note)),
      ], (n) => tr('{0} more to celebrate', [n])),
    ];
  }

  /// Everything of one day.
  List<Widget> _day(DateTime day, String title, bool choice) {
    final here = day == dayOf(clock()), p = Plans(day), dated = [for (final n in p.needs) if (n.s('due').isNotEmpty) n], undated = [for (final n in p.needs) if (n.s('due').isEmpty) n];
    final few = undated.length > 5 ? 4 : undated.length;
    return [
      Head(title),
      if (p.events.isEmpty && p.shops.isEmpty) Empty(here ? tr('Nowhere to go today.') : tr('Nowhere to go on this day.')),
      if (p.events.isNotEmpty) Rows([for (final e in p.events) EventLine(e, day, tick: true)]),
      for (final (s, l) in p.shops) ShopBlock(s, l),
      if (p.work.isNotEmpty) ...[Head(tr('Homework due')), if (fam.onlyMine && choice) Padding(padding: const EdgeInsetsDirectional.only(start: 4, bottom: 6), child: Text(tr('School is for both parents.'), style: small)), Rows([for (final (k, h) in p.work) WorkLine(k, h)])],
      if (p.needs.isNotEmpty) ...[
        Head(tr('To fix or do'), more: here ? tr('See all') : null, tap: () => widget.go(1)),
        Rows([
          for (final n in dated) NeedLine(n), for (final n in undated.take(few)) NeedLine(n),
          if (few < undated.length) Line(tr('{0} more', [undated.length - few]), lead: Icon(Icons.more_horiz, color: brand), tap: () => widget.go(1)),
        ]),
      ],
    ];
  }

  Widget _turn(String text, void Function(int) move) => Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Row(children: [
          IconButton(iconSize: 32, color: brand, tooltip: tr('Before'), icon: const Icon(Icons.chevron_left), onPressed: () => setState(() => move(-1))),
          Expanded(child: Text(text, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleMedium)),
          IconButton(iconSize: 32, color: brand, tooltip: tr('Next'), icon: const Icon(Icons.chevron_right), onPressed: () => setState(() => move(1))),
        ]),
      );

  /// Seven days below each other, each with all that belongs to it.
  List<Widget> _week(DateTime from, DateTime today) {
    final rest = weeks == 0 ? [for (final n in fam.needsOn(today, open: true)) if (n.s('due').isEmpty && fam.mine(whoOf(n))) n] : const <Item>[];
    return [
      _turn('${shortDay(from)} – ${shortDay(plus(from, 6))}', (n) => weeks += n),
      for (var i = 0; i < 7; i++) DayCard(plus(from, i), () => show(plus(from, i))),
      if (rest.isNotEmpty) ...[Head(tr('To fix or do, without a day')), Rows([for (final n in rest) NeedLine(n)])],
    ];
  }

  /// The month as on a wall calendar; the chosen day stands below it.
  List<Widget> _month(DateTime day, DateTime today) => [
        _turn(monthName(day), (n) {
          final m = DateTime(day.year, day.month + n);
          chosen = m.year == today.year && m.month == today.month ? today : m;
        }),
        MonthGrid(day, show),
        ..._day(day, day == today ? tr('Today') : longDay(day), false),
        if (fam.christian) ChurchLine(day),
        Rows([Line(tr('Everything planned'), lead: Icon(Icons.list_alt, color: brand), end: Icon(Icons.chevron_right, color: soft), tap: () => open(context, const CalendarPage()))]),
      ];
}

/// What one day holds for whoever looks. What comes next stands first; what is ticked goes to the end.
class Plans {
  final List<Item> events, needs;
  final List<(Item?, List<Item>)> shops;
  final List<(Item, Item)> work;
  const Plans._(this.events, this.shops, this.work, this.needs);
  factory Plans(DateTime day) {
    final now = clock(), here = day == dayOf(now), k = 'd:${dayKey(day)}', all = [for (final e in fam.eventsOn(day)) if (fam.mine([...e.l('who'), if (e.s('pick').isNotEmpty) e.s('pick')])) e];
    return Plans._(
      [for (final e in all) if (!e.b(k)) e, for (final e in all) if (e.b(k)) e],
      [
        for (final (s, l) in here ? fam.shopsToVisit(now) : fam.shopsOn(day))
          // Who goes to the shop sees the whole list but what somebody else brings; the others see what they bring.
          if ([for (final i in l) if (fam.mine(whoOf(i).isEmpty && s != null ? whoOf(s) : whoOf(i))) i] case final own when own.isNotEmpty || l.isEmpty && fam.mine(s == null ? const [] : whoOf(s))) (s, own),
      ],
      [for (final (k, h) in here ? [for (final k in fam.kids) for (final h in fam.homeworkFor(fam.boxOf(k)!, now)) (k, h)] : fam.workOn(day)) if (fam.mine(whoOf(h))) (k, h)],
      [for (final n in fam.needsOn(day, late: here, open: here)) if (fam.mine(whoOf(n))) n],
    );
  }
}

/// One day of the week: its date, and everything of it in short lines.
class DayCard extends StatelessWidget {
  final DateTime day;
  final VoidCallback tap;
  const DayCard(this.day, this.tap, {super.key});
  @override
  Widget build(BuildContext context) {
    final now = clock(), p = Plans(day), feast = fam.christian ? fam.church(day) : null, needs = [for (final n in p.needs) if (n.s('due').isNotEmpty) n];
    final empty = p.events.isEmpty && p.shops.isEmpty && p.work.isEmpty && needs.isEmpty;
    return Rows([
      Line(nearDay(day, now) == shortDay(day) ? weekdayLong(day) : nearDay(day, now),
          sub: [if (feast != null && feast.name.isNotEmpty) feast.name, if (feast != null && feast.rule.isNotEmpty) feast.rule, if (empty) tr('Nothing planned.')].join('\n'),
          lead: Container(
            width: 42, height: 42, alignment: Alignment.center, decoration: BoxDecoration(color: day == dayOf(now) ? brand : tint, borderRadius: BorderRadius.circular(13)),
            child: Text('${day.day}', textScaler: capped(context, 1.2), style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: day == dayOf(now) ? onBrand : brand)),
          ),
          end: IconButton(icon: Icon(Icons.add_circle_outline, color: brand), tooltip: '${tr('Add')}, ${longDay(day)}', onPressed: () => addAnything(context, day: day)), tap: tap),
      for (final e in p.events) EventLine(e, day, tick: true),
      for (final (s, l) in p.shops)
        Line(s == null ? tr('Any shop') : label(s), pic: s == null ? pic('Another shop') : placePic(s), lead: Tick(l.isNotEmpty && l.every((i) => i.b('cart')), tr('Finished at {0}', [s == null ? tr('Any shop') : label(s)]), () => finishShop(context, s, l)),
            sub: [if (s != null && fam.namesOf(s).isNotEmpty) fam.namesOf(s), tr('{0} to buy', [l.where((i) => !i.b('cart')).length])].join(', '), end: shopWho(s), tap: () => open(context, ShopPage(s?.id ?? ''))),
      for (final (k, h) in p.work) WorkLine(k, h),
      for (final n in needs) NeedLine(n),
    ]);
  }
}

/// A month on a wall calendar. A dot says that there is something on that day.
class MonthGrid extends StatelessWidget {
  final DateTime day;
  final void Function(DateTime) tap;
  const MonthGrid(this.day, this.tap, {super.key});
  @override
  Widget build(BuildContext context) {
    final today = dayOf(clock()), first = DateTime(day.year, day.month), from = plus(first, 1 - first.weekday), weeks = (daysBetween(from, DateTime(day.year, day.month + 1)) + 6) ~/ 7;
    Widget one(DateTime d) {
      final on = d == day, full = busyOn(d), out = d.month != day.month;
      return Semantics(
        button: true, selected: on, label: [longDay(d), if (full) tr('something is planned')].join(', '),
        child: InkWell(
          onTap: () => tap(d), borderRadius: BorderRadius.circular(14),
          child: ExcludeSemantics(
            child: Container(
              height: 50, margin: const EdgeInsets.all(1),
              decoration: BoxDecoration(color: on ? brand : Colors.transparent, borderRadius: BorderRadius.circular(14), border: d == today && !on ? Border.all(color: brand, width: 2) : null),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text('${d.day}', textScaler: capped(context, 1.2), style: TextStyle(fontSize: 18, height: 1.15, fontWeight: out ? FontWeight.w500 : FontWeight.w800, color: on ? onBrand : out ? soft : ink)),
                const SizedBox(height: 3),
                Container(width: 7, height: 7, decoration: BoxDecoration(shape: BoxShape.circle, color: !full ? Colors.transparent : on ? gold : brand)),
              ]),
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: card, borderRadius: BorderRadius.circular(20), clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(5, 9, 5, 5),
          child: Column(children: [
            ExcludeSemantics(child: Row(children: [for (var i = 1; i <= 7; i++) Expanded(child: FittedBox(fit: BoxFit.scaleDown, child: Text(weekday(i), textScaler: capped(context, 1.1), style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: soft))))])),
            const SizedBox(height: 4),
            for (var w = 0; w < weeks; w++) Row(children: [for (var i = 0; i < 7; i++) Expanded(child: one(plus(from, w * 7 + i)))]),
          ]),
        ),
      ),
    );
  }
}

/// Large parts of one page beside each other; one is open.
class Parts extends StatelessWidget {
  final List<String> names;
  final int on;
  final void Function(int) tap;
  const Parts(this.names, this.on, this.tap, {super.key});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Material(
          color: card, borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: Row(children: [
              for (final (i, n) in names.indexed)
                Expanded(child: Material(
                  color: i == on ? brand : Colors.transparent, borderRadius: BorderRadius.circular(15),
                  child: InkWell(
                    onTap: () => tap(i), borderRadius: BorderRadius.circular(15),
                    child: Semantics(button: true, selected: i == on, child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 48),
                      child: Padding(padding: const EdgeInsets.symmetric(horizontal: 6), child: Center(heightFactor: 1, child: FittedBox(fit: BoxFit.scaleDown, child: Text(n, style: TextStyle(fontWeight: FontWeight.w800, color: i == on ? onBrand : ink))))),
                    )),
                  ),
                )),
            ]),
          ),
        ),
      );
}

/// Something is planned on this day.
bool busyOn(DateTime d) {
  final p = Plans(d);
  return p.events.isNotEmpty || p.shops.isNotEmpty || p.work.any((w) => !w.$2.b('done')) || p.needs.any((n) => n.s('due').isNotEmpty);
}

/// The picture of whoever uses the app now; a tap changes it.
class WhoDot extends Screen {
  const WhoDot({super.key});
  @override
  Widget view(BuildContext context) {
    final p = fam.person(fam.using);
    return Tooltip(
      message: tr('Who is using it?'),
      child: InkWell(
        customBorder: const CircleBorder(), onTap: () => changeWho(context),
        child: Semantics(button: true, label: tr('Who is using it?'), child: SizedBox(width: 48, height: 48, child: Center(child: p == null || p.gone ? const Icon(Icons.people_outline, size: 27, color: Colors.white) : Dot.of(p, size: 34)))),
      ),
    );
  }
}

/// How the phones of the family stand, in one quiet line. Never silent when something waits.
class SyncLine extends Screen {
  const SyncLine({super.key});
  @override
  Widget view(BuildContext context) => !fam.shared && fam.state != SyncState.removed
      ? const SizedBox()
      : InkWell(
          onTap: fam.sync, borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(4, 2, 4, 10),
            child: Row(children: [
              Icon(syncWaits ? Icons.cloud_off_outlined : Icons.cloud_done_outlined, size: 19, color: syncWaits ? warn : good), const SizedBox(width: 8),
              Expanded(child: Text(syncWaits && fam.waiting > 0 ? '${stateText()} (${fam.waiting})' : stateText(), style: small.copyWith(color: syncWaits ? warn : soft))),
            ]),
          ),
        );
}

const _fieldNames = {'title': 'Name', 'name': 'Name', 'qty': 'How much?', 'time': 'Time', 'end': 'Until when?', 'day': 'Day', 'due': 'Day', 'place': 'Address', 'addr': 'Address', 'why': 'What for?', 'shop': 'Shop', 'who': 'Who', 'phone': 'Telephone', 'bday': 'Birthday', 'nday': 'Name day'};

/// Two people changed the same thing at the same time: the newest stands, the other one is one tap away.
class ClashCard extends StatelessWidget {
  final Clash c;
  const ClashCard(this.c, {super.key});
  String show(Object? v) => c.field == 'shop' ? fam.shopName('$v') : v is List ? (v.isEmpty ? tr('Everyone') : v.map((i) => fam.nameOf('$i')).join(', ')) : c.field == 'who' ? fam.nameOf('$v') : readDay('$v') != null ? shortDay(readDay('$v')!) : '$v';
  @override
  Widget build(BuildContext context) {
    final i = fam.boxes[c.box]?.items[c.id];
    if (i == null || i.gone) return const SizedBox();
    return Container(
      margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
      decoration: BoxDecoration(color: note, borderRadius: BorderRadius.circular(20)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(tr('Changed on two phones: {0}', [i.s('name').isEmpty ? label(i) : i.s('name')]), style: const TextStyle(fontWeight: FontWeight.w800)),
        Text('${tr(_fieldNames[c.field] ?? 'Name')}: ${show(i[c.field])}'),
        Big.green(tr('That is right'), () => fam.settle(c), height: 50),
        Big.plain(tr('Take the other: {0}', [show(c.other)]), () => fam.settle(c, other: true), height: 50),
      ]),
    );
  }
}

/// Homework of a child. Who finished it can hear a good word, when a parent wants to.
class WorkLine extends StatelessWidget {
  final Item kid, h;
  final bool named;
  const WorkLine(this.kid, this.h, {super.key, this.named = true});
  @override
  Widget build(BuildContext context) {
    final b = fam.boxOf(kid)!, now = clock(), due = readDay(h.s('due')), done = h.b('done');
    return Line(h.s('title'), pic: pic(h.s('title')), struck: done,
        lead: Tick(done, h.s('title'), () => fam.step(() => fam.put(b.id, 'homework', {'done': !done}, id: h.id))),
        sub: [
          if (named) kid.s('name') else if (due != null) tr('Due: {0}', [nearDay(due, now)]),
          if (fam.namesOf(h).isNotEmpty) tr('{0} helps', [fam.namesOf(h)]), if (h.b('pack')) tr('goes into the bag'), if (h.s('by') == 'child') tr('added by {0}', [kid.s('name')]), if (h.s('praise').isNotEmpty) '“${h.s('praise')}”',
        ].join(', '),
        right: !done && h.s('due').isNotEmpty && h.s('due').compareTo(dayKey(now)) < 0 ? tr('late') : '', rightColor: warn,
        end: done ? IconButton(icon: Icon(h.s('praise').isNotEmpty || fam.hasStar(b, h) ? Icons.star_rounded : Icons.star_outline_rounded, color: brand), tooltip: tr('A good word'), onPressed: () => praise(context, kid, h)) : null,
        tap: () => editHomework(context, b, h: h));
  }
}

Future<T?> open<T>(BuildContext context, Widget page) => Navigator.push<T>(context, MaterialPageRoute(builder: (_) => page));

/// One button for everything new. Each opens the same page as everywhere else.
Future<void> addAnything(BuildContext context, {DateTime? day, Item? kid}) async {
  final what = await sheet<String>(context, tr('What do you want to add?'), (c, _) => [
        for (final (v, t, i) in [
          ('go', tr('Appointment or outing'), Icons.event_outlined), ('buy', tr('Something to buy'), Icons.shopping_basket_outlined), ('need', tr('Something for the home'), Icons.home_outlined),
          if (fam.kids.isNotEmpty) ('work', tr('Homework'), Icons.menu_book_outlined), ('place', tr('New shop or place'), Icons.add_business_outlined),
        ])
          Big.plain(t, () => Navigator.pop(c, v), icon: i, height: 62),
      ]);
  if (what == null || !context.mounted) return;
  switch (what) {
    case 'go':
      await editEvent(context, day: day);
    case 'buy':
      await open(context, const AddGoods());
    case 'need':
      await editNeed(context, day: day);
    case 'place':
      if (await editPlace(context) != null) say(tr('Saved'));
    case 'work':
      final k = kid ?? await chooseKid(context);
      if (k != null && context.mounted) await editHomework(context, fam.boxOf(k)!, day: day);
  }
}

/// The only child, or the one that is chosen.
Future<Item?> chooseKid(BuildContext context) async => fam.kids.length == 1
    ? fam.kids.first
    : sheet<Item>(context, tr('For whom?'), (c, _) => [Rows([for (final k in fam.kids) Line(k.s('name'), lead: Dot.of(k), tap: () => Navigator.pop(c, k))])]);

/// On top of every page while a new version lies ready. Also on a child's phone.
class UpdateBar extends StatelessWidget {
  const UpdateBar({super.key});
  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: updater,
        builder: (_, __) => updater.version.isEmpty && !updater.restart
            ? const SizedBox()
            : Material(
                color: gold,
                child: InkWell(
                  onTap: updater.restart || updater.loading ? null : updater.install,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 54),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
                      child: Row(children: [
                        const Icon(Icons.system_update_alt, color: onGold), const SizedBox(width: 12),
                        Expanded(child: Text(updater.restart ? tr('A new version is ready. Close the app and open it again.') : updater.loading ? tr('One moment …') : tr('New version {0}', [updater.version]), style: const TextStyle(color: onGold, fontWeight: FontWeight.w800, fontSize: 17))),
                        if (!updater.restart && !updater.loading) Semantics(button: true, child: Container(padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9), decoration: BoxDecoration(color: deep, borderRadius: BorderRadius.circular(14)), child: Text(tr('Update'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 17)))),
                      ]),
                    ),
                  ),
                ),
              ),
      );
}

/// The first thing in Settings: which version this is, and a button to look for a new one.
class VersionLine extends StatelessWidget {
  const VersionLine({super.key});
  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: updater,
        builder: (_, __) {
          final there = updater.version.isNotEmpty, asking = updater.answer == 'asking' || updater.loading;
          return Rows([
            Line(tr('Version {0}', [appVersion]), lead: Icon(there || updater.restart ? Icons.system_update_alt : Icons.verified_outlined, color: brand),
                sub: updater.restart ? tr('A new version is ready. Close the app and open it again.') : there ? [tr('New version {0}', [updater.version]), if (updater.mb > 0) '${updater.mb} MB'].join(', ') : switch (updater.answer) { 'asking' => tr('One moment …'), 'fine' => tr('This is the newest version'), 'soon' => tr('A new version is there. The system installs it by itself.'), 'offline' => tr('No answer. Is there internet?'), _ => '' },
                right: asking || updater.restart ? '' : there ? tr('Update') : tr('Check now'), rightColor: brand, tap: asking || updater.restart ? null : there ? updater.install : () => updater.look(now: true)),
          ]);
        },
      );
}

/// Only there when something could not be written to this device.
class SaveLine extends StatelessWidget {
  const SaveLine({super.key});
  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: fam,
        builder: (_, __) => !fam.unsaved
            ? const SizedBox()
            : Rows([Line(tr('The last changes are not saved yet'), sub: tr('Is the storage full? Keep the app open.'), lead: Icon(Icons.sd_card_alert_outlined, color: warn), right: tr('Try again'), rightColor: warn, tap: fam.saveNow)]),
      );
}

/// The feast or fast of the day, small, beside the days; prayers and feasts are one tap away.
class ChurchLine extends StatelessWidget {
  final DateTime day;
  const ChurchLine(this.day, {super.key});
  @override
  Widget build(BuildContext context) {
    final c = fam.church(day), t = [c.name, c.rule].where((s) => s.isNotEmpty).join('. ');
    return InkWell(
      borderRadius: BorderRadius.circular(14), onTap: () => open(context, const Prayers()),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          child: Row(children: [
            Cross(height: 27, color: brand), const SizedBox(width: 10),
            Expanded(child: Text(t.isEmpty ? tr('Prayers and feasts') : t, style: TextStyle(fontSize: 15.5, height: 1.25, color: ink, fontWeight: c.name.isEmpty ? FontWeight.w600 : FontWeight.w800))),
            Icon(Icons.chevron_right, color: soft),
          ]),
        ),
      ),
    );
  }
}

/// The church day as a card, for children.
class ChurchCard extends StatelessWidget {
  final DateTime day;
  const ChurchCard(this.day, {super.key});
  @override
  Widget build(BuildContext context) {
    final c = fam.church(day), n = nextFeast(day, old: fam.oldCalendar);
    final name = c.name.isNotEmpty ? c.name : n == null ? longDay(day) : tr('Next feast: {0}, {1}', [n.$2, monthDay(n.$1)]);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: deep, borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18), onTap: () => open(context, const Prayers()),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            child: Row(children: [
              const Cross(height: 36), const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(name, style: TextStyle(color: Colors.white, fontSize: c.name.isEmpty ? 15 : 16.5, fontWeight: FontWeight.w800, height: 1.25)),
                if (c.rule.isNotEmpty) Text(c.rule, style: const TextStyle(color: Colors.white, fontSize: 14.5)),
              ])),
              const Icon(Icons.chevron_right, color: Colors.white),
            ]),
          ),
        ),
      ),
    );
  }
}

class Prayers extends Screen {
  const Prayers({super.key});
  @override
  Widget view(BuildContext context) {
    final now = clock(), from = fam.parent && !fam.lent ? null : (fam.boxes[fam.myBox] ?? (fam.person(fam.kidNow) == null ? null : fam.boxOf(fam.person(fam.kidNow)!)))?.items['profile'];
    final old = (from ?? fam.settings)?.s('calendar') == 'old', mine = fam.parent && !fam.lent;
    final next = [for (var i = 1; i < 60; i++) (plus(now, i), churchDay(plus(now, i), old: old))].where((e) => e.$2.great).take(4).toList();
    return Page1(tr('Prayers and feasts'), [
      Rows([
        for (final (t, p) in prayers)
          Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              title: Text(tr(t), style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: ink)), iconColor: brand, collapsedIconColor: brand,
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              expandedAlignment: AlignmentDirectional.centerStart,
              children: [Text(tr(p), style: const TextStyle(fontSize: 18, height: 1.5))],
            ),
          ),
      ]),
      Head(tr('The coming days')),
      Rows([
        for (var i = 0; i < 7; i++)
          if (fam.church(plus(now, i), from: from) case final c)
            Line(nearDay(plus(now, i), now), sub: [c.name, c.rule, if (c.own) tr('as in our parish')].where((s) => s.isNotEmpty).join('\n'),
                end: mine ? Icon(Icons.edit_outlined, size: 20, color: soft) : null, tap: mine ? () => _own(context, plus(now, i)) : null),
      ]),
      if (next.isNotEmpty) ...[Head(tr('Great feasts')), Rows([for (final (d, c) in next) Line(c.name, sub: shortDay(d))])],
      Hint(tr('Fasting is different from parish to parish. Your priest knows best what is right for your family.')),
      if (mine) Text(tr('Tap a day to keep it as your parish does. The feasts follow the Orthodox reckoning of Pascha and were checked for the years 2024 to 2040.'), style: small),
    ]);
  }

  Future<void> _own(BuildContext context, DateTime d) => sheet(context, longDay(d), (c, _) => [
        Rows([
          for (final (f, n) in [('', tr('As in the calendar')), ('fast', tr('Fast day')), ('fish', tr('Fast day, fish allowed')), ('dairy', tr('No meat, but milk and eggs')), ('none', tr('No fast'))])
            Line(n, end: (fam.settings?.s('fast:${dayKey(d)}') ?? '') == f ? Icon(Icons.check_circle, color: brand) : null, tap: () {
              fam.saveSettings({'fast:${dayKey(d)}': f});
              Navigator.pop(c);
            }),
        ]),
      ]);
}

/// A child's question, answered with one tap.
class AskCard extends StatelessWidget {
  final Item kid, ask;
  const AskCard(this.kid, this.ask, {super.key});

  /// On the list of the shop where it is usually bought; what is there already is not put there twice.
  void yes(BuildContext context) {
    final box = fam.boxOf(kid)!.id, text = ask.s('text');
    late Item i;
    final s = fam.step(() {
      fam.put(box, 'ask', {'state': 'yes'}, id: ask.id);
      final have = fam.onList(text, asleep: false, now: clock());
      i = have ?? fam.addToShopping(text, shop: fam.shopFor(text), why: kid.s('name')).$1;
    });
    final n = nav.currentContext;
    say(tr('On the list: {0}', [fam.shopName(i.s('shop'))]), undo: s, act: fam.shops.isEmpty || n == null ? null : (tr('Change'), () => editGood(n, i)));
  }

  @override
  Widget build(BuildContext context) {
    final box = fam.boxOf(kid)!.id;
    Widget b(String t, Color c, Color i, VoidCallback f) => Padding(
        padding: const EdgeInsetsDirectional.only(start: 8),
        child: Material(color: c, borderRadius: BorderRadius.circular(16), child: InkWell(borderRadius: BorderRadius.circular(16), onTap: f, child: Semantics(button: true, child: Padding(padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12), child: Text(t, style: TextStyle(fontWeight: FontWeight.w800, color: i)))))));
    return Container(
      margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
      decoration: BoxDecoration(color: note, borderRadius: BorderRadius.circular(20)),
      child: SizedBox(width: double.infinity, child: Wrap(alignment: WrapAlignment.spaceBetween, crossAxisAlignment: WrapCrossAlignment.center, runSpacing: 8, children: [
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 130, maxWidth: 420),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            if (pic(ask.s('text')) case final p?) Padding(padding: const EdgeInsetsDirectional.only(end: 10), child: p),
            Flexible(child: Text.rich(TextSpan(children: [TextSpan(text: '${tr('{0} asks', [kid.s('name')])}: ', style: const TextStyle(fontWeight: FontWeight.w800)), TextSpan(text: ask.s('text'))]), style: const TextStyle(fontSize: 17))),
          ]),
        ),
        Row(mainAxisSize: MainAxisSize.min, children: [
          b(tr('Yes'), brand, onBrand, () => yes(context)),
          b(tr('No'), card, ink, () => say(tr('Answered'), undo: fam.step(() => fam.put(box, 'ask', {'state': 'no'}, id: ask.id)))),
        ]),
      ])),
    );
  }
}

const eventKinds = {'go': ('To go', Icons.directions_walk), 'visit': ('Appointment', Icons.event_available_outlined), 'school': ('School', Icons.school_outlined), 'work': ('Work', Icons.work_outline), 'church': ('Church', Icons.church_outlined)};

/// One place: who goes, what for, when. With a tick on the page of today.
class EventLine extends StatelessWidget {
  final Item e;
  final DateTime day;
  final bool tick, named;
  const EventLine(this.e, this.day, {super.key, this.tick = false, this.named = true});
  @override
  Widget build(BuildContext context) {
    final (from, to) = timesOn(e, day);
    final w = e.l('who'), k = 'd:${dayKey(day)}', done = tick && e.b(k), pick = fam.nameOf(e.s('pick'));
    return Line(label(e), pic: picOf(e, other: 'pin'), struck: done,
        lead: tick
            ? Tick(done, label(e), () => fam.step(() => fam.put(fam.mainId, 'event', {k: !done}, id: e.id)))
            : SizedBox(width: 42, child: Center(child: w.isEmpty ? Dot.of(null) : Dots([for (final x in w) if (fam.person(x) case final p?) p]))),
        sub: [
          [fam.whoText(e), if (!tick && named) nearDay(day, clock())].join(', '),
          if (e.s('why').isNotEmpty) e.s('why'), if (e.s('place').isNotEmpty) e.s('place'), if (pick.isNotEmpty) tr('{0} brings home', [pick]),
        ].join('\n'),
        right: [from, if (to.isNotEmpty) to].join('\n'),
        end: tick ? WhoTap(w, (l) => fam.step(() => fam.saveEvent({'who': l}, id: e.id)), everyone: true) : null,
        tap: () => editEvent(context, e: e, day: day));
  }
}

/// Who goes to this shop. What belongs to no shop is decided one by one.
Widget? shopWho(Item? s) => s == null ? null : WhoTap(whoOf(s), (w) => fam.step(() => fam.put(fam.mainId, 'shop', putWho(w, had: s), id: s.id)));

/// A shop is a place to go too: who goes, and what to buy there.
class ShopBlock extends StatelessWidget {
  final Item? shop;
  final List<Item> goods;
  const ShopBlock(this.shop, this.goods, {super.key});
  @override
  Widget build(BuildContext context) {
    final s = shop, all = goods.isNotEmpty && goods.every((i) => i.b('cart')), who = s == null ? '' : fam.namesOf(s), show = goods.length > 3 ? 2 : goods.length, name = s == null ? tr('Any shop') : label(s);
    void go() => open(context, ShopPage(s?.id ?? ''));
    return Rows([
      Line(name, pic: s == null ? pic('Another shop') : placePic(s), struck: all,
          lead: Tick(all, tr('Finished at {0}', [name]), () => finishShop(context, s, goods)),
          sub: [if (who.isNotEmpty) who, tr('{0} to buy', [goods.where((i) => !i.b('cart')).length])].join(', '),
          end: shopWho(s),
          tap: go),
      for (final i in goods.take(show)) GoodLine(i, under: true),
      if (show < goods.length) Line(tr('{0} more', [goods.length - show]), under: true, lead: Icon(Icons.more_horiz, color: brand), tap: go),
    ]);
  }
}

/// A plan of the coming weeks. Everything that is planned can be found here, however far away.
class CalendarPage extends StatefulWidget {
  /// Beside the day on a wide screen.
  final bool beside;
  const CalendarPage({super.key, this.beside = false});
  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> with Live {
  DateTime? start;
  static const days = 28;

  @override
  Widget build(BuildContext context) {
    final now = dayOf(clock()), from = start ?? now, end = plus(from, days);
    final near = [for (var i = 0; i < days; i++) if (fam.eventsOn(plus(from, i)) case final l when l.isNotEmpty) (plus(from, i), l)];
    final later = <(DateTime, Item)>[
      for (final e in fam.main.of('event'))
        if (!near.any((n) => n.$2.contains(e)))
          if (nextOf(e, end) case final d?) (d, e),
    ]..sort((a, b) => a.$1 != b.$1 ? a.$1.compareTo(b.$1) : byTime(a.$2, b.$2));
    return Page1(tr('Calendar'), wheel: !widget.beside, add: widget.beside ? null : (tr('Add'), () => editEvent(context, day: start)), [
      Row(children: [
        Expanded(child: Big.plain(tr('Today'), start == null ? null : () => setState(() => start = null))),
        const SizedBox(width: 10),
        Expanded(child: Big.plain(start == null ? tr('Go to a day') : shortDay(from), () async {
          final d = await askDay(context, from);
          if (d != null && mounted) setState(() => start = dayOf(d));
        }, icon: Icons.calendar_month_outlined)),
      ]),
      if (near.isEmpty && later.isEmpty) Empty(tr('Nothing planned.')),
      for (final (d, l) in near) ...[
        Head(nearDay(d, now) == shortDay(d) ? shortDay(d) : '${nearDay(d, now)}, ${monthDay(d)}'),
        Rows([for (final e in l) EventLine(e, d, named: false)]),
      ],
      if (later.isNotEmpty) ...[
        Head(tr('Later')),
        Rows([for (final (d, e) in later) EventLine(e, d)]),
      ],
    ]);
  }
}

const repeats = [('', 'Once'), ('week', 'Every week'), ('month', 'Every month'), ('year', 'Every year')];

Future<String?> askTime(BuildContext context, String time) async {
  final t = await showTimePicker(context: context, initialTime: time.isEmpty ? const TimeOfDay(hour: 15, minute: 0) : TimeOfDay(hour: int.parse(time.substring(0, 2)), minute: int.parse(time.substring(3))),
      builder: (c, w) => MediaQuery(data: MediaQuery.of(c).copyWith(alwaysUse24HourFormat: true), child: w!));
  return t == null ? null : '${two(t.hour)}:${two(t.minute)}';
}

Future<void> editEvent(BuildContext context, {Item? e, DateTime? day, Item? at}) {
  final title = TextEditingController(text: e != null ? label(e) : at == null ? '' : label(at)), why = TextEditingController(text: e?.s('why') ?? ''), place = TextEditingController(text: e?.s('place') ?? at?.s('addr') ?? '');
  var where = e?.s('at') ?? at?.id ?? '';
  final series = (e?.s('rep') ?? '').isNotEmpty && day != null, was = day ?? readDay(e?.s('day') ?? '') ?? dayOf(clock());
  var who = [...?e?.l('who')], time = e?.s('time') ?? '', end = e?.s('end') ?? '', rep = e?.s('rep') ?? '', type = e?.s('type') ?? 'go', pick = e?.s('pick') ?? '', days = e?.n('days') ?? 0, show = e?.b('show') ?? false, otherTimes = e?.l('times').isNotEmpty ?? false;
  // Times of their own for single days of the week.
  final times = {for (final x in e?.l('times') ?? const <String>[]) if (x.split(' ') case [final d, final a, final b]) int.parse(d): (a, b == '-' ? '' : b)};
  bool isWork() => type == 'work' || type == 'go' && lists.placeGroups.firstWhere((g) => g.$1 == 'work').$3.contains(presetOf(title.text));
  var on = dayOf(was), more = end.isNotEmpty || place.text.isNotEmpty || pick.isNotEmpty, before = fam.remind[e?.id] ?? 0;

  Map<String, Object?> fields() => {
        ...named(title.text), 'who': who, 'time': time, 'type': isWork() ? 'work' : type,
        if (isWork() || e != null && e.f.containsKey('show')) 'show': show,
        for (final (k, v) in [('at', fam.main.items[where]?.gone == false ? where : ''), ('why', why.text.trim()), ('end', time.isEmpty ? '' : end), ('place', place.text.trim()), ('pick', pick)]) if (v.isNotEmpty || e != null && e.f.containsKey(k)) k: v,
      };
  void remindOf(String id) {
    before == 0 ? fam.remind.remove(id) : fam.remind[id] = before;
    fam.changed();
  }

  void saveAll() {
    // A series keeps the day it began with, unless another day was chosen here.
    final first = series && dayKey(on) == dayKey(was) ? e!.s('day') : dayKey(on);
    late String id;
    fam.step(() => id = fam.saveEvent({...fields(), 'day': first, 'rep': rep, if (days > 0 || e != null && e.f.containsKey('days')) 'days': rep == 'week' ? days : 0,
          if (times.isNotEmpty || e != null && e.f.containsKey('times')) 'times': [if (rep == 'week' && days > 0 && time.isNotEmpty) for (final t in times.entries) if (days >> (t.key - 1) & 1 == 1) '${t.key} ${t.value.$1} ${t.value.$2.isEmpty ? '-' : t.value.$2}']}, id: e?.id));
    remindOf(id);
  }

  void saveOne() {
    late String id;
    fam.step(() {
      fam.saveEvent({'skip': [...e!.l('skip'), dayKey(was)]}, id: e.id);
      id = fam.saveEvent({...fields(), if (time == e.s('time') && timesOn(e, was).$1 != time) ...{'time': timesOn(e, was).$1, 'end': timesOn(e, was).$2}, 'day': dayKey(on), 'rep': ''});
    });
    remindOf(id);
  }

  var allPlaces = false, endGone = false, denied = false;
  // What is set already is opened for a change; the rest waits behind one line.
  more = false;
  Future<bool?> which(BuildContext c, String t) => sheet<bool>(c, t, (c, _) => [Big.green(tr('Only {0}', [shortDay(was)]), () => Navigator.pop(c, true)), Big.plain(tr('The whole series'), () => Navigator.pop(c, false))]);

  return sheet(context, e == null ? tr('New appointment') : label(e), foot: (c, set) => Big.green(tr('Save'), title.text.trim().isEmpty ? null : () async {
        final one = series ? await which(c, tr('Change what?')) : false;
        if (one == null) return;
        one ? saveOne() : saveAll();
        if (c.mounted) Navigator.pop(c);
      }), (c, set) {
    final clash = fam.clash(on, time, end, who, not: e?.id ?? ''), at = fam.main.items[where];
    final mine = [for (final p in fam.usualPlaces) if (!isShop(p)) p, for (final p in fam.usualPlaces) if (isShop(p)) p], has = {for (final p in mine) label(p)};
    void take(Item p) {
      if (isShop(p)) {
        // A shop opens with its list, because there is something to buy.
        Navigator.pop(c);
        if (nav.currentContext case final n?) editPlace(n, p: p, visit: true, day: day);
        return;
      }
      set(() {
        title.text = label(p);
        where = p.id;
        place.text = p.s('addr');
        type = kindsOf(p).contains('church') ? 'church' : kindsOf(p).contains('school') ? 'school' : kindsOf(p).contains('work') ? 'work' : 'visit';
      });
    }

    Widget own(Item p) => PlaceChip.of(p, () => take(p));
    Widget ready(String p) => PlaceChip(pic(p, other: 'pin', size: 28)!, tr(p), () => set(() {
          title.text = tr(p);
          type = lists.churchPlaces.contains(p) || p == 'Our church' || p == 'Monastery' ? 'church' : p == 'School' || p == 'Parents’ evening' ? 'school' : lists.placeGroups.firstWhere((g) => g.$1 == 'work').$3.contains(p) ? 'work' : 'visit';
        }));
    final newPlace = PlaceChip(Icon(Icons.add, color: brand, size: 28), tr('New shop or place'), () async {
      final id = await editPlace(c);
      if (fam.main.items[id] case final p? when c.mounted) take(p);
    });
    final q = title.text.trim(), usual = [for (final p in [...lists.places, if (fam.christian) ...lists.churchPlaces]) if (!has.contains(tr(p))) p];
    final found = e != null || q.isEmpty || at != null ? const <Widget>[] : [
      for (final p in mine) if (label(p).toLowerCase().contains(q.toLowerCase()) && label(p) != q) own(p),
      for (final p in findPlaces(q, church: fam.christian)) if (!has.contains(tr(p)) && tr(p) != q) ready(p),
    ].take(6).toList();
    final few = [...mine.take(6).map(own), ...usual.take(mine.length > 4 ? 2 : 8 - mine.length).map(ready), newPlace];
    final set0 = [
      if (why.text.trim().isNotEmpty) why.text.trim(), if (place.text.trim().isNotEmpty) place.text.trim(), if (end.isNotEmpty) tr('Until {0}', [end]),
      if (fam.nameOf(pick).isNotEmpty) tr('{0} brings home', [fam.nameOf(pick)]), if (before > 0) tr(reminders.firstWhere((r) => r.$1 == before, orElse: () => reminders[1]).$2),
    ];
    return [
      TextField(controller: title, textCapitalization: TextCapitalization.sentences, decoration: InputDecoration(hintText: tr('For example: bank, dentist, grandma')), onChanged: (_) => set(() {})),
      if (e == null && title.text.isEmpty) ...[
        const SizedBox(height: 10),
        if (!allPlaces) ...[Wrap(spacing: 8, runSpacing: 8, children: few), Align(alignment: AlignmentDirectional.centerStart, child: TextButton(onPressed: () => set(() => allPlaces = true), child: Padding(padding: const EdgeInsets.all(8), child: Text(tr('See all'), style: TextStyle(color: brand, fontSize: 16, fontWeight: FontWeight.w800)))))]
        else ...[
          Wrap(spacing: 8, runSpacing: 8, children: [...mine.map(own), newPlace, ...usual.map(ready)]),
          for (final (k, n, l) in lists.placeGroups)
            if (k != 'church' || fam.christian)
              if ([for (final p in l) if (!has.contains(tr(p)) && !usual.contains(p)) ready(p)] case final r when r.isNotEmpty) ...[Head(tr(n)), Wrap(spacing: 8, runSpacing: 8, children: r)],
        ],
      ],
      if (found.isNotEmpty) ...[const SizedBox(height: 10), Wrap(spacing: 8, runSpacing: 8, children: found)],
      // The appointment may have a name of its own and still belongs to this place.
      if (at != null && !at.gone && title.text.trim() != label(at))
        Padding(padding: const EdgeInsets.only(top: 8), child: Rows([Line(tr('At: {0}', [label(at)]), lead: placePic(at), end: IconButton(icon: Icon(Icons.close, color: soft), tooltip: tr('Without this place'), onPressed: () => set(() => where = '')))])),
      Head(tr('When?')),
      Row(children: [
        Expanded(child: Big.plain(nearDay(on, clock()), () async {
          final d = await askDay(c, on);
          if (d != null && c.mounted) set(() => on = dayOf(d));
        }, icon: Icons.calendar_today_outlined)),
        const SizedBox(width: 10),
        Expanded(child: Big.plain(time.isEmpty ? tr('No time') : time, () async {
          final t = await askTime(c, time);
          if (t != null && c.mounted) {
            set(() {
              time = t;
              endGone = end.isNotEmpty && end.compareTo(time) <= 0;
              if (endGone) end = '';
            });
          }
        }, icon: Icons.schedule)),
      ]),
      const SizedBox(height: 6),
      Pick([for (final (v, n) in repeats) (v, tr(n))], (v) => v == rep, (v) => set(() => rep = v)),
      if (rep == 'week') ...[
        ...weekDays(on, days, (d) => set(() => days = d)),
        if (days > 0 && time.isNotEmpty) ...[
          const SizedBox(height: 8),
          Rows([
            Line(tr('Another time on one of these days'), lead: Icon(Icons.more_time, color: brand), end: Icon(otherTimes ? Icons.expand_less : Icons.expand_more, color: brand), tap: () => set(() => otherTimes = !otherTimes)),
            if (otherTimes)
              for (var i = 1; i <= 7; i++)
                if (days >> (i - 1) & 1 == 1)
                  Line(weekdayLong(DateTime(2024, 1, i)), under: true, right: times[i]?.$1 ?? time, rightColor: brand, end: times[i] == null ? null : IconButton(icon: Icon(Icons.close, color: soft), tooltip: tr('The same time again'), onPressed: () => set(() => times.remove(i))), tap: () async {
                    final t = await askTime(c, times[i]?.$1 ?? time);
                    if (t != null && c.mounted) set(() => t == time ? times.remove(i) : times[i] = (t, ''));
                  }),
          ]),
        ],
      ],
      if (endGone) Hint(tr('The end was before the new beginning and was taken out.'), color: note),
      if (clash != null) Hint(tr('At that time there is already: {0}, {1}', [label(clash), clash.s('time')]), icon: Icons.warning_amber_rounded, color: note),
      Head(tr('Who does it?')),
      Pick([('', tr('Everyone')), for (final p in fam.people) (p.id, p.s('name'))], (p) => p.isEmpty ? who.isEmpty : who.contains(p),
          (p) => set(() => p.isEmpty ? who = [] : who.contains(p) ? who.remove(p) : who.add(p))),
      if (isWork() && fam.kids.isNotEmpty && !who.any((w) => fam.person(w)?.b('child') ?? false)) ...[
        const SizedBox(height: 12),
        Rows([Line(tr('The children may see it'), sub: tr('Work of the parents does not go to the phones of the children.'), lead: Icon(show ? Icons.visibility_outlined : Icons.visibility_off_outlined, color: brand), end: Switch(value: show, activeTrackColor: brand, onChanged: (v) => set(() => show = v)), tap: () => set(() => show = !show))]),
      ],
      const SizedBox(height: 12),
      if (!more)
        Rows([Line(tr('More'), sub: set0.isEmpty ? tr('What for, address, until when, who brings home, reminder') : set0.join(', '), lead: Icon(Icons.tune, color: brand), end: Icon(Icons.expand_more, color: brand), tap: () => set(() => more = true))])
      else ...[
        TextField(controller: why, textCapitalization: TextCapitalization.sentences, decoration: InputDecoration(hintText: tr('What for?'))),
        const SizedBox(height: 10),
        TextField(controller: place, textCapitalization: TextCapitalization.sentences, decoration: InputDecoration(hintText: tr('Address or place'))),
        if (time.isNotEmpty)
          Big.plain(end.isEmpty ? tr('Until when?') : tr('Until {0}', [end]), () async {
            final t = await askTime(c, end.isEmpty ? time : end);
            if (t != null && c.mounted) set(() => end = t.compareTo(time) > 0 ? t : '');
          }, icon: Icons.schedule),
        Head(tr('Who brings them home?')),
        Pick([('', tr('Nobody')), for (final p in fam.people) if (!p.b('child')) (p.id, p.s('name'))], (p) => p == pick, (p) => set(() => pick = p)),
        if (Device.canRemind) ...[
          Head(tr('Remind me on this phone')),
          Pick([for (final (m, n) in reminders) (m, tr(n))], (m) => m == before, (m) async {
            final ok = m == 0 || await Device.mayRemind();
            if (c.mounted) {
              set(() {
                denied = !ok;
                before = ok ? m : before;
              });
            }
          }),
          if (denied) Rows([Line(tr('This phone does not let the app remind you.'), lead: Icon(Icons.notifications_off_outlined, color: warn), right: tr('Settings'), rightColor: brand, tap: Device.remindSettings)]),
        ],
        if (e != null) PictureLine(title.text, () => set(() {})),
      ],
      if (e != null)
        Big.plain(tr('Delete'), () async {
          final one = series ? await which(c, tr('Delete what?')) : false;
          if (one == null) return;
          final s = fam.step(() => fam.saveEvent(one ? {'skip': [...e.l('skip'), dayKey(was)]} : {'x': true}, id: e.id));
          if (c.mounted) Navigator.pop(c);
          say(tr('Deleted'), undo: s);
        }),
    ];
  });
}
