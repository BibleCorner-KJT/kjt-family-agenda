import 'package:flutter/material.dart';

import '../data.dart';
import '../day.dart';
import '../lists.dart';
import '../look.dart';
import '../names.dart';
import '../words.dart';
import 'places.dart';
import 'today.dart';

/// How often something comes back: days, or every month on the same day.
const backs = [('0', 'Just once'), ('7', 'Every week'), ('14', 'Every 2 weeks'), ('month', 'Every month')];

/// One shop and nothing else: this is open while shopping. Empty for what belongs to no shop.
class ShopPage extends Screen {
  final String id;
  const ShopPage(this.id, {super.key});
  @override
  Widget view(BuildContext context) {
    final s = fam.main.items[id], now = clock(), l = fam.toBuy(now, shop: id), got = [for (final i in l) if (i.b('cart')) i], name = fam.shopName(id);
    return Page1(name, actions: [if (s != null) BarIcon(Icons.info_outline, tr('About this place'), () => open(context, PlacePage(id)))],
        add: (tr('Add'), () => open(context, AddGoods(shop: id, any: id.isEmpty))),
        bottom: got.isEmpty ? null : Big(tr('Finished: {0}', [got.length]), () => say(tr('Finished!'), undo: fam.finishShopping(got, now)), height: 62), [
      if (s != null && (fam.nameOf(s.s('who')).isNotEmpty || s.s('day').isNotEmpty))
        Padding(padding: const EdgeInsets.only(bottom: 8), child: Text([if (fam.nameOf(s.s('who')).isNotEmpty) fam.nameOf(s.s('who')), if (readDay(s.s('day')) case final d?) nearDay(d, now)].join(', '), style: TextStyle(color: soft))),
      if (l.isEmpty) Empty(tr('Nothing to buy.')) else if (l.length > got.length) Rows([for (final i in l) if (!i.b('cart')) GoodLine(i)]),
      // What lies in the trolley is out of the way, and one tap brings it back.
      if (got.isNotEmpty) ...[Head(tr('In the trolley: {0}', [got.length])), Few(got.length > 4 ? 2 : 4, [for (final i in got) Rows([GoodLine(i)])], (n) => tr('{0} more', [n]))],
    ]);
  }
}

/// One thing to buy: a tap ticks it, the three dots change it.
class GoodLine extends StatelessWidget {
  final Item i;
  final bool under;
  const GoodLine(this.i, {super.key, this.under = false});
  @override
  Widget build(BuildContext context) {
    void tick() => fam.step(() => fam.put(fam.mainId, 'buy', {'cart': !i.b('cart')}, id: i.id));
    return Line(label(i), pic: picOf(i, other: 'basket', size: under ? 26 : 30), under: under, struck: i.b('cart'),
        sub: [if (i.s('qty').isNotEmpty) i.s('qty'), if (i.s('why').isNotEmpty) tr('for {0}', [i.s('why')]), if (!under && i.n('every') > 0) tr('comes back')].join(', '),
        lead: Tick(i.b('cart'), label(i), tick, size: under ? 26 : 30), tap: tick,
        end: under ? null : IconButton(icon: Icon(Icons.more_horiz, color: soft), tooltip: tr('Change'), onPressed: () => editGood(context, i)));
  }
}

/// The tick of a whole shop. When something was not ticked, it asks first.
Future<void> finishShop(BuildContext context, Item? s, List<Item> goods) async {
  final got = [for (final i in goods) if (i.b('cart')) i], left = goods.length - got.length;
  var all = true;
  if (left > 0) {
    final a = await sheet<bool>(context, tr('Finished at {0}?', [s == null ? tr('Any shop') : label(s)]), (c, _) => [
          if (got.isNotEmpty) Big.green(tr('Only what is ticked. {0} stay on the list.', [left]), () => Navigator.pop(c, false)),
          (got.isEmpty ? Big.green : Big.plain)(tr('Yes, everything was bought'), () => Navigator.pop(c, true)),
        ]);
    if (a == null) return;
    all = a;
  }
  say(tr('Finished!'), undo: fam.finishShopping(all ? goods : got, clock()));
}

