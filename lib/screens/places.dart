import 'package:flutter/material.dart';

import '../data.dart';
import '../day.dart';
import '../device.dart';
import '../lists.dart';
import '../look.dart';
import '../names.dart';
import '../words.dart';
import 'shopping.dart';
import 'today.dart';

/// The picture of a place: of its name, or else of its category.
Widget placePic(Item p, {double size = 30}) {
  final k = kindsOf(p).first, g = placeGroups.where((g) => g.$1 == k).firstOrNull?.$2 ?? k;
  return picOf(p, size: size) ?? pic(g, other: 'pin', size: size)!;
}

/// A place as a button with its picture.
class PlaceChip extends StatelessWidget {
  final Widget lead;
  final String name;
  final VoidCallback tap;
  final Color? color;
  const PlaceChip(this.lead, this.name, this.tap, {super.key, this.color});
  PlaceChip.of(Item p, this.tap, {super.key, this.color}) : lead = placePic(p, size: 28), name = label(p);
  @override
  Widget build(BuildContext context) => Material(color: color ?? tint, borderRadius: BorderRadius.circular(16), child: InkWell(
        borderRadius: BorderRadius.circular(16), onTap: tap,
        child: Padding(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11), child: Row(mainAxisSize: MainAxisSize.min, children: [Padding(padding: const EdgeInsetsDirectional.only(end: 8), child: lead), Flexible(child: Text(name, style: const TextStyle(fontWeight: FontWeight.w800)))])),
      ));
}

/// Every place of the family, by category. Saved once, then only tapped.
class Places extends Screen {
  const Places({super.key});
  @override
  Widget view(BuildContext context) {
    final all = fam.places, own = {for (final p in all) for (final k in kindsOf(p)) if (k.startsWith('own:')) k};
    final parts = [(tr('Shops'), [for (final p in all) if (isShop(p)) p]), for (final (k, n, _) in placeGroups) (tr(n), [for (final p in all) if (kindsOf(p).contains(k)) p]), for (final k in own) (k.substring(4), [for (final p in all) if (kindsOf(p).contains(k)) p])];
    return Page1(tr('Shops and places'), add: (tr('New shop or place'), () => editPlace(context)), [
      if (all.isEmpty) ...[
        Empty(tr('No places yet.')),
        Text(tr('Shops, bank, doctor, church, grandparents: save each place once. Then a tap is enough to plan it.'), style: TextStyle(color: soft)),
        const SizedBox(height: 10),
        Big.green(tr('New shop or place'), () => editPlace(context), icon: Icons.add),
      ],
      for (final (n, l) in parts)
        if (l.isNotEmpty) ...[
          Head(n),
          Rows([
            for (final p in l)
              Line(label(p), lead: placePic(p), sub: [if (isShop(p) && kindText(p) != label(p)) kindText(p), if (p.s('addr').isNotEmpty) p.s('addr')].join('\n'),
                  right: isShop(p) && fam.left(clock(), shop: p.id).isNotEmpty ? '${fam.left(clock(), shop: p.id).length}' : '', end: Icon(Icons.chevron_right, color: soft), tap: () => open(context, PlacePage(p.id))),
          ]),
        ],
    ]);
  }
}

class PlacePage extends Screen {
  final String id;
  const PlacePage(this.id, {super.key});
  @override
  Widget view(BuildContext context) {
    final p = fam.main.items[id];
    if (p == null || p.gone) return Page1(tr('Places'), const []);
    final now = clock(), shop = isShop(p), list = shop ? fam.toBuy(now, shop: id) : const <Item>[];
    final plans = [for (final e in fam.main.of('event')) if (e.s('at') == id) if (nextFall(e.s('day'), e.s('rep'), now, skip: e.l('skip')) case final d?) (d, e)]..sort((a, b) => a.$1.compareTo(b.$1));
    Future<void> go(Future<bool> Function() f) async {
      if (!await f()) say(tr('Nothing was found on this device for that.'));
    }

    return Page1(label(p), sub: kindText(p), actions: [BarIcon(Icons.edit_outlined, tr('Change'), () => editPlace(context, p: p))], [
      if (p.s('phone').isNotEmpty || p.s('addr').isNotEmpty || p.s('hours').isNotEmpty)
        Rows([
          if (p.s('phone').isNotEmpty) Line(p.s('phone'), lead: Icon(Icons.call_outlined, color: brand), right: Device.canCall ? tr('Call') : '', rightColor: brand, tap: Device.canCall ? () => go(() => Device.call(p.s('phone'))) : null),
          if (p.s('addr').isNotEmpty) Line(p.s('addr'), lead: Icon(Icons.place_outlined, color: brand), right: tr('Map'), rightColor: brand, tap: () => go(() => Device.map(p.s('addr')))),
          if (p.s('hours').isNotEmpty) Line(p.s('hours'), lead: Icon(Icons.schedule, color: brand)),
        ]),
      if (shop) ...[
        Head(tr('To buy'), more: tr('Add'), tap: () => open(context, AddGoods(shop: id))),
        if (list.isEmpty) Empty(tr('Nothing to buy.')) else Rows([for (final i in list) GoodLine(i)]),
        Rows([Line([if (fam.nameOf(p.s('who')).isNotEmpty) fam.nameOf(p.s('who')), readDay(p.s('day')) == null ? tr('As soon as it suits') : nearDay(readDay(p.s('day'))!, now)].join(', '), lead: Icon(Icons.event_outlined, color: brand), right: tr('Change'), rightColor: brand, tap: () => editPlace(context, p: p, visit: true))]),
      ] else ...[
        Head(tr('Planned'), more: tr('Add'), tap: () => editEvent(context, at: p)),
        if (plans.isEmpty) Empty(tr('Nothing planned.')) else Rows([for (final (d, e) in plans) EventLine(e, d)]),
      ],
    ]);
  }
}

