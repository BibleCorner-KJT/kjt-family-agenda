import 'package:flutter/material.dart';

import '../data.dart';
import '../look.dart';
import '../words.dart';

List<(String, String)> occasions(bool christian) => [('birthday', 'Birthday'), if (christian) ('name', 'Name day'), ('christmas', 'Christmas'), ('other', 'Other')];

/// Ideas for presents. Only parents see them; they never go to a child's phone.
class Gifts extends StatefulWidget {
  final String who;
  const Gifts({super.key, this.who = ''});
  @override
  State<Gifts> createState() => _GiftsState();
}

class _GiftsState extends State<Gifts> with Live {
  late String who = widget.who;

  @override
  Widget build(BuildContext context) {
    final people = fam.people, now = clock(), p = fam.person(who)?.gone == false ? fam.person(who)! : (fam.kids.firstOrNull ?? people.firstOrNull);
    if (p == null) return Page1(tr('Gift ideas'), [Empty(tr('First add the family in Settings.'))]);
    final ideas = [for (final g in fam.main.of('gift')) if (g.b('idea') && g.s('for') == p.id) g];
    String when(String o) => switch (o) {
          'birthday' => nextDate(p.s('bday'), now) == null ? '' : ', ${nearDay(nextDate(p.s('bday'), now)!, now)}',
          'name' => nextDate(p.s('nday'), now) == null ? '' : ', ${monthDay(nextDate(p.s('nday'), now)!)}',
          _ => '',
        };
    final all = occasions(fam.christian), known = {for (final (o, _) in all) o};
    return Secret(Page1(tr('Gift ideas'), add: (tr('New idea'), () => edit(context, p)), [
      Hint(tr('Only parents see this page. It never goes to a child’s phone and is never printed.'), icon: Icons.lock_outline),
      Pick([for (final x in people) (x.id, x.s('name'))], (x) => x == p.id, (x) => setState(() => who = x)),
      const SizedBox(height: 6),
      if (ideas.isEmpty) Empty(tr('No ideas yet.')),
      for (final (o, name) in all)
        if (ideas.where((w) => w.s('when') == o || o == 'other' && !known.contains(w.s('when'))).toList() case final l when l.isNotEmpty) ...[
          Head('${tr(name)}${when(o)}', pic: pic(tr(name), other: 'wrapped-gift')),
          Rows([
            for (final g in l)
              Line(g.s('title'), pic: pic(g.s('title')), sub: g.s('note'), struck: g.b('bought'), tap: () => edit(context, p, g: g),
                  end: Material(
                    color: g.b('bought') ? brand : thin, borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14), onTap: () => fam.step(() => fam.put(fam.mainId, 'gift', {'bought': !g.b('bought')}, id: g.id)),
                      child: Padding(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12), child: Text(g.b('bought') ? tr('Bought') : tr('Mark bought'), style: TextStyle(fontWeight: FontWeight.w800, color: g.b('bought') ? onBrand : ink))),
                    ),
                  )),
          ]),
        ],
    ]));
  }

  Future<void> edit(BuildContext context, Item p, {Item? g}) {
    final title = TextEditingController(text: g?.s('title') ?? ''), note = TextEditingController(text: g?.s('note') ?? '');
    var when = g?.s('when') ?? 'birthday';
    return sheet(context, g == null ? tr('An idea for {0}', [p.s('name')]) : g.s('title'), (c, set) => [
          TextField(controller: title, textCapitalization: TextCapitalization.sentences, decoration: InputDecoration(hintText: tr('What?')), onChanged: (_) => set(() {})),
          const SizedBox(height: 12),
          Pick([for (final (o, n) in occasions(fam.christian)) (o, tr(n))], (o) => o == when, (o) => set(() => when = o), pics: true),
          const SizedBox(height: 12),
          TextField(controller: note, textCapitalization: TextCapitalization.sentences, minLines: 1, maxLines: 3, decoration: InputDecoration(hintText: tr('Note'))),
          const SizedBox(height: 12),
          Big.green(tr('Save'), title.text.trim().isEmpty ? null : () {
            fam.step(() => fam.put(fam.mainId, 'gift', {'title': title.text.trim(), 'when': when, 'for': p.id, 'idea': true, if (note.text.trim().isNotEmpty || g != null && g.s('note').isNotEmpty) 'note': note.text.trim()}, id: g?.id));
            Navigator.pop(c);
          }),
          if (g != null)
            Big.plain(tr('Delete'), () {
              final s = fam.step(() => fam.put(fam.mainId, 'gift', {'x': true}, id: g.id));
              Navigator.pop(c);
              say(tr('Deleted'), undo: s);
            }),
        ]);
  }
}
