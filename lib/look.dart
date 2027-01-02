// The look: warm, calm, big. No pink.
import 'package:flutter/material.dart';

import 'data.dart';
import 'day.dart';
import 'device.dart';
import 'family.dart';
import 'lists.dart' show flags, nowCalled;
import 'names.dart';
import 'pics.dart';
import 'themes.dart';
import 'words.dart';

export 'data.dart' show clock;
export 'names.dart' show label;

late Family fam;
final nav = GlobalKey<NavigatorState>();
final bar = GlobalKey<ScaffoldMessengerState>();

/// The colours in use now: the theme of this device, light or dark.
Palette colours = looks.first.light;

Color get ground => colours.ground;
Color get card => colours.card;
Color get ink => colours.ink;
Color get soft => colours.soft;
Color get thin => colours.line;
Color get tint => colours.tint;
Color get brand => colours.brand;
Color get onBrand => colours.onBrand;
Color get deep => colours.head;
Color get gold => colours.gold;
Color get good => colours.good;
Color get warn => colours.warn;
Color get note => colours.note;

/// Letters on gold and on the light colours of the family.
const onGold = Color(0xFF1C1420);

const kidColors = [Color(0xFFF4C95D), Color(0xFFBBD7EA), Color(0xFFCFE0B6), Color(0xFFF2B98A), Color(0xFFA9DAD0), Color(0xFFCFC6EC), Color(0xFFE2D3B0), Color(0xFFC3CCD4)];

const _fonts = ['NotoSans', 'NotoArabic'];

ThemeData theme() {
  final t = ThemeData(
    useMaterial3: true, brightness: colours.light,
    colorScheme: ColorScheme.fromSeed(seedColor: brand, brightness: colours.light).copyWith(
      primary: brand, onPrimary: onBrand, primaryContainer: tint, onPrimaryContainer: ink, secondaryContainer: tint, onSecondaryContainer: ink, tertiaryContainer: note, onTertiaryContainer: ink,
      surface: ground, onSurface: ink, onSurfaceVariant: soft, error: warn, outline: soft, outlineVariant: thin, surfaceTint: Colors.transparent,
      surfaceContainerLowest: card, surfaceContainerLow: card, surfaceContainer: card, surfaceContainerHigh: card, surfaceContainerHighest: tint),
    scaffoldBackgroundColor: ground, iconTheme: IconThemeData(color: ink),
    fontFamily: 'Nunito',
    fontFamilyFallback: _fonts,
  );
  TextStyle s(double z, FontWeight w) => TextStyle(fontFamily: 'Nunito', fontFamilyFallback: _fonts, fontSize: z, fontWeight: w, color: ink, height: 1.3);
  return t.copyWith(
    textTheme: t.textTheme.copyWith(bodyLarge: s(17, FontWeight.w600), bodyMedium: s(16, FontWeight.w600), bodySmall: s(14, FontWeight.w600), titleMedium: s(17, FontWeight.w800), titleLarge: s(21, FontWeight.w800), headlineMedium: s(29, FontWeight.w800), labelLarge: s(17, FontWeight.w800)),
    inputDecorationTheme: InputDecorationTheme(
      filled: true, fillColor: card, contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      hintStyle: s(17, FontWeight.w600).copyWith(color: soft),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide(color: brand, width: 2)),
    ),
    bottomSheetTheme: BottomSheetThemeData(backgroundColor: ground, surfaceTintColor: Colors.transparent, constraints: const BoxConstraints(maxWidth: 640), shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28)))),
    snackBarTheme: SnackBarThemeData(backgroundColor: deep, actionTextColor: gold, contentTextStyle: s(16, FontWeight.w700).copyWith(color: Colors.white), behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
  );
}

TextStyle get small => TextStyle(fontSize: 14.5, color: soft, height: 1.3);

/// A short message. [undo] takes back exactly this action; [act] is another button.
void say(String s, {Act? undo, (String, VoidCallback)? act}) {
  bar.currentState
    ?..clearSnackBars()
    ..showSnackBar(SnackBar(
        content: Text(s), duration: const Duration(seconds: 5), persist: false,
        action: act != null ? SnackBarAction(label: act.$1, onPressed: act.$2) : undo != null && !undo.isEmpty ? SnackBarAction(label: tr('Undo'), onPressed: () => fam.undo(undo)) : null));
}

/// Something that nobody here did. It waits until a message with "Undo" is gone.
void tell(String s) => bar.currentState?.showSnackBar(SnackBar(content: Text(s), duration: const Duration(seconds: 6), persist: false, showCloseIcon: true));

