import 'package:flutter/material.dart';

import '../data.dart';
import '../day.dart';
import '../lists.dart' as lists;
import '../look.dart';
import '../names.dart';
import '../words.dart';
import 'child.dart';
import 'gifts.dart';
import 'paper.dart';
import 'phones.dart';
import 'settings.dart';
import 'today.dart';
import 'who.dart';

class Kids extends Screen {
  const Kids({super.key});
  @override
  Widget view(BuildContext context) {
    final now = clock();
    return Page1(tr('Kids'), add: (tr('Add'), () => addAnything(context)), actions: [if (fam.kids.isNotEmpty) BarIcon(Icons.print_outlined, tr('Print'), () => open(context, const PaperPage(what: 'routine'))), BarIcon(Icons.person_add_alt, tr('Add a child'), () => addChild(context)), const WhoDot()], [
      const SyncLine(),
      if (fam.kids.isEmpty) ...[Empty(tr('No children yet.')), Big.green(tr('Add a child'), () => addChild(context), icon: Icons.add)],
      for (final k in fam.kids) _card(context, k, now),
      if (fam.kids.isNotEmpty) Rows([Line(tr('Gift ideas'), sub: tr('Only for parents'), pic: pic('Gift'), end: Icon(Icons.lock_outline, color: soft), tap: () => open(context, const Gifts()))]),
    ]);
  }

  Widget _card(BuildContext context, Item k, DateTime now) {
    final b = fam.boxOf(k)!, d = dayKey(now), hw = fam.homeworkFor(b, now).where((h) => !h.b('done')).length;
    (String, bool) state(List<Item> l, String day) {
      final n = l.where((t) => t.kind == 'homework' ? t.b('packed') : t.b('d:$day')).length;
      return l.isEmpty ? (tr('Nothing today'), true) : n == l.length ? (tr('Finished'), true) : (tr('{0} of {1} finished', [n, l.length]), false);
    }

    final bd = fam.bagDay(now), pack = fam.packOn(b, bd);
    final rows = [
      (tr('Homework'), hw == 0 ? (tr('Nothing due'), true) : (tr('{0} to do', [hw]), false)),
      (tr('School bag'), state([...fam.tasksOn(b, bd, 'bag'), ...pack], dayKey(bd))),
      (tr('Chores and routines'), state([for (final g in ['morning', 'chore', 'evening']) ...fam.tasksOn(b, now, g)], d)),
    ];
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Material(
        color: card, borderRadius: BorderRadius.circular(22),
        child: InkWell(
          borderRadius: BorderRadius.circular(22), onTap: () => open(context, KidPage(k.id)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(children: [
              Row(children: [
                Dot.of(k, size: 46), const SizedBox(width: 12),
                Expanded(child: Text(k.s('name'), style: Theme.of(context).textTheme.titleLarge)),
                Icon(Icons.chevron_right, color: soft),
              ]),
              const SizedBox(height: 10),
              for (final (n, (s, ok)) in rows)
                Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: Row(children: [Expanded(child: Text(n)), Text(s, style: TextStyle(fontWeight: FontWeight.w800, color: ok ? good : warn))])),
            ]),
          ),
        ),
      ),
    );
  }
}

class Stars extends StatelessWidget {
  final int n;
  final double size;
  const Stars(this.n, {super.key, this.size = 26});
  @override
  Widget build(BuildContext context) => Semantics(
      label: tr('{0} stars', [n]),
      child: ExcludeSemantics(child: Row(mainAxisSize: MainAxisSize.min, children: [
        Stack(children: [Icon(Icons.star_rounded, size: size, color: gold), Icon(Icons.star_outline_rounded, size: size, color: warn)]),
        const SizedBox(width: 6), Text('$n', style: TextStyle(fontSize: size * .8, fontWeight: FontWeight.w800)),
      ])));
}

