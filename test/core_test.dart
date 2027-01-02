import 'dart:convert';
import 'dart:io';
import 'dart:math' show Random;
import 'dart:typed_data';

import 'package:family_agenda/church.dart';
import 'package:family_agenda/data.dart';
import 'package:family_agenda/day.dart';
import 'package:family_agenda/family.dart';
import 'package:family_agenda/lists.dart';
import 'package:family_agenda/locks.dart';
import 'package:family_agenda/look.dart';
import 'package:family_agenda/news.dart';
import 'package:family_agenda/update.dart';
import 'package:family_agenda/vault.dart';
import 'package:family_agenda/names.dart';
import 'package:family_agenda/words.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('codes', () {
    for (var i = 0; i < 50; i++) {
      final b = randomBytes(20), c = codeOf(b);
      expect(c.length, 32);
      expect(readCode(prettyCode(c).toLowerCase()), b);
      expect(readCode('KJTFA1:$c'), b);
    }
    expect(readCode('ABC'), null);
  });

  test('the fixed signature that the website also knows', () async {
    final i = await Identity.of('00112233445566778899aabbccddeeff', [for (var i = 0; i < 32; i++) i], randomBytes(32));
    expect(i.pub, 'A6EHv_POEL4dcN0Y50vAmWfk1jCbpQ1fHdyGZBJVMbg');
    final m = 'KJTFA1\npull\n${i.id}\n1800000000\n${'0f' * 16}\n{}';
    expect(await i.sign(m), '_zo4uhghg2ZeXBW9x8laODRd5QshPgemQYlc7pED8OAWqHQ44i4b3rEhV_clM_hnRYF8RewrZMAOqKZSHU6yDw');
    expect(await checkSign(i.pub, '${m}x', await i.sign(m)), false);
  });

  test('a new Windows version needs the right signature', () async {
    final k = await Identity.fresh(), other = await Identity.fresh(), m = 'KJTFA-WINDOWS\n2.0.0\nabc';
    expect(await signed('2.0.0', 'abc', await k.sign(m), key: k.pub), true);
    expect(await signed('2.0.1', 'abc', await k.sign(m), key: k.pub), false);
    expect(await signed('2.0.0', 'abd', await k.sign(m), key: k.pub), false);
    expect(await signed('2.0.0', 'abc', await other.sign(m), key: k.pub), false);
    expect(await signed('2.0.0', 'abc', await k.sign(m)), false);
  });

  test('sealed for one, open for nobody else', () async {
    final a = await Identity.fresh(), b = await Identity.fresh(), s = await sealFor(a.xpub, utf8.encode('hello'));
    expect(utf8.decode(await a.open(s)), 'hello');
    await expectLater(b.open(s), throwsA(anything));
    s[50] ^= 1;
    await expectLater(a.open(s), throwsA(anything));
  });

  test('changes come together the same way in any order', () {
    Op o(String t, Map f) => {'i': 'a', 'k': 'need', 't': t, 'f': f};
    final ops = [o('1', {'title': 'x', 'done': false}), o('2', {'title': 'y'}), o('3', {'done': true})];
    for (final order in [[0, 1, 2], [2, 1, 0], [1, 0, 2], [2, 0, 1, 1]]) {
      final b = Box('b', '');
      for (final n in order) {
        b.apply(ops[n]);
      }
      expect([b.items['a']!['title'], b.items['a']!['done']], ['y', true]);
      final c = Box('b', '');
      b.all().forEach(c.apply);
      expect(jsonEncode(c.all()), jsonEncode(b.all()));
    }
  });

  test('what a child may change', () {
    final b = Box('b', 'k')..apply({'i': 't', 'k': 'task', 't': '1', 'f': {'title': 'Bed'}});
    Map? f(Op o) => childMay(o, b)?['f'] as Map?;
    expect(f({'i': 't', 'k': 'task', 't': '2', 'f': {'d:2027-02-10': true, 'title': 'Nothing'}}), {'d:2027-02-10': true});
    expect(f({'i': 'new', 'k': 'task', 't': '2', 'f': {'d:2027-02-10': true}}), null);
    expect(f({'i': 's', 'k': 'star', 't': '2', 'f': {'n': 100}}), null);
    expect(f({'i': 'a', 'k': 'ask', 't': '2', 'f': {'text': 'glue', 'state': 'yes'}}), {'text': 'glue'});
    expect(f({'i': 'h1', 'k': 'homework', 't': '2', 'f': {'title': 'Maths', 'due': '2027-02-11', 'praise': 'Bravo', 'by': 'parent'}}), {'title': 'Maths', 'due': '2027-02-11', 'by': 'child'});
    b.apply({'i': 'h2', 'k': 'homework', 't': '1', 'f': {'title': 'From Mum'}});
    b.apply({'i': 'h3', 'k': 'homework', 't': '1', 'f': {'title': 'My own', 'by': 'child'}});
    expect(f({'i': 'h2', 'k': 'homework', 't': '2', 'f': {'x': true, 'title': 'Nothing', 'done': true}}), {'done': true});
    expect(f({'i': 'h3', 'k': 'homework', 't': '2', 'f': {'x': true, 'praise': 'I am great'}}), {'x': true});
    expect(f({'i': 'd', 'k': 'deed', 't': '2', 'f': {'title': 'Call grandma', 'day': '2027-02-11'}}), {'title': 'Call grandma', 'day': '2027-02-11', 'by': 'child'});
    expect(f({'i': 'w', 'k': 'wish', 't': '2', 'f': {'title': 'More'}}), null);
    expect(f({'i': 'profile', 'k': 'profile', 't': '2', 'f': {'name': 'King'}}), null);
  });

  test('repeats', () {
    expect(falls('2027-01-31', 'month', DateTime(2027, 2, 28)), true);
    expect(falls('2027-01-31', 'month', DateTime(2027, 3, 31)), true);
    expect(falls('2027-01-31', 'month', DateTime(2027, 3, 28)), false);
    expect(falls('2027-02-10', 'week', DateTime(2027, 10, 27)), true);
    expect(falls('2027-02-10', 'week', DateTime(2027, 2, 3)), false);
    expect(falls('2027-02-10', '', DateTime(2027, 2, 17)), false);
    expect(nextDate('02-29', DateTime(2027, 1, 1)), DateTime(2027, 2, 28));
    expect(nextDate('01-02', DateTime(2027, 1, 3)), DateTime(2028, 1, 2));
  });

  test('the church calendar', () {
    expect([for (final y in [2024, 2025, 2026, 2027, 2028]) dayKey(pascha(y))], ['2024-05-05', '2025-04-20', '2026-04-12', '2027-05-02', '2028-04-16']);
    ChurchDay c(int y, int m, int d, {bool old = false}) => churchDay(DateTime(y, m, d), old: old);
    expect(c(2027, 2, 10).name, 'Saint Haralambos');
    expect(c(2027, 2, 10).fast, Fast.fast); // a Wednesday
    expect(c(2027, 2, 11).fast, Fast.none);
    expect(c(2027, 2, 24).fast, Fast.free); // Wednesday after the Publican and the Pharisee
    expect(c(2027, 3, 15).name, 'Clean Monday');
    expect(c(2027, 3, 10).fast, Fast.dairy);
    expect(c(2027, 3, 25).fast, Fast.fish);
    expect(c(2027, 4, 25).name, 'Palm Sunday');
    expect(c(2027, 4, 30).name, contains('Holy Friday'));
    expect(c(2027, 5, 2).name, 'Holy Pascha');
    expect(c(2027, 5, 3).name, contains('Saint George')); // waits, because 23 April is in Holy Week
    expect(c(2027, 4, 23).name, isNot(contains('George')));
    expect(c(2026, 4, 23).name, 'Saint George the Great Martyr');
    expect(c(2027, 5, 5).fast, Fast.free);
    expect(c(2027, 6, 10).name, contains('Ascension'));
    expect(c(2027, 6, 20).name, 'Holy Pentecost');
    expect(c(2026, 12, 25).fast, Fast.free);
    expect(c(2026, 12, 24).fast, Fast.fast);
    expect(c(2027, 1, 6).fast, Fast.none);
    expect(c(2027, 1, 7, old: true).name, 'Nativity of Christ');
    expect(c(2027, 1, 7).name, 'Synaxis of Saint John the Baptist');
    expect(c(2026, 6, 10).fast, Fast.fast); // fast of the Apostles
    expect(c(2026, 6, 9).fast, Fast.fast);
    expect(c(2027, 6, 26).fast, Fast.free); // the week after Pentecost
    expect(c(2027, 6, 28).fast, Fast.fast);
    expect(c(2027, 6, 29).name, 'Saints Peter and Paul');
  });

  test('Pascha and its feasts, 2024 to 2040, in both calendars', () {
    const days = {
      2024: '05-05', 2025: '04-20', 2026: '04-12', 2027: '05-02', 2028: '04-16', 2029: '04-08', 2030: '04-28', 2031: '04-13', 2032: '05-02', 2033: '04-24',
      2034: '04-09', 2035: '04-29', 2036: '04-20', 2037: '04-05', 2038: '04-25', 2039: '04-17', 2040: '05-06',
    };
    for (final MapEntry(key: y, value: d) in days.entries) {
      final p = pascha(y);
      expect(dayKey(p), '$y-$d');
      expect(p.weekday, DateTime.sunday);
      for (final old in [false, true]) {
        ChurchDay c(int n) => churchDay(plus(p, n), old: old);
        expect(c(0).name, startsWith('Holy Pascha'));
        for (var n = 0; n <= 6; n++) {
          expect(c(n).fast, Fast.free, reason: '$y $n $old');
        }
        for (var n = -48; n < 0; n++) {
          expect(c(n).fasting, true, reason: '$y $n $old');
        }
        // Saint George is kept once every year, never in the great fast.
        final g = [for (var n = -60; n < 60; n++) if (c(n).name.contains('Saint George the')) n];
        expect(g.length, 1, reason: '$y $old $g');
        expect(g.single, greaterThan(0));
        final m = [for (var n = -60; n < 60; n++) if (c(n).name.contains('Saint Mark')) n];
        expect(m.length, lessThanOrEqualTo(1));
        expect(m.every((n) => n > 0), true, reason: '$y $old $m');
        // The Annunciation has its own day, also in the great fast.
        final a = DateTime(y, 3, 25 + (old ? 13 : 0));
        expect(churchDay(a, old: old).name, contains('Annunciation'));
        // The fast of the Apostles ends with their feast.
        expect(churchDay(DateTime(y, 6, 29 + (old ? 13 : 0)), old: old).name, contains('Peter and Paul'));
      }
    }
  });

  Future<Family> home() async {
    final f = Family(null);
    await f.load();
    await f.start(christian: false);
    for (final s in ['Supermarket', 'Pharmacy']) {
      f.put(f.mainId, 'shop', named(s), id: s);
    }
    return f;
  }

  test('far appointments, single days of a series', () async {
    final now = DateTime(2027, 1, 1), f = await home();
    for (final n in [12, 500, 1500]) {
      expect(nextFall(dayKey(plus(now, n)), '', now), plus(now, n));
    }
    expect(nextFall('2024-02-29', 'year', now), DateTime(2027, 2, 28));
    expect(nextFall('2027-01-31', 'month', DateTime(2027, 2, 1)), DateTime(2027, 2, 28));
    final id = f.saveEvent({'title': 'Football', 'day': '2027-01-06', 'rep': 'week', 'who': <String>[]}), e = f.main.items[id]!;
    f.saveEvent({'skip': ['2027-01-13']}, id: id);
    expect([for (var i = 0; i < 21; i++) if (f.eventsOn(plus(now, i)).contains(e)) i + 1], [6, 20]);
  });

  test('one intended purchase, however it is added', () async {
    clock = () => DateTime(2027, 1, 31, 10);
    final f = await home();
    final (a, was) = f.addToShopping('Aubergines', shop: 'Supermarket', qty: '2');
    expect(was, false);
    f.put(f.mainId, 'buy', {'cart': true}, id: a.id);
    for (final n in ['aubergine', 'Eggplant', 'AUBERGINES']) {
      final (b, again) = f.addToShopping(n, shop: 'Supermarket');
      expect((b.id, again, b.b('cart'), b.s('qty')), (a.id, true, true, '2'));
    }
    expect(f.addToShopping('Eggplant', shop: 'Pharmacy').$2, false);
    expect(f.main.of('buy').length, 2);
    expect({for (final n in ['Fresh coriander', 'Coriander seeds', 'Ground coriander', 'Fries', 'Crisps']) keyOf(n)}.length, 5);
    expect(keyOf('french fries'), 'Chips');
    // Chips are crisps in Canada. Chips on the list of an older version stay what they were: fries.
    expect(keyOf('chips'), 'Crisps');
    expect(label(Item('x', 'buy', {'title': ('Chips', '1'), 'g': ('Chips', '1')})), 'Fries');
    expect([tr('Pita'), keyOf('pita'), tr('Flat bread'), keyOf('markouk'), tr('Shrimps'), tr('Yoghurt')], ['Lebanese bread', 'Pita', 'Markouk', 'Flat bread', 'Shrimps', 'Yoghurt']);
    expect(keyOf('هامور'), 'Grouper');
    expect(splitQuantity('2 L milk'), ('Milk', '2 L'));
    expect(splitQuantity('7 up'), ('7 up', ''));
    expect(findGoods('coriander').take(3), contains('Fresh coriander'));
    expect(findGoods('milk').first, 'Milk');
    // Monthly things keep the day of the month.
    final (m, _) = f.addToShopping('Coffee', shop: 'Supermarket', every: 31, rep: 'month');
    f.finishShopping([m], clock());
    expect(m.s('until'), '2027-02-28');
    f.finishShopping([m], DateTime(2027, 3, 1));
    expect(m.s('until'), '2027-03-31');
    // What was bought can be asked for again, and knows its shop.
    final (p, _) = f.addToShopping('Plasters', shop: 'Pharmacy');
    f.finishShopping([p], clock());
    expect(f.main.of('buy').any((i) => i.s('title') == 'Plasters'), false);
    expect(f.shopFor('plasters'), 'Pharmacy');
    expect(f.shopFor('Something new'), '', reason: 'nobody has to clear out a shop that does not have it');
    expect(f.shopFor('Steak'), 'Supermarket');
    f.put(f.mainId, 'shop', {'title': 'Ali', 'cats': ['Butcher']}, id: 'ali');
    expect(f.shopFor('Steak'), 'ali', reason: 'the special shop is better');
    expect(isShop(f.main.items['ali']!), true);
    f.put(f.mainId, 'shop', {'title': 'Our bank', 'cats': ['office']}, id: 'bank');
    expect((f.shops.length, f.places.length), (3, 4));
    expect(f.recent(clock()), contains(tr('Plasters')));
    expect(f.addToShopping('Plasters', shop: 'Pharmacy').$2, false);
    expect(f.main.of('buy').where((i) => i.s('title') == 'Plasters').length, 1);
    clock = DateTime.now;
  });

  test('a bill keeps the 31st, and a missed month is not skipped', () async {
    final f = await home(), n = f.main.items[f.put(f.mainId, 'need', {'title': 'Rent', 'type': 'due', 'due': '2027-01-31', 'rep': 'month', 'done': false})]!;
    f.finishNeed(n, DateTime(2027, 2, 2));
    expect(n.s('due'), '2027-02-28');
    final s = f.finishNeed(n, DateTime(2027, 4, 5));
    expect(n.s('due'), '2027-03-31');
    expect(f.needs(done: true).length, 2);
    f.undo(s);
    expect((n.s('due'), f.needs(done: true).length), ('2027-02-28', 1));
  });

  test('the bag is packed for the next school day', () async {
    final f = await home();
    expect(f.bagDay(DateTime(2027, 1, 1, 15)), DateTime(2027, 1, 4)); // Friday afternoon: Monday
    f.setSchoolDays(79);
    expect(f.bagDay(DateTime(2027, 1, 1, 15)), DateTime(2027, 1, 3)); // Sunday to Thursday
    expect(f.bagDay(DateTime(2027, 1, 7, 9)), DateTime(2027, 1, 7));
  });

  test('undo takes back exactly its own action', () async {
    final f = await home();
    final a = f.put(f.mainId, 'need', {'title': 'A'}), b = f.put(f.mainId, 'need', {'title': 'B'});
    final s = f.step(() => f.put(f.mainId, 'need', {'x': true}, id: a));
    f.step(() => f.put(f.mainId, 'need', {'title': 'B2'}, id: b));
    f.undo(s);
    expect((f.main.items[a]!.gone, f.main.items[b]!.s('title')), (false, 'B2'));
    // Somebody else changed it after the step: that stays.
    final t = f.step(() => f.put(f.mainId, 'need', {'title': 'B3', 'done': true}, id: b));
    f.put(f.mainId, 'need', {'title': 'from Dad'}, id: b);
    f.undo(t);
    expect((f.main.items[b]!.s('title'), f.main.items[b]!.b('done')), ('from Dad', false));
  });

  group('on the device', () {
    late Directory d;
    setUp(() async => d = await Directory.systemTemp.createTemp('agenda'));
    tearDown(() => d.delete(recursive: true));
    String all() => [for (final f in d.listSync(recursive: true).whereType<File>()) '${f.path} ${String.fromCharCodes(f.readAsBytesSync())}'].join('\n');
    Future<Family> full() async {
      final f = Family(d);
      await f.load();
      await f.start(christian: false);
      f.savePerson({'name': 'Annabel', 'child': true});
      await f.saveNow();
      f.put(f.mainId, 'need', {'title': 'Secretlamp'});
      await f.saveNow();
      return f;
    }

    test('deleted is deleted, also after an interruption', () async {
      final f = await full();
      await File('${d.path}/damaged.json').writeAsString('Annabel');
      await File('${d.path}/other.txt').writeAsString('not ours');
      expect(all(), contains('Annabel'));
      f.changed();
      expect(await f.forget(), true);
      await Future<void>.delayed(const Duration(milliseconds: 700));
      expect(all(), isNot(contains('Annabel')));
      expect(all(), isNot(contains('Secretlamp')));
      expect(all(), contains('not ours'));
      final g = Family(d);
      await g.load();
      expect((g.ready, g.unreadable), (false, false));
      // Stopped in the middle: the mark is there, and so are the files.
      await full();
      await File('${d.path}/reset').writeAsString('reset');
      await File('${d.path}/family.json').delete();
      final h = Family(d);
      await h.load();
      expect(h.ready, false);
      expect(all(), isNot(contains('Annabel')));
    });

    test('a failed save never stops the next one, and a damaged file never replaces the good copy', () async {
      final f = await full(), block = Directory('${d.path}/family.json.new');
      await block.create();
      f.put(f.mainId, 'need', {'title': 'First'});
      expect(await f.saveNow(), false);
      expect(f.unsaved, true);
      f.put(f.mainId, 'need', {'title': 'Second'});
      await block.delete();
      expect(await f.saveNow(), true);
      expect(f.unsaved, false);
      var g = Family(d);
      await g.load();
      expect([for (final n in g.needs()) n.s('title')].toSet(), {'Secretlamp', 'First', 'Second'});
      expect(g.needs().length, 3);
      await g.saveNow();
      await File('${d.path}/family.json').writeAsString('{"half');
      g = Family(d);
      await g.load();
      expect(g.ready, true, reason: 'the previous copy is used');
      expect(await Vault(d).open(File('${d.path}/family.json.old').readAsBytesSync()), contains('Annabel'));
      await g.saveNow();
      expect(await Vault(d).open(File('${d.path}/family.json.old').readAsBytesSync()), contains('Annabel'));
      // Nothing can be read: the app says so and does not act as if it were new.
      await File('${d.path}/family.json').writeAsString('{"half');
      await File('${d.path}/family.json.old').writeAsString('');
      g = Family(d);
      await g.load();
      expect((g.ready, g.unreadable), (false, true));
      f.dispose();
    });

    test('the saved file is locked, and open files of earlier versions are changed over', () async {
      final f = await full();
      await f.saveNow();
      bool sees(String n) => latin1.decode(File('${d.path}/$n').readAsBytesSync()).contains('Annabel');
      expect(Vault.locked(File('${d.path}/family.json').readAsBytesSync()), true);
      expect(sees('family.json'), false);
      // As version 1.3.0 left it: open, with an open copy and an open damaged one.
      final plain = jsonEncode(f.toJson());
      await File('${d.path}/family.key').delete();
      for (final n in ['family.json', 'family.json.old', 'damaged.json']) {
        await File('${d.path}/$n').writeAsString(plain);
      }
      final g = Family(d);
      await g.load();
      expect((g.ready, g.unreadable, g.kids.single.s('name')), (true, false, 'Annabel'));
      for (final n in ['family.json', 'family.json.old', 'damaged.json']) {
        expect(sees(n), false, reason: n);
      }
      // The locked copy works as well, and the next version reads it.
      await File('${d.path}/family.json').writeAsBytes([1, 2, 3]);
      final h = Family(d);
      await h.load();
      expect(h.kids.single.s('name'), 'Annabel');
      // Interrupted in the middle of the change: the open file is still there and still good.
      await File('${d.path}/family.json').writeAsString(plain);
      await File('${d.path}/family.json.new').writeAsString('KJTF1 half');
      final i = Family(d);
      await i.load();
      expect((i.kids.single.s('name'), sees('family.json')), ('Annabel', false));
      // One changed bit is noticed.
      final b = File('${d.path}/family.json').readAsBytesSync();
      b[b.length ~/ 2] ^= 1;
      await expectLater(Vault(d).open(b), throwsA(anything));
      // Without the key it is not read, not deleted, and nothing is written over it until a new family begins.
      await i.saveNow();
      await File('${d.path}/family.key').writeAsString('k:AAAA');
      final k = Family(d);
      await k.load();
      expect((k.ready, k.unreadable), (false, true));
      expect(File('${d.path}/damaged.json').existsSync(), true);
      await k.start(christian: false);
      expect(await k.saveNow(), true);
      expect(File('${d.path}/family.key.old').existsSync(), true);
      final l = Family(d);
      await l.load();
      expect((l.ready, l.kids.length), (true, 0));
      await l.forget();
      expect(File('${d.path}/family.key.old').existsSync() || File('${d.path}/damaged.json').existsSync() || File('${d.path}/family.json.old').existsSync(), false);
    });

    test('the key is locked by the phone where it can be', () async {
      Vault.wrap = (t) async => t.split('').reversed.join();
      Vault.unwrap = (t) async => t.split('').reversed.join();
      addTearDown(() => Vault.wrap = Vault.unwrap = null);
      final f = await full();
      await f.saveNow();
      expect(File('${d.path}/family.key').readAsStringSync(), startsWith('a:'));
      final g = Family(d);
      await g.load();
      expect(g.kids.single.s('name'), 'Annabel');
      // The key store does not answer for a moment: nothing is lost, and the next try works.
      final ok = Vault.unwrap;
      Vault.unwrap = (t) async => throw const FormatException();
      final h = Family(d);
      await h.load();
      expect((h.ready, h.unreadable), (false, true));
      Vault.unwrap = ok;
      await h.load();
      expect((h.ready, h.kids.single.s('name')), (true, 'Annabel'));
    });

    test('the file of version 1.0.0 is read completely', () async {
      final f = await full();
      f.put(f.mainId, 'buy', {'title': 'Milk', 'shop': 'gone', 'qty': '2', 'every': 30, 'cart': true, 'until': ''});
      f.put(f.boxOf(f.kids.single)!.id, 'task', {'title': 'Make your bed', 'group': 'morning', 'days': 127});
      await f.setPin('2580');
      final j = f.toJson();
      for (final k in ['lent', 'paper', 'saved', 'remind', 'look', 'shade']) {
        j.remove(k);
      }
      await File('${d.path}/family.json').writeAsString(jsonEncode(j));
      final g = Family(d);
      await g.load();
      expect((g.ready, g.lent, g.kids.single.s('name'), g.schoolDays), (true, false, 'Annabel', 31));
      final milk = g.toBuy(DateTime.now(), shop: '').single;
      expect((milk.n('every'), milk.b('cart'), keyOfItem(milk)), (30, true, 'Milk'));
      expect(g.tasksOn(g.boxOf(g.kids.single)!, DateTime.now(), 'morning').length, 1);
      expect(await g.tryPin('2580'), true);
    });

    test('what 1.2.0 wrote becomes what this version knows, once', () async {
      final f = await full(), k = f.kids.single, b = f.boxOf(k)!.id;
      final w = f.put(b, 'wish', {'title': 'Ball', 'when': 'birthday'});
      f.put(f.mainId, 'gift', {'bought': true, 'for': k.id, 'note': 'blue'}, id: w);
      f.put(f.mainId, 'wish', {'title': 'Scarf', 'when': 'name', 'for': 'mum'});
      final n = f.put(f.mainId, 'need', {'title': 'Water bill', 'g': 'Water bill', 'due': '2027-02-12', 'rep': 'month', 'done': false});
      f.put(f.mainId, 'shop', {'title': 'Supermarket', 'g': 'Supermarket'});
      await f.saveNow();
      for (var i = 0; i < 2; i++) {
        final g = Family(d);
        await g.load();
        expect(g.boxOf(g.kids.single)!.of('wish'), isEmpty);
        expect({for (final x in g.main.of('gift')) x.s('title')}, {'Ball', 'Scarf'});
        expect((g.main.items[w]!.b('bought'), g.main.items[w]!.s('note'), g.main.items[w]!.b('idea')), (true, 'blue', true));
        expect((g.main.items[n]!.s('rep'), g.needs().length), ('', 2));
        expect(sells(g.shops.single), contains('Meat'));
        await g.saveNow();
      }
    });

    test('a phone that was lent stays closed for the parents’ side', () async {
      final f = await full(), kid = f.kids.single;
      await f.setPin('2580');
      expect(await f.lend(kid), true);
      var g = Family(d);
      await g.load();
      expect((g.lent, g.kidNow), (true, kid.id));
      await g.removePerson(kid.id);
      await g.saveNow();
      expect((g.lent, g.kidNow), (true, ''));
      g = Family(d);
      await g.load();
      expect(g.lent, true);
      expect(await g.tryPin('1111'), false);
      expect(g.lent, true);
      expect(await g.tryPin('2580'), true);
      expect(g.lent, false);
      // Writing to a child that is gone does nothing.
      g.put('no such box', 'task', {'title': 'x'});
    });
  });

  test('every grocery is there once, and every other name leads to it', () {
    final n = [for (final (g, l) in goods) if (g != 'Fasting food' && g != 'Electronics') ...l];
    expect(n.length, n.toSet().length);
    expect(n.map((x) => bare(x)).toSet().length, n.length);
    for (final e in alsoCalled.entries) {
      expect(everything.contains(e.key), true, reason: e.key);
      for (final a in e.value) {
        expect(keyOf(a), e.key, reason: a);
      }
    }
  });

  test('typing, favourite lists, new names and who brings it', () async {
    expect(splitMany('milk, eggs,2 bread'), ['milk', 'eggs', '2 bread']);
    expect(splitMany('1,5 kg flour'), ['1,5 kg flour']);
    expect(findPlaces('tenn').first, 'Tennis');
    final f = Family(null);
    await f.load();
    await f.start(christian: true);
    // A list of an older version keeps its thing, under the new name.
    f.put(f.mainId, 'buy', {'title': 'Parmesan', 'g': 'Parmesan', 'shop': ''}, id: 'old');
    expect(label(f.main.items['old']!), 'Parmigiano Reggiano');
    expect(f.addToShopping('Parmesan').$2, true);
    expect(f.addToShopping('Parmigiano Reggiano').$2, true);
    expect(f.addToShopping('Prosciutto').$2, false);
    expect(f.addToShopping('Prosciutto di Parma').$2, true);
    final id = f.put(f.mainId, 'fav', {'title': 'Weekly', 'goods': [DayOfFamily.favOf('Milk', '2 L'), DayOfFamily.favOf('Grandma flour', '')]});
    final a = f.useFav(f.main.items[id]!);
    expect(f.onList('Milk')!.s('qty'), '2 L');
    expect(f.onList('Grandma flour'), isNotNull);
    f.undo(a);
    expect(f.toBuy(clock()).any((i) => i.s('title') == 'Grandma flour'), false);
    // What is bought often comes first.
    for (var n = 0; n < 2; n++) {
      f.finishShopping([f.addToShopping('Bread').$1], clock());
    }
    f.finishShopping([f.addToShopping('Butter').$1], clock());
    expect(f.recent(clock()).first, 'Bread');
    f.saveSettings({'hide': ['Baby']});
    expect(f.hidden, {'Baby'});
  });

  test('several days a week, times of their own, amounts, names and faces', () async {
    // Monday and Thursday; 11 February 2027 is a Thursday.
    expect(falls('2027-02-11', 'week', DateTime(2027, 2, 15), days: 9), true);
    expect(falls('2027-02-11', 'week', DateTime(2027, 2, 18), days: 9), true);
    expect(falls('2027-02-11', 'week', DateTime(2027, 2, 16), days: 9), false);
    expect(falls('2027-02-11', 'week', DateTime(2027, 2, 8), days: 9), false);
    expect([stepped('', 1), stepped('2', -1), stepped('', -1), stepped('500 g', 1), stepped('250 g', -1), stepped('1 kg', 1), stepped('a big one', 1)], ['2', '', null, '750 g', null, '2 kg', 'a big one']);
    final f = Family(null);
    await f.load();
    await f.start(christian: true);
    final dad = f.savePerson({'name': 'Dad', 'child': false}), a = f.savePerson({'name': 'Anna', 'child': true}), l = f.savePerson({'name': 'Luke', 'child': true});
    final ab = f.boxOf(f.person(a)!)!, lb = f.boxOf(f.person(l)!)!;
    final e = f.main.items[f.saveEvent({'title': 'Judo', 'who': [a], 'day': '2027-02-11', 'time': '16:00', 'end': '', 'rep': 'week', 'days': 9, 'times': ['4 17:30 18:30']})]!;
    expect(timesOn(e, DateTime(2027, 2, 15)), ('16:00', ''));
    expect(timesOn(e, DateTime(2027, 2, 18)), ('17:30', '18:30'));
    expect(nextOf(e, DateTime(2027, 2, 12)), DateTime(2027, 2, 15));
    expect(isOn(ab.items[e.id]!, DateTime(2027, 2, 15)), true);
    expect(lb.items[e.id], null);
    // Work stays with the parents until they want to show it.
    final w = f.saveEvent({'title': 'Meeting', 'who': <String>[], 'day': '2027-02-11', 'time': '', 'rep': '', 'type': 'work'});
    expect(ab.items[w], null);
    f.saveEvent({'show': true}, id: w);
    expect(ab.items[w]?.gone, false);
    f.saveEvent({'show': false}, id: w);
    expect(ab.items[w]?.gone, true);
    // Several people, and how an earlier version reads it.
    final n = f.main.items[f.put(f.mainId, 'need', {'title': 'Shelf', ...putWho([dad, a])})]!;
    expect([n.s('who'), ...whoOf(n), f.namesOf(n)], [dad, dad, a, 'Dad, Anna']);
    f.put(f.mainId, 'need', putWho(const [], had: n), id: n.id);
    expect(whoOf(n), isEmpty);
    expect([f.namedIn('Fix Luke’s cabinet')?.id, f.namedIn("fix luke's cabinet")?.id, f.namedIn('a present for Anna')?.id, f.namedIn('lukewarm water'), f.namedIn('Annabelle’s shop')], [l, l, a, null, null]);
    expect([f.splitFor('shoes for Luke'), f.splitFor('food for the cat')], [('shoes', 'Luke'), ('food for the cat', '')]);
    // A chore of two: one of them ticks it, and it is done.
    for (final b in [ab, lb]) {
      f.put(b.id, 'task', {'title': 'Tidy', 'group': 'chore', 'days': 127, 'team': true}, id: 'team1');
    }
    final k = 'd:${dayKey(clock())}';
    f.tickTask(ab, ab.items['team1']!, k, true);
    expect(lb.items['team1']!.b(k), true);
    f.tickTask(lb, lb.items['team1']!, k, false);
    expect(ab.items['team1']!.b(k), false);
    // The amount that was bought twice comes by itself.
    for (var i = 0; i < 2; i++) {
      f.finishShopping([f.addToShopping('Bread', qty: '2').$1], clock());
    }
    expect(f.addToShopping('Bread').$1.s('qty'), '2');
    f.stepGood(f.onList('Bread')!, 1);
    expect(f.onList('Bread')!.s('qty'), '3');
    // A child chooses its own face and changes nothing else of itself.
    expect(childMay({'i': 'face', 'k': 'face', 't': '1', 'f': {'n': 21, 'name': 'x'}}, ab)?['f'], {'n': 21});
    expect(childMay({'i': 'other', 'k': 'face', 't': '1', 'f': {'n': 21}}, ab), null);
    expect(childMay({'i': 'profile', 'k': 'profile', 't': '1', 'f': {'name': 'x'}}, ab), null);
  });

  test('undo', () async {
    final f = Family(null);
    await f.load();
    await f.start(christian: true);
    f.step(() => f.put(f.mainId, 'need', {'title': 'Tap'}, id: 'n'));
    f.step(() => f.put(f.mainId, 'need', {'title': 'Door'}, id: 'n'));
    f.undo();
    expect(f.main.items['n']!.s('title'), 'Tap');
    f.undo();
    expect(f.main.of('need'), isEmpty);
  });

  group('a family with several phones', () {
    late Process web;
    late Directory tmp;
    late String url;
    var offline = false;
    final seen = StringBuffer();
    Post post() => (b) async {
          if (offline) throw const SocketException('no internet');
          final r = await postTo(url, b);
          seen.write(jsonEncode(b));
          seen.write(jsonEncode(r.$2));
          return r;
        };
    Future<Family> phone(String n) async {
      final f = Family(await Directory('${tmp.path}/$n').create(), post: post())..sendAfter = const Duration(hours: 1);
      await f.load();
      return f;
    }

    setUpAll(() async {
      tmp = await Directory.systemTemp.createTemp('family');
      final s = await ServerSocket.bind('127.0.0.1', 0), port = s.port;
      await s.close();
      url = 'http://127.0.0.1:$port/';
      web = await Process.start('php', ['-S', '127.0.0.1:$port', 'test/website_example.php'], environment: {'FA_DB': '${tmp.path}/web.db'});
      web.stderr.drain<void>();
      web.stdout.drain<void>();
      await Future<void>.delayed(const Duration(seconds: 2));
    });
    tearDownAll(() => web.kill());

    test('join, share, hide, remove, recover', () async {
      final mum = await phone('mum');
      await mum.start(christian: true);
      final luke = mum.savePerson({'name': 'Luke', 'child': true, 'color': 1}), mary = mum.savePerson({'name': 'Mary', 'child': true, 'color': 2});
      final lukeBox = mum.boxOf(mum.person(luke)!)!.id, maryBox = mum.boxOf(mum.person(mary)!)!.id;
      final wish = mum.put(lukeBox, 'deed', {'title': 'Football', 'day': '2027-02-10'});
      mum.put(mum.mainId, 'gift', {'bought': true, 'for': luke, 'secretword': 'BOUGHTITALREADY'}, id: wish);
      mum.put(maryBox, 'homework', {'title': 'Maths of Mary', 'due': '2027-02-10'});
      mum.saveEvent({'title': 'Vespers', 'day': '2027-02-10', 'time': '18:30', 'who': <String>[]});
      mum.saveEvent({'title': 'Dentist of Mary', 'day': '2027-02-10', 'time': '15:30', 'who': [mary]});
      final code = await mum.turnOn('Phone of Mum');
      await mum.sync();
      expect(mum.state, SyncState.fine);

      // Dad joins as a parent.
      final dad = await phone('dad'), c1 = randomBytes(20);
      await dad.offer(c1);
      expect(await dad.letIn(c1), false);
      await mum.welcome(c1, name: 'Phone of Dad');
      expect(await dad.letIn(c1), true);
      expect(dad.kids.map((k) => k.s('name')), ['Luke', 'Mary']);
      expect(dad.boxes[lukeBox]!.items[wish]!.s('title'), 'Football');
      expect(dad.main.items[wish]!.b('bought'), true);

      // Dad lets Luke's phone in.
      final boy = await phone('luke'), c2 = randomBytes(20);
      await boy.offer(c2);
      await dad.welcome(c2, name: 'Phone of Luke', kid: luke);
      expect(await boy.letIn(c2), true);
      expect(boy.role, 'child');
      expect(boy.boxes.keys, [lukeBox]);
      expect(boy.boxes[lukeBox]!.of('event').map((e) => e.s('title')), ['Vespers']);
      expect(boy.settings!.s('name'), 'Luke');
      await boy.saveNow();
      final kept = await Vault(Directory('${tmp.path}/luke')).open(await File('${tmp.path}/luke/family.json').readAsBytes());
      for (final w in ['BOUGHT', 'bought', 'gift', 'Mary', 'Dentist', 'Maths', maryBox, mum.mainId]) {
        expect(kept.contains(w), false, reason: 'the phone of Luke must not hold "$w"');
      }

      // Luke asks; a parent answers. Luke cannot answer himself, nor give himself stars.
      final ask = boy.put(lukeBox, 'ask', {'text': 'glue stick', 'state': 'yes'});
      boy.put(lukeBox, 'star', {'n': 50});
      await boy.sync();
      await mum.sync();
      expect(mum.boxes[lukeBox]!.items[ask]!.s('text'), 'glue stick');
      expect(mum.boxes[lukeBox]!.items[ask]!.s('state'), '');
      expect(mum.boxes[lukeBox]!.of('star'), isEmpty);
      mum.put(lukeBox, 'ask', {'state': 'no'}, id: ask);
      await mum.sync();
      await boy.sync();
      expect(boy.boxes[lukeBox]!.items[ask]!.s('state'), 'no');

      // Changes at the same time, without internet.
      final n = mum.put(mum.mainId, 'need', {'title': 'Tap', 'done': false});
      await mum.sync();
      await dad.sync();
      offline = true;
      mum.put(mum.mainId, 'need', {'title': 'Kitchen tap'}, id: n);
      dad.put(dad.mainId, 'need', {'done': true}, id: n);
      final only = dad.put(dad.mainId, 'need', {'title': 'Lamp'});
      await dad.sync();
      expect(dad.state, SyncState.offline);
      offline = false;
      for (final f in [dad, mum, dad]) {
        await f.sync();
      }
      for (final f in [mum, dad]) {
        expect([f.main.items[n]!.s('title'), f.main.items[n]!.b('done'), f.main.items[only]!.s('title')], ['Kitchen tap', true, 'Lamp']);
      }
      String all(Family f) => jsonEncode([for (final b in f.boxes.values.toList()..sort((a, b) => a.id.compareTo(b.id))) [for (final o in b.all()) jsonEncode(o)]..sort()]);
      expect(all(mum), all(dad));

      // Both put the same thing on the list without internet, and both say yes to the same question.
      offline = true;
      final shop = mum.put(mum.mainId, 'shop', {'title': 'Shop'}, id: 'shop1');
      dad.put(dad.mainId, 'shop', {'title': 'Shop'}, id: 'shop1');
      mum.addToShopping('Milk', shop: shop, qty: '2 L');
      dad.addToShopping('milk', shop: shop);
      offline = false;
      for (final f in [dad, mum, dad]) {
        await f.sync();
      }
      for (final f in [mum, dad]) {
        expect(f.main.of('buy').where((i) => keyOfItem(i) == 'Milk').length, 1);
      }

      // The app is closed and opened again.
      final again = Family(Directory('${tmp.path}/dad'), post: post());
      await again.load();
      expect(all(again), all(dad));
      expect(again.shared, true);

      // A new child, made by one parent, reaches the other.
      final elias = mum.savePerson({'name': 'Elias', 'child': true, 'color': 3});
      mum.put(mum.boxOf(mum.person(elias)!)!.id, 'task', {'title': 'Tidy toys', 'group': 'chore', 'days': 127});
      await mum.sync();
      await dad.sync();
      expect(dad.boxOf(dad.person(elias)!)!.of('task').single.s('title'), 'Tidy toys');

      // Luke loses his phone.
      final d = mum.devices.firstWhere((d) => d.s('for') == luke).id;
      await mum.removeDevice(d);
      mum.put(lukeBox, 'homework', {'title': 'New after the loss', 'due': '2027-02-11'});
      await mum.sync();
      await boy.sync();
      expect(boy.state, SyncState.removed);
      expect(boy.ready, false, reason: 'the lost phone forgets everything');
      await dad.sync();
      expect(dad.boxes[lukeBox]!.of('homework').single.s('title'), 'New after the loss');

      // Dad's phone goes too; the old locks no longer open anything new.
      final oldKeys = {for (final r in dad.rings.entries) r.key: Set.of(r.value.keys)};
      await mum.removeDevice(dad.me.id);
      for (final b in mum.rings.keys) {
        expect(mum.rings[b]!.keys.toSet().difference(oldKeys[b] ?? {}), isNotEmpty);
      }
      await dad.sync();
      expect(dad.state, SyncState.removed);
      mum.put(mum.mainId, 'buy', {'title': 'Bread'});
      await mum.sync();
      expect(mum.state, SyncState.fine);

      // All phones are lost; the paper opens the family on a new one.
      final fresh = await phone('new');
      await fresh.recover(readCode(prettyCode(code))!, 'New phone');
      expect(fresh.state, SyncState.fine);
      expect([for (final i in fresh.main.of('buy')) i.s('title')], contains('Bread'));
      expect(fresh.kids.length, 3);
      expect(fresh.boxes[lukeBox]!.of('homework').length, 1);
      await fresh.removeDevice(mum.me.id);
      expect(fresh.devices.length, 2);

      // A new paper code replaces the old one, and works.
      final code2 = await fresh.newPaper();
      final x = await phone('x');
      await expectLater(x.recover(readCode(code)!, 'x'), throwsA(anything));
      final y = await phone('y');
      await y.recover(readCode(code2)!, 'y');
      expect(y.kids.length, 3);
      await fresh.sync();
      y.put(y.mainId, 'need', {'title': 'From y'});
      await y.sync();
      await fresh.sync();
      expect(fresh.main.of('need').any((i) => i.s('title') == 'From y'), true);

      // A child leaves the app; then everything online is deleted.
      await fresh.removePerson(elias);
      await fresh.sync();
      await y.sync();
      expect(y.kids.length, 2);
      await fresh.deleteOnline();
      expect(fresh.kids.length, 2);
      expect(fresh.boxes[fresh.person(luke)!.s('box')]!.of('homework').length, 1);
      final z = await fresh.turnOn('again');
      expect(z.length, 32);
      expect(fresh.state, SyncState.fine);

      // Nothing readable ever went over the line.
      for (final w in ['Football', 'Luke', 'Vespers', 'BOUGHTITALREADY', 'glue', 'Kitchen tap', 'Phone of', 'Bread', code]) {
        expect(seen.toString().contains(w), false, reason: 'readable on the way: $w');
      }
    }, timeout: const Timeout(Duration(minutes: 5)));

    String everythingIn(Family f) => jsonEncode([for (final b in f.boxes.values.toList()..sort((a, b) => a.id.compareTo(b.id))) [for (final i in b.items.values) for (final e in i.f.entries) '${i.id} ${e.key} ${jsonEncode(e.value.$1)} ${e.value.$2}']..sort()]);

    test('two devices for several people, and what each may hold', () async {
      final mum = await phone('m3');
      await mum.start(christian: false);
      final a = mum.savePerson({'name': 'Anna', 'child': true}), b = mum.savePerson({'name': 'Ben', 'child': true}), c = mum.savePerson({'name': 'Clara', 'child': true});
      for (final k in [a, b, c]) {
        mum.put(mum.boxOf(mum.person(k)!)!.id, 'homework', {'title': 'Work of ${mum.nameOf(k)}', 'due': '2027-02-10'});
      }
      mum.put(mum.mainId, 'gift', {'title': 'Surprise', 'for': a, 'idea': true});
      await mum.setPin('2580');
      await mum.turnOn('m');
      // The computer of two children.
      final pc = await phone('pc'), c1 = randomBytes(20);
      await pc.offer(c1);
      await mum.welcome(c1, name: 'PC', kid: '$a,$b');
      expect(await pc.letIn(c1), true);
      expect((pc.role, pc.asking, pc.boxes.length), ('child', true, 2));
      await pc.saveNow();
      final kept = await Vault(Directory('${tmp.path}/pc')).open(await File('${tmp.path}/pc/family.json').readAsBytes());
      for (final w in ['Clara', 'Surprise', mum.mainId, mum.boxOf(mum.person(c)!)!.id, '"h"']) {
        expect(kept.contains(w), false, reason: w);
      }
      final bb = mum.boxOf(mum.person(b)!)!.id, ab = mum.boxOf(mum.person(a)!)!.id;
      pc.come(bb);
      expect((pc.asking, pc.settings!.s('name')), (false, 'Ben'));
      pc.put(bb, 'homework', {'title': 'Science', 'due': '2027-02-12', 'by': 'child', 'done': false});
      pc.come(ab);
      pc.put(ab, 'deed', {'title': 'Call grandma', 'by': 'child', 'done': true, 'day': '2027-02-10'});
      await pc.sync();
      await mum.sync();
      expect(mum.boxes[bb]!.of('homework').map((h) => h.s('title')), contains('Science'));
      expect(mum.boxes[ab]!.of('deed').single.b('done'), true);
      // The tablet of everyone: it starts closed, and the PIN of Mum opens it.
      final tab = await phone('tab'), c2 = randomBytes(20);
      await tab.offer(c2);
      await mum.welcome(c2, name: 'Tablet', all: true);
      expect(await tab.letIn(c2), true);
      expect((tab.parent, tab.asking, tab.everyone, tab.kids.length), (true, true, true, 3));
      expect(await tab.tryPin('1111'), false);
      expect(await tab.tryPin('2580'), true);
      expect(tab.asking, false);
      await tab.leave();
      expect(tab.asking, true);
      await tab.lend(tab.kids.last);
      expect((tab.asking, tab.lent), (false, true));
      // Taken out: both locks are changed, the computer forgets.
      await mum.removeDevice(pc.me.id);
      await pc.sync();
      expect(pc.ready, false);
      await tab.sync();
      mum.put(bb, 'homework', {'title': 'After', 'due': '2027-02-13'});
      await mum.sync();
      await tab.sync();
      expect(everythingIn(tab), everythingIn(mum));
    }, timeout: const Timeout(Duration(minutes: 5)));

    test('a change goes out with one question, and one that is made meanwhile does not wait', () async {
      final ops = <String>[];
      void Function()? during;
      Post slow() => (b) async {
            ops.add('${b['op']}');
            final d = during;
            during = null;
            d?.call();
            await Future<void>.delayed(const Duration(milliseconds: 150));
            return postTo(url, b);
          };
      Future<Family> one(String n) async {
        final f = Family(await Directory('${tmp.path}/$n').create(), post: slow())..sendAfter = const Duration(milliseconds: 100);
        await f.load();
        return f;
      }

      final mum = await one('m9');
      await mum.start(christian: false);
      await mum.turnOn('m');
      final dad = await one('d9'), c = randomBytes(20);
      await dad.offer(c);
      await mum.welcome(c, name: 'd');
      await dad.letIn(c);
      for (var i = 0; i < 3; i++) {
        await mum.sync();
        await dad.sync();
      }
      await Future<void>.delayed(const Duration(seconds: 2));
      ops.clear();
      await dad.sync(show: false);
      expect(ops, ['pull'], reason: 'nothing new: one question');
      ops.clear();
      late String late;
      during = () => late = mum.put(mum.mainId, 'need', {'title': 'Second', 'due': ''});
      final a = mum.put(mum.mainId, 'need', {'title': 'First', 'due': ''});
      mum.changed();
      // Nobody presses anything.
      await Future<void>.delayed(const Duration(milliseconds: 400));
      expect(ops.first, 'push');
      await Future<void>.delayed(const Duration(seconds: 3));
      expect((ops.length <= 4, mum.waiting, mum.state), (true, 0, SyncState.fine), reason: '$ops');
      await dad.sync(show: false);
      expect((dad.main.items[a]?.s('title'), dad.main.items[late]?.s('title')), ('First', 'Second'));
      mum.dispose();
      dad.dispose();
    }, timeout: const Timeout(Duration(minutes: 3)));

    test('everything that is added reaches the others, and they are told', () async {
      final mum = await phone('m10');
      await mum.start(christian: true);
      final k = mum.savePerson({'name': 'Kim', 'child': true}), kb = mum.boxOf(mum.person(k)!)!.id;
      mum.put(mum.mainId, 'need', {'title': 'Was there before', 'due': ''});
      await mum.turnOn('m');
      final dad = await phone('d10'), kim = await phone('k10'), c = randomBytes(20), c2 = randomBytes(20);
      final told = <String>[];
      dad.onNews = () {
        fam = dad;
        final n = takeNews(DateTime(2027, 2, 10, 8));
        if (n != null) told.addAll([n.$1, ...n.$2.split('\n')]);
      };
      await dad.offer(c);
      await mum.welcome(c, name: 'Phone of Dad');
      await dad.letIn(c);
      await kim.offer(c2);
      await mum.welcome(c2, name: 'Phone of Kim', kid: k);
      await kim.letIn(c2);
      await mum.sync();
      await dad.sync();
      expect(told, isEmpty, reason: 'a phone that joins is not told what was there');
      // A shop, a cut of meat, a product, a thing of their own with its picture, a place, a plan, homework, something to fix.
      final box = mum.mainId, shop = mum.put(box, 'shop', {'title': 'Butcher of the square', 'g': '', 'kinds': ['butcher'], 'addr': 'Main street 1'});
      for (final (t, s) in [('Lamb chops', shop), ('Milk', ''), ('Grandma’s special flour', '')]) {
        mum.put(box, 'buy', {'title': t, 'shop': s, 'qty': '2', 'cart': false, 'until': '', 'every': 0, 'x': false});
      }
      mum.put(box, 'pic', {'p': 'flour'}, id: 'pic:grandma’s special flour');
      mum.saveEvent({'title': 'Dentist', 'day': '2027-02-11', 'time': '15:30', 'who': <String>[]});
      mum.saveEvent({'title': 'Long ago', 'day': '2026-02-11', 'who': <String>[]});
      mum.put(kb, 'homework', {'title': 'Maths', 'due': '2027-02-11'});
      mum.put(kb, 'task', {'title': 'Make the bed', 'group': 'morning', 'days': 127});
      mum.put(box, 'need', {'title': 'Tap drips', 'type': 'broken', 'due': '', 'done': false});
      mum.saveSettings({'school': 31});
      await mum.sync();
      await dad.sync(show: false);
      expect(everythingIn(dad), everythingIn(mum));
      expect(told.first, 'New from m');
      final t = told.join(' | ');
      for (final w in ['Butcher of the square', 'Lamb chops', 'Milk', 'Grandma’s special flour', 'Dentist', '15:30', 'Kim: Maths', 'Tap drips']) {
        expect(t, contains(w));
      }
      for (final w in ['Long ago', 'bed', 'Was there before']) {
        expect(t, isNot(contains(w)));
      }
      // Nobody is told what he did himself, and nothing twice.
      told.clear();
      dad.put(box, 'need', {'title': 'Mine', 'due': '', 'done': false});
      await dad.sync();
      await dad.sync();
      expect(told, isEmpty);
      await kim.sync();
      kim.put(kb, 'ask', {'text': 'Glue stick', 'day': '2027-02-10'});
      await kim.sync();
      await dad.sync();
      expect(told, ['New from Phone of Kim', 'Kim asks: Glue stick']);
    }, timeout: const Timeout(Duration(minutes: 5)));

    test('changed on two phones: the newest stands, the other can come back; deleted stays deleted', () async {
      final mum = await phone('m4');
      await mum.start(christian: false);
      await mum.turnOn('m');
      final dad = await phone('d4'), c = randomBytes(20);
      await dad.offer(c);
      await mum.welcome(c, name: 'd');
      await dad.letIn(c);
      final e = mum.saveEvent({'title': 'Dentist', 'day': '2027-02-10', 'time': '15:00', 'place': '', 'who': <String>[]});
      await mum.sync();
      await dad.sync();
      offline = true;
      dad.saveEvent({'time': '16:00'}, id: e);
      dad.saveEvent({'place': 'Main street'}, id: e);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      mum.saveEvent({'time': '17:00'}, id: e);
      offline = false;
      await mum.sync();
      await dad.sync();
      await mum.sync();
      for (final f in [mum, dad]) {
        expect((f.main.items[e]!.s('time'), f.main.items[e]!.s('place')), ('17:00', 'Main street'));
      }
      expect((mum.clashes.length, dad.clashes.length), (0, 1));
      expect((dad.clashes.single.field, dad.clashes.single.other), ('time', '16:00'));
      dad.settle(dad.clashes.single, other: true);
      await dad.sync();
      await mum.sync();
      expect((mum.main.items[e]!.s('time'), dad.clashes.length), ('16:00', 0));
      // Dad's phone sleeps. Mum deletes; Dad changes the same thing later without knowing.
      offline = true;
      mum.saveEvent({'x': true}, id: e);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      dad.saveEvent({'time': '18:00'}, id: e);
      offline = false;
      for (final f in [mum, dad, mum]) {
        await f.sync();
      }
      for (final f in [mum, dad]) {
        expect(f.main.items[e]!.gone, true);
      }
      expect(everythingIn(mum), everythingIn(dad));
    }, timeout: const Timeout(Duration(minutes: 5)));

    test('a phone that lost something notices it and repairs it', () async {
      final mum = await phone('m5');
      await mum.start(christian: false);
      final k = mum.savePerson({'name': 'Kim', 'child': true}), kb = mum.boxOf(mum.person(k)!)!.id;
      await mum.turnOn('m');
      final dad = await phone('d5'), c = randomBytes(20);
      await dad.offer(c);
      await mum.welcome(c, name: 'd');
      await dad.letIn(c);
      final a = mum.put(mum.mainId, 'need', {'title': 'Lamp'}), t = mum.put(kb, 'task', {'title': 'Bed', 'group': 'morning', 'days': 127, 'd:${dayKey(DateTime.now())}': true});
      for (var i = 0; i < 3; i++) {
        await mum.sync();
        await dad.sync();
      }
      expect(dad.compared.keys.toSet(), {mum.mainId, kb}, reason: 'both hold the same and know it');
      // Dad's phone loses two things; Mum's phone loses one that only Dad still has.
      dad.main.items.remove(a);
      dad.boxes[kb]!.items.remove(t);
      final only = mum.put(mum.mainId, 'need', {'title': 'Door'});
      await mum.sync();
      await dad.sync();
      mum.main.items.remove(only);
      for (final f in [mum, dad]) {
        f.told.clear();
        f.compared.clear();
      }
      for (var i = 0; i < 4; i++) {
        await mum.sync();
        await dad.sync();
      }
      expect((dad.main.items[a]?.s('title'), dad.boxes[kb]!.items[t]?.s('title'), mum.main.items[only]?.s('title')), ('Lamp', 'Bed', 'Door'));
      expect(everythingIn(mum), everythingIn(dad));
      expect((mum.state, dad.state), (SyncState.fine, SyncState.fine));
    }, timeout: const Timeout(Duration(minutes: 5)));

    test('bad internet for days: lost questions, lost answers, restarts, and still everyone holds the same', () async {
      final r = Random(20270101);
      var bad = false;
      Post shaky() => (b) async {
            if (bad && r.nextInt(5) == 0) throw const SocketException('nothing arrived');
            final a = await postTo(url, b);
            if (bad && r.nextInt(5) == 0) throw const SocketException('the answer was lost');
            return a;
          };
      Future<Family> open(String n) async {
        final f = Family(await Directory('${tmp.path}/$n').create(), post: shaky());
        await f.load();
        return f;
      }

      final all = <Family>[await open('s0')];
      await all[0].start(christian: false);
      final k = all[0].savePerson({'name': 'Kim', 'child': true}), kb = all[0].boxOf(all[0].person(k)!)!.id;
      await all[0].turnOn('s0');
      for (final (n, kid) in [('s1', ''), ('s2', ''), ('s3', k)]) {
        final f = await open(n), c = randomBytes(20);
        await f.offer(c);
        await all[0].welcome(c, name: n, kid: kid);
        expect(await f.letIn(c), true);
        all.add(f);
      }
      bad = true;
      final written = <String>{}, deleted = <String>{}, ids = <String>[];
      for (var i = 0; i < 260; i++) {
        final n = r.nextInt(4), f = all[n];
        if (n == 3) {
          final h = f.put(kb, 'homework', {'title': 'Kim $i', 'due': '2027-02-10', 'done': false, 'by': 'child'});
          written.add(h);
        } else if (ids.isNotEmpty && r.nextInt(3) == 0) {
          final id = ids[r.nextInt(ids.length)];
          // Not every phone knows every thing yet.
          if (f.main.items.containsKey(id)) {
            if (r.nextInt(3) == 0) {
              f.put(f.mainId, 'need', {'x': true}, id: id);
              deleted.add(id);
            } else {
              f.put(f.mainId, 'need', {'title': 'changed $i', 'done': r.nextBool()}, id: id);
            }
          }
        } else {
          final id = f.put(f.mainId, 'need', {'title': 'thing $i', 'done': false});
          ids.add(id);
          written.add(id);
        }
        if (r.nextInt(3) == 0) await f.sync();
        if (r.nextInt(25) == 0) {
          // The app is closed in the middle and opened again.
          await f.saveNow();
          final again = await open('s$n');
          f.dispose();
          all[n] = again;
        }
      }
      bad = false;
      for (var i = 0; i < 3; i++) {
        for (final f in all) {
          await f.sync();
        }
      }
      for (final f in all) {
        expect((f.state, f.waiting), (SyncState.fine, 0));
      }
      expect(everythingIn(all[1]), everythingIn(all[0]));
      expect(everythingIn(all[2]), everythingIn(all[0]));
      for (final id in written) {
        final i = all[0].main.items[id] ?? all[0].boxes[kb]!.items[id];
        expect(i, isNotNull, reason: 'nothing that was written is lost');
        expect(i!.gone, deleted.contains(id));
      }
      final kid = all[3].boxes[kb]!, seen0 = all[0].boxes[kb]!;
      expect({for (final h in kid.of('homework')) h.id}, {for (final h in seen0.of('homework')) h.id});
      expect(all[0].mended.isEmpty && all[1].mended.isEmpty && all[2].mended.isEmpty, true, reason: 'nothing had to be repaired');
    }, timeout: const Timeout(Duration(minutes: 8)));

    test('lost answers and a busy website while starting, joining and taking out', () async {
      var lose = '', busy = 0;
      Post shaky() => (b) async {
            if (busy > 0) {
              busy--;
              return (503, const {});
            }
            final a = await postTo(url, b);
            if (b['op'] == lose) {
              lose = '';
              throw const SocketException('the answer was lost');
            }
            return a;
          };
      Future<Family> open(String n) async {
        final f = Family(await Directory('${tmp.path}/$n').create(), post: shaky())..pace = .01;
        await f.load();
        return f;
      }

      final mum = await open('l0');
      await mum.start(christian: false);
      lose = 'family.create';
      await expectLater(mum.turnOn('m'), throwsA(anything));
      expect(mum.shared, false);
      expect((await mum.turnOn('m')).length, 32, reason: 'the second try works');
      final n = mum.put(mum.mainId, 'need', {'title': 'Lamp'});
      busy = 2;
      await mum.sync();
      expect((mum.state, mum.waiting), (SyncState.fine, 0), reason: 'a moment of being busy is not even noticed');
      final dad = await open('l1'), c = randomBytes(20);
      await dad.offer(c);
      lose = 'device.add';
      await expectLater(mum.welcome(c, name: 'd'), throwsA(anything));
      await mum.welcome(c, name: 'd');
      expect(await dad.letIn(c), true);
      expect(dad.main.items[n]!.s('title'), 'Lamp');
      lose = 'device.remove';
      await expectLater(mum.removeDevice(dad.me.id), throwsA(anything));
      await mum.removeDevice(dad.me.id);
      mum.put(mum.mainId, 'need', {'title': 'After'});
      await mum.sync();
      await dad.sync();
      expect((mum.state, dad.ready), (SyncState.fine, false));
      busy = 99;
      mum.put(mum.mainId, 'need', {'title': 'Waits'});
      await mum.sync();
      expect((mum.state, mum.waiting > 0), (SyncState.trouble, true), reason: 'it says so, and keeps it');
      busy = 0;
      await mum.sync();
      expect((mum.state, mum.waiting), (SyncState.fine, 0));
    }, timeout: const Timeout(Duration(minutes: 5)));

    test('more changes than one picture holds', () async {
      final a = await phone('a1');
      await a.start(christian: false);
      await a.turnOn('a');
      final b = await phone('b1'), c = randomBytes(20);
      await b.offer(c);
      await a.welcome(c, name: 'b');
      await b.letIn(c);
      for (var r = 0; r < 8; r++) {
        for (var i = 0; i < 60; i++) {
          a.put(a.mainId, 'buy', {'title': 'thing $r $i'}, id: 'r${r}i$i');
          if (i % 2 == 0) await Future<void>.delayed(Duration.zero);
        }
        await a.sync();
      }
      await b.sync();
      expect(b.main.of('buy').length, 480);
    }, timeout: const Timeout(Duration(minutes: 5)));

    test('a locked copy in a file', () async {
      final a = await phone('a2');
      await a.start(christian: true);
      final k = a.savePerson({'name': 'Anna', 'child': true});
      a.put(a.boxOf(a.person(k)!)!.id, 'star', {'n': 1});
      final (file, code) = await a.backup();
      expect(latin1.decode(file).contains('Anna'), false);
      final b = await phone('b2');
      Matcher why(String w) => throwsA(isA<FileError>().having((e) => e.why, 'why', w));
      await expectLater(b.restore(file, randomBytes(20)), why('code'));
      await expectLater(b.restore(Uint8List.fromList(utf8.encode('just a letter from grandma, nothing to open here')), readCode(code)!), why('file'));
      await expectLater(b.restore(Uint8List.fromList([...file]..[6] = 0x32), readCode(code)!), why('version'));
      await b.start(christian: false);
      b.put(b.mainId, 'need', {'title': 'Still here'});
      await expectLater(b.restore(file, randomBytes(20)), why('code'));
      expect(b.needs().single.s('title'), 'Still here');
      await b.restore(file, Uint8List.fromList(readCode(code)!));
      expect(b.kids.single.s('name'), 'Anna');
      expect(b.boxOf(b.kids.single)!.of('star').length, 1);
      expect((await b.turnOn('b')).length, 32);
      expect(b.state, SyncState.fine);
    });
  });
}
