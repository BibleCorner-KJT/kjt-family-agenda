// Names of ready-made things: the same thing is known by every spelling, in every language.
import 'data.dart';
import 'lists.dart';
import 'words.dart';

/// Small letters, no signs, and no ending of the plural.
String bare(String s) => [
      for (final w in s.toLowerCase().split(RegExp(r'[\s,.;:!?()/"]+')))
        if (w.isNotEmpty) w.length > 4 && w.endsWith('oes') ? w.substring(0, w.length - 2) : w.length > 3 && w.endsWith('s') && !w.endsWith('ss') ? w.substring(0, w.length - 1) : w,
    ].join(' ');

String _for = '';
Map<String, String> _ids = const {}, _own = const {};

/// Everything that can be tapped, in the order of the lists. English is the number that never changes.
final everything = <String>{
  for (final (_, l) in goods) ...l,
  ...shopKinds, for (final (_, _, l) in placeGroups) ...l, ...morning, ...evening, ...chores, ...bag, ...homeNeeds, ...places, ...churchPlaces, ...deeds, ...churchDeeds, ...olderNames,
};

void _ready() {
  if (_for == lang) return;
  _for = lang;
  // The language of the person comes last and wins: chips in Canada and in France are not fries.
  _own = {for (final n in everything) bare(n): n, for (final n in everything) bare(tr(n)): n};
  _ids = {for (final e in alsoCalled.entries) for (final a in e.value) bare(a): e.key, ..._own};
}

/// The ready-made thing with exactly this name, or null.
String? presetOf(String t) {
  _ready();
  final p = _own[bare(t)];
  return p != null && (p.toLowerCase() == t.trim().toLowerCase() || tr(p).toLowerCase() == t.trim().toLowerCase()) ? p : null;
}

/// Two names with the same key are the same thing: eggplant and aubergines.
String keyOf(String t) {
  _ready();
  return _ids[bare(t)] ?? bare(t);
}

String keyOfItem(Item i) => i.s('g').isNotEmpty ? nowCalled[i.s('g')] ?? i.s('g') : keyOf(i.s('title'));

/// What is written for a name: the words of the person, and the number of a ready-made thing.
Map<String, Object?> named(String t) => {'title': t.trim(), 'g': presetOf(t) ?? ''};

/// What kinds of place this is. Shops of earlier versions had none: then the name tells it.
List<String> kindsOf(Item p) => p.l('cats').isNotEmpty ? p.l('cats') : [for (final k in shopKinds) if (keyOfItem(p) == k || bare(p.s('title')).contains(bare(k))) k].take(1).toList().orGroceries;
bool isShop(Item p) => kindsOf(p).any(shopSells.containsKey);

/// The groups of goods of a shop; empty when it could have anything.
Set<String> sells(Item p) => {for (final k in kindsOf(p)) ...?shopSells[k]};

extension on List<String> {
  List<String> get orGroceries => isEmpty ? const ['Groceries'] : this;
}

/// The category of a place in words.
String kindText(Item p) => [
      for (final k in kindsOf(p))
        k.startsWith('own:') ? k.substring(4) : tr(placeGroups.where((g) => g.$1 == k).firstOrNull?.$2 ?? shopKindName(k)),
    ].join(', ');

/// The name to show. Ready-made things change with the language, own words never.
String label(Item i) => i.s('g').isEmpty ? i.s('title') : tr(nowCalled[i.s('g')] ?? i.s('g'));

/// "2 × Milk": the number stands in front, where it is seen first.
String goodName(Item i) => switch (pieces(i.s('qty'))) { final n? when n > 1 => '$n × ${label(i)}', _ => label(i) };

final _groceries = {for (final (_, l) in goods) ...l}.toList();

/// Groceries for these letters, the best first.
List<String> findGoods(String q) => _find(q, _groceries);

/// Places, sports and appointments for these letters.
List<String> findPlaces(String q, {bool church = true}) => _find(q, {...places, if (church) ...churchPlaces, for (final (k, _, l) in placeGroups) if (church || k != 'church') ...l}.toList());