Future<void> addChild(BuildContext context) async {
  final had = {for (final k in fam.kids) k.id};
  await editPerson(context, child: true);
  final k = fam.kids.where((k) => !had.contains(k.id)).firstOrNull;
  if (k != null && context.mounted) await howChild(context, k);
}

/// A good word for finished homework. Only when a parent wants to, and only the parent decides about a star.
Future<void> praise(BuildContext context, Item kid, Item h) {
  final b = fam.boxOf(kid)!, own = TextEditingController(text: lists.praises.any((p) => tr(p) == h.s('praise')) ? '' : h.s('praise'));
  var word = h.s('praise'), star = fam.hasStar(b, h);
  return sheet(context, tr('A good word for {0}', [kid.s('name')]), (c, set) => [
        Text(h.s('title'), style: TextStyle(color: soft)),
        const SizedBox(height: 10),
        Pick([for (final p in lists.praises) (tr(p), tr(p))], (p) => p == word, (p) => set(() {
              word = word == p ? '' : p;
              own.clear();
            }), pics: true),
        const SizedBox(height: 10),
        TextField(controller: own, textCapitalization: TextCapitalization.sentences, decoration: InputDecoration(hintText: tr('Or your own words')), onChanged: (t) => set(() => word = t.trim())),
        const SizedBox(height: 10),
        Rows([Line(tr('With a star'), lead: Icon(Icons.star_rounded, color: gold, size: 30), end: Switch(value: star, onChanged: (v) => set(() => star = v), activeTrackColor: brand), tap: () => set(() => star = !star))]),
        Big.green(tr('Save'), () {
          fam.step(() {
            fam.put(b.id, 'homework', {'praise': word, 'from': word.isEmpty ? '' : fam.nameOf(fam.using), 'said': word.isEmpty && !star ? '' : dayKey(clock())}, id: h.id);
            if (star != fam.hasStar(b, h)) fam.put(b.id, 'star', {'n': 1, 'day': dayKey(clock()), 'x': !star}, id: 'star:${h.id}');
          });
          Navigator.pop(c);
        }),
      ]);
}

/// Something kind that a child did or could do. Quiet: no points, no stars.
Future<void> addDeed(BuildContext context, Box b, {bool byChild = false}) {
  final t = TextEditingController(), christian = byChild ? b.items['profile']?.b('christian') ?? false : fam.christian;
  return sheet(context, tr('Kind deeds'), (c, set) => [
        TextField(controller: t, textCapitalization: TextCapitalization.sentences, decoration: InputDecoration(hintText: byChild ? tr('What do I want to do for someone?') : tr('What could be done for someone?')), onChanged: (_) => set(() {})),
        const SizedBox(height: 10),
        Pick([for (final d in [...lists.deeds, if (christian) ...lists.churchDeeds]) (d, tr(d))], (d) => t.text == tr(d), (d) => set(() => t.text = tr(d)), pics: true),
        const SizedBox(height: 12),
        Big.green(tr('Save'), t.text.trim().isEmpty ? null : () {
          fam.step(() => fam.put(b.id, 'deed', {...named(t.text), 'day': dayKey(clock()), 'done': false, if (byChild) 'by': 'child'}));
          Navigator.pop(c);
        }),
      ]);
}

/// What is still open, and what was done today.
List<Item> deedsOf(Box b, DateTime now) => [for (final d in b.of('deed')) if (!d.b('done') || d.s('day') == dayKey(now)) d]..sort((x, y) => (x.f['title']?.$2 ?? '').compareTo(y.f['title']?.$2 ?? ''));

const groups = [('morning', 'Morning routine', Icons.wb_sunny_outlined), ('chore', 'Chores', Icons.cleaning_services_outlined), ('evening', 'Evening routine', Icons.nightlight_outlined), ('bag', 'School bag', Icons.backpack_outlined)];

