// The printed page. It is painted as a picture, so every language and direction of writing comes out right.
import 'dart:io' show zlib;
import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../data.dart';
import '../day.dart';
import '../device.dart';
import '../locks.dart';
import '../look.dart';
import '../names.dart';
import '../words.dart';

class PRow {
  final String lead, text;
  final bool box, bold;
  const PRow(this.text, {this.lead = '', this.box = false, this.bold = false});
}

class PBlock {
  final String title;
  final List<PRow> rows;
  const PBlock(this.title, this.rows);
}

/// A list to tick off on every day of a week: one line for each thing, one box for each day it belongs to.
class PTable {
  final String title;
  final List<(PRow, int days)> rows;
  const PTable(this.title, this.rows);
}

class Sheet {
  final String title, sub;
  final bool cross;

  /// A whole month as on a wall calendar.
  final DateTime? month;
  final List<PTable> tables;

  /// Over the whole width, then in two columns.
  final List<PBlock> wide, blocks;
  final int lines;
  final void Function(Canvas, double top)? extra;

  /// The face of the child whose page this is; 0 is none.
  final int face;
  const Sheet(this.title, this.sub, {this.cross = false, this.wide = const [], this.blocks = const [], this.tables = const [], this.month, this.lines = 0, this.extra, this.face = 0});
}

/// The paper of this device: A4, or Letter where that is used.
String get paperNow => fam.paper.isNotEmpty ? fam.paper : const {'US', 'CA', 'MX', 'PH', 'CL', 'CO', 'VE'}.contains(ui.PlatformDispatcher.instance.locale.countryCode) ? 'letter' : 'a4';
bool get _letter => paperNow == 'letter';
double get _w => _letter ? 816 : 794;
double get _h => _letter ? 1056 : 1123;
const _m = 60.0;
bool get _rtl => const {'ar', 'ur', 'fa'}.contains(lang);

TextPainter _text(String s, double size, FontWeight w, double width, {int? most}) => TextPainter(
    maxLines: most, ellipsis: most == null ? null : '…',
    text: TextSpan(text: s, style: TextStyle(fontFamily: 'Nunito', fontFamilyFallback: const ['NotoSans', 'NotoArabic'], fontSize: size, fontWeight: w, color: Colors.black, height: 1.25)),
    textDirection: _rtl ? TextDirection.rtl : TextDirection.ltr)
  ..layout(maxWidth: width);

/// Where everything of a sheet stands. Worked out once for each size of letters.
class Laid {
  final List<(int, void Function(Canvas))> _draw = [];

  /// Every row that is on the paper: page, top, bottom and row. Tests compare it with what should be there.
  final List<(int, double, double, PRow)> rows = [];
  int pages = 1;
  double bottom = 0;
  void paint(Canvas c, int page) {
    for (final (p, d) in _draw) {
      if (p == page) d(c);
    }
  }
}

