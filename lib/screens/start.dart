import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../device.dart';
import '../family.dart';
import '../locks.dart';
import '../look.dart';
import '../words.dart';
import 'phones.dart';
import 'settings.dart';
import 'today.dart' show open;
import 'who.dart';

class Start extends Screen {
  const Start({super.key});
  @override
  Widget view(BuildContext context) => Page1('KJT Family Agenda™', sub: tr('One home. One plan. More time together.'), [
        if (fam.state == SyncState.removed) Hint(tr('A parent took this phone out of the family.'), color: note),
        Center(child: Padding(padding: const EdgeInsets.symmetric(vertical: 18), child: Image.asset('assets/icon.png', width: 150))),
        if (fam.unreadable) ...[
          Hint(tr('There is a family on this device, but it cannot be read. Nothing was deleted. Try again, or open your saved file or the recovery paper.'), icon: Icons.warning_amber_rounded, color: note),
          Big(tr('Try again'), () async {
            await fam.load();
            fam.changed();
          }, icon: Icons.refresh, height: 72),
          ..._copies(context),
        ] else
          Big.green(tr('Start our family'), () => open(context, const NewFamily()), icon: Icons.home_outlined, height: 72),
        Big(tr('Join my family'), () => open(context, const Join()), icon: Icons.qr_code_2, height: 72),
        const SizedBox(height: 18),
        if (!fam.unreadable)
          ..._copies(context)
        else
          Big.plain(tr('Start a new family'), () async {
            if (await sure(context, tr('Start a new family?'), tr('The family that cannot be read is put aside on this device. You begin with an empty one.'), tr('Start a new family')) && context.mounted) await open(context, const NewFamily());
          }),
        Hint(tr('No account, no ads, no tracking. It all stays in your family.'), icon: Icons.verified_user_outlined),
      ]);

  List<Widget> _copies(BuildContext context) => [
        Rows([
          Line(tr('I have the recovery paper'), lead: Icon(Icons.description_outlined, color: brand), tap: () => _paper(context)),
          Line(tr('I have a saved file'), lead: Icon(Icons.folder_open, color: brand), tap: () => _file(context)),
        ]),
      ];

  Future<void> _paper(BuildContext context) => askCode(context, tr('The recovery paper'), (code) => fam.recover(code, tr('New phone')),
      (e) => e is SyncError && e.word == 'auth' ? tr('This code is not right, or a newer paper has taken its place.') : whyNot(e));

  Future<void> _file(BuildContext context) async {
    final b = await Device.open();
    if (b == null || !context.mounted) return;
    await askCode(context, tr('The code for this file'), (code) => fam.restore(b, code), fileWhy);
  }
}

Future<void> askCode(BuildContext context, String title, Future<void> Function(Uint8List) work, String Function(Object) why, {String? yes}) {
  final t = TextEditingController();
  var busy = false;
  return sheet(context, title, (c, set) {
    final code = readCode(t.text);
    return [
      TextField(controller: t, maxLines: 2, minLines: 1, textCapitalization: TextCapitalization.characters, autocorrect: false, decoration: InputDecoration(hintText: tr('The 32 letters on the paper')), onChanged: (_) => set(() {})),
      const SizedBox(height: 12),
      Big.green(busy ? tr('One moment …') : yes ?? tr('Open my family'), code == null || busy ? null : () async {
        set(() => busy = true);
        try {
          await work(code);
          if (c.mounted) Navigator.pop(c);
        } catch (e) {
          say(why(e));
          if (c.mounted) set(() => busy = false);
        }
      }),
    ];
  });
}

String fileWhy(Object e) => switch (e is FileError ? e.why : '') {
      'file' => tr('This is not a saved file of the Family Agenda.'),
      'version' => tr('This file was made by a newer version of the app. Please update the app first.'),
      'code' => tr('The code and the file do not belong together. It is the code that was printed for this file, not the recovery code of your phones.'),
      'damaged' => tr('This file is damaged.'),
      _ => tr('That did not work. Please try again.'),
    };