class KidPage extends Screen {
  final String id;
  const KidPage(this.id, {super.key});
  @override
  Widget view(BuildContext context) {
    final k = fam.person(id), b = k == null ? null : fam.boxOf(k);
    if (k == null || b == null || k.gone) return Page1(tr('Kids'), const []);
    final now = clock(), work = b.of('homework').where((h) => !h.b('done') || h.s('due').compareTo(dayKey(plus(now, -7))) >= 0).toList()..sort((x, y) => '${x.b('done')}${x.s('due')}'.compareTo('${y.b('done')}${y.s('due')}'));
    final stars = fam.starsOf(b), deeds = deedsOf(b, now);
    final own = [for (final d in fam.devices) if (d.s('for').split(',').contains(k.id)) d.s('name')];
    final device = Rows([Line(tr('Add a phone or computer'), sub: own.isEmpty ? tr('Only the page of {0} is on it', [k.s('name')]) : tr('Has already: {0}', [own.join(', ')]), lead: Icon(Icons.devices_outlined, color: brand), end: Icon(Icons.chevron_right, color: soft), tap: () => addDevice(context, k))]);
    return Page1(k.s('name'), add: (tr('Add'), () => addAnything(context, kid: k)), actions: [
      BarIcon(Icons.print_outlined, tr('Print'), () => open(context, PaperPage(what: 'child', kid: k.id))),
      BarIcon(Icons.edit_outlined, tr('Change'), () => editPerson(context, p: k)),
    ], bottom: Big.green(tr('Open the page of {0}', [k.s('name')]), () => toChild(context, k), icon: Icons.child_care), [
      for (final a in fam.asksOf(b)) AskCard(k, a),
      // Easy to see until the child has one; then it waits at the end of the page.
      if (own.isEmpty) device,
      Head(tr('Homework'), more: tr('Add'), tap: () => editHomework(context, b)),
      if (stars > 0) Align(alignment: AlignmentDirectional.centerStart, child: Padding(padding: const EdgeInsetsDirectional.only(start: 4, bottom: 8), child: Stars(stars, size: 20))),
      if (work.isEmpty)
        Empty(tr('No homework.'))
      else
        Rows([
          for (final h in work) WorkLine(k, h, named: false),
        ]),
      for (final (g, name, _) in groups)
        ...() {
          final day = g == 'bag' ? fam.bagDay(now) : dayOf(now), pack = g == 'bag' ? fam.packOn(b, day) : const <Item>[], l = fam.tasksOn(b, day, g), key = dayKey(day), any = b.of('task').any((t) => t.s('group') == g);
          return [
            Head(g == 'bag' ? '${tr(name)}: ${nearDay(day, now)}' : tr(name), more: any ? tr('Change') : tr('Add'), tap: () => open(context, TaskPage(id, g))),
            if (l.isEmpty && pack.isEmpty)
              Empty(tr('Nothing today.'))
            else
              Rows([
                for (final t in l)
                  Line(label(t), pic: picOf(t), struck: t.b('d:$key'), lead: Tick(t.b('d:$key'), label(t), () => fam.tickTask(b, t, 'd:$key', !t.b('d:$key'))), sub: t.l('with').isEmpty ? '' : tr('together with {0}', [t.l('with').join(', ')]), tap: () => fam.tickTask(b, t, 'd:$key', !t.b('d:$key'))),
                for (final h in pack)
                  Line(h.s('title'), pic: pic(h.s('title')), sub: tr('Homework'), struck: h.b('packed'), lead: Tick(h.b('packed'), h.s('title'), () => fam.put(b.id, 'homework', {'packed': !h.b('packed')}, id: h.id)), tap: () => fam.put(b.id, 'homework', {'packed': !h.b('packed')}, id: h.id)),
              ]),
          ];
        }(),
      Head(tr('Kind deeds'), more: tr('Add'), tap: () => addDeed(context, b)),
      if (deeds.isNotEmpty)
        Rows([
          for (final d in deeds)
            Line(label(d), pic: picOf(d), struck: d.b('done'), lead: Tick(d.b('done'), label(d), () => fam.step(() => fam.put(b.id, 'deed', {'done': !d.b('done'), 'day': dayKey(now)}, id: d.id))),
                end: IconButton(icon: Icon(Icons.close, color: soft), tooltip: tr('Delete'), onPressed: () => say(tr('Deleted'), undo: fam.step(() => fam.put(b.id, 'deed', {'x': true}, id: d.id))))),
        ]),
      const SizedBox(height: 8),
      Rows([Line(tr('Gift ideas'), sub: tr('Only for parents'), pic: pic('Gift'), end: Icon(Icons.lock_outline, color: soft), tap: () => open(context, Gifts(who: k.id)))]),
      if (own.isNotEmpty) device,
    ]);
  }
}