Laid layOut(Sheet s, double k) {
  final l = Laid(), w = _w, h = _h, rtl = _rtl;
  var page = 0;
  void put(TextPainter t, double x, double y) => l._draw.add((page, (c) => t.paint(c, Offset(rtl ? w - x - t.width : x, y))));
  void rect(double x, double y, double rw, double rh, {bool line = false}) {
    final r = Rect.fromLTWH(rtl ? w - x - rw : x, y, rw, rh);
    l._draw.add((page, (c) => line ? c.drawRect(r, Paint()..color = Colors.black) : c.drawRRect(RRect.fromRectAndRadius(r, Radius.circular(4 * k)), Paint()..color = Colors.black..style = PaintingStyle.stroke..strokeWidth = 1.8)));
  }

  final left = s.cross ? 60.0 : 0.0, head = _text(s.title, 33, FontWeight.w800, w - 2 * _m - left), sub = _text(s.sub, 18, FontWeight.w600, w - 2 * _m - left);
  put(head, _m + left, 52);
  put(sub, _m + left, 54 + head.height);
  if (s.cross) l._draw.add((0, (c) => CrossPainter.draw(c, Rect.fromLTWH(rtl ? w - _m - 40 : _m, 54, 40, 62), Colors.black)));
  if (faceImages[s.face] case final f?) {
    l._draw.add((0, (c) => c.drawImageRect(f, Rect.fromLTWH(0, 0, f.width + 0.0, f.height + 0.0), Rect.fromLTWH(rtl ? _m : w - _m - 76, 44, 76, 76), Paint()..filterQuality = FilterQuality.medium)));
  }
  final top = 54 + head.height + sub.height + 24, end = h - 70, gapY = 22 * k;

  /// One heading or row at this place; gives its height. Without [draw] it is only measured.
  double title(String t, double x, double y, double cw, bool draw) {
    if (t.isEmpty) return 0;
    final p = _text(t, 20 * k, FontWeight.w800, cw);
    if (draw) {
      put(p, x, y);
      rect(x, y + p.height + 3 * k, cw, 1.6, line: true);
    }
    return p.height + 10 * k;
  }

  double row(PRow r, double x, double y, double cw, bool draw, {bool again = false}) {
    var in0 = r.box ? 28 * k : 0.0;
    TextPainter? lead;
    if (r.lead.isNotEmpty) {
      lead = _text(r.lead, 16.5 * k, FontWeight.w800, cw * .45);
      in0 = lead.width < 52 * k ? 60 * k : lead.width + 10 * k;
    }
    final t = _text(r.text, 16.5 * k, r.bold ? FontWeight.w800 : FontWeight.w600, cw - in0), rh = (lead != null && lead.height > t.height ? lead.height : t.height) + 7 * k;
    if (draw) {
      if (r.box) rect(x, y + 5 * k, 16 * k, 16 * k);
      if (lead != null) put(lead, x, y + 2 * k);
      put(t, x + in0, y + 2 * k);
      if (!again) l.rows.add((page, y, y + rh, r));
    }
    return rh;
  }

  /// Blocks in columns. A block that is too long goes on in the next column or on the next page, with its heading again.
  List<double> flow(List<PBlock> blocks, List<double> xs, double cw, double from) {
    final y = [for (final _ in xs) from];
    var fresh = from;
    void next() {
      page++;
      fresh = 60;
      y.fillRange(0, y.length, 60);
    }

    for (final b in blocks) {
      final rows = b.rows, need = rows.fold(title(b.title, 0, 0, cw, false), (a, r) => a + row(r, 0, 0, cw, false));
      var i = 0;
      for (var j = 1; j < y.length; j++) {
        if (y[j] < y[i]) i = j;
      }
      if (y[i] + need > end) {
        final other = y.indexWhere((v) => v + need <= end);
        if (other >= 0) i = other;
      }
      var n = 0, started = false;
      PRow? group;
      while (n < rows.length || !started) {
        // A heading never stands alone at the bottom: it needs its first row, and a shop its first thing.
        double least(int n) => n >= rows.length ? 0 : row(rows[n], 0, 0, cw, false) + (rows[n].bold && !rows[n].box && n + 1 < rows.length ? row(rows[n + 1], 0, 0, cw, false) : 0);
        final t = started ? (b.title.isEmpty ? '' : tr('{0}, continued', [b.title])) : b.title, again = started && group != null && !rows[n].bold ? group : null;
        final first = title(t, 0, 0, cw, false) + (again == null ? 0 : row(again, 0, 0, cw, false)) + least(n);
        if (y[i] + first > end && y[i] > fresh) {
          final o = y.indexWhere((v) => v + first <= end);
          if (o >= 0) {
            i = o;
          } else {
            next();
            i = 0;
          }
        }
        y[i] += title(t, xs[i], y[i], cw, true);
        if (again != null) y[i] += row(again, xs[i], y[i], cw, true, again: true);
        started = true;
        var some = false;
        while (n < rows.length && (!some || y[i] + least(n) <= end)) {
          y[i] += row(rows[n], xs[i], y[i], cw, true);
          if (rows[n].bold && !rows[n].box) group = rows[n];
          some = true;
          n++;
        }
        if (n < rows.length) y[i] = end + 1;
      }
      y[i] += gapY;
    }
    return y;
  }

  var y = flow(s.wide, const [_m], w - 2 * _m, top).first;
  // The week to tick off.
  for (final t in s.tables) {
    final name = (w - 2 * _m) * .46, col = (w - 2 * _m - name) / 7;
    double top0(String title0, double y) {
      final h0 = title(title0, _m, y, w - 2 * _m, true);
      for (var d = 0; d < 7; d++) {
        final n = _text(weekday(d + 1), 13.5 * k, FontWeight.w800, col);
        put(n, _m + name + d * col + (col - n.width) / 2, y + h0);
      }
      return h0 + 24 * k;
    }

    double high(PRow r) {
      final t = _text(r.text, 16.5 * k, FontWeight.w600, name - 12);
      return (t.height > 22 * k ? t.height : 22 * k) + 11 * k;
    }

    if (t.rows.isEmpty) continue;
    if (y + 60 * k + high(t.rows.first.$1) > end) {
      page++;
      y = 60;
    }
    y += top0(t.title, y);
    for (final (r, days) in t.rows) {
      final rh = high(r);
      if (y + rh > end) {
        page++;
        y = 60;
        y += top0(tr('{0}, continued', [t.title]), y);
      }
      put(_text(r.text, 16.5 * k, FontWeight.w600, name - 12), _m, y + 4 * k);
      for (var d = 0; d < 7; d++) {
        if (days >> d & 1 == 1) rect(_m + name + d * col + (col - 20 * k) / 2, y + 4 * k, 20 * k, 20 * k);
      }
      rect(_m, y + rh - 2 * k, w - 2 * _m, .8, line: true);
      l.rows.add((page, y, y + rh, r));
      y += rh;
    }
    y += gapY;
  }
  // The month. What does not fit in its square stands in full on the next page.
  final rest = <PBlock>[];
  if (s.month case final m?) {
    final first = DateTime(m.year, m.month), from = plus(first, 1 - first.weekday), weeks = (daysBetween(from, DateTime(m.year, m.month + 1)) + 6) ~/ 7;
    final full = w - 2 * 36, cw0 = full / 7, size = 12.5 * (k < .86 ? .86 : k);
    for (var d = 0; d < 7; d++) {
      final n = _text(weekday(d + 1), 14, FontWeight.w800, cw0);
      put(n, 36 + d * cw0 + (cw0 - n.width) / 2, y);
    }
    y += 24;
    final ch = (end - y) / weeks;
    for (var i = 0; i < weeks * 7; i++) {
      final d = plus(from, i), x = 36 + (i % 7) * cw0, top0 = y + (i ~/ 7) * ch;
      final edge = Rect.fromLTWH(rtl ? w - x - cw0 : x, top0, cw0, ch), p0 = page;
      l._draw.add((p0, (c) => c.drawRect(edge, Paint()..color = Colors.black..style = PaintingStyle.stroke..strokeWidth = 1)));
      if (d.month != m.month) continue;
      final n = _text('${d.day}', 17, FontWeight.w800, cw0);
      put(n, x + 6, top0 + 3);
      final c = fam.christian ? fam.church(d) : null;
      if (c != null && c.fasting) {
        final f = _text(tr('Fast'), 10.5, FontWeight.w700, cw0 - n.width - 18, most: 1);
        put(f, x + cw0 - f.width - 6, top0 + 8);
      }
      final lines = [if (c != null && c.great && c.name.isNotEmpty) c.name, ...monthLines(d)];
      var at = top0 + 27;
      for (final (j, t) in lines.indexed) {
        final p = _text(t, size, j == 0 && c != null && c.great ? FontWeight.w800 : FontWeight.w600, cw0 - 9, most: 3), cut = p.didExceedMaxLines;
        if (at + p.height > top0 + ch - (j < lines.length - 1 ? 16 : 2) || cut) {
          put(_text('+ ${lines.length - j}', size, FontWeight.w800, cw0), x + 5, at > top0 + ch - 18 ? top0 + ch - 18 : at);
          rest.add(PBlock(longDay(d), [for (final t in lines) PRow(t)]));
          break;
        }
        put(p, x + 5, at);
        at += p.height + 2;
      }
    }
    y = end;
    if (rest.isNotEmpty) {
      page++;
      y = 60;
    }
  }
  const gap = 40.0;
  final cw = (w - 2 * _m - gap) / 2;
  final blocks = [...rest, ...s.blocks];
  if (blocks.isNotEmpty) {
    if (y > end) {
      page++;
      y = 60;
    }
    final c = flow(blocks, [_m, _m + cw + gap], cw, y);
    y = c[0] > c[1] ? c[0] : c[1];
  }
  if (s.extra case final e?) l._draw.add((page, (c) => e(c, y)));
  if (s.lines > 0 && y + 100 <= end) {
    final t = _text(tr('Notes'), 20 * k, FontWeight.w800, 300);
    var at = y + 10;
    put(t, _m, at);
    at += t.height + 4;
    rect(_m, at, w - 2 * _m, 1.6, line: true);
    for (var i = 0; i < s.lines; i++) {
      at += 38;
      if (at >= end - 10) break;
      rect(_m, at, w - 2 * _m, 1.1, line: true);
    }
  }
  l.pages = page + 1;
  for (page = 0; page < l.pages; page++) {
    put(_text('KJT Family Agenda™${l.pages > 1 ? '   ${page + 1}/${l.pages}' : ''}', 12, FontWeight.w600, 400), _m, h - 52);
  }
  return l;
}