Future<void> editGood(BuildContext context, Item i) {
  final title = TextEditingController(text: label(i)), qty = TextEditingController(text: i.s('qty')), why = TextEditingController(text: i.s('why'));
  var shop = i.s('shop'), every = i.s('rep') == 'month' ? 'month' : '${i.n('every')}';
  return sheet(context, label(i), (c, set) => [
        TextField(controller: title, decoration: InputDecoration(hintText: tr('What?')), onChanged: (_) => set(() {})),
        PictureLine(title.text, () => set(() {})),
        const SizedBox(height: 10),
        TextField(controller: qty, decoration: InputDecoration(hintText: tr('How much? For example 2 bags'))),
        const SizedBox(height: 10),
        TextField(controller: why, textCapitalization: TextCapitalization.sentences, decoration: InputDecoration(hintText: tr('What for? For example Sunday lunch'))),
        Head(tr('Where?')),
        Pick([('', tr('Any shop')), for (final s in fam.shops) (s.id, label(s))], (s) => s == (fam.main.items[shop]?.gone == false ? shop : ''), (s) => set(() => shop = s)),
        Head(tr('How often?')),
        Pick([for (final (d, n) in backs) (d, tr(n)), if (!backs.any((b) => b.$1 == every)) (every, tr('Every {0} days', [every]))], (d) => d == every, (d) => set(() => every = d)),
        const SizedBox(height: 12),
        Big.green(tr('Save'), () {
          if (title.text.trim().isNotEmpty) {
            fam.step(() {
              fam.put(fam.mainId, 'buy', {
                if (title.text.trim() != label(i)) ...named(title.text), 'qty': qty.text.trim(), 'every': every == 'month' ? 31 : int.parse(every),
                if (why.text.isNotEmpty || i.s('why').isNotEmpty) 'why': why.text.trim(), if (every == 'month' || i.s('rep').isNotEmpty) 'rep': every == 'month' ? 'month' : '',
              }, id: i.id);
              if (shop != i.s('shop')) fam.moveToShop(i, shop);
            });
          }
          Navigator.pop(c);
        }),
        Big.plain(tr('Delete'), () {
          final s = fam.step(() => fam.put(fam.mainId, 'buy', {'x': true}, id: i.id));
          Navigator.pop(c);
          say(tr('Deleted'), undo: s);
        }),
      ]);
}

/// Type and press enter, again and again; or tap what was bought before.
class QuickAdd extends StatefulWidget {
  /// For this shop; null finds the shop by itself, empty is any shop.
  final String? shop;
  const QuickAdd({super.key, this.shop});
  @override
  State<QuickAdd> createState() => QuickAddState();
}

class QuickAddState extends State<QuickAdd> with Live {
  final text = TextEditingController(), focus = FocusNode();
  bool all = false;

  /// Something the app has no picture for.
  String unknown = '';

  /// It is on the list already, but with another amount: the person decides.
  (Item, String)? twice;

  @override
  void dispose() {
    text.dispose();
    focus.dispose();
    super.dispose();
  }

  void add(String typed) {
    if (typed.trim().isEmpty) return;
    final (t, q) = splitQuantity(typed);
    late (Item, bool) r;
    fam.step(() => r = fam.addToShopping(t, shop: widget.shop, qty: q));
    if (r.$2) {
      final i = r.$1, c = nav.currentContext;
      if (q.isNotEmpty && q.toLowerCase() != i.s('qty').toLowerCase()) {
        twice = (i, q);
      } else {
        say([tr('Already on the list: {0}', [label(i)]), fam.shopName(i.s('shop')), if (i.s('qty').isNotEmpty) i.s('qty')].join(', '), act: c == null ? null : (tr('Change'), () => editGood(c, i)));
      }
    }
    text.clear();
    setState(() {
      all = false;
      unknown = pictureOf(t) == null ? t : '';
    });
  }