/// The same sheet for parents and for the child. A child changes only what it wrote itself.
Future<void> editHomework(BuildContext context, Box b, {Item? h, DateTime? day, bool byChild = false}) {
  final grown = byChild ? const <Item>[] : [for (final p in fam.people) if (!p.b('child')) p];
  final who = h == null ? <String>[] : whoOf(h);
  final title = TextEditingController(text: h?.s('title') ?? '');
  var due = readDay(h?.s('due') ?? '') ?? day ?? fam.bagDay(plus(dayOf(clock()), 1), school: byChild ? b.items['profile']?.n('school', 31) : null), pack = h?.b('pack') ?? false;
  return sheet(context, h == null ? tr('New homework') : h.s('title'), (c, set) => [
        TextField(controller: title, textCapitalization: TextCapitalization.sentences, decoration: InputDecoration(hintText: tr('For example: Maths, page 42')), onChanged: (_) => set(() {})),
        if (h == null) ...[const SizedBox(height: 10), Pick([for (final s in lists.subjects) (s, tr(s))], (s) => title.text.startsWith(tr(s)), (s) => set(() => title.text = '${tr(s)}, '), pics: true)],
        Head(tr('For when?')),
        Pick([for (var i = 1; i <= 5; i++) (i, nearDay(plus(clock(), i), clock()))], (i) => dayKey(plus(clock(), i)) == dayKey(due), (i) => set(() => due = plus(dayOf(clock()), i))),
        Big.plain(longDay(due), () async {
          final d = await askDay(c, due);
          if (d != null) set(() => due = d);
        }, icon: Icons.calendar_today_outlined),
        if (grown.length > 1) ...[Head(tr('Who helps?')), Pick([('', tr('Not decided')), for (final p in grown) (p.id, p.s('name'))], (p) => p.isEmpty ? who.isEmpty : who.contains(p), (p) => set(() => p.isEmpty ? who.clear() : who.contains(p) ? who.remove(p) : who.add(p)))],
        const SizedBox(height: 4),
        Rows([Line(tr('Pack it into the school bag'), lead: Icon(Icons.backpack_outlined, color: brand), end: Switch(value: pack, onChanged: (v) => set(() => pack = v), activeTrackColor: brand), tap: () => set(() => pack = !pack))]),
        Big.green(tr('Save'), title.text.trim().isEmpty ? null : () {
          fam.step(() => fam.put(b.id, 'homework', {'title': title.text.trim().replaceFirst(RegExp(r',$'), ''), 'due': dayKey(due), if (pack || h != null && h.f.containsKey('pack')) 'pack': pack, if (!byChild && (who.isNotEmpty || h != null && h.f.containsKey('who'))) ...{...putWho(who, had: h), 'help': [for (final w in who) fam.nameOf(w)].join(', ')}, if (h == null) 'done': false, if (h == null && byChild) 'by': 'child'}, id: h?.id));
          Navigator.pop(c);
        }),
        if (h != null)
          Big.plain(tr('Delete'), () {
            final s = fam.step(() => fam.put(b.id, 'homework', {'x': true}, id: h.id));
            Navigator.pop(c);
            say(tr('Deleted'), undo: s);
          }),
      ]);
}