final _fits = Expando<Laid>();

/// The biggest letters with which it fits on one page; small ones are not readable on the fridge, so then more pages.
Laid fitted(Sheet s) => _fits[s] ??= () {
      final n = [...s.wide, ...s.blocks].fold(s.tables.fold(0, (int n, t) => n + t.rows.length), (int n, b) => n + b.rows.length);
      for (var k = n > 130 ? 0 : 1.12; k >= .7; k -= .06) {
        final l = layOut(s, k.toDouble());
        if (l.pages == 1) return l;
      }
      return layOut(s, .86);
    }();

/// The faces that were read for the paper.
final faceImages = <int, ui.Image>{};
Future<void> readFace(int n) async {
  if (n == 0 || faceImages.containsKey(n)) return;
  final b = await rootBundle.load('assets/faces/$n.png'), c = await ui.instantiateImageCodec(b.buffer.asUint8List());
  faceImages[n] = (await c.getNextFrame()).image;
}

class SheetPainter extends CustomPainter {
  final Sheet s;
  final int page;
  SheetPainter(this.s, this.page);
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / _w);
    canvas.drawRect(Rect.fromLTWH(0, 0, _w, _h), Paint()..color = Colors.white);
    fitted(s).paint(canvas, page);
  }

  @override
  bool shouldRepaint(SheetPainter o) => true;
}

