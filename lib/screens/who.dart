import 'package:flutter/material.dart';

import '../data.dart';
import '../look.dart';
import '../words.dart';
import 'child.dart';
import 'phones.dart';
import 'today.dart';

/// A parent is there: with the PIN, when it was the children's turn.
Future<void> comeParent(BuildContext context, Item p) async {
  if (fam.lent) {
    if (await askPin(context, p.s('name'), tr('Please type the PIN.'), check: (t) async {
          final me = fam.using;
          // Known before the pages of the parents open.
          fam.using = p.id;
          final ok = await fam.tryPin(t);
          if (!ok) fam.using = me;
          return ok;
        }) ==
        null) return;
  } else {
    fam.using = p.id;
    fam.changed();
  }
}

/// Everyone who can be there, big enough for a tap.
List<Widget> whoButtons(BuildContext context, {VoidCallback? before}) {
  Widget one(Item p, String name, VoidCallback tap, {bool lock = false, bool on = false}) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Material(
          color: card, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22), side: on ? BorderSide(color: brand, width: 2.5) : BorderSide.none), clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: tap,
            child: Semantics(
              button: true, selected: on,
              child: Padding(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12), child: Row(children: [
                Dot.of(p, size: 52), const SizedBox(width: 16),
                Expanded(child: Text(name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800))),
                if (lock) Icon(Icons.lock_outline, color: soft),
              ])),
            ),
          ),
        ),
      );
  if (!fam.parent) {
    return [
      for (final b in fam.boxes.values)
        if (b.items['profile'] case final p?)
          one(p, p.s('name'), () {
            before?.call();
            fam.come(b.id);
          }, on: !fam.asking && b.id == fam.myBox),
    ];
  }
  return [
    for (final p in fam.people)
      one(p, p.s('name'), () async {
        if (p.b('child')) {
          before?.call();
          await toChild(nav.currentContext ?? context, p);
        } else {
          await comeParent(context, p);
          if (!fam.lent) before?.call();
        }
      }, lock: fam.lent && !p.b('child'), on: fam.lent ? p.id == fam.kidNow : p.id == fam.using),
  ];
}

/// From inside the app: somebody else takes the device.
Future<void> changeWho(BuildContext context) => sheet<void>(context, tr('Who is using it?'), (c, _) => [
      ...whoButtons(c, before: () {
        if (c.mounted && (ModalRoute.of(c)?.isCurrent ?? false)) Navigator.pop(c);
      }),
      if (fam.parent && !fam.lent && fam.kids.isNotEmpty) Hint(tr('Children see only their own page. A parent comes back with the PIN.'), icon: Icons.lock_outline),
    ]);

/// Nobody has said yet who is there: nothing of the family is shown but the names.
class WhoPage extends Screen {
  const WhoPage({super.key});
  @override
  Widget view(BuildContext context) => Page1('KJT Family Agenda™', color: tint, [
        const SizedBox(height: 6),
        Text(tr('Who is using it?'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
        const SizedBox(height: 14),
        const UpdateLine(),
        ...whoButtons(context),
      ]);
}

/// After a new child: how this child gets to the page of its own.
Future<void> howChild(BuildContext context, Item kid) async {
  final n = kid.s('name');
  final a = await sheet<String>(context, tr('Does {0} use a phone or computer alone?', [n]), (c, _) => [
        Big.plain(tr('Yes'), () => Navigator.pop(c, 'yes'), icon: Icons.phone_android),
        Big.plain(tr('No, we share this one'), () => Navigator.pop(c, 'no'), icon: Icons.people_outline),
      ]);
  if (a == null || !context.mounted) return;
  a == 'yes' ? await open(context, const Phones()) : await howShare(context);
}

Future<void> howShare(BuildContext context) => sheet<void>(context, tr('One device for all of you'), (c, _) => [
      for (final (i, t) in [
        (Icons.account_circle_outlined, tr('Tap the picture at the top, then the name of whoever takes the device.')),
        (Icons.child_care, tr('A child sees only the page of its own, with what is new from everyone.')),
        (Icons.lock_outline, tr('You come back with your picture and your PIN.')),
        if (fam.kids.length > 1) (Icons.info_outline, tr('Children can also open each other’s pages. Only the pages of the parents need the PIN.')),
      ])
        Hint(t, icon: i),
      Big.green(tr('Understood'), () => Navigator.pop(c)),
    ]);