/// What parents expect: chosen by tapping, with the days of the week.
class TaskPage extends StatefulWidget {
  final String kid, group;
  const TaskPage(this.kid, this.group, {super.key});
  @override
  State<TaskPage> createState() => _TaskPageState();
}

class _TaskPageState extends State<TaskPage> with Live {
  final text = TextEditingController();
  /// Null when the child was taken out of the family meanwhile.
  Box? get box => fam.person(widget.kid) == null ? null : fam.boxOf(fam.person(widget.kid)!);
  Box get b => box!;
  List<Item> get mine => [for (final t in box?.of('task') ?? const <Item>[]) if (t.s('group') == widget.group) t]..sort((a, b) => (a.f['title']?.$2 ?? '').compareTo(b.f['title']?.$2 ?? ''));

  @override
  void dispose() {
    text.dispose();
    super.dispose();
  }

  void add(String t) {
    if (t.trim().isEmpty || box == null) return;
    // A school bag is for school days.
    late (Item?, bool) r;
    fam.step(() => r = fam.addTask(b, widget.group, t, widget.group == 'bag' ? fam.schoolDays : 127));
    text.clear();
    if (r.$2) edit(r.$1!);
  }

  String days(int n) => n == 127 ? tr('Every day') : n == fam.schoolDays ? tr('School days') : n == 96 ? tr('Weekend') : [for (var i = 0; i < 7; i++) if (n >> i & 1 == 1) weekday(i + 1)].join(', ');

  @override
  Widget build(BuildContext context) {
    if (box == null) return Page1(tr('Kids'), const []);
    final l = mine, have = {for (final t in l) keyOfItem(t)}, others = [for (final k in fam.kids) if (k.id != widget.kid) k], ready = switch (widget.group) { 'morning' => lists.morning, 'evening' => lists.evening, 'bag' => lists.bag, _ => lists.chores };
    final left = [for (final r in ready) if (!have.contains(r)) r];
    return Page1(tr(groups.firstWhere((g) => g.$1 == widget.group).$2), sub: fam.person(widget.kid)?.s('name') ?? '', bottom: Big.green(tr('Done'), () => Navigator.pop(context)), [
      if (l.isNotEmpty)
        Rows([for (final t in l) Line(label(t), pic: picOf(t), sub: [days(t.n('days', 127)), if (t.l('with').isNotEmpty) tr('together with {0}', [t.l('with').join(', ')])].join(', '), end: Icon(Icons.chevron_right, color: soft), tap: () => edit(t))]),
      if (l.isNotEmpty && others.isNotEmpty) Big.plain(tr('Also for another child'), () => copy(others), icon: Icons.copy_outlined),
      const SizedBox(height: 8),
      TextField(
        controller: text, textCapitalization: TextCapitalization.sentences, onSubmitted: add,
        decoration: InputDecoration(hintText: tr('Type, or choose below'), suffixIcon: IconButton(icon: Icon(Icons.add_circle, color: brand, size: 32), tooltip: tr('Add'), onPressed: () => add(text.text))),
      ),
      const SizedBox(height: 12),
      Pick([for (final r in left) (r, tr(r))], (_) => false, (r) => add(tr(r)), pics: true),
    ]);
  }

  /// The same routine for brothers and sisters. Everyone ticks alone.
  Future<void> copy(List<Item> others) {
    final to = <String>{};
    return sheet(context, tr('For whom?'), (c, set) => [
          Pick([for (final k in others) (k.id, k.s('name'))], to.contains, (k) => set(() => to.contains(k) ? to.remove(k) : to.add(k))),
          const SizedBox(height: 12),
          Big.green(tr('Copy'), to.isEmpty ? null : () {
            final l = mine, s = fam.step(() {
              for (final k in to) {
                final box = fam.person(k) == null ? null : fam.boxOf(fam.person(k)!);
                if (box == null) continue;
                for (final t in l) {
                  fam.addTask(box, widget.group, label(t), t.n('days', 127));
                }
              }
            });
            Navigator.pop(c);
            say(tr('Saved'), undo: s);
          }),
        ]);
  }