/// 300 points to the inch, in grey.
Future<Uint8List> pdfOf(Sheet s) async {
  final l = fitted(s), n = l.pages, pt = _letter ? '612 0 0 792' : '595 0 0 842', size = _letter ? '612 792' : '595 842';
  final out = BytesBuilder(), at = <int>[];
  void w(String t) => out.add(latin1.encode(t));
  void obj(String t) {
    at.add(out.length);
    w('${at.length} 0 obj\n$t\nendobj\n');
  }

  w('%PDF-1.4\n%\xE2\xE3\xCF\xD3\n');
  obj('<</Type/Catalog/Pages 2 0 R>>');
  obj('<</Type/Pages/Count $n/Kids[${[for (var i = 0; i < n; i++) '${3 + i * 3} 0 R'].join(' ')}]>>');
  final pw = _letter ? 2550 : 2480, ph = _letter ? 3300 : 3508;
  for (var i = 0; i < n; i++) {
    final rec = ui.PictureRecorder(), c = Canvas(rec);
    c.drawRect(Rect.fromLTWH(0, 0, pw * 1.0, ph * 1.0), Paint()..color = Colors.white);
    c.scale(pw / _w);
    l.paint(c, i);
    final img = await rec.endRecording().toImage(pw, ph), px = (await img.toByteData(format: ui.ImageByteFormat.rawRgba))!.buffer.asUint8List(), g = Uint8List(pw * ph);
    img.dispose();
    for (var p = 0, q = 0; p < g.length; p++, q += 4) {
      g[p] = (px[q] * 77 + px[q + 1] * 150 + px[q + 2] * 29) >> 8;
    }
    final z = zlib.encode(g), b = 3 + i * 3;
    obj('<</Type/Page/Parent 2 0 R/MediaBox[0 0 $size]/Resources<</XObject<</I ${b + 2} 0 R>>>>/Contents ${b + 1} 0 R>>');
    final draw = 'q $pt 0 0 cm /I Do Q';
    obj('<</Length ${draw.length}>>stream\n$draw\nendstream');
    at.add(out.length);
    w('${at.length} 0 obj\n<</Type/XObject/Subtype/Image/Width $pw/Height $ph/ColorSpace/DeviceGray/BitsPerComponent 8/Filter/FlateDecode/Length ${z.length}>>stream\n');
    out.add(z);
    w('\nendstream\nendobj\n');
  }
  final x = out.length;
  w('xref\n0 ${at.length + 1}\n0000000000 65535 f \n${[for (final a in at) '${'$a'.padLeft(10, '0')} 00000 n \n'].join()}trailer<</Size ${at.length + 1}/Root 1 0 R>>\nstartxref\n$x\n%%EOF');
  return out.toBytes();
}

String _about(String name, List<String> more) => [name, ...more.where((m) => m.isNotEmpty)].join(', ');

/// What is still to be bought on this day; what lies in the trolley already is left out.
PBlock _buyBlock(DateTime d) => PBlock(tr('Shopping'), [
      for (final s in [...fam.shops, null])
        if (fam.left(d, shop: s?.id ?? '') case final l when l.isNotEmpty) ...[
          PRow(s == null ? tr('Any shop') : _about(label(s), [fam.namesOf(s)]), bold: true),
          for (final i in l) PRow(_about(goodName(i), [if (pieces(i.s('qty')) == null) i.s('qty'), fam.namesOf(i), if (i.s('why').isNotEmpty) tr('for {0}', [i.s('why')])]), box: true),
        ],
    ]);

PRow _eventRow(Item e, DateTime d) => PRow('${label(e)}: ${[fam.whoText(e), if (fam.paperAll) ...[e.s('why'), e.s('place')], if (fam.nameOf(e.s('pick')).isNotEmpty) tr('{0} brings home', [fam.nameOf(e.s('pick'))])].where((s) => s.isNotEmpty).join(', ')}',
    lead: timesOn(e, d).$1.isEmpty ? '–' : [timesOn(e, d).$1, if (timesOn(e, d).$2.isNotEmpty) timesOn(e, d).$2].join('–'));