/// The picture that belongs to a name: a ready-made thing, or something typed that holds such a word ("2 brown breads").
String? pictureOf(String title, {String id = ''}) {
  if (fam.parent) {
    // One that the family chose for a thing of its own.
    final own = fam.main.items['pic:${id.isNotEmpty ? id : _keys.putIfAbsent(title, () => keyOf(title))}'];
    if (own != null && !own.gone && own.s('p').isNotEmpty) return own.s('p');
  }
  if (_picsFor != lang) {
    _picsFor = lang;
    _found.clear();
    _keys.clear();
    _pics = {for (final e in pictures.entries) if (e.key != 'Other') ...{bare(e.key): e.value, bare(tr(e.key)): e.value}};
  }
  return _found.putIfAbsent('$id\t$title', () {
    final k = id.isNotEmpty ? id : keyOf(title);
    if (pictures[k] case final p?) return p;
    if (groupOf(k) case final g?) return pictures[g];
    final t = bare(title);
    if (_pics[t] case final p?) return p;
    String best = '';
    for (final k in _pics.keys) {
      if (k.length > best.length && ' $t '.contains(' $k ')) best = k;
    }
    return _pics[best];
  });
}

String _picsFor = '';
Map<String, String> _pics = {};
final _found = <String, String?>{}, _keys = <String, String>{};

void choosePicture(String title, String picture) => fam.step(() => fam.put(fam.mainId, 'pic', {'p': picture}, id: 'pic:${keyOf(title)}'));

/// All pictures once, each with the name it is best known by.
final allPictures = {for (final e in pictures.entries.toList().reversed) e.value: e.key};

/// Pictures that could fit: names that begin alike, or that differ by a letter or two; then a few that fit many things.
List<String> likelyPictures(String title, {int n = 7}) {
  final words = bare(title).split(' ').where((w) => w.length > 2).toList(), l = <(int, String)>[];
  for (final e in pictures.entries) {
    var best = 999;
    for (final a in {...bare(tr(e.key)).split(' '), ...bare(e.key).split(' ')}) {
      for (final w in words) {
        if (a.length < 3) continue;
        // The longer the part that is the same, the better.
        final d = (a == w ? 0 : a.length > 3 && w.length > 3 && (a.startsWith(w) || w.startsWith(a) || w.endsWith(a)) ? 1 : (a.length - w.length).abs() < 2 && w.length > 4 ? 1 + _apart(a, w) : 99) * 10 - (a.length < w.length ? a.length : w.length);
        if (d < best) best = d;
      }
    }
    if (best < 32) l.add((best, e.value));
  }
  l.sort((a, b) => a.$1 - b.$1);
  return {for (final (_, p) in l) p, 'basket', 'jar', 'package', 'shopping-bags', 'bowl-with-spoon', 'wrapped-gift', 'toolbox'}.take(n).toList();
}

int _apart(String a, String b) {
  var row = [for (var i = 0; i <= b.length; i++) i];
  for (var i = 1; i <= a.length; i++) {
    final next = [i];
    for (var j = 1; j <= b.length; j++) {
      final c = row[j - 1] + (a[i - 1] == b[j - 1] ? 0 : 1);
      next.add([c, row[j] + 1, next[j - 1] + 1].reduce((x, y) => x < y ? x : y));
    }
    row = next;
  }
  return row.last;
}

/// A few pictures to tap for something the app does not know; the last button shows all of them.
class PicturesFor extends StatelessWidget {
  final String title;
  final VoidCallback? done;
  const PicturesFor(this.title, {super.key, this.done});
  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(12), width: double.infinity,
        decoration: BoxDecoration(color: tint, borderRadius: BorderRadius.circular(20)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text(tr('Which picture fits {0}?', [title]), style: const TextStyle(fontWeight: FontWeight.w800))),
            if (done != null) IconButton(icon: Icon(Icons.close, color: soft), tooltip: tr('None'), onPressed: done),
          ]),
          const SizedBox(height: 8),
          Wrap(spacing: 6, runSpacing: 6, children: [
            for (final p in likelyPictures(title)) PicButton(p, () {
              choosePicture(title, p);
              done?.call();
            }),
            Material(color: card, borderRadius: BorderRadius.circular(14), child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () async {
                if (await Navigator.push<bool>(context, MaterialPageRoute(builder: (_) => AllPictures(title))) == true) done?.call();
              },
              child: Padding(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15), child: Text(tr('See all'), style: TextStyle(color: brand, fontWeight: FontWeight.w800))),
            )),
          ]),
        ]),
      );
}

class PicButton extends StatelessWidget {
  final String picture;
  final VoidCallback tap;
  final bool on;
  const PicButton(this.picture, this.tap, {super.key, this.on = false});
  @override
  Widget build(BuildContext context) => Semantics(
        button: true, selected: on, label: tr(allPictures[picture] ?? picture),
        child: Material(
          color: card, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: on ? BorderSide(color: brand, width: 3) : BorderSide.none),
          child: InkWell(borderRadius: BorderRadius.circular(14), onTap: tap, child: Padding(padding: const EdgeInsets.all(8), child: Image.asset('assets/pics/$picture.png', width: 36, height: 36, filterQuality: FilterQuality.medium))),
        ),
      );
}

