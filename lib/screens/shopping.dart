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
  String get who => fam.namesOf(i);
  @override
  Widget build(BuildContext context) {
    void tick() => fam.step(() => fam.put(fam.mainId, 'buy', {'cart': !i.b('cart')}, id: i.id));
    return Line(goodName(i), pic: picOf(i, other: 'basket', size: under ? 26 : 30), under: under, struck: i.b('cart'), flag: flagOf(label(i)),
        sub: [if (under && pieces(i.s('qty')) == null) i.s('qty'), if (who.isNotEmpty) who, if (i.s('why').isNotEmpty) tr('for {0}', [i.s('why')]), if (!under && i.n('every') > 0) tr('comes back')].join(', '),
        lead: Tick(i.b('cart'), label(i), tick, size: under ? 26 : 30), tap: tick,
        end: under ? null : Row(mainAxisSize: MainAxisSize.min, children: [
          // What belongs to a shop is done by whoever goes there.
          if (who.isNotEmpty || fam.main.items[i.s('shop')]?.gone != false) WhoTap(whoOf(i), (w) => fam.step(() => fam.put(fam.mainId, 'buy', putWho(w, had: i), id: i.id))),
          // How many: always to be seen, and one tap away from everything else about it.
          Tooltip(message: tr('Change'), child: InkWell(
            borderRadius: BorderRadius.circular(12), onTap: () => editGood(context, i),
            child: Semantics(button: true, label: '${tr('Change')}, ${label(i)}, ${i.s('qty').isEmpty ? '1' : i.s('qty')}', child: ExcludeSemantics(child: ConstrainedBox(constraints: const BoxConstraints(minWidth: 44, minHeight: 48, maxWidth: 76), child: Center(widthFactor: 1, child: Container(
              constraints: const BoxConstraints(minWidth: 36), padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5), decoration: BoxDecoration(color: tint, borderRadius: BorderRadius.circular(11)),
              child: Text(i.s('qty').isEmpty ? '1' : i.s('qty'), maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, textScaler: capped(context, 1.2), style: TextStyle(fontWeight: FontWeight.w800, color: brand)),
            ))))),
          )),
        ]));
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
  final who = whoOf(i);
  var shop = i.s('shop'), every = i.s('rep') == 'month' ? 'month' : '${i.n('every')}';
  return sheet(context, label(i), (c, set) => [
        TextField(controller: title, decoration: InputDecoration(hintText: tr('What?')), onChanged: (_) => set(() {})),
        PictureLine(title.text, () => set(() {})),
        const SizedBox(height: 10),
        ...howMuch(keyOfItem(i), qty, set),
        const SizedBox(height: 10),
        TextField(controller: why, textCapitalization: TextCapitalization.sentences, decoration: InputDecoration(hintText: tr('What for? For example Sunday lunch'))),
        Head(tr('Where?')),
        Pick([('', tr('Any shop')), for (final s in fam.shops) (s.id, label(s))], (s) => s == (fam.main.items[shop]?.gone == false ? shop : ''), (s) => set(() => shop = s)),
        Head(tr('How often?')),
        Pick([for (final (d, n) in backs) (d, tr(n)), if (!backs.any((b) => b.$1 == every)) (every, tr('Every {0} days', [every]))], (d) => d == every, (d) => set(() => every = d)),
        ...whoDoes(who, set),
        const SizedBox(height: 12),
        Big.green(tr('Save'), () {
          if (title.text.trim().isNotEmpty) {
            fam.step(() {
              fam.put(fam.mainId, 'buy', {
                if (title.text.trim() != label(i)) ...named(title.text), 'qty': qty.text.trim(), 'every': every == 'month' ? 31 : int.parse(every),
                if (why.text.isNotEmpty || i.s('why').isNotEmpty) 'why': why.text.trim(), if (every == 'month' || i.s('rep').isNotEmpty) 'rep': every == 'month' ? 'month' : '',
                ...putWho(who, had: i),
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

/// The same question for everything that is to be done. Several people are possible.
List<Widget> whoDoes(List<String> who, StateSetter set) => fam.people.length < 2
    ? const []
    : [Head(tr('Who does it?')), Pick([('', tr('Not decided')), for (final p in fam.people) (p.id, p.s('name'))], (p) => p.isEmpty ? who.isEmpty : who.contains(p), (p) => set(() => p.isEmpty ? who.clear() : who.contains(p) ? who.remove(p) : who.add(p)))];

/// How much of it: − 1 +, a few amounts that suit it, or own words.
List<Widget> howMuch(String id, TextEditingController qty, StateSetter set) => [
      Row(children: [
        Stepper1(qty.text, tr(id), (n) => set(() => qty.text = stepped(qty.text, n) ?? qty.text), color: brand, back: card),
        const SizedBox(width: 10),
        Expanded(child: TextField(controller: qty, decoration: InputDecoration(hintText: tr('or: a big one')), onChanged: (_) => set(() {}))),
      ]),
      const SizedBox(height: 8),
      Pick([for (final a in amountsFor(id, pounds: fam.pounds)) (a, a)], (a) => a == (qty.text.trim().isEmpty ? '1' : qty.text.trim()), (a) => set(() => qty.text = a == '1' ? '' : a)),
    ];

/// Only the amount of something on the list.
Future<void> askMuch(BuildContext context, Item i) {
  final qty = TextEditingController(text: i.s('qty'));
  return sheet(context, label(i), (c, set) => [
        ...howMuch(keyOfItem(i), qty, set),
        const SizedBox(height: 12),
        Big.green(tr('Save'), () {
          fam.step(() => fam.put(fam.mainId, 'buy', {'qty': qty.text.trim()}, id: i.id));
          Navigator.pop(c);
        }),
      ]);
}

/// Goods as buttons. What is on the list shows − 1 + in its place.
class GoodsPick extends StatelessWidget {
  final List<String> all;
  final Map<String, Item> on;
  final void Function(String) add;
  const GoodsPick(this.all, this.on, this.add, {super.key});
  @override
  Widget build(BuildContext context) => Wrap(spacing: 8, runSpacing: 8, children: [
        for (final g in all)
          if (on[g] case final i? when !i.gone)
            Material(
              color: brand, borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(14, 2, 4, 2),
                child: Wrap(crossAxisAlignment: WrapCrossAlignment.center, children: [
                  Row(mainAxisSize: MainAxisSize.min, children: [
                    if (pic(tr(g), id: g, size: 28) case final p?) Padding(padding: const EdgeInsetsDirectional.only(end: 8), child: p),
                    Flexible(child: Padding(padding: const EdgeInsetsDirectional.only(end: 4, top: 10, bottom: 10), child: Text(tr(g), style: TextStyle(fontWeight: FontWeight.w800, color: onBrand)))),
                    if (flagOf(tr(g)) case final f?) Padding(padding: const EdgeInsetsDirectional.only(start: 3, end: 2), child: f),
                  ]),
                  Stepper1(i.s('qty'), tr(g), (n) {
                    final s = fam.stepGood(i, n);
                    if (i.gone) say(tr('Taken off the list: {0}', [tr(g)]), undo: s);
                  }, color: onBrand, back: Colors.transparent, more: () => askMuch(context, i)),
                ]),
              ),
            )
          else
            Pick([(g, tr(g))], (_) => false, add, pics: true),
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

  /// What was typed before the last comma; a tap on a suggestion ends the last thing only.
  String get first => text.text.substring(0, text.text.length - last.length);
  String get last => text.text.trimRight().endsWith(',') ? '' : splitMany(text.text).lastOrNull ?? '';

  void add(String typed) {
    final l = splitMany(typed);
    if (l.length > 1) {
      // "milk, eggs, 2 bread": all at once, and one "Undo" for all.
      var n = 0;
      final s = fam.step(() {
        for (final x in l) {
          final (y, whom) = fam.splitFor(x);
          final (t, q) = splitQuantity(y);
          if (!fam.addToShopping(t, shop: widget.shop, qty: q, why: whom).$2) n++;
        }
      });
      text.clear();
      setState(() {
        all = false;
        unknown = '';
        twice = null;
      });
      return say(n == 0 ? tr('All of it is on the list already.') : tr('Put on the list: {0}', [n]), undo: s);
    }
    if (l.isEmpty) return;
    typed = l.single;
    // "shoes for Mary": the list knows for whom.
    final (what, whom) = fam.splitFor(typed);
    final (t, q) = splitQuantity(what);
    late (Item, bool) r;
    fam.step(() => r = fam.addToShopping(t, shop: widget.shop, qty: q, why: whom));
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
    final now = clock(), q = splitQuantity(last).$1, found = findGoods(q), on = {for (final i in fam.toBuy(now, shop: widget.shop)) keyOfItem(i): i};
    final sold = widget.shop == null || fam.main.items[widget.shop] == null ? const <String>{} : sells(fam.main.items[widget.shop]!);
    // A butcher does not offer shampoo that was bought before.
    final before = q.isNotEmpty ? const <String>[] : [for (final g in fam.recent(now, n: 30)) if (sold.isEmpty || sold.contains(groupOf(keyOf(g)))) g].take(8).toList();
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      TextField(
        controller: text, focusNode: focus, textInputAction: TextInputAction.next, textCapitalization: TextCapitalization.sentences, onChanged: (_) => setState(() => all = false),
        // The keyboard stays open for the next thing.
        onEditingComplete: () {}, onSubmitted: add,
        decoration: InputDecoration(hintText: tr('milk, eggs, 2 bread'), prefixIcon: Icon(Icons.search, color: soft), suffixIcon: IconButton(icon: Icon(Icons.add_circle, color: brand, size: 32), tooltip: tr('Put on the list'), onPressed: () => add(text.text))),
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
      if (found.isNotEmpty) GoodsPick([...all ? found : found.take(8)], on, (g) => add('$first${splitQuantity(last).$2.isEmpty ? '' : '${splitQuantity(last).$2} '}${tr(g)}')),
      if (found.length > 8 && !all) SeeAll(found.length, () => setState(() => all = true)),
      if (before.isNotEmpty) ...[Text(tr('What you buy most'), style: small), const SizedBox(height: 6), Pick([for (final g in before) (g, g)], (_) => false, add, pics: true)],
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
  String? openGroup;

  @override
  Widget build(BuildContext context) {
    final s = fam.main.items[widget.shop], here = fam.toBuy(clock(), shop: s == null && !widget.any ? null : widget.shop), on = {for (final i in here) keyOfItem(i): i}, sold = s == null ? const <String>{} : sells(s);
    final hide = s == null ? fam.hidden : const <String>{}, groups = [for (final g in shelves) if (!hide.contains(g.$1) && (sold.isEmpty || sold.contains(g.$1))) g], any = s == null;
    // In a fast the food for it comes first.
    if (any && fam.christian && fam.church(clock()).fast.index > 1) groups.sort((a, b) => (a.$1 == 'Fasting food' ? 0 : 1) - (b.$1 == 'Fasting food' ? 0 : 1));
    // A shop with a few groups shows them at once.
    bool isOpen(String n) => openGroup == null ? groups.length <= 3 : openGroup == n;
    return NotificationListener<ScrollUpdateNotification>(onNotification: (_) {
      _look();
      return false;
    }, child: Page1(any ? tr('Add to the list') : label(s), bottom: Big.green(here.isEmpty ? tr('Done') : tr('Done, {0} on the list', [here.length]), () => Navigator.pop(context)), over: lost.isEmpty ? null : Padding(
      padding: const EdgeInsets.fromLTRB(18, 4, 18, 0),
      child: Material(
        color: brand, borderRadius: BorderRadius.circular(18), elevation: 5,
        child: InkWell(borderRadius: BorderRadius.circular(18), onTap: () => close(lost), child: Padding(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10), child: Row(children: [
          if (pic(lost) case final p?) Padding(padding: const EdgeInsetsDirectional.only(end: 10), child: p),
          Expanded(child: Text(tr(lost), style: TextStyle(color: onBrand, fontWeight: FontWeight.w800, fontSize: 17))),
          Icon(Icons.expand_less, color: onBrand, semanticLabel: tr('Close')),
        ]))),
      ),
    ), [
      QuickAdd(shop: any ? (widget.any ? '' : null) : s.id),
      if (any && fam.favs.isNotEmpty) ...[
        Head(tr('Favourite lists')),
        Rows([
          for (final f in fam.favs)
            Line(f.s('title'), lead: Icon(Icons.favorite_border, color: brand, size: 28), sub: f.l('goods').map((g) => FamilyFavs.nameOf(g)).join(', '),
                end: IconButton(icon: Icon(Icons.more_horiz, color: soft), tooltip: tr('Change'), onPressed: () => editFav(context, f: f)),
                tap: () => say(tr('{0} is on the list', [f.s('title')]), undo: fam.useFav(f, shop: widget.any ? '' : null))),
        ]),
      ],
      for (final (name, first, parts) in groups) _group(name, first, parts, on, isOpen(name)),
      if (any) ...[
        const SizedBox(height: 8),
        Rows([Line(tr('New favourite list'), sub: tr('For example: weekly shop, barbecue. Later one tap adds all of it.'), lead: Icon(Icons.favorite_border, color: brand, size: 28), end: Icon(Icons.add, color: brand), tap: () => editFav(context))]),
        if (hide.isNotEmpty) Text(tr('Hidden in Settings: {0}', [hide.map(tr).join(', ')]), style: small),
      ],
    ]));
  }

  /// A group: closed it is one line. Open it has a glowing frame, so that the eye finds it again.
  Widget _group(String name, List<String> first, List<(String, List<String>)> parts, Map<String, Item> on, bool open) {
    final all = {for (final (_, l) in parts) ...l}, few = all.length > first.length + 2 && !wide.contains(name);
    // Never through the search field: it is gone from memory while it is far above, and then the tap did nothing.
    void add(String g) => fam.step(() => fam.addToShopping(tr(g), shop: fam.main.items[widget.shop]?.id ?? (widget.any ? '' : null)));
    final line = Line(tr(name), pic: pic(name), sub: open ? '' : [for (final g in all) if (on[g] case final i?) pieces(i.s('qty')) == null ? '${tr(g)} ${i.s('qty')}' : goodName(i)].join(', '), end: Icon(open ? Icons.expand_less : Icons.expand_more, color: brand), tap: () => open ? close(name) : setState(() {
          openGroup = name;
          lost = '';
        }));
    if (!open) return Rows([line]);
    return Container(
      key: frames[name] ??= GlobalKey(), margin: const EdgeInsets.only(top: 6, bottom: 14), clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: tint, borderRadius: BorderRadius.circular(24), border: Border.all(color: brand, width: 3), boxShadow: [BoxShadow(color: brand.withValues(alpha: .35), blurRadius: 16, spreadRadius: 1)]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Material(color: card, child: line),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (few) ...[
              GoodsPick([...first, for (final g in all) if (on.containsKey(g) && !first.contains(g)) g], on, add),
              SeeAll(all.length, () => setState(() => wide.add(name))),
            ] else
              for (final (n, l) in parts) ...[if (parts.length > 1) Head(tr(n)), GoodsPick(l, on, add)],
          ]),
        ),
      ]),
    );
  }

  /// Groups of which everything is shown.
  final wide = <String>{}, frames = <String, GlobalKey>{};

  /// The open group whose name went out of sight.
  String lost = '';
  void _look() {
    var now = '';
    for (final e in frames.entries) {
      final b = e.value.currentContext?.findRenderObject();
      if (b is! RenderBox || !b.attached || !b.hasSize) continue;
      final top = b.localToGlobal(Offset.zero).dy, bar = MediaQuery.paddingOf(context).top + 68;
      if (top < bar - 50 && top + b.size.height > bar + 90) now = e.key;
    }
    if (now != lost && mounted) setState(() => lost = now);
  }

  void close(String name) {
    final c = frames[name]?.currentContext;
    if (lost == name && c != null) Scrollable.ensureVisible(c);
    setState(() {
      openGroup = '';
      lost = '';
    });
  }
}

/// A list to use again and again. A new one begins with what is on the shopping list now.
Future<void> editFav(BuildContext context, {Item? f}) {
  final name = TextEditingController(text: f?.s('title') ?? ''), more = TextEditingController();
  final l = f?.l('goods').toList() ?? [for (final i in fam.toBuy(clock())) FamilyFavs.line(i)];
  void add(StateSetter set) => set(() {
        for (final x in splitMany(more.text)) {
          final (t, q) = splitQuantity(x);
          final g = DayOfFamily.favOf(t, q);
          if (!l.contains(g)) l.add(g);
        }
        more.clear();
      });
  return sheet(context, f == null ? tr('New favourite list') : f.s('title'), foot: (c, set) => Big.green(tr('Save'), name.text.trim().isEmpty || l.isEmpty && more.text.trim().isEmpty ? null : () {
    add(set);
    fam.step(() => fam.put(fam.mainId, 'fav', {'title': name.text.trim(), 'goods': l}, id: f?.id));
    Navigator.pop(c);
  }), (c, set) {
    return [
      TextField(controller: name, textCapitalization: TextCapitalization.sentences, decoration: InputDecoration(hintText: tr('What is it called? For example: weekly shop')), onChanged: (_) => set(() {})),
      const SizedBox(height: 10),
      TextField(controller: more, textCapitalization: TextCapitalization.sentences, onEditingComplete: () {}, onSubmitted: (_) => add(set),
          decoration: InputDecoration(hintText: tr('milk, eggs, 2 bread'), suffixIcon: IconButton(icon: Icon(Icons.add_circle, color: brand, size: 32), tooltip: tr('Add'), onPressed: () => add(set)))),
      const SizedBox(height: 10),
      if (l.isNotEmpty)
        Rows([
          for (final g in l)
            if (DayOfFamily.favGood(g) case (final t, final q)) Line(t, pic: pic(t, other: 'basket'), flag: flagOf(t), sub: q, end: IconButton(icon: Icon(Icons.close, color: soft), tooltip: tr('Take out {0}', [t]), onPressed: () => set(() => l.remove(g)))),
        ]),
      if (f != null)
        Big.plain(tr('Delete'), () {
          final s = fam.step(() => fam.put(fam.mainId, 'fav', {'x': true}, id: f.id));
          Navigator.pop(c);
          say(tr('Deleted'), undo: s);
        }),
    ];
  });
}

/// How the things of a favourite list are shown.
abstract final class FamilyFavs {
  static String nameOf(String g) => switch (DayOfFamily.favGood(g)) { (final t, '') => t, (final t, final q) => '$t ($q)' };
  static String line(Item i) => DayOfFamily.favOf(label(i), i.s('qty'));
}