Sheet daySheet(DateTime d) {
  final c = fam.christian ? fam.church(d) : null, e = [for (final x in fam.eventsOn(d)) if (!x.b('d:${dayKey(d)}')) x], buy = _buyBlock(d), needs = fam.needs();
  return Sheet(longDay(d), c == null ? '' : [c.name, c.rule].where((s) => s.isNotEmpty).join('. '), cross: c != null, lines: 4, wide: [
    if (e.isNotEmpty) PBlock(tr('Places to go'), [for (final x in e) _eventRow(x, d)]),
  ], blocks: [
    if (buy.rows.isNotEmpty) buy,
    for (final k in fam.kids)
      if (_kid(k, d) case final r when r.isNotEmpty) PBlock(k.s('name'), r),
    if (needs.isNotEmpty) PBlock(tr('To fix or do'), [for (final n in needs) _needRow(n)]),
  ]);
}

/// One child's day for the fridge, for children without a phone.
Sheet kidSheet(Item k, DateTime d) {
  final b = fam.boxOf(k)!, bag = fam.bagDay(d), key = dayKey(d);
  PBlock? part(String g, String name) {
    final on = g == 'bag' ? bag : d, l = [if (g == 'bag') for (final h in fam.packOn(b, bag)) PRow(h.s('title'), box: true), for (final t in fam.tasksOn(b, on, g)) PRow(label(t), box: true)];
    return l.isEmpty ? null : PBlock(name, l);
  }

  final work = [for (final h in b.of('homework')) if (!h.b('done')) h]..sort((x, y) => x.s('due').compareTo(y.s('due')));
  final c = fam.christian ? fam.church(d) : null;
  return Sheet(k.s('name'), [longDay(d), if (c != null && c.name.isNotEmpty) c.name].join('. '), cross: c != null, lines: 3, face: faceOf(k), wide: [
    if ([for (final e in fam.eventsOn(d, box: b)) PRow([label(e), if (fam.paperAll) e.s('place')].where((s) => s.isNotEmpty).join(', '), lead: timesOn(e, d).$1.isEmpty ? '–' : timesOn(e, d).$1)] case final l when l.isNotEmpty) PBlock(tr('Where I go'), l),
  ], blocks: [
    if (part('morning', tr('Good morning')) case final p?) p,
    if (work.isNotEmpty) PBlock(tr('Homework'), [for (final h in work) PRow(_about(h.s('title'), [if (h.s('due') != key && readDay(h.s('due')) != null) shortDay(readDay(h.s('due'))!)]), box: true)]),
    if (part('chore', tr('My chores')) case final p?) p,
    if (part('bag', tr('School bag')) case final p?) p,
    if (part('evening', tr('This evening')) case final p?) p,
    if ([for (final x in b.of('deed')) if (!x.b('done')) PRow(label(x), box: true)] case final l when l.isNotEmpty) PBlock(tr('Kind deeds'), l),
  ]);
}

PRow _needRow(Item n) => PRow(_about(label(n), [fam.namesOf(n), if (readDay(n.s('due')) case final x?) shortDay(x)]), box: true);

/// The bag on this page is the one for this very day, not the one that is packed tonight.
List<PRow> _kid(Item k, DateTime d) {
  final b = fam.boxOf(k)!;
  return [
    for (final h in fam.homeworkFor(b, d)) if (!h.b('done')) PRow(_about(h.s('title'), [if (h.s('due') != dayKey(d)) tr('late')]), box: true),
    for (final g in ['morning', 'chore', 'bag', 'evening']) ...[
      if (g == 'bag') for (final h in fam.packOn(b, d)) if (!h.b('packed')) PRow('${tr('School bag')}: ${h.s('title')}', box: true),
      for (final t in fam.tasksOn(b, d, g)) if (!t.b('d:${dayKey(d)}')) PRow(g == 'bag' ? '${tr('School bag')}: ${label(t)}' : label(t), box: true),
    ],
  ];
}