/// Every picture of the app, with a search.
class AllPictures extends StatefulWidget {
  final String title;
  const AllPictures(this.title, {super.key});
  @override
  State<AllPictures> createState() => _AllPicturesState();
}

class _AllPicturesState extends State<AllPictures> {
  String q = '';
  @override
  Widget build(BuildContext context) {
    final now = pictureOf(widget.title), k = bare(q), l = q.trim().isEmpty ? allPictures.keys.toList() : {for (final e in pictures.entries) if (bare(tr(e.key)).contains(k) || bare(e.key).contains(k)) e.value}.toList();
    return Page1(tr('Choose a picture'), sub: widget.title, [
      TextField(decoration: InputDecoration(hintText: tr('Search'), prefixIcon: Icon(Icons.search, color: soft)), onChanged: (t) => setState(() => q = t)),
      const SizedBox(height: 12),
      if (l.isEmpty) Empty(tr('Nothing found.')),
      Wrap(spacing: 6, runSpacing: 6, children: [for (final p in l) PicButton(p, on: p == now, () {
        choosePicture(widget.title, p);
        Navigator.pop(context, true);
      })]),
    ]);
  }
}

/// In a sheet where something is changed: its picture, and another one with a tap.
class PictureLine extends StatelessWidget {
  final String title;
  final VoidCallback again;
  const PictureLine(this.title, this.again, {super.key});
  @override
  Widget build(BuildContext context) => title.trim().isEmpty || !fam.parent
      ? const SizedBox()
      : Padding(padding: const EdgeInsets.only(top: 10), child: Rows([
          Line(tr('Picture'), lead: pic(title) ?? Icon(Icons.image_outlined, color: brand, size: 30), right: pictureOf(title) == null ? tr('Choose') : tr('Change'), rightColor: brand, tap: () async {
            await Navigator.push<bool>(context, MaterialPageRoute(builder: (_) => AllPictures(title.trim())));
            again();
          }),
        ]));
}

/// The small picture beside a name. Without one for this name, the other one or nothing.
Widget? pic(String title, {String? other, double size = 30, String id = ''}) {
  final p = pictureOf(title, id: id) ?? other;
  return p == null ? null : ExcludeSemantics(child: Image.asset('assets/pics/$p.png', width: size, height: size, filterQuality: FilterQuality.medium));
}

Widget? picOf(Item i, {String? other, double size = 30}) => pic(label(i), id: i.s('g').isEmpty ? '' : nowCalled[i.s('g')] ?? i.s('g'), other: other, size: size);

/// The small flag of a food that clearly belongs to one country; null for all others.
Widget? flagOf(String title) {
  final c = flags[keyOf(title)];
  return c == null ? null : ExcludeSemantics(child: ClipRRect(borderRadius: BorderRadius.circular(3), child: DecoratedBox(position: DecorationPosition.foreground, decoration: BoxDecoration(border: Border.all(color: const Color(0x33000000), width: .8), borderRadius: BorderRadius.circular(3)), child: Image.asset('assets/flags/$c.png', width: 20, height: 15, filterQuality: FilterQuality.medium))));
}

/// A screen that shows things of the family: it is drawn again whenever something changes, here or on another phone.
abstract class Screen extends StatelessWidget {
  const Screen({super.key});
  Widget view(BuildContext context);
  @override
  Widget build(BuildContext context) => ListenableBuilder(listenable: fam, builder: (c, _) => view(c));
}

/// The same for screens that remember something themselves.
mixin Live<T extends StatefulWidget> on State<T> {
  void _again() {
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    fam.addListener(_again);
  }

  @override
  void dispose() {
    fam.removeListener(_again);
    super.dispose();
  }
}

/// Titles are big already; with very big letters their words must not break.
TextScaler capped(BuildContext c, double most) => TextScaler.linear((MediaQuery.textScalerOf(c).scale(16) / 16).clamp(.9, most));

/// A line on top of every page when something could not be saved; set by the app.
Widget Function()? warning;

/// Right under the bar of every page: that a new version is ready; set by the app.
Widget Function()? onTop;

/// What the settings wheel opens; set by the app.
void Function(BuildContext)? openSettings;

/// A page with the bar of all KJT apps: purple, the title, small white buttons, and the settings wheel always last.
/// The content never gets wider than is comfortable.
class Page1 extends StatelessWidget {
  final String title, sub;
  final List<Widget> actions, children;
  final Widget? bottom;
  final Color? color;

  /// Stays on top while the page is moved.
  final Widget? over;