  @override
  Widget build(BuildContext context) {
    final now = clock(), q = splitQuantity(text.text).$1, found = findGoods(q), on = {for (final i in fam.toBuy(now, shop: widget.shop)) keyOfItem(i)};
    final sold = widget.shop == null || fam.main.items[widget.shop] == null ? const <String>{} : sells(fam.main.items[widget.shop]!);
    // A butcher does not offer shampoo that was bought before.
    final before = q.isNotEmpty ? const <String>[] : [for (final g in fam.recent(now, n: 30)) if (sold.isEmpty || sold.contains(groupOf(keyOf(g)))) g].take(8).toList();
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      TextField(
        controller: text, focusNode: focus, textInputAction: TextInputAction.next, textCapitalization: TextCapitalization.sentences, onChanged: (_) => setState(() => all = false),
        // The keyboard stays open for the next thing.
        onEditingComplete: () {}, onSubmitted: add,
        decoration: InputDecoration(hintText: tr('Add something to buy'), suffixIcon: IconButton(icon: Icon(Icons.add_circle, color: brand, size: 32), tooltip: tr('Put on the list'), onPressed: () => add(text.text))),
      ),
      const SizedBox(height: 10),
      if (twice case (final i, final n) when !i.gone)
        Container(
          margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.fromLTRB(14, 12, 14, 8), decoration: BoxDecoration(color: note, borderRadius: BorderRadius.circular(20)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text([tr('Already on the list: {0}', [label(i)]), if (i.s('qty').isNotEmpty) i.s('qty'), fam.shopName(i.s('shop'))].join(', '), style: const TextStyle(fontWeight: FontWeight.w800)),
            Big.green(tr('Change to {0}', [n]), () {
              fam.step(() => fam.put(fam.mainId, 'buy', {'qty': n}, id: i.id));
              setState(() => twice = null);
            }, height: 50),
            Big.plain(i.s('qty').isEmpty ? tr('Leave it as it is') : tr('Keep {0}', [i.s('qty')]), () => setState(() => twice = null), height: 50),
          ]),
        ),
      if (unknown.isNotEmpty && q.isEmpty) PicturesFor(unknown, done: () => mounted ? setState(() => unknown = '') : null),
      if (found.isNotEmpty) Pick([for (final g in all ? found : found.take(8)) (g, tr(g))], (g) => on.contains(g), (g) => add('${splitQuantity(text.text).$2.isEmpty ? '' : '${splitQuantity(text.text).$2} '}${tr(g)}'), pics: true),
      if (found.length > 8 && !all) Align(alignment: AlignmentDirectional.centerStart, child: TextButton(onPressed: () => setState(() => all = true), child: Padding(padding: const EdgeInsets.all(8), child: Text(tr('See all {0}', [found.length]), style: TextStyle(color: brand, fontSize: 16, fontWeight: FontWeight.w800))))),
      if (before.isNotEmpty) ...[Text(tr('Bought before'), style: small), const SizedBox(height: 6), Pick([for (final g in before) (g, g)], (_) => false, add, pics: true)],
      const SizedBox(height: 6),
    ]);
  }
}

/// What a shop has, by group. Without a shop: everything, and each thing finds its shop.
class AddGoods extends StatefulWidget {
  final String shop;

  /// For the list that belongs to no shop.
  final bool any;
  const AddGoods({super.key, this.shop = '', this.any = false});
  @override
  State<AddGoods> createState() => _AddGoodsState();
}

class _AddGoodsState extends State<AddGoods> with Live {
  final quick = GlobalKey<QuickAddState>();
  String? openGroup;

  @override
  Widget build(BuildContext context) {
    final s = fam.main.items[widget.shop], here = fam.toBuy(clock(), shop: s == null && !widget.any ? null : widget.shop), on = {for (final i in here) keyOfItem(i)}, sold = s == null ? const <String>{} : sells(s);
    final groups = [for (final g in goods) if (sold.isEmpty || sold.contains(g.$1)) g];
    // A shop with one or two groups shows them at once.
    bool isOpen(String n) => openGroup == null ? groups.length <= 2 : openGroup == n;
    return Page1(s == null ? tr('Add to the list') : label(s), bottom: Big.green(here.isEmpty ? tr('Done') : tr('Done, {0} on the list', [here.length]), () => Navigator.pop(context)), [
      QuickAdd(key: quick, shop: s == null ? (widget.any ? '' : null) : s.id),
      for (final (name, l) in groups) ...[
        Rows([
          Line(tr(name), pic: pic(name), sub: [for (final g in l) if (on.contains(g)) tr(g)].join(', '), end: Icon(isOpen(name) ? Icons.expand_less : Icons.expand_more, color: brand), tap: () => setState(() => openGroup = isOpen(name) ? '' : name)),
        ]),
        if (isOpen(name)) Padding(padding: const EdgeInsets.only(bottom: 12, top: 4), child: Pick([for (final g in l) (g, tr(g))], on.contains, (g) => quick.currentState?.add(tr(g)), pics: true)),
      ],
    ]);
  }
}