Sheet weekSheet(DateTime from) {
  final needs = fam.needs(), first = dayKey(from);
  final days = [
    for (var i = 0; i < 7; i++)
      if (plus(from, i) case final d)
        PBlock(shortDay(d), [
          if (fam.christian)
            if (fam.church(d) case final c when c.name.isNotEmpty || c.fasting) PRow([c.name, if (c.fasting) c.rule].where((s) => s.isNotEmpty).join('. '), bold: c.great),
          for (final e in fam.eventsOn(d)) _eventRow(e, d),
          for (final k in fam.kids)
            for (final h in fam.boxOf(k)!.of('homework'))
              if (!h.b('done') && (h.s('due') == dayKey(d) || i == 0 && h.s('due').compareTo(first) < 0)) PRow(_about('${k.s('name')}: ${h.s('title')}', [if (h.s('due').compareTo(first) < 0) tr('late')]), box: true),
          for (final n in needs)
            if (n.s('due') == dayKey(d) || i == 0 && n.s('due').isNotEmpty && n.s('due').compareTo(first) < 0) PRow(_about(label(n), [fam.namesOf(n), if (n.s('due').compareTo(first) < 0) tr('late')]), box: true),
        ]),
  ];
  String on(Item t) {
    final n = t.n('days', 127);
    return n == 127 ? label(t) : '${label(t)} (${[for (var i = 0; i < 7; i++) if (n >> i & 1 == 1) weekday(i + 1)].join(' ')})';
  }

  final chores = [
    for (final k in fam.kids)
      if ([for (final g in ['morning', 'chore', 'evening']) for (final t in fam.boxOf(k)!.of('task')) if (t.s('group') == g && t.n('days', 127) > 0) on(t)] case final l when l.isNotEmpty) ...[PRow(k.s('name'), bold: true), for (final t in l) PRow(t)],
  ];
  final buy = _buyBlock(clock()), rest = [for (final n in needs) if (n.s('due').isEmpty) _needRow(n)];
  return Sheet(tr('Our week'), '${shortDay(from)} – ${shortDay(plus(from, 6))}', cross: fam.christian, wide: [
    // One row for each day, with a little room to write.
    for (final d in days) d.rows.isEmpty ? PBlock(d.title, const [PRow(' ')]) : d,
  ], blocks: [
    if (chores.isNotEmpty) PBlock(tr('Chores and routines'), chores),
    if (rest.isNotEmpty) PBlock(tr('To fix or do'), rest),
    if (buy.rows.isNotEmpty) buy,
  ]);
}

/// What stands in the square of a day.
List<String> monthLines(DateTime d) => [
      for (final e in fam.eventsOn(d)) [if (timesOn(e, d).$1.isNotEmpty) timesOn(e, d).$1, label(e)].join(' '),
      for (final p in fam.people)
        for (final (f, say) in [('bday', 'Birthday of {0}'), if (fam.christian) ('nday', 'Name day of {0}')])
          if (nextDate(p.s(f), d) == d) tr(say, [p.s('name')]),
      for (final (s, _) in fam.shopsOn(d)) label(s!),
      for (final (k, h) in fam.workOn(d)) if (!h.b('done')) '${k.s('name')}: ${h.s('title')}',
      for (final n in fam.needsOn(d)) label(n),
    ];

Sheet monthSheet(DateTime d) => Sheet(monthName(d), '', cross: fam.christian, month: DateTime(d.year, d.month));

/// Every shop with its own list, and room to write.
Sheet shopSheet(DateTime d) => Sheet(tr('Shopping list'), longDay(d), lines: 8, blocks: [
      for (final s in [...fam.shops, null])
        if (fam.left(d, shop: s?.id ?? '') case final l when l.isNotEmpty)
          PBlock(s == null ? tr('Any shop') : _about(label(s), [fam.namesOf(s)]), [for (final i in l) PRow(_about(goodName(i), [if (pieces(i.s('qty')) == null) i.s('qty'), fam.namesOf(i), if (i.s('why').isNotEmpty) tr('for {0}', [i.s('why')])]), box: true)]),
    ]);

Sheet homeSheet(DateTime d) => Sheet(tr('To fix or do at home'), longDay(d), lines: 10, wide: [
      if (fam.needs() case final l when l.isNotEmpty) PBlock('', [for (final n in l) _needRow(n)]),
    ]);

/// Homework that is open, by day, and room for what is still to come.
Sheet workSheet(List<Item> kids, DateTime d) => Sheet(tr('Homework'), kids.length == 1 ? '${kids.first.s('name')}, ${longDay(d)}' : longDay(d), lines: 10, wide: [
      for (final k in kids)
        if (([for (final h in fam.boxOf(k)!.of('homework')) if (!h.b('done')) h]..sort((a, b) => a.s('due').compareTo(b.s('due')))) case final l when l.isNotEmpty)
          PBlock(kids.length == 1 ? '' : k.s('name'), [
            for (final h in l) PRow(_about(h.s('title'), [if (h.b('pack')) tr('goes into the bag'), if (h.s('due').isNotEmpty && h.s('due').compareTo(dayKey(d)) < 0) tr('late')]), lead: readDay(h.s('due')) == null ? '' : shortDay(readDay(h.s('due'))!), box: readDay(h.s('due')) == null),
          ]),
    ]);