/// "milk, eggs, 2 bread" are three things. A comma inside a number stays: 1,5 kg.
List<String> splitMany(String t) => [for (final p in t.split(RegExp(r'[\n;،]|,(?!\d)|(?<!\d),'))) if (p.trim().isNotEmpty) p.trim()];

List<String> _find(String q, List<String> all) {
  q = q.trim().toLowerCase();
  if (q.isEmpty) return const [];
  int? rank(String n) {
    final t = n.toLowerCase();
    return t == q || bare(t) == bare(q) ? 0 : t.startsWith(q) ? 1 : t.split(' ').any((w) => w.startsWith(q)) ? 2 : t.contains(q) ? 3 : null;
  }

  final l = <(int, int, String)>[];
  for (final (i, g) in all.indexed) {
    final r = [rank(tr(g)), for (final a in [if (tr(g) != g) g, ...?alsoCalled[g]]) if (rank(a) case final r?) r + 1].whereType<int>();
    if (r.isNotEmpty) l.add((r.reduce((a, b) => a < b ? a : b), i, g));
  }
  l.sort((a, b) => a.$1 != b.$1 ? a.$1 - b.$1 : a.$2 - b.$2);
  return [for (final (_, _, g) in l) g];
}

final _much = RegExp(r'^(\d+(?:[.,]\d+)?\s*(?:kg|g|l|ml|litres?|liters?|bags?|packs?|bottles?|cartons?|tins?|cans?|boxes|box|jars?|lbs?|oz|x)?)\s+(?:of\s+)?(\D.*)$', caseSensitive: false);

/// How many more or fewer: 1, 2, 3; in steps of 250 g; 1 kg, 2 kg. Null takes it off the list. Words stay as they are.
String? stepped(String qty, int by) {
  final m = RegExp(r'^(\d+(?:[.,]\d+)?)\s*(.*)$').firstMatch(qty.trim());
  if (m == null) return qty.trim().isEmpty ? (by > 0 ? '2' : null) : (by > 0 ? qty : null);
  final n = double.parse(m[1]!.replaceAll(',', '.')), unit = m[2]!, u = unit.toLowerCase(), step = u == 'g' || u == 'ml' ? 250 : 1, to = (by > 0 && n < step && step == 1 ? 0 : n) + by * step;
  if (to <= 0) return null;
  final t = to == to.roundToDouble() ? '${to.round()}' : '$to';
  return unit.isEmpty ? (t == '1' ? '' : t) : '$t $unit';
}

/// Only a number of pieces; empty is one piece. Null for weights and words.
int? pieces(String qty) => qty.trim().isEmpty ? 1 : int.tryParse(qty.trim());

/// Amounts that suit this thing.
List<String> amountsFor(String id, {bool pounds = false}) {
  const byWeight = {'Vegetables', 'Fruit', 'Cheese', 'Chicken and poultry', 'Meat', 'Ham and cold cuts', 'Fish and seafood', 'Nuts and dried fruit'};
  const byLitre = {'Milk', 'Laban', 'Kefir', 'Oil', 'Olive oil', 'Water', 'Sparkling water', 'Juice', 'Plant milk', 'Oat milk', 'Soy milk', 'Almond milk'};
  final g = goods.where((g) => g.$2.contains(id)).firstOrNull?.$1;
  return byLitre.contains(id) ? const ['1 L', '2 L', '4 L'] : byWeight.contains(g) ? (pounds ? const ['1 lb', '2 lb', '3 lb', '5 lb'] : const ['250 g', '500 g', '1 kg', '2 kg']) : const ['1', '2', '3', '6', '12'];
}

/// "2 L milk" is milk, 2 L. Only when the rest is surely a grocery; everything else stays as it was typed.
(String, String) splitQuantity(String t) {
  t = t.trim();
  final m = _much.firstMatch(t);
  if (m == null) return (t, '');
  _ready();
  final rest = m[2]!.trim();
  if (!_ids.containsKey(bare(rest))) return (t, '');
  return (rest[0].toUpperCase() + rest.substring(1), m[1]!.trim());
}
