import 'dart:async';

import 'package:flutter/material.dart';

import '../data.dart';
import '../day.dart';
import '../device.dart';
import '../look.dart';
import '../names.dart';
import '../words.dart';
import 'settings.dart';
import 'kids.dart';
import 'today.dart' show Prayers, open;
import 'who.dart';

/// From the parents' side to the simple child screen. Without a PIN nobody could be kept out, so it is asked first.
Future<void> toChild(BuildContext context, Item k) async {
  if (fam.pin.isEmpty && !await newPin(context)) return;
  // First written to the phone, then handed over: after a restart the child's page opens again, never the parents'.
  if (!await fam.lend(k)) return say(tr('This could not be saved. The phone stays with the parents.'));
  unawaited(Device.hide(true));
  nav.currentState?.popUntil((r) => r.isFirst);
}

Future<bool> newPin(BuildContext context) async {
  String? first;
  for (;;) {
    if (!context.mounted) return false;
    final p = await askPin(context, first == null ? tr('Choose a PIN for parents') : tr('Once more'), tr('With these 4 numbers a parent comes back from the child screen.'));
    if (p == null) return false;
    if (first == null) {
      first = p;
    } else if (first == p) {
      await fam.setPin(p);
      return true;
    } else {
      first = null;
      say(tr('The two were not the same. Please start again.'));
    }
  }
}

/// Four numbers on big keys. Gives null when closed.
Future<String?> askPin(BuildContext context, String title, String text, {Future<bool> Function(String)? check}) {
  var typed = '', wrong = '', busy = false;
  return sheet<String>(context, title, (c, set) {
    Future<void> press(String k) async {
      if (busy) return;
      set(() {
        wrong = '';
        typed = k == '<' ? (typed.isEmpty ? '' : typed.substring(0, typed.length - 1)) : typed + k;
      });
      if (typed.length < 4) return;
      if (check == null) return Navigator.pop(c, typed);
      final wait = fam.pinWait;
      busy = true;
      final ok = wait == Duration.zero && await check(typed);
      busy = false;
      if (!c.mounted) return;
      // Opening the parents' side closes every page by itself.
      if (ok) return ModalRoute.of(c)?.isCurrent ?? false ? Navigator.pop(c, typed) : null;
      set(() {
        typed = '';
        final w = fam.pinWait;
        wrong = w > Duration.zero ? tr('Too many tries. Please wait {0} minutes.', [(w.inSeconds / 60).ceil()]) : tr('That was not the right PIN.');
      });
    }

    return [
      Text(text, style: TextStyle(color: soft)),
      const SizedBox(height: 14),
      Semantics(
        label: tr('{0} of 4', [typed.length]),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          for (var i = 0; i < 4; i++) Container(margin: const EdgeInsets.all(8), width: 20, height: 20, decoration: BoxDecoration(color: i < typed.length ? brand : card, shape: BoxShape.circle, border: Border.all(color: brand, width: 2))),
        ]),
      ),
      SizedBox(height: 28, child: Text(wrong, textAlign: TextAlign.center, style: TextStyle(color: warn, fontWeight: FontWeight.w800))),
      Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: SizedBox(
            width: 300,
            child: Column(children: [
              for (final r in ['123', '456', '789', ' 0<'])
                Row(children: [
                  for (final k in r.split(''))
                    Expanded(
                      child: k == ' ' ? const SizedBox() : Padding(
                        padding: const EdgeInsets.all(5),
                        child: Material(
                          color: card, borderRadius: BorderRadius.circular(18),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(18), onTap: () => press(k),
                            child: SizedBox(height: 62, child: Center(child: k == '<' ? Icon(Icons.backspace_outlined, semanticLabel: tr('Delete')) : Text(k, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800)))),
                          ),
                        ),
                      ),
                    ),
                ]),
            ]),
          ),
        ),
      ),
    ];
  });
}

/// The child's own side: on the child's phone, or on a parent's phone that was lent.
class ChildHome extends Screen {
  final Box box;
  const ChildHome(this.box, {super.key});