/// A week to tick off. Without dates, so the same paper can be copied every week.
Sheet tickSheet(List<Item> kids, String title, List<(String, String)> groups) => Sheet(kids.length == 1 ? kids.first.s('name') : title, [if (kids.length == 1) title, '${tr('Week')}: ____________________'].join('   '), cross: fam.christian, tables: [
      for (final k in kids)
        for (final (g, name) in groups)
          if (([for (final t in fam.boxOf(k)!.of('task')) if (t.s('group') == g && t.n('days', 127) & 127 > 0) t]..sort((a, b) => (a.f['title']?.$2 ?? '').compareTo(b.f['title']?.$2 ?? ''))) case final l when l.isNotEmpty)
            PTable(kids.length == 1 ? name : '${k.s('name')}: $name', [for (final t in l) (PRow(label(t)), t.n('days', 127) & 127)]),
    ], blocks: [
      if (groups.any((g) => g.$1 == 'chore'))
        for (final k in kids)
          if ([for (final x in fam.boxOf(k)!.of('deed')) if (!x.b('done')) PRow(label(x), box: true)] case final l when l.isNotEmpty) PBlock(kids.length == 1 ? tr('Kind deeds') : '${k.s('name')}: ${tr('Kind deeds')}', l),
    ]);

class PaperPage extends StatefulWidget {
  final bool week;

  /// The page that is open first, and the child it is for.
  final String what, kid;

  /// The day that is open in the agenda.
  final DateTime? day;
  const PaperPage({super.key, this.week = false, this.day, this.what = '', this.kid = ''});
  @override
  State<PaperPage> createState() => _PaperPageState();
}

class _PaperPageState extends State<PaperPage> with Live {
  late final DateTime day = widget.day ?? dayOf(clock());
  bool get _other => day.isAfter(plus(dayOf(clock()), 1));
  late String what = widget.what.isNotEmpty ? widget.what : widget.week ? 'week' : _other ? 'day' : day == dayOf(clock()) ? 'today' : 'tomorrow', who = widget.kid;
  bool busy = false;

  @override
  void initState() {
    super.initState();
    for (final k in fam.kids) {
      readFace(faceOf(k)).then((_) => mounted ? setState(() {}) : null).catchError((_) => null);
    }
  }

  @override
  Widget build(BuildContext context) {
    // A shop or a child that changes meanwhile changes the page too.
    final now = dayOf(clock()), kids = fam.kids.toList(), forKids = const {'child', 'work', 'chore', 'routine'}.contains(what), one = kids.where((k) => k.id == who).firstOrNull ?? (what == 'child' ? kids.firstOrNull : null), of = one == null ? kids : [one];
    final s = switch (what) {
      'day' => daySheet(day), 'tomorrow' => daySheet(plus(now, 1)), 'week' => weekSheet(widget.week && day.isAfter(now) ? day : now), 'month' => monthSheet(day),
      'shop' => shopSheet(now), 'home' => homeSheet(now),
      'child' when one != null => kidSheet(one, day.isBefore(now) ? now : day), 'work' when kids.isNotEmpty => workSheet(of, now),
      'chore' when kids.isNotEmpty => tickSheet(of, tr('Chores'), [('chore', tr('Chores'))]),
      'routine' when kids.isNotEmpty => tickSheet(of, tr('Morning and evening'), [('morning', tr('Morning')), ('bag', tr('School bag')), ('evening', tr('Evening'))]),
      _ => daySheet(now),
    };
    return Page1(tr('Print'), bottom: Big.green(busy ? tr('One moment …') : tr('Print'), busy ? null : () => printSheet(s, 'family-$what', (b) => mounted ? setState(() => busy = b) : null), icon: Icons.print_outlined, height: 62), [
      Head(tr('Agenda')),
      Pick([('today', tr('Today')), ('tomorrow', tr('Tomorrow')), if (_other) ('day', shortDay(day)), ('week', tr('Week')), ('month', tr('Month'))], (w) => w == what, (w) => setState(() => what = w)),
      Head(tr('Home')),
      Pick([('shop', tr('Shopping list')), ('home', tr('To fix or do'))], (w) => w == what, (w) => setState(() => what = w)),
      if (kids.isNotEmpty) ...[
        Head(tr('Kids')),
        Pick([('child', tr('The whole day')), ('work', tr('Homework')), ('chore', tr('Chores')), ('routine', tr('Morning and evening'))], (w) => w == what, (w) => setState(() => what = w)),
        if (forKids && kids.length > 1) ...[
          const SizedBox(height: 12),
          Pick([if (what != 'child') ('', tr('All children')), for (final k in kids) (k.id, k.s('name'))], (w) => w == (one?.id ?? ''), (w) => setState(() => who = w)),
        ],
      ],
      const SizedBox(height: 14),
      if (const {'today', 'tomorrow', 'day', 'week', 'child'}.contains(what)) Rows([Line(tr('With addresses and notes'), sub: tr('Everyone who passes the fridge can read them'), end: Switch(value: fam.paperAll, activeTrackColor: brand, onChanged: (v) {
        fam.paperAll = v;
        fam.changed();
      }), tap: () {
        fam.paperAll = !fam.paperAll;
        fam.changed();
      })]),
      if (what == 'tomorrow') Hint(tr('The shopping list is the one of today, with what comes back tomorrow.')),
      SheetView(s),
    ]);
  }
}