  /// The round button for something new.
  final (String, VoidCallback)? add;

  /// Without the wheel: in the settings themselves, and where nothing may be skipped.
  final bool wheel;
  const Page1(this.title, this.children, {super.key, this.sub = '', this.actions = const [], this.bottom, this.color, this.over, this.add, this.wheel = true});

  @override
  Widget build(BuildContext context) {
    final back = !(ModalRoute.of(context)?.isFirst ?? true), t = Theme.of(context).textTheme;
    Widget mid(Widget w) => Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 680), child: w));
    return Scaffold(
      backgroundColor: color ?? ground,
      body: Column(children: [
        Material(
          color: deep,
          child: SafeArea(
            bottom: false,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 60),
              child: Padding(
                padding: EdgeInsetsDirectional.fromSTEB(back ? 4 : 18, 4, 6, 4),
                child: Row(children: [
                  if (back) BarIcon(Icons.arrow_back, tr('Back'), () => Navigator.pop(context)),
                  Expanded(child: Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, textScaler: capped(context, 1.15), style: t.titleLarge!.copyWith(fontSize: 22, color: Colors.white, height: 1.15))),
                  ...actions,
                  if (wheel && fam.ready && fam.parent && !fam.lent) BarIcon(Icons.settings_outlined, tr('Settings'), () => openSettings?.call(context)),
                ]),
              ),
            ),
          ),
        ),
        if (onTop != null) onTop!(),
        Expanded(
          child: Stack(children: [
            SafeArea(
              top: false, bottom: bottom == null,
              child: ListView(padding: EdgeInsets.fromLTRB(18, 12, 18, add == null ? 24 : 96), children: [
                if (warning != null) mid(warning!()),
                if (sub.isNotEmpty) mid(SizedBox(width: double.infinity, child: Padding(padding: const EdgeInsets.only(bottom: 10), child: Text(sub, style: TextStyle(color: soft))))),
                for (final c in children) mid(SizedBox(width: double.infinity, child: c)),
              ]),
            ),
            if (over != null) PositionedDirectional(start: 0, end: 0, top: 0, child: mid(over!)),
            if (add case final a?)
              PositionedDirectional(
                end: 16, bottom: 14,
                child: Tooltip(
                  message: a.$1,
                  child: Material(
                    color: brand, borderRadius: BorderRadius.circular(20), elevation: 4,
                    child: InkWell(borderRadius: BorderRadius.circular(20), onTap: a.$2, child: Semantics(button: true, label: a.$1, child: SizedBox(width: 62, height: 62, child: Icon(Icons.add, size: 32, color: onBrand)))),
                  ),
                ),
              ),
          ]),
        ),
        if (bottom != null) SafeArea(top: false, child: mid(Padding(padding: const EdgeInsets.fromLTRB(18, 4, 18, 14), child: bottom))),
      ]),
    );
  }
}

/// A white button in the bar.
class BarIcon extends StatelessWidget {
  final IconData icon;
  final String name;
  final VoidCallback? tap;
  const BarIcon(this.icon, this.name, this.tap, {super.key});
  @override
  Widget build(BuildContext context) => Tooltip(
        message: name,
        child: InkWell(
          customBorder: const CircleBorder(), onTap: tap,
          child: Semantics(button: true, label: name, child: SizedBox(width: 48, height: 48, child: Icon(icon, size: 26, color: Colors.white))),
        ),
      );
}

class IconSquare extends StatelessWidget {
  final IconData icon;
  final String name;
  final VoidCallback? tap;
  const IconSquare(this.icon, this.name, this.tap, {super.key});
  @override
  Widget build(BuildContext context) => Tooltip(
        message: name,
        child: Material(
          color: card, borderRadius: BorderRadius.circular(18),
          child: InkWell(
            borderRadius: BorderRadius.circular(18), onTap: tap,
            child: Semantics(button: true, label: name, child: SizedBox(width: 52, height: 52, child: Icon(icon, size: 26, color: brand))),
          ),
        ),
      );
}

class Head extends StatelessWidget {
  final String text;
  final String? more;
  final VoidCallback? tap;
  final Widget? pic;
  const Head(this.text, {super.key, this.more, this.tap, this.pic});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 10, bottom: 6),
        child: Row(children: [
          if (pic != null) Padding(padding: const EdgeInsetsDirectional.only(end: 8), child: pic),
          Expanded(child: Text(text, style: Theme.of(context).textTheme.titleMedium)),
          if (more != null)
            InkWell(
              onTap: tap, borderRadius: BorderRadius.circular(12),
              child: Semantics(container: true, button: true, child: Padding(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9), child: Text(more!, style: TextStyle(color: brand, fontWeight: FontWeight.w800)))),
            ),
        ]),
      );
}