  @override
  Widget view(BuildContext context) {
    final now = clock(), today = dayKey(now), p = box.items['profile'], bd = fam.bagDay(now, school: p?.n('school', 31) ?? 31), bk = dayKey(bd), stars = fam.starsOf(box), deeds = deedsOf(box, now);
    final church = p?.b('christian') == true ? fam.church(now, from: p) : null;
    final work = [for (final h in box.of('homework')) if (!h.b('done') || h.s('due').compareTo(today) >= 0 || h.s('said').compareTo(dayKey(plus(now, -2))) >= 0) h]..sort((a, b) => a.s('due').compareTo(b.s('due')));
    final answers = [for (final a in box.of('ask')) if (a.s('state').isEmpty || a.s('day').compareTo(dayKey(plus(now, -3))) >= 0) a];

    Widget job(Item t, String name, String sub, bool done, VoidCallback tap, {Widget? end}) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Material(
            color: card, borderRadius: BorderRadius.circular(24),
            child: InkWell(
              borderRadius: BorderRadius.circular(24), onTap: tap,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                child: Row(children: [
                  Tick(done, name, tap, round: true, size: 42), const SizedBox(width: 8),
                  if (pic(name, size: 40) case final p?) Padding(padding: const EdgeInsetsDirectional.only(end: 12), child: p),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(name, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: done ? soft : ink)),
                    if (sub.isNotEmpty) Text(sub, style: TextStyle(color: ink)),
                  ])),
                  if (end != null) end,
                ]),
              ),
            ),
          ),
        );
    Widget head(String s) => Padding(padding: const EdgeInsets.fromLTRB(4, 8, 4, 8), child: Text(s, style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: ink)));
    List<Widget> group(String g, String name, {String? day}) {
      final k = day ?? today, l = fam.tasksOn(box, day == null ? dayOf(now) : bd, g);
      final pack = g == 'bag' ? fam.packOn(box, bd) : const <Item>[];
      return l.isEmpty && pack.isEmpty ? const [] : [head(name), for (final h in pack) job(h, h.s('title'), tr('Homework'), h.b('packed'), () => fam.put(box.id, 'homework', {'packed': !h.b('packed')}, id: h.id)), for (final t in l) job(t, label(t), t.l('with').isEmpty ? '' : tr('together with {0}', [t.l('with').join(', ')]), t.b('d:$k'), () => fam.tickTask(box, t, 'd:$k', !t.b('d:$k')))];
    }

    final early = now.hour < 12, parts = [
      if (early) ...group('morning', tr('Good morning')),
      if (work.isNotEmpty) ...[
        Row(children: [Expanded(child: head(tr('Homework'))), if (stars > 0) Stars(stars, size: 20)]),
        for (final h in work)
          job(h, h.s('title'), [
            if (!h.b('done') && readDay(h.s('due')) != null) tr('Due: {0}', [nearDay(readDay(h.s('due'))!, now)]),
            if (!h.b('done') && h.s('help').isNotEmpty) tr('{0} helps', [h.s('help')]),
            if (h.s('praise').isNotEmpty) h.s('from').isEmpty ? '“${h.s('praise')}”' : tr('“{0}”, from {1}', [h.s('praise'), h.s('from')]),
          ].join('\n'), h.b('done'), () => fam.put(box.id, 'homework', {'done': !h.b('done')}, id: h.id),
              end: fam.hasStar(box, h) ? Icon(Icons.star_rounded, color: gold, size: 32, semanticLabel: tr('1 star')) : h.s('by') == 'child' && !h.b('done') ? IconButton(icon: Icon(Icons.edit_outlined, color: soft), tooltip: tr('Change'), onPressed: () => editHomework(context, box, h: h, byChild: true)) : null),
      ],
      ...group('chore', tr('My chores')),
      ...group('bag', tr('My school bag: {0}', [nearDay(bd, now)]), day: bk),
      ...group('evening', tr('This evening')),
      if (!early) ...group('morning', tr('This morning')),
    ];
    final sharing = fam.parent || fam.boxes.length > 1;
    final events = [for (var i = 0; i < 7; i++) for (final e in fam.eventsOn(plus(now, i), box: box)) (plus(now, i), e)].take(5).toList();
    return Page1(tr('Hello {0}!', [p?.s('name') ?? '']), color: tint, actions: [
      if (sharing)
        Tooltip(
          message: tr('Who is using it?'),
          child: InkWell(
            customBorder: const CircleBorder(), onTap: () => changeWho(context),
            child: Semantics(button: true, label: tr('Who is using it?'), child: SizedBox(width: 56, height: 52, child: Center(child: p == null ? const Icon(Icons.people_outline, color: Colors.white) : Dot.of(p, size: 40)))),
          ),
        ),
      if (!fam.parent) BarIcon(Icons.settings_outlined, tr('Settings'), () => open(context, const Settings())),
    ], bottom: Row(children: [
      Expanded(child: Big(tr('I need something'), () => _ask(context), height: 72, most: 1.05)),
      const SizedBox(width: 12),
      Expanded(child: Big.green(tr('Add homework'), () => editHomework(context, box, byChild: true), height: 72, most: 1.05)),
    ]), [
      if (church != null && church.name.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Material(color: deep, borderRadius: BorderRadius.circular(20), child: InkWell(
            borderRadius: BorderRadius.circular(20), onTap: () => open(context, const Prayers()),
            child: Padding(padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10), child: Row(children: [const Cross(height: 34), const SizedBox(width: 12), Expanded(child: Text(church.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)))])),
          )),
        ),
      for (final a in answers)
        if (a.s('state').isNotEmpty)
          Rows([Line(a.s('text'), lead: Icon(a.s('state') == 'yes' ? Icons.check_circle : Icons.do_not_disturb_on_outlined, color: a.s('state') == 'yes' ? good : warn), right: a.s('state') == 'yes' ? tr('Yes!') : tr('Not now'), rightColor: a.s('state') == 'yes' ? good : warn)])
        else
          Rows([Line(a.s('text'), sub: tr('Waiting for an answer'), lead: Icon(Icons.hourglass_empty, color: brand))]),
      if (parts.isEmpty) Rows([Line(tr('Nothing to do. Enjoy your day!'), lead: Icon(Icons.sentiment_very_satisfied, color: good))]),
      ...parts,
      Row(children: [Expanded(child: head(tr('Kind deeds'))), TextButton(onPressed: () => addDeed(context, box, byChild: true), child: Padding(padding: const EdgeInsets.all(8), child: Text(tr('Add'), style: TextStyle(color: brand, fontSize: 16, fontWeight: FontWeight.w800))))]),
      if (deeds.isEmpty)
        Rows([Line(tr('What could I do for someone today?'), lead: Icon(Icons.volunteer_activism_outlined, color: brand), tap: () => addDeed(context, box, byChild: true))])
      else
        for (final d in deeds) job(d, label(d), '', d.b('done'), () => fam.put(box.id, 'deed', {'done': !d.b('done'), 'day': today}, id: d.id)),
      const SizedBox(height: 8),
      if (events.isNotEmpty) ...[head(tr('Where I go')), Rows([for (final (d, e) in events) Line(label(e), pic: picOf(e, other: 'pin'), sub: [nearDay(d, now), if (e.s('place').isNotEmpty) e.s('place')].join(', '), right: timesOn(e, d).$1)])],
      const SizedBox(height: 8),
      if (p != null)
        Rows([Line(faceOf(p) == 0 ? tr('Choose your face') : tr('Another face'), lead: Dot.of(p, size: 46), end: Icon(Icons.chevron_right, color: soft), tap: () async {
          final n = await chooseFace(context, faceOf(p), of: fam.person(box.child));
          if (n != null) fam.put(box.id, 'face', {'n': n}, id: 'face');
        })]),
    ]);
  }

  Future<void> _ask(BuildContext context) {
    final t = TextEditingController(), open = {for (final a in fam.asksOf(box)) keyOf(a.s('text'))};
    return sheet(context, tr('What do you need?'), (c, set) => [
          TextField(controller: t, textCapitalization: TextCapitalization.sentences, decoration: InputDecoration(hintText: tr('For example: glue')), onChanged: (_) => set(() {})),
          const SizedBox(height: 10),
          Pick([for (final g in ['Glue stick', 'Notebooks', 'Pencils', 'Pens', 'Eraser', 'Colouring pencils', 'Shampoo', 'Toothpaste', 'Plasters']) (g, tr(g))], (_) => false, (g) => set(() => t.text = tr(g)), pics: true),
          const SizedBox(height: 12),
          if (open.contains(keyOf(t.text))) Hint(tr('You asked for this already. Your parents will answer.')),
          Big.green(tr('Ask my parents'), t.text.trim().isEmpty || open.contains(keyOf(t.text)) ? null : () {
            fam.put(box.id, 'ask', {'text': t.text.trim(), 'day': dayKey(clock())});
            Navigator.pop(c);
            say(tr('Your parents will see it.'));
          }),
        ]);
  }
}

/// Asks for the PIN when there is one. For things that nobody else should do on an open phone.
Future<bool> parentOnly(BuildContext context) async => fam.pin.isEmpty || await askPin(context, tr('For parents'), tr('Please type the PIN.'), check: fam.tryPin) != null;