Future<void> printSheet(Sheet s, String name, void Function(bool) busy) async {
  busy(true);
  try {
    if (!await Device.printPdf(await pdfOf(s), name, letter: _letter)) say(tr('No program for PDF pages was found.'));
  } catch (_) {
    say(tr('Printing did not work.'));
  }
  busy(false);
}

class SheetView extends StatelessWidget {
  final Sheet s;
  const SheetView(this.s, {super.key});
  @override
  Widget build(BuildContext context) => Column(children: [
        for (var i = 0; i < fitted(s).pages; i++)
          Container(
            margin: const EdgeInsets.only(bottom: 14),
            decoration: const BoxDecoration(boxShadow: [BoxShadow(color: Color(0x22000000), blurRadius: 12, offset: Offset(0, 3))]),
            child: AspectRatio(aspectRatio: _w / _h, child: CustomPaint(painter: SheetPainter(s, i))),
          ),
      ]);
}

/// A code to print or write down. It is shown only once.
class CodePaper extends StatefulWidget {
  final String code;
  final bool recovery;
  const CodePaper(this.code, {super.key, this.recovery = true});
  @override
  State<CodePaper> createState() => _CodePaperState();
}

Sheet codeSheet(String code, bool recovery) {
  final pretty = prettyCode(code);
  return Sheet(recovery ? tr('Our recovery code') : tr('The code for our saved file'), 'KJT Family Agenda™, ${dayKey(clock())}', wide: [
    PBlock('', [
      PRow(recovery ? tr('If all phones are lost, this code opens the family again on a new one.') : tr('This code opens the file that was saved on this day.')),
      PRow(recovery ? tr('In the app: "I have the recovery paper", then type the letters.') : tr('In the app: "I have a saved file", choose the file, then type the letters.')),
      PRow(tr('Keep this paper in a safe place. Whoever has it can read everything. Do not photograph it or send it.'), bold: true),
    ]),
  ], extra: (c, top) {
    // Letters and numbers always from left to right.
    for (final (i, l) in [pretty.substring(0, 19), pretty.substring(20)].indexed) {
      final t = TextPainter(text: TextSpan(text: l, style: const TextStyle(fontFamily: 'NotoSans', fontSize: 40, fontWeight: FontWeight.w700, color: Colors.black, letterSpacing: 3)), textDirection: TextDirection.ltr)..layout();
      t.paint(c, Offset((_w - t.width) / 2, top + 20 + i * 62));
    }
  });
}

class _CodePaperState extends State<CodePaper> {
  bool busy = false, ok = false;
  @override
  Widget build(BuildContext context) {
    final s = codeSheet(widget.code, widget.recovery);
    return Secret(PopScope(
      canPop: ok,
      onPopInvokedWithResult: (did, _) {
        if (!did) say(tr('First print the code or write it down. It is shown only once.'));
      },
      child: Page1(wheel: false, widget.recovery ? tr('Your recovery code') : tr('The code for your file'), bottom: Column(children: [
        Big.green(busy ? tr('One moment …') : tr('Print'), busy ? null : () => printSheet(s, 'family-code', (b) => mounted ? setState(() => busy = b) : null), icon: Icons.print_outlined),
        Big(tr('I have it on paper'), () {
          setState(() => ok = true);
          WidgetsBinding.instance.addPostFrameCallback((_) => Navigator.pop(context));
        }),
      ]), [
        Hint(widget.recovery ? tr('With this code you open the family again if all phones are lost. Print it or write it down. It is shown only once.') : tr('The saved file opens only with this code. Print it or write it down. It is shown only once.'), icon: Icons.priority_high, color: note),
        Container(
          padding: const EdgeInsets.all(18), margin: const EdgeInsets.symmetric(vertical: 8), decoration: BoxDecoration(color: card, borderRadius: BorderRadius.circular(20)),
          child: Directionality(textDirection: TextDirection.ltr, child: SelectableText(prettyCode(widget.code), textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'NotoSans', fontSize: 25, fontWeight: FontWeight.w700, letterSpacing: 2, height: 1.6))),
        ),
      ]),
    ));
  }
}