/// White card with lines between the rows.
class Rows extends StatelessWidget {
  final List<Widget> rows;
  const Rows(this.rows, {super.key});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Material(
          color: card, borderRadius: BorderRadius.circular(20), clipBehavior: Clip.antiAlias,
          child: Column(children: [
            for (var i = 0; i < rows.length; i++) ...[if (i > 0) Divider(height: 1, thickness: 1, color: thin), rows[i]],
          ]),
        ),
      );
}

Widget _flagged(Widget? flag, Widget text) => flag == null ? text : Row(mainAxisSize: MainAxisSize.min, children: [Flexible(child: text), const SizedBox(width: 7), flag]);

class Line extends StatelessWidget {
  final Widget? lead, end, pic, flag;
  final String text, sub, right;
  final Color? rightColor;
  final bool struck;

  /// Belongs to the line above it.
  final bool under;
  final VoidCallback? tap;
  const Line(this.text, {super.key, this.under = false, this.flag, this.lead, this.end, this.pic, this.sub = '', this.right = '', this.rightColor, this.struck = false, this.tap});
  @override
  Widget build(BuildContext context) => InkWell(
        onTap: tap,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: under ? 48 : 56),
          child: Padding(
            padding: EdgeInsetsDirectional.fromSTEB(under ? 34 : 14, under ? 0 : 6, 14, under ? 0 : 6),
            child: Row(children: [
              if (lead != null) Padding(padding: const EdgeInsetsDirectional.only(end: 12), child: lead),
              // With very big letters the words need the room.
              if (pic != null && (lead == null || MediaQuery.textScalerOf(context).scale(10) < (MediaQuery.sizeOf(context).width < 360 ? 12.5 : 16))) Padding(padding: const EdgeInsetsDirectional.only(end: 12), child: pic),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                _flagged(flag, Text(text, style: TextStyle(fontSize: 17, color: struck ? soft : ink, decoration: struck ? TextDecoration.lineThrough : null))),
                if (sub.isNotEmpty) Text(sub, style: small),
              ])),
              if (right.isNotEmpty) Flexible(flex: 0, child: Padding(padding: const EdgeInsetsDirectional.only(start: 10), child: Text(right, style: TextStyle(fontWeight: FontWeight.w800, color: rightColor ?? ink)))),
              if (end != null) Padding(padding: const EdgeInsetsDirectional.only(start: 8), child: end),
            ]),
          ),
        ),
      );
}

/// While this is open, the phone shows nothing of the app in the list of open apps and allows no picture of the screen.
class Secret extends StatefulWidget {
  final Widget child;
  const Secret(this.child, {super.key});
  @override
  State<Secret> createState() => _SecretState();
}

class _SecretState extends State<Secret> {
  @override
  void initState() {
    super.initState();
    Device.secret(true);
  }

  @override
  void dispose() {
    Device.secret(false);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class Tick extends StatelessWidget {
  final bool on, round;
  final String name;
  final VoidCallback tap;
  final double size;
  const Tick(this.on, this.name, this.tap, {super.key, this.round = false, this.size = 30});
  @override
  Widget build(BuildContext context) => Semantics(
        checked: on, label: name,
        child: InkWell(
          onTap: tap, borderRadius: BorderRadius.circular(size),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: AnimatedContainer(
              duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 160),
              width: size, height: size,
              decoration: BoxDecoration(color: on ? brand : card, borderRadius: BorderRadius.circular(round ? size : 10), border: Border.all(color: on ? brand : soft, width: 2.5)),
              child: on ? Icon(Icons.check_rounded, size: size * .72, color: onBrand) : null,
            ),
          ),
        ),
      );
}

/// How many faces there are, and where each part begins.
const faces = 48, faceParts = [(1, 'Dads'), (11, 'Mothers'), (21, 'Boys'), (29, 'Girls'), (37, 'Grandparents'), (41, 'Just for fun')];

/// The face that somebody chose. That of a child lies in its own box, so that the child can choose it.
int faceOf(Item p) {
  final b = p.kind == 'profile' ? fam.boxes.values.where((b) => identical(b.items['profile'], p)).firstOrNull : p.b('child') ? fam.boxOf(p) : null;
  final n = b != null ? b.items['face']?.n('n') ?? 0 : p.n('face');
  return n > faces || n < 0 ? 0 : n;
}