/// A new place, or a change. [visit]: only who goes to this shop, and when.
Future<String?> editPlace(BuildContext context, {Item? p, bool visit = false, DateTime? day}) {
  final name = TextEditingController(text: p == null ? '' : label(p)), own = TextEditingController();
  final addr = TextEditingController(text: p?.s('addr') ?? ''), phone = TextEditingController(text: p?.s('phone') ?? ''), hours = TextEditingController(text: p?.s('hours') ?? '');
  var kinds = p == null ? <String>{} : {...kindsOf(p)}, who = p?.s('who') ?? '', on = day ?? readDay(p?.s('day') ?? '');
  var group = p == null ? '' : isShop(p) ? 'shop' : kinds.first.startsWith('own:') ? 'own' : kinds.first;
  if (group == 'own') own.text = kinds.first.substring(4);
  return sheet<String>(context, p == null ? tr('New shop or place') : label(p), (c, set) {
    if (group == 'own') kinds = {if (own.text.trim().isNotEmpty) 'own:${own.text.trim()}'};
    final shop = group == 'shop', names = placeGroups.where((g) => g.$1 == group).firstOrNull?.$3 ?? const <String>[];
    return [
      if (!visit) ...[
        Head(tr('What kind of place?')),
        Pick([('shop', tr('Shop')), for (final (k, n, _) in placeGroups) (k, tr(n)), ('own', tr('Something else'))], (g) => g == group, (g) => set(() {
              if (group == g) return;
              group = g;
              kinds = g == 'shop' || g == 'own' ? {} : {g};
            })),
        if (group == 'own') ...[const SizedBox(height: 10), TextField(controller: own, textCapitalization: TextCapitalization.sentences, decoration: InputDecoration(hintText: tr('Your own category')), onChanged: (_) => set(() {}))],
        if (shop) ...[
          Head(tr('What does it have? Several are possible.')),
          PickFew([for (final k in shopKinds) (k, tr(shopKindName(k)))], kinds.contains, (k) => set(() => kinds.contains(k) ? kinds.remove(k) : kinds.add(k)), pics: true),
        ],
        if (group.isNotEmpty) ...[
          Head(tr('What is it called?')),
          TextField(controller: name, textCapitalization: TextCapitalization.words, decoration: InputDecoration(hintText: shop ? tr('Name of the shop') : tr('Name of the place')), onChanged: (_) => set(() {})),
          if (name.text.isEmpty && names.isNotEmpty) ...[const SizedBox(height: 10), PickFew([for (final n in names) (n, tr(n))], (_) => false, (n) => set(() => name.text = tr(n)), pics: true)],
          if (p != null) PictureLine(name.text, () => set(() {})),
          Head(tr('Only if you like')),
          TextField(controller: addr, textCapitalization: TextCapitalization.words, decoration: InputDecoration(hintText: tr('Address'), prefixIcon: Icon(Icons.place_outlined, color: soft))),
          const SizedBox(height: 8),
          TextField(controller: phone, keyboardType: TextInputType.phone, decoration: InputDecoration(hintText: tr('Telephone'), prefixIcon: Icon(Icons.call_outlined, color: soft))),
          const SizedBox(height: 8),
          TextField(controller: hours, decoration: InputDecoration(hintText: tr('When is it open?'), prefixIcon: Icon(Icons.schedule, color: soft))),
        ],
      ],
      if (visit || shop && p != null) ...[
        ...whoDoes(who, (x) => set(() => who = x)),
        Head(tr('When?')),
        Pick([('', tr('As soon as it suits')), if (on case final d?) ('day', nearDay(d, clock())), ('choose', tr('Choose a day'))], (v) => v == (on == null ? '' : 'day'), (v) async {
          if (v == '') set(() => on = null);
          if (v != 'choose') return;
          final d = await askDay(c, on ?? dayOf(clock()));
          if (d != null) set(() => on = d);
        }),
      ],
      const SizedBox(height: 12),
      Big.green(tr('Save'), name.text.trim().isEmpty || kinds.isEmpty ? null : () {
        late String id;
        fam.step(() => id = fam.put(fam.mainId, 'shop', {
              if (p == null || name.text.trim() != label(p)) ...named(name.text),
              if (!visit) 'cats': kinds.toList(),
              for (final (k, t) in [('addr', addr), ('phone', phone), ('hours', hours)]) if (t.text.trim().isNotEmpty || p != null && p.f.containsKey(k)) k: t.text.trim(),
              if (visit || p != null) ...{'who': who, 'day': on == null ? '' : dayKey(on!)},
            }, id: p?.id));
        Navigator.pop(c, id);
      }),
      if (p != null && !visit)
        Big.plain(tr('Delete'), () async {
          final mine = [for (final i in fam.main.of('buy')) if (i.s('shop') == p.id) i], others = [for (final x in fam.shops) if (x.id != p.id) x];
          String? to = '';
          if (mine.isNotEmpty && others.isNotEmpty) {
            to = await sheet<String>(c, tr('Where should these {0} things go?', [mine.length]), (c, _) => [
                  Rows([for (final x in others) Line(label(x), lead: placePic(x), tap: () => Navigator.pop(c, x.id)), Line(tr('Any shop'), lead: pic('Another shop'), tap: () => Navigator.pop(c, ''))]),
                ]);
            if (to == null) return;
          }
          final step = fam.step(() {
            for (final i in mine) {
              fam.moveToShop(i, to!);
            }
            fam.put(fam.mainId, 'shop', {'x': true}, id: p.id);
          });
          if (c.mounted) Navigator.pop(c);
          say(tr('Deleted'), undo: step);
        }),
    ];
  });
}