const parents = {'father': ('Father', 'Dad, Baba, Papa …'), 'mother': ('Mother', 'Mum, Mom, Mama …')};

/// Who else lives here? Opens again after each one, until it is enough.
Future<void> addFamily(BuildContext context) async {
  for (;;) {
    final have = {for (final p in fam.people) p.s('role')};
    if (!context.mounted) return;
    final who = await sheet<String>(context, tr('Who else is in the family?'), (c, _) => [
          Wrap(spacing: 14, runSpacing: 8, children: [for (final p in fam.people) Column(mainAxisSize: MainAxisSize.min, children: [Dot.of(p, size: 46), Text(p.s('name'))])]),
          const SizedBox(height: 12),
          for (final r in parents.entries) if (!have.contains(r.key)) Big.plain(tr(r.key == 'mother' ? 'Add the mother' : 'Add the father'), () => Navigator.pop(c, r.key), icon: Icons.person_add_alt),
          Big.plain(tr('Add a child'), () => Navigator.pop(c, 'child'), icon: Icons.child_care),
          Big.green(fam.people.length > 1 ? tr('Done') : tr('Later'), () => Navigator.pop(c)),
        ]);
    if (who == null || !context.mounted) return;
    await editPerson(context, child: who == 'child', role: who == 'child' ? '' : who);
  }
}

class NewFamily extends StatefulWidget {
  const NewFamily({super.key});
  @override
  State<NewFamily> createState() => _NewFamilyState();
}

class _NewFamilyState extends State<NewFamily> {
  bool? christian;
  String role = '';
  bool busy = false;
  final me = TextEditingController();

  @override
  void dispose() {
    me.dispose();
    super.dispose();
  }

  Future<void> begin() async {
    if (busy) return;
    setState(() => busy = true);
    await fam.start(christian: christian!, setup: () {
      fam.using = fam.savePerson({'name': me.text.trim(), 'child': false, 'role': role, 'color': role == 'father' ? 4 : 2, 'bday': '', 'nday': ''});
    });
    nav.currentState?.popUntil((r) => r.isFirst);
    final c = nav.currentContext;
    if (c != null && c.mounted) await addFamily(c);
    if (c != null && c.mounted && fam.kids.isNotEmpty) await howShare(c);
  }

  @override
  Widget build(BuildContext context) => Page1(tr('Start our family'), bottom: Big.green(busy ? tr('One moment …') : tr('Begin'), busy || role.isEmpty || christian == null || me.text.trim().isEmpty ? null : begin), [
        Head(tr('I am the …')),
        Row(children: [
          for (final r in parents.entries) ...[
            if (r.key == 'mother') const SizedBox(width: 10),
            Expanded(child: role == r.key ? Big.green(tr(r.value.$1), () {}, height: 64) : Big.plain(tr(r.value.$1), () => setState(() => role = r.key), height: 64)),
          ],
        ]),
        if (role.isNotEmpty) ...[
          Head(tr('What are you called?')),
          TextField(controller: me, textCapitalization: TextCapitalization.words, decoration: InputDecoration(hintText: tr(parents[role]!.$2)), onChanged: (_) => setState(() {})),
        ],
        Head(tr('Do you want Christian mode?')),
        for (final (v, t, s, i) in [
          (true, tr('Yes'), tr('With Orthodox feasts, fasts, name days and short prayers.'), Icons.church_outlined),
          (false, tr('No'), tr('A plain family agenda.'), Icons.home_outlined),
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Material(
              color: christian == v ? tint : card,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide(color: christian == v ? brand : Colors.transparent, width: 2.5)), clipBehavior: Clip.antiAlias,
              child: Line(t, sub: s, lead: Icon(i, color: brand, size: 30), end: christian == v ? Icon(Icons.check_circle, color: brand) : null, tap: () => setState(() => christian = v)),
            ),
          ),
        Text(tr('You can change this at any time in Settings.'), style: small),
      ]);
}