/// All faces to choose from. What another one of the family has already is pale. Null when nothing was chosen.
Future<int?> chooseFace(BuildContext context, int now, {Item? of}) {
  final taken = {for (final p in fam.parent && !fam.lent ? fam.people : const <Item>[]) if (p.id != of?.id && faceOf(p) > 0) faceOf(p)};
  return sheet<int>(context, tr('Choose a face'), (c, _) => [
        for (final (i, (from, name)) in faceParts.indexed) ...[
          Head(tr(name)),
          Wrap(spacing: 10, runSpacing: 10, children: [
            for (var n = from; n < (i + 1 < faceParts.length ? faceParts[i + 1].$1 : faces + 1); n++)
              Semantics(
                button: true, selected: n == now, enabled: !taken.contains(n), label: '${tr(name)} ${n - from + 1}',
                child: InkWell(
                  customBorder: const CircleBorder(), onTap: taken.contains(n) ? null : () => Navigator.pop(c, n),
                  child: Opacity(
                    opacity: taken.contains(n) ? .25 : 1,
                    child: Container(width: 66, height: 66, padding: const EdgeInsets.all(3), decoration: BoxDecoration(shape: BoxShape.circle, color: n == now ? brand : card), child: Image.asset('assets/faces/$n.png', filterQuality: FilterQuality.medium)),
                  ),
                ),
              ),
          ]),
        ],
        const SizedBox(height: 10),
        Big.plain(tr('Only the letter'), () => Navigator.pop(c, 0)),
      ]);
}

/// Two or three circles, one over the other.
class Dots extends StatelessWidget {
  final List<Item> l;
  const Dots(this.l, {super.key});
  @override
  Widget build(BuildContext context) => l.length == 1
      ? Dot.of(l.first, size: 32)
      : l.length > 2 ? Dot('${l.length}', tint, size: 32)
      : SizedBox(width: 42, height: 34, child: Stack(children: [PositionedDirectional(start: 0, top: 0, child: Dot.of(l[0], size: 26)), PositionedDirectional(end: 0, bottom: 0, child: Dot.of(l[1], size: 26))]));
}

class Dot extends StatelessWidget {
  final String text;
  final Color color;
  final double size;

  /// The number of a face; 0 shows the letter.
  final int face;
  const Dot(this.text, this.color, {super.key, this.size = 36, this.face = 0});
  factory Dot.of(Item? p, {double size = 36}) => p == null
      ? Dot(tr('All'), tint, size: size)
      : Dot(p.s('name').isEmpty ? '?' : p.s('name').characters.first.toUpperCase(), kidColors[p.n('color') % kidColors.length], size: size, face: faceOf(p));
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: Container(
          width: size, height: size, alignment: Alignment.center, padding: EdgeInsets.all(face > 0 ? size * .065 : 5),
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          // The ring keeps the colour of the person.
          child: face > 0 ? Image.asset('assets/faces/$face.png', filterQuality: FilterQuality.medium) : FittedBox(child: Text(text, style: TextStyle(fontWeight: FontWeight.w800, fontSize: size * .45, height: 1.1, color: color.computeLuminance() > .35 ? onGold : Colors.white))),
        ),
      );
}

class Big extends StatelessWidget {
  final String text;
  final VoidCallback? tap;
  final int kind;
  final IconData? icon;
  final double height;

  /// How much bigger the letters may get: less where two buttons share a line.
  final double most;
  const Big(this.text, this.tap, {super.key, this.icon, this.height = 58, this.most = 1.4}) : kind = 0;
  const Big.green(this.text, this.tap, {super.key, this.icon, this.height = 58, this.most = 1.4}) : kind = 1;
  const Big.plain(this.text, this.tap, {super.key, this.icon, this.height = 58, this.most = 1.4}) : kind = 2;
  Color get color => [gold, brand, card][kind];
  Color get ink2 => [onGold, onBrand, ink][kind];
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Opacity(
          opacity: tap == null ? .5 : 1,
          child: Material(
            color: color, borderRadius: BorderRadius.circular(20),
            child: InkWell(
              onTap: tap, borderRadius: BorderRadius.circular(20),
              child: Semantics(
                button: true,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: height),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      if (icon != null) Padding(padding: const EdgeInsetsDirectional.only(end: 10), child: Icon(icon, color: ink2)),
                      Flexible(child: Text(text, textScaler: capped(context, most), textAlign: TextAlign.center, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: ink2, height: 1.2))),
                    ]),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}

/// Buttons to choose one or several of a few.
class Pick<T> extends StatelessWidget {
  final List<(T, String)> all;
  final bool Function(T) on;
  final void Function(T) tap;

  /// With the small pictures of the ready-made things.
  final bool pics;
  const Pick(this.all, this.on, this.tap, {super.key, this.pics = false});
  @override
  Widget build(BuildContext context) => Wrap(spacing: 8, runSpacing: 8, children: [
        for (final (v, n) in all)
          Material(
            color: on(v) ? brand : card, borderRadius: BorderRadius.circular(16),
            child: InkWell(
              borderRadius: BorderRadius.circular(16), onTap: () => tap(v),
              child: Semantics(
                button: true, selected: on(v),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    if (pics) if (pic(n, size: 28) case final p?) Padding(padding: const EdgeInsetsDirectional.only(end: 8), child: p),
                    Flexible(child: _flagged(pics ? flagOf(n) : null, Text(n, style: TextStyle(fontWeight: FontWeight.w800, color: on(v) ? onBrand : ink)))),
                  ]),
                ),
              ),
            ),
          ),
      ]);
}