  Future<void> edit(Item t) {
    final title = TextEditingController(text: label(t));
    final others = [for (final k in fam.kids) if (k.id != widget.kid) k], old = {if (t.b('team')) for (final k in others) if (fam.boxOf(k)?.items[t.id]?.gone == false) k.id}, more = {...old};
    var d = t.n('days', 127), together = t.b('team');
    return sheet(context, label(t), (c, set) => [
          TextField(controller: title, decoration: InputDecoration(hintText: tr('What?')), onChanged: (_) => set(() {})),
          PictureLine(title.text, () => set(() {})),
          Head(tr('On which days?')),
          Pick([for (final n in {127, fam.schoolDays, 127 ^ fam.schoolDays}) if (n > 0) (n, days(n))], (n) => n == d, (n) => set(() => d = n)),
          const SizedBox(height: 8),
          Pick([for (var i = 0; i < 7; i++) (i, weekday(i + 1))], (i) => d >> i & 1 == 1, (i) => set(() => d = d ^ 1 << i)),
          if (widget.group == 'chore' && others.isNotEmpty) ...[
            Head(tr('Who else does it?')),
            Pick([for (final k in others) (k.id, k.s('name'))], more.contains, (k) => set(() => more.contains(k) ? more.remove(k) : more.add(k))),
            if (more.isNotEmpty) ...[
              const SizedBox(height: 8),
              Pick([(false, tr('Each one alone')), (true, tr('Together'))], (v) => v == together, (v) => set(() => together = v)),
              Padding(padding: const EdgeInsets.only(top: 6), child: Text(together ? tr('When one of them ticks it, it is done for all.') : tr('Each of them ticks it.'), style: small)),
            ],
          ],
          const SizedBox(height: 12),
          Big.green(tr('Save'), d == 0 ? null : () {
            if (title.text.trim().isNotEmpty) {
              fam.step(() {
                final f = {if (title.text.trim() != label(t)) ...named(title.text), 'days': d}, team = together && more.isNotEmpty;
                final all = {widget.kid, ...more};
                List<String> mates(String id) => [for (final k in all) if (k != id) fam.nameOf(k)];
                fam.put(b.id, 'task', {...f, if (team || t.b('team')) ...{'team': team, 'with': team ? mates(widget.kid) : const <String>[]}}, id: t.id);
                for (final id in more) {
                  final box = fam.person(id) == null ? null : fam.boxOf(fam.person(id)!);
                  if (box == null) continue;
                  if (team) {
                    fam.put(box.id, 'task', {'title': t.s('title'), 'g': t.s('g'), ...f, 'group': widget.group, 'team': true, 'with': mates(id), 'x': false}, id: t.id);
                  } else {
                    if (old.contains(id)) fam.put(box.id, 'task', {'x': true}, id: t.id);
                    fam.addTask(box, widget.group, title.text.trim(), d);
                  }
                }
                for (final id in old.difference(more)) {
                  if (fam.person(id) case final k?) fam.put(fam.boxOf(k)!.id, 'task', {'x': true}, id: t.id);
                }
              });
            }
            Navigator.pop(c);
          }),
          Big.plain(tr('Delete'), () {
            final s = fam.step(() {
              for (final k in {widget.kid, ...old}) {
                if (fam.person(k) case final p?) fam.put(fam.boxOf(p)!.id, 'task', {'x': true}, id: t.id);
              }
            });
            Navigator.pop(c);
            say(tr('Deleted'), undo: s);
          }),
        ]);
  }
}