/// The first few buttons, and all of them with one tap. What is chosen is always there to see.
class PickFew<T> extends StatefulWidget {
  final List<(T, String)> all;
  final bool Function(T) on;
  final void Function(T) tap;
  final bool pics;
  final int show;
  const PickFew(this.all, this.on, this.tap, {super.key, this.pics = false, this.show = 9});
  @override
  State<PickFew<T>> createState() => _PickFewState<T>();
}

class _PickFewState<T> extends State<PickFew<T>> {
  bool open = false;
  @override
  Widget build(BuildContext context) {
    final w = widget, few = !open && w.all.length > w.show + 2;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Pick<T>([for (final (i, e) in w.all.indexed) if (!few || i < w.show || w.on(e.$1)) e], w.on, w.tap, pics: w.pics),
      if (few) SeeAll(w.all.length, () => setState(() => open = true)),
    ]);
  }
}

class SeeAll extends StatelessWidget {
  final int n;
  final VoidCallback tap;
  const SeeAll(this.n, this.tap, {super.key});
  @override
  Widget build(BuildContext context) => Align(
      alignment: AlignmentDirectional.centerStart,
      child: TextButton(onPressed: tap, child: Padding(padding: const EdgeInsets.all(8), child: Text(tr('See all {0}', [n]), style: TextStyle(color: brand, fontSize: 16, fontWeight: FontWeight.w800)))));
}

/// Who does it: a coloured circle on the thing itself. One tap shows the family, the next one chooses.
class WhoTap extends StatelessWidget {
  final List<String> who;

  /// What nobody means: everyone, as for a plan, or not decided yet.
  final bool everyone;
  final void Function(List<String>) set;
  const WhoTap(this.who, this.set, {super.key, this.everyone = false});
  @override
  Widget build(BuildContext context) {
    final l = [for (final w in who) if (fam.person(w) case final p? when !p.gone) p];
    if (fam.people.length < 2) return const SizedBox();
    return Tooltip(
      message: tr('Who does it?'),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () async {
          final now = [for (final p in l) p.id];
          await sheet<void>(context, tr('Who does it?'), (c, again) {
            void tap(String id) => again(() {
                  id.isEmpty ? now.clear() : now.contains(id) ? now.remove(id) : now.add(id);
                  set([...now]);
                });
            return [
              Rows([
                for (final p in fam.people) Line(p.s('name'), lead: Dot.of(p), end: now.contains(p.id) ? Icon(Icons.check_circle, color: brand) : null, tap: () => tap(p.id)),
                Line(everyone ? tr('Everyone') : tr('Not decided'), lead: everyone ? Dot.of(null) : Icon(Icons.person_outline, size: 36, color: soft), end: now.isEmpty ? Icon(Icons.check_circle, color: brand) : null, tap: () => tap('')),
              ]),
              Text(tr('Several people are possible.'), style: small),
              const SizedBox(height: 8),
              Big.green(tr('Done'), () => Navigator.pop(c)),
            ];
          });
        },
        child: Semantics(
          button: true, label: '${tr('Who does it?')} ${l.isEmpty ? (everyone ? tr('Everyone') : tr('Not decided')) : [for (final p in l) p.s('name')].join(', ')}',
          child: SizedBox(width: 44, height: 48, child: Center(child: l.isNotEmpty ? Dots(l) : everyone ? Dot.of(null, size: 32) : Icon(Icons.person_add_alt, size: 25, color: soft))),
        ),
      ),
    );
  }
}

/// − 2 + : how many of it.
class Stepper1 extends StatelessWidget {
  final String qty, name;
  final Color color, back;
  final void Function(int) step;
  final VoidCallback? more;
  const Stepper1(this.qty, this.name, this.step, {super.key, required this.color, required this.back, this.more});
  @override
  Widget build(BuildContext context) {
    Widget b(IconData i, String t, VoidCallback f) => Tooltip(message: t, child: InkWell(customBorder: const CircleBorder(), onTap: f, child: Semantics(button: true, label: t, child: SizedBox(width: 44, height: 46, child: Icon(i, color: color, size: 26)))));
    return Material(
      color: back, borderRadius: BorderRadius.circular(14),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        b(Icons.remove, tr('One fewer: {0}', [name]), () => step(-1)),
        InkWell(onTap: more, borderRadius: BorderRadius.circular(10), child: Semantics(button: more != null, label: '${tr('How much?')} ${qty.isEmpty ? '1' : qty}', child: ExcludeSemantics(child: ConstrainedBox(constraints: const BoxConstraints(minWidth: 30, minHeight: 46, maxWidth: 110), child: Center(widthFactor: 1, child: Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: Text(qty.isEmpty ? '1' : qty, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 18)))))))),
        b(Icons.add, tr('One more: {0}', [name]), () => step(1)),
      ]),
    );
  }
}

class Hint extends StatelessWidget {
  final String text;
  final IconData icon;
  final Color? color;
  const Hint(this.text, {super.key, this.icon = Icons.info_outline, this.color});
  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.symmetric(vertical: 6), padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        decoration: BoxDecoration(color: color ?? tint, borderRadius: BorderRadius.circular(20)),
        child: Row(children: [Icon(icon), const SizedBox(width: 12), Expanded(child: Text(text, style: const TextStyle(fontSize: 15.5)))]),
      );
}

class Empty extends StatelessWidget {
  final String text;
  const Empty(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Rows([Line(text, lead: Icon(Icons.eco_outlined, color: brand))]);
}

/// Only the first few; the rest opens with a tap.
class Few extends StatefulWidget {
  final int show;
  final List<Widget> all;
  final String Function(int) more;
  const Few(this.show, this.all, this.more, {super.key});
  @override
  State<Few> createState() => _FewState();
}

class _FewState extends State<Few> {
  bool open = false;
  @override
  Widget build(BuildContext context) {
    final rest = widget.all.length - widget.show;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      ...open || rest < 2 ? widget.all : widget.all.take(widget.show),
      if (rest > 1)
        Align(alignment: AlignmentDirectional.centerStart, child: InkWell(
          onTap: () => setState(() => open = !open), borderRadius: BorderRadius.circular(12),
          child: Padding(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12), child: Text(open ? tr('Show less') : widget.more(rest), style: TextStyle(color: brand, fontWeight: FontWeight.w800))),
        )),
    ]);
  }
}

/// A sheet from below, for adding and changing.
/// [foot] stays in reach at the bottom, also above the keyboard.
Future<T?> sheet<T>(BuildContext context, String title, List<Widget> Function(BuildContext, StateSetter) body, {Widget Function(BuildContext, StateSetter)? foot}) => showModalBottomSheet<T>(
      context: context, isScrollControlled: true, useSafeArea: true,
      builder: (c) => StatefulBuilder(
        builder: (c, set) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(c).bottom),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
                  Row(children: [
                    Expanded(child: Text(title, style: Theme.of(c).textTheme.titleLarge)),
                    IconSquare(Icons.close, tr('Close'), () => Navigator.pop(c)),
                  ]),
                  const SizedBox(height: 10),
                  ...body(c, set),
                ]),
              ),
            ),
            if (foot != null) Padding(padding: const EdgeInsets.fromLTRB(18, 0, 18, 12), child: foot(c, set)),
          ]),
        ),
      ),
    );

Future<bool> sure(BuildContext context, String title, String text, String yes) async =>
    await sheet<bool>(context, title, (c, _) => [
          Text(text), const SizedBox(height: 12),
          Big(yes, () => Navigator.pop(c, true)),
          Big.plain(tr('No, go back'), () => Navigator.pop(c, false)),
        ]) ??
    false;

Future<DateTime?> askDay(BuildContext context, DateTime from) =>
    showDatePicker(context: context, initialDate: from, firstDate: DateTime(clock().year - 100), lastDate: DateTime(clock().year + 5, 12, 31), confirmText: tr('Choose'), cancelText: tr('Close'));

/// The Orthodox cross. The lower bar is raised on the viewer's left, in every language.
class Cross extends StatelessWidget {
  final double height;
  final Color? color;
  const Cross({super.key, this.height = 46, this.color});
  @override
  Widget build(BuildContext context) => Semantics(label: tr('Orthodox cross'), child: CustomPaint(size: Size(height * 30 / 46, height), painter: CrossPainter(color ?? gold)));
}

class CrossPainter extends CustomPainter {
  final Color color;
  const CrossPainter(this.color);
  static void draw(Canvas c, Rect r, Color color) {
    final k = r.height / 46, p = Paint()..color = color..strokeWidth = 3.4 * k..strokeCap = StrokeCap.round;
    void l(double a, double b, double x, double y) => c.drawLine(r.topLeft + Offset(a, b) * k, r.topLeft + Offset(x, y) * k, p);
    l(15, 2, 15, 44);
    l(10, 8, 20, 8);
    l(3, 16, 27, 16);
    l(8, 29, 22, 36);
  }

  @override
  void paint(Canvas canvas, Size size) => draw(canvas, Offset.zero & size, color);
  @override
  bool shouldRepaint(CrossPainter o) => o.color != color;
}
