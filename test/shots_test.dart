// Draws the main screens with made-up names into shots/, so the look can be checked.
import 'dart:io';
import 'dart:typed_data';

import 'package:family_agenda/church.dart';
import 'package:family_agenda/data.dart';
import 'package:family_agenda/day.dart';
import 'package:family_agenda/family.dart';
import 'package:family_agenda/lists.dart';
import 'package:family_agenda/locks.dart';
import 'package:family_agenda/names.dart';
import 'package:family_agenda/parts.dart';
import 'package:family_agenda/remind.dart';
import 'package:family_agenda/look.dart';
import 'package:family_agenda/main.dart';
import 'package:family_agenda/screens/paper.dart';
import 'package:family_agenda/screens/home.dart';
import 'package:family_agenda/screens/gifts.dart';
import 'package:family_agenda/screens/kids.dart';
import 'package:family_agenda/screens/phones.dart';
import 'package:family_agenda/screens/places.dart';
import 'package:family_agenda/screens/settings.dart';
import 'package:family_agenda/screens/shopping.dart';
import 'package:family_agenda/screens/today.dart';
import 'package:family_agenda/themes.dart';
import 'package:family_agenda/update.dart';
import 'package:family_agenda/words.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Future<Family> sample({bool christian = true}) async {
  final f = Family(null);
  await f.load();
  await f.start(christian: christian);
  String p(String n, int c, bool kid, String b, String d, [String r = '']) => f.savePerson({'name': n, 'child': kid, 'color': c, 'bday': b, 'nday': d, 'role': r});
  final mum = p('Mum', 2, false, '06-03', '', 'mother'), dad = p('Dad', 4, false, '', '', 'father');
  final m = p('Mary', 0, true, '09-08', '08-15'), l = p('Luke', 1, true, '02-22', '10-18'), e = p('Elias', 3, true, '', '07-20');
  // Faces, as families will have them.
  f.put(f.mainId, 'person', {'face': 12}, id: mum);
  f.put(f.mainId, 'person', {'face': 2}, id: dad);
  for (final (k, n) in [(m, 30), (l, 24)]) {
    f.put(f.boxOf(f.person(k)!)!.id, 'face', {'n': n}, id: 'face');
  }
  final shops = [for (final s in ['Corner supermarket', 'Big supermarket', 'Butcher', 'Pharmacy']) f.put(f.mainId, 'shop', {...named(s), if (s == 'Butcher') ...{'who': dad, 'day': '2027-02-10'}, if (s == 'Pharmacy') 'day': '2027-02-12', if (s == 'Corner supermarket') 'who': mum})];
  f.saveEvent({...named('Bank'), 'why': 'A new card', 'who': [dad], 'day': '2027-02-10', 'time': '', 'rep': '', 'type': 'visit'});
  f.addToShopping('Bread', shop: shops[0], every: 7);
  f.addToShopping('Milk', shop: shops[0], qty: '2 litres', every: 7);
  f.addToShopping('Lentils', shop: shops[1], qty: '2 bags');
  f.addToShopping('Olive oil', shop: shops[1]);
  f.addToShopping('Chicken thighs', shop: shops[2], qty: '1 kg', why: 'Sunday lunch');
  f.addToShopping('Plasters', shop: shops[3]);
  f.put(f.mainId, 'buy', {'cart': true}, id: f.toBuy(clock()).last.id);
  f.put(f.mainId, 'need', {'title': 'Kitchen tap drips', 'type': 'broken', 'due': '', 'rep': '', 'done': false});
  f.put(f.mainId, 'need', {...named('Clean the filter'), 'type': 'due', 'due': '2027-02-12', 'rep': 'month', 'done': false});
  f.saveEvent({...named('Dentist'), 'who': [m], 'why': 'Check-up', 'pick': mum, 'day': '2027-02-10', 'time': '15:30', 'rep': '', 'type': 'visit'});
  f.saveEvent({...named('Football'), 'who': [l], 'day': '2027-02-10', 'time': '17:00', 'rep': 'week', 'type': 'go'});
  f.saveEvent({'title': christian ? 'Vespers' : 'Dinner with grandma', 'who': <String>[], 'day': '2027-02-10', 'time': '18:30', 'rep': '', 'type': 'church'});
  f.saveEvent({...named('Swimming'), 'who': [m, e], 'day': '2027-02-12', 'time': '16:00', 'rep': '', 'type': 'go'});
  for (final k in [m, l, e]) {
    final b = f.boxOf(f.person(k)!)!.id;
    for (final (t, g, d) in [('Make your bed', 'morning', 127), ('Brush your teeth', 'morning', 127), ('Set the table', 'chore', 127), ('Lunch box', 'bag', 31), ('Sports shoes', 'bag', 4)]) {
      f.put(b, 'task', {...named(t), 'group': g, 'days': d, if (g == 'morning') 'd:2027-02-10': k != e || t == 'Make your bed'});
    }
    for (var i = 0; i < {m: 3, l: 2, e: 0}[k]!; i++) {
      f.put(b, 'star', {'n': 1});
    }
  }
  final lb = f.boxOf(f.person(l)!)!.id;
  final h = f.put(f.boxOf(f.person(m)!)!.id, 'homework', {'title': 'Maths, page 42', 'due': '2027-02-10', 'done': true, 'praise': 'Excellent work', 'from': 'Dad'});
  f.put(f.boxOf(f.person(m)!)!.id, 'star', {'n': 1}, id: 'star:$h');
  f.put(lb, 'homework', {'title': 'Reading, 10 minutes', 'due': '2027-02-10', 'done': false});
  f.put(lb, 'homework', {'title': 'Spelling', 'due': '2027-02-11', 'pack': true, 'done': false});
  f.put(lb, 'ask', {'text': 'Glue stick', 'day': '2027-02-10'});
  for (final (t, w, b) in [('Football', 'birthday', true), ('Book about ships', 'birthday', false), ('Icon of Saint Luke', 'name', false)]) {
    f.put(f.mainId, 'gift', {'title': t, 'when': w, 'for': l, 'idea': true, 'bought': b});
  }
  f.put(f.mainId, 'shop', {...named('Bank'), 'cats': ['office'], 'phone': '012 345', 'addr': 'Market Street 4', 'hours': '9 to 15'}, id: 'bank');
  f.put(f.mainId, 'shop', {...named('Dentist'), 'cats': ['health']});
  f.put(f.mainId, 'shop', {'title': 'Saint Nicholas', 'g': '', 'cats': ['church']});
  f.put(f.mainId, 'shop', {...named('Grandparents'), 'cats': ['family'], 'addr': 'Garden Road 12'});
  f.put(f.boxOf(f.person(m)!)!.id, 'deed', {...named('Call grandma'), 'day': '2027-02-10', 'done': true});
  f.put(f.boxOf(f.person(m)!)!.id, 'deed', {...named('Help without being asked'), 'day': '2027-02-10', 'done': false});
  f.using = mum;
  f.put(f.mainId, 'gift', {'title': 'A day at the sea', 'when': 'birthday', 'for': l, 'idea': true});
  return f;
}

void main() {
  setUpAll(() async {
    Future<void> add(String n, List<String> files) async {
      final l = FontLoader(n);
      for (final f in files) {
        l.addFont(Future.value(ByteData.view(File(f).readAsBytesSync().buffer)));
      }
      await l.load();
    }

    await add('Nunito', ['fonts/Nunito-600.ttf', 'fonts/Nunito-700.ttf', 'fonts/Nunito-800.ttf']);
    await add('NotoSans', ['fonts/NotoSans-Regular.ttf', 'fonts/NotoSans-Bold.ttf']);
    await add('NotoArabic', ['fonts/NotoSansArabic-Regular.ttf', 'fonts/NotoSansArabic-Bold.ttf']);
    await add('MaterialIcons', ['${Platform.environment['FLUTTER_ROOT'] ?? File(Platform.resolvedExecutable).parent.parent.parent.parent.parent.parent.path}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf']);
    clock = () => DateTime(2027, 2, 10, 13, 5);
  });

  Future<void> shot(WidgetTester t, String name, {Size size = const Size(390, 860), Future<void> Function()? after, TextDirection? dir, bool christian = true, bool empty = false, int big = 0, String kid = '', String look = '', int shade = 1, String inLang = 'en'}) async {
    t.view.physicalSize = size * 2;
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    await t.runAsync(() async {
      fam = empty ? Family(null) : await sample(christian: christian);
      if (empty) await fam.load();
      fam.bigger = big;
      fam.look = look;
      fam.shade = shade;
      if (kid.isNotEmpty) {
        fam.kidNow = kid == '?' ? '' : fam.kids.firstWhere((k) => k.s('name') == kid).id;
        fam.lent = true;
      }
      await useLanguage(inLang);
    });
    await t.pumpWidget(FamilyAgenda(direction: dir));
    await t.runAsync(() => precacheImage(const AssetImage('assets/icon.png'), t.element(find.byType(Front))));
    await t.pumpAndSettle();
    await after?.call();
    await t.pumpAndSettle();
    await t.runAsync(() async {
      for (final e in find.byType(Image).evaluate().toList()) {
        await precacheImage((e.widget as Image).image, e);
      }
    });
    await t.pumpAndSettle();
    await expectLater(find.byType(FamilyAgenda), matchesGoldenFile('../shots/$name.png'));
    if (inLang != 'en') await t.runAsync(() => useLanguage('en'));
    await t.pumpWidget(const SizedBox());
  }

  Future<void> tab(WidgetTester t, String n) async {
    await t.tap(find.text(n).last);
    await t.pumpAndSettle();
  }

  void page(String n, Widget w) => testWidgets(n, (t) => shot(t, n, after: () async {
        nav.currentState!.push(MaterialPageRoute<void>(builder: (_) => w));
      }));

  testWidgets('start', (t) => shot(t, 'start', empty: true));
  testWidgets('new family', (t) => shot(t, 'new', empty: true, after: () async {
        await tab(t, 'Start our family');
        await tab(t, 'Father');
      }));
  testWidgets('today', (t) => shot(t, 'today', size: const Size(390, 1750)));
  page('calendar', const CalendarPage());
  page('places', const Places());
  page('place', const PlacePage('bank'));
  page('gifts', const Gifts());
  page('pictures', const AllPictures('Sesame paste'));
  testWidgets('who', (t) => shot(t, 'who', kid: '?'));
  testWidgets('tomorrow', (t) => shot(t, 'tomorrow', after: () async {
        await t.tap(find.text('Month'));
        await t.pumpAndSettle();
        await t.tap(find.text('12').first);
      }));
  testWidgets('one shop', (t) => shot(t, 'shop', after: () async {
        nav.currentState!.push(MaterialPageRoute<void>(builder: (_) => ShopPage(fam.shops.first.id)));
      }));
  testWidgets('new place', (t) => shot(t, 'new-place', size: const Size(390, 1200), after: () async {
        editPlace(nav.currentContext!).ignore();
        await t.pumpAndSettle();
        await t.tap(find.text('Shop').last);
        await t.pumpAndSettle();
        await t.tap(find.text('Butcher').last);
      }));
  testWidgets('a good word', (t) => shot(t, 'praise', after: () async {
        final k = fam.kids.first;
        praise(nav.currentContext!, k, fam.boxOf(k)!.of('homework').first).ignore();
      }));
  testWidgets('something the app does not know', (t) => shot(t, 'unknown', after: () async {
        await tab(t, 'Home');
        await t.enterText(find.byType(TextField).first, 'Chocolat spread');
        await t.testTextInput.receiveAction(TextInputAction.next);
      }));
  testWidgets('today plain', (t) => shot(t, 'today-plain', christian: false));
  testWidgets('today right to left', (t) => shot(t, 'today-rtl', dir: TextDirection.rtl));
  testWidgets('today big letters, small phone', (t) => shot(t, 'today-big', size: const Size(340, 640), big: 2));
  testWidgets('today wide', (t) => shot(t, 'today-wide', size: const Size(1200, 800)));
  testWidgets('home', (t) => shot(t, 'home', size: const Size(390, 1500), after: () => tab(t, 'Home')));
  testWidgets('kids', (t) => shot(t, 'kids', after: () => tab(t, 'Kids')));
  testWidgets('child', (t) => shot(t, 'child', size: const Size(390, 1150), kid: 'Luke'));
  testWidgets('prayers', (t) => shot(t, 'prayers', after: () => t.tap(find.textContaining('Saint Haralambos').first)));
  page('print-day', const PaperPage());
  page('print-week', const PaperPage(week: true));
  for (final w in ['month', 'shop', 'home', 'child', 'work', 'chore', 'routine']) {
    page('print-$w', PaperPage(what: w));
  }
  page('code', const CodePaper('ABCDEFGHJKLMNPQRSTUVWXYZ23456789'));
  page('phones', const Phones());
  testWidgets('add to the list', (t) => shot(t, 'goods', after: () async {
        nav.currentState!.push(MaterialPageRoute<void>(builder: (_) => AddGoods(shop: fam.shops[2].id)));
        await t.pumpAndSettle();
        // A butcher offers chicken and meat, and no shampoo.
        expect(find.text('Cleaning'), findsNothing);
        await t.tap(find.text('Chicken wings'));
        await t.pumpAndSettle();
        expect(fam.toBuy(clock(), shop: fam.shops[2].id).where((i) => i.s('title') == 'Chicken wings').length, 1);
      }));
  testWidgets('a place to go', (t) => shot(t, 'event', after: () async {
        await t.tap(find.byTooltip('Add').last);
        await t.pumpAndSettle();
        await t.tap(find.text('Appointment or outing'));
        await t.pumpAndSettle();
        await t.tap(find.text('See all').last);
        await t.pumpAndSettle();
        await t.tap(find.text('Doctor'));
      }));
  testWidgets('one child', (t) => shot(t, 'kid', size: const Size(390, 1150), after: () async {
        await tab(t, 'Kids');
        await t.tap(find.text('Luke').last);
      }));

  // The eight pictures for the website, all the same size.
  const web = Size(390, 844);
  testWidgets('web today', (t) => shot(t, 'web-1-today', size: web));
  testWidgets('web home', (t) => shot(t, 'web-2-home', size: web, after: () => tab(t, 'Home')));
  testWidgets('web kids', (t) => shot(t, 'web-3-kids', size: web, after: () => tab(t, 'Kids')));
  testWidgets('web child', (t) => shot(t, 'web-4-child', size: web, kid: 'Mary'));
  testWidgets('web who', (t) => shot(t, 'web-5-who', size: web, kid: '?'));
  testWidgets('web places', (t) => shot(t, 'web-6-places', size: web, after: () async {
        nav.currentState!.push(MaterialPageRoute<void>(builder: (_) => const Places()));
      }));
  for (final v in ['Week', 'Month']) {
    testWidgets('web $v', (t) => shot(t, 'web-9-${v.toLowerCase()}', size: web, after: () => t.tap(find.text(v))));
    testWidgets('view $v', (t) => shot(t, 'view-${v.toLowerCase()}', size: const Size(390, 1700), after: () => t.tap(find.text(v))));
  }
  testWidgets('web print', (t) => shot(t, 'web-7-print', size: web, after: () async {
        nav.currentState!.push(MaterialPageRoute<void>(builder: (_) => const PaperPage(week: true)));
      }));
  testWidgets('web prayers', (t) => shot(t, 'web-8-prayers', size: web, after: () => t.tap(find.textContaining('Saint Haralambos').first)));

  testWidgets('from parent to child and back, only with the PIN', (t) async {
    t.view.physicalSize = const Size(800, 1900);
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    await t.runAsync(() async => fam = await sample());
    await t.pumpWidget(const FamilyAgenda());
    await tab(t, 'Kids');
    await t.tap(find.text('Luke').last);
    await t.pumpAndSettle();
    await t.tap(find.text('Open the page of Luke'));
    await t.pumpAndSettle();
    Future<void> pin(String p) async {
      for (final k in p.split('')) {
        await t.tap(find.text(k).last);
        await t.pump();
      }
      await t.runAsync(() => Future<void>.delayed(const Duration(seconds: 4)));
      await t.pumpAndSettle();
    }

    await pin('2580');
    await pin('2580');
    expect(find.text('Hello Luke!'), findsOneWidget);
    expect(find.text('Agenda'), findsNothing);
    expect(find.byTooltip('Settings'), findsNothing);
    // Another child without a PIN, a parent only with it.
    await t.tap(find.byTooltip('Who is using it?'));
    await t.pumpAndSettle();
    await t.tap(find.text('Mary'));
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await t.pumpAndSettle();
    expect(find.text('Hello Mary!'), findsOneWidget);
    await t.tap(find.byTooltip('Who is using it?'));
    await t.pumpAndSettle();
    await t.tap(find.text('Dad').last);
    await t.pumpAndSettle();
    await pin('1111');
    expect(find.text('That was not the right PIN.'), findsOneWidget);
    await pin('2580');
    expect(find.text('Hello Mary!'), findsNothing);
    expect(find.text('Agenda'), findsWidgets);
    expect(fam.nameOf(fam.using), 'Dad');
    // A device for everyone asks again after a while, and then shows nothing but names.
    fam.everyone = true;
    await t.runAsync(fam.leave);
    await t.pumpAndSettle();
    expect(find.text('Who is using it?'), findsOneWidget);
    for (final w in ['Agenda', 'Bank', 'Home']) {
      expect(find.text(w), findsNothing);
    }
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('every page follows what changes', (t) async {
    t.view.physicalSize = const Size(800, 2400);
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    await t.runAsync(() async => fam = await sample());
    await t.pumpWidget(const FamilyAgenda());
    await t.pumpAndSettle();
    await tab(t, 'Home');
    await t.tap(find.text('See all').first);
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField).last, 'Lamb chops');
    await t.testTextInput.receiveAction(TextInputAction.next);
    await t.pumpAndSettle();
    expect(find.byTooltip('Back'), findsOneWidget);
    await t.tap(find.textContaining('Done,'));
    await t.pumpAndSettle();
    expect(fam.onList('Lamb chops')!.s('shop'), fam.shops[2].id, reason: 'meat goes to the butcher by itself');
    expect(find.text('Lamb chops'), findsOneWidget);
    // As if another phone had sent it.
    fam.put(fam.mainId, 'buy', {'title': 'From far away', 'shop': fam.shops.first.id, 'until': '', 'every': 0, 'cart': false, 'qty': ''});
    await t.pumpAndSettle();
    await t.tap(find.text('From far away'));
    await t.pumpAndSettle();
    expect(fam.toBuy(clock()).firstWhere((i) => i.s('title') == 'From far away').b('cart'), true);
    await t.tap(find.text('Finished: 2'));
    await t.pumpAndSettle();
    expect(find.widgetWithText(GoodLine, 'From far away'), findsNothing);
    // It is offered again under what was bought before.
    expect(find.text('From far away'), findsOneWidget);
    await t.pump(const Duration(seconds: 6));
    await t.pumpAndSettle();
    await t.scrollUntilVisible(find.widgetWithText(NeedLine, 'Kitchen tap drips'), 200, scrollable: find.byType(Scrollable).first);
    await t.ensureVisible(find.widgetWithText(NeedLine, 'Kitchen tap drips'));
    await t.pumpAndSettle();
    await t.tap(find.descendant(of: find.widgetWithText(NeedLine, 'Kitchen tap drips'), matching: find.byType(Tick)));
    await t.pumpAndSettle();
    await t.scrollUntilVisible(find.textContaining('Finished lately'), 200, scrollable: find.byType(Scrollable).first);
    await t.pump(const Duration(seconds: 6));
    await t.pumpAndSettle();
    await tab(t, 'Kids');
    await t.tap(find.text('Luke').last);
    await t.pumpAndSettle();
    final box = fam.boxOf(fam.kids[1])!, stars = fam.starsOf(box);
    await t.tap(find.descendant(of: find.widgetWithText(WorkLine, 'Reading, 10 minutes'), matching: find.byType(Tick)));
    await t.pumpAndSettle();
    expect(fam.starsOf(box), stars, reason: 'no star by itself');
    await t.tap(find.byTooltip('A good word').first);
    await t.pumpAndSettle();
    await t.tap(find.text('Bravo'));
    await t.pumpAndSettle();
    await t.tap(find.text('With a star'));
    await t.pumpAndSettle();
    await t.tap(find.text('Save'));
    await t.pumpAndSettle();
    expect((fam.starsOf(box), box.of('homework').firstWhere((h) => h.b('done')).s('praise')), (stars + 1, 'Bravo'));
    await t.ensureVisible(find.text('Set the table'));
    await t.tap(find.text('Set the table'));
    await t.pumpAndSettle();
    expect(t.widgetList<Line>(find.byType(Line)).firstWhere((l) => l.text == 'Set the table').struck, true);
    await t.tap(find.byTooltip('Back'));
    await t.pumpAndSettle();
    expect(find.text('3 of 3 finished'), findsNothing);
    expect(find.text('Finished'), findsOneWidget);
    await t.pump(const Duration(seconds: 6));
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('a child writes down homework and a kind deed', (t) async {
    t.view.physicalSize = const Size(800, 3000);
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    await t.runAsync(() async => fam = await sample());
    fam.kidNow = fam.kids[1].id;
    fam.lent = true;
    await t.pumpWidget(const FamilyAgenda());
    await t.pumpAndSettle();
    expect(find.text('Well done!'), findsNothing);
    await t.tap(find.text('Add homework'));
    await t.pumpAndSettle();
    await t.tap(find.text('Science'));
    await t.pumpAndSettle();
    await t.tap(find.text('Save'));
    await t.pumpAndSettle();
    final box = fam.boxOf(fam.kids[1])!;
    expect(box.of('homework').firstWhere((h) => h.s('title') == 'Science').s('by'), 'child');
    await t.ensureVisible(find.text('What could I do for someone today?'));
    await t.tap(find.text('What could I do for someone today?'));
    await t.pumpAndSettle();
    await t.tap(find.text('Say sorry'));
    await t.pumpAndSettle();
    await t.tap(find.text('Save'));
    await t.pumpAndSettle();
    expect(box.of('deed').single.s('title'), 'Say sorry');
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('reminders for a year, by the clock on the wall', (t) async {
    await t.runAsync(() async => fam = await sample());
    final now = DateTime(2027, 2, 10, 8);
    final w = fam.saveEvent({'title': 'Pick up from school', 'day': '2027-02-10', 'time': '14:30', 'rep': 'week', 'who': <String>[], 'skip': ['2027-02-17']});
    for (var i = 0; i < 80; i++) {
      fam.remind[fam.saveEvent({'title': 'Trip $i', 'day': '2027-06-${two(1 + i % 28)}', 'time': '10:00', 'who': <String>[]})] = 60;
    }
    fam.remind[w] = 15;
    final l = [for (final r in nextReminders(now)) if (r['id'] == w) r];
    expect(l.length, 52, reason: 'every week of a year but the one that was left out');
    expect((l.first['on'], l[1]['on']), ('2027-02-10T14:15', '2027-02-24T14:15'));
    expect(l.every((r) => '${r['on']}'.endsWith('T14:15')), true, reason: 'also after the change to summer time');
    expect((l.first['title'], '${l.first['short']}'.contains('Pick')), ('Pick up from school', false));
    expect(nextReminders(now).length, 132);
    fam.lent = true;
    expect(nextReminders(now), isEmpty);
  });

  testWidgets('two litres of milk, a place with another name, an end that no longer fits', (t) async {
    t.view.physicalSize = const Size(800, 3600);
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    await t.runAsync(() async => fam = await sample());
    final m = fam.addToShopping('Milk', qty: '1 L').$1;
    fam.put(fam.mainId, 'buy', {'qty': '1 L'}, id: m.id);
    final n = fam.toBuy(clock()).length;
    await t.pumpWidget(const FamilyAgenda());
    await t.pumpAndSettle();
    await tab(t, 'Home');
    for (final (press, want) in [('Keep 1 L', '1 L'), ('Change to 2 L', '2 L')]) {
      await t.enterText(find.byType(TextField).first, '2 L milk');
      await t.testTextInput.receiveAction(TextInputAction.next);
      await t.pumpAndSettle();
      expect(fam.main.items[m.id]!.s('qty'), '1 L', reason: 'nothing changes by itself');
      await t.tap(find.text(press));
      await t.pumpAndSettle();
      expect((fam.main.items[m.id]!.s('qty'), fam.toBuy(clock()).length), (want, n));
    }
    // An appointment with its own name stays with its place.
    editEvent(nav.currentContext!).ignore();
    await t.pumpAndSettle();
    await t.tap(find.text('Dentist').last);
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField).last, 'New braces');
    await t.pumpAndSettle();
    expect(find.text('At: Dentist'), findsOneWidget);
    expect(find.text('Who brings them home?'), findsNothing, reason: 'the first view is short');
    await t.tap(find.text('Save'));
    await t.pumpAndSettle();
    final e = fam.main.of('event').firstWhere((e) => e.s('title') == 'New braces');
    expect(label(fam.main.items[e.s('at')]!), 'Dentist');
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('the page of the day that is open is printed, without addresses', (t) async {
    await t.runAsync(() async => fam = await sample());
    fam.saveEvent({'title': 'Visit', 'day': '2027-02-13', 'time': '10:00', 'place': 'Garden Road 12', 'why': 'secret note', 'who': <String>[]});
    String words() => [for (final b in [...daySheet(DateTime(2027, 2, 13)).wide]) for (final r in b.rows) r.text].join(' ');
    expect((words().contains('Visit'), words().contains('Garden'), words().contains('secret')), (true, false, false));
    fam.paperAll = true;
    expect((words().contains('Garden'), words().contains('secret')), (true, true));
    await t.pumpWidget(MaterialApp(theme: theme(), navigatorKey: nav, home: PaperPage(day: DateTime(2027, 2, 13))));
    await t.pumpAndSettle();
    expect(t.widget<SheetView>(find.byType(SheetView)).s.title, longDay(DateTime(2027, 2, 13)));
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('a very full family stays quick', (t) async {
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 2.75;
    addTearDown(t.view.reset);
    await t.runAsync(() async => fam = await sample());
    for (var i = 0; i < 12; i++) {
      fam.put(fam.mainId, 'shop', {'title': 'Shop $i', 'cats': ['Groceries']}, id: 'x$i');
    }
    for (var i = 0; i < 300; i++) {
      fam.put(fam.mainId, 'buy', {'title': 'Thing $i', 'shop': 'x${i % 12}', 'cart': false, 'every': 0, 'until': '', 'qty': ''});
    }
    for (var i = 0; i < 500; i++) {
      fam.saveEvent({'title': 'Plan $i', 'day': dayKey(plus(DateTime(2026, 9), i)), 'time': '10:00', 'rep': i % 5 == 0 ? 'week' : '', 'who': <String>[]});
    }
    await t.pumpWidget(const FamilyAgenda());
    await t.pumpAndSettle();
    final w = Stopwatch()..start();
    for (var i = 0; i < 20; i++) {
      fam.changed();
      await t.pump();
    }
    final one = w.elapsedMilliseconds / 20;
    await tab(t, 'Home');
    w.reset();
    for (var i = 0; i < 20; i++) {
      await t.enterText(find.byType(TextField).first, 'mil$i');
      await t.pump();
    }
    // ignore: avoid_print
    print('FULL FAMILY: a change $one ms, a letter ${w.elapsedMilliseconds / 20} ms');
    expect(one < 250, true, reason: '$one ms');
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('the days on top, and only my things', (t) async {
    t.view.physicalSize = const Size(800, 4200);
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    await t.runAsync(() async => fam = await sample());
    await t.pumpWidget(const FamilyAgenda());
    await t.pumpAndSettle();
    expect(find.text('Swimming'), findsNothing, reason: 'today shows today');
    expect(find.text('Light does not work').evaluate().isNotEmpty || fam.needsOn(clock(), open: true).every((n) => find.text(label(n)).evaluate().isNotEmpty || n.s('due').isEmpty), true);
    await t.tap(find.text('Week'));
    await t.pumpAndSettle();
    expect(find.byType(DayCard), findsNWidgets(7));
    expect(find.text('Swimming'), findsOneWidget);
    expect(find.text('Appointments and places'), findsNothing);
    await t.tap(find.text('Today').first);
    await t.pumpAndSettle();
    await t.tap(find.text('My things'));
    await t.pumpAndSettle();
    // Mum does not go to the bank, but brings Mary home from the dentist.
    expect(find.text('Bank'), findsNothing);
    expect(find.text('Dentist'), findsOneWidget);
    await t.tap(find.text('Whole family'));
    await t.pumpAndSettle();
    await t.tap(find.text('Month'));
    await t.pumpAndSettle();
    await t.tap(find.text('12').first);
    await t.pumpAndSettle();
    expect(find.text('Swimming'), findsOneWidget);
    expect(find.text('Pharmacy'), findsOneWidget);
    expect(find.text('Bread'), findsNothing, reason: 'what has no day belongs to today');
    await t.tap(find.byTooltip('Next'));
    await t.pumpAndSettle();
    expect(find.text('March 2027'), findsOneWidget);
    // What has to be fixed at home is a thing to do as well, also without a day.
    await t.tap(find.text('Today').first);
    await t.pumpAndSettle();
    fam.put(fam.mainId, 'need', {'title': 'Shelf is loose', 'type': 'broken', 'due': '', 'rep': '', 'done': false});
    await t.pumpAndSettle();
    final open0 = fam.needsOn(clock(), open: true).where((n) => n.s('due').isEmpty).length;
    expect(open0 > 5 || find.text('Shelf is loose').evaluate().length == 1, true);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('finished shopping: usual things come back, the others go', (t) async {
    await t.runAsync(() async => fam = await sample());
    final milk = fam.toBuy(clock()).firstWhere((i) => i.s('title') == 'Milk'), oil = fam.toBuy(clock()).firstWhere((i) => i.s('title') == 'Olive oil');
    fam.finishShopping([milk, oil], clock());
    expect(fam.toBuy(clock()).any((i) => i.id == milk.id || i.id == oil.id), false);
    expect(fam.toBuy(plus(clock(), 7)).any((i) => i.id == milk.id), true);
    expect(fam.toBuy(plus(clock(), 7)).any((i) => i.id == oil.id), false);
    fam.undo();
    expect(fam.toBuy(clock()).any((i) => i.id == oil.id), true);
    final bill = fam.needs().firstWhere((n) => n.s('rep') == 'month');
    fam.finishNeed(bill, clock());
    expect(bill.s('due'), '2027-03-12');
  });

  testWidgets('the code of a new phone can be read from a camera picture', (t) async {
    await t.runAsync(() async {
      final text = 'KJTFA1:${codeOf(randomBytes(20))}', m = QrPicture(text).m;
      const w = 1280, h = 720, k = 11;
      final g = Uint8List(w * h)..fillRange(0, w * h, 190);
      for (var y = 0; y < m.height * k; y++) {
        for (var x = 0; x < m.width * k; x++) {
          g[(y + 120) * w + x + 420] = m.get(x ~/ k, y ~/ k) ? 30 : 225;
        }
      }
      expect(readQr(g, w, h, w), text);
    });
  });

  for (final l in looks) {
    for (final (n, s) in [('light', 1), ('dark', 2)]) {
      testWidgets('theme ${l.id} $n', (t) => shot(t, 'theme-${l.id}-$n', look: l.id, shade: s, size: const Size(390, 844)));
    }
  }
  for (final (n, s, b, l) in [('small', const Size(320, 640), 2, 'en'), ('fold', const Size(700, 800), 0, 'en'), ('ar', const Size(390, 1500), 0, 'ar'), ('es', const Size(320, 1500), 2, 'es'), ('fr', const Size(390, 1500), 0, 'fr')]) {
    if (!File('assets/lang/$l.json').existsSync() && l != 'en') continue;
    for (final (i, x) in ['Agenda', 'Home', 'Kids'].indexed) {
      testWidgets('fits $n $x', (t) => shot(t, 'fits-$n-$i', size: s, big: b, inLang: l, after: () => tab(t, tr(x))));
    }
    void p(String k, Widget w) => testWidgets('fits $n $k', (t) => shot(t, 'fits-$n-$k', size: s, big: b, inLang: l, after: () async {
          nav.currentState!.push(MaterialPageRoute<void>(builder: (_) => w));
        }));
    for (final v in ['Week', 'Month']) {
      testWidgets('fits $n $v', (t) => shot(t, 'fits-$n-${v.toLowerCase()}', size: s, big: b, inLang: l, after: () => t.tap(find.text(tr(v)))));
    }
    p('settings', const Settings());
    p('add', const AddGoods());
    p('calendar', const CalendarPage());
    p('places', const Places());
    p('phones', const AddPhone());
    p('print', const PaperPage(week: true));
    p('print-month', const PaperPage(what: 'month'));
    p('print-routine', const PaperPage(what: 'routine'));
    testWidgets('fits $n child', (t) => shot(t, 'fits-$n-child', size: s, big: b, inLang: l, kid: 'Luke'));
    testWidgets('fits $n event', (t) => shot(t, 'fits-$n-event', size: s, big: b, inLang: l, after: () async {
          editEvent(nav.currentContext!, e: fam.main.of('event').firstWhere((e) => e.s('g') == 'Dentist'), day: clock()).ignore();
        }));
  }
  testWidgets('another language: nothing is doubled, own words stay, every sentence is there', (t) async {
    await t.runAsync(() async {
      fam = await sample();
      for (final l in languages.keys) {
        await useLanguage(l);
        final milk = fam.toBuy(clock()).firstWhere((i) => i.s('g') == 'Milk'), n = fam.main.of('buy').length;
        expect(label(milk), tr('Milk'));
        expect(fam.addToShopping(tr('Milk'), shop: milk.s('shop')).$2, true, reason: l);
        expect(fam.addToShopping('Milk', shop: milk.s('shop')).$2, true, reason: l);
        if (l == 'fr') expect([keyOf('chips'), keyOf('raisin'), keyOf('frites')], ['Crisps', 'Grapes', 'Chips']);
        expect(fam.main.of('buy').length, n);
        expect(findGoods(tr('Milk')).first, 'Milk');
        expect({for (final g in everything) keyOf(tr(g))}.length, everything.length, reason: l);
        expect(label(Item('x', 'buy', {'title': ('Grandma’s soup', '1')})), 'Grandma’s soup');
        expect(longDay(clock()), isNotEmpty);
      }
      await useLanguage('en');
    });
  });
  testWidgets('dark child', (t) => shot(t, 'dark-child', shade: 2, kid: 'Luke'));
  testWidgets('dark home', (t) => shot(t, 'dark-home', shade: 2, after: () => tab(t, 'Home')));
  testWidgets('dark settings', (t) => shot(t, 'dark-settings', shade: 2, size: const Size(390, 1900), after: () async {
        nav.currentState!.push(MaterialPageRoute<void>(builder: (_) => const Settings()));
      }));
  testWidgets('add meat', (t) => shot(t, 'add-meat', size: const Size(390, 1500), after: () async {
        nav.currentState!.push(MaterialPageRoute<void>(builder: (_) => const AddGoods()));
        await t.pumpAndSettle();
        await t.tap(find.text('Meat'));
      }));
  testWidgets('every ready-made thing has a picture, typed things get a fitting one', (t) async {
    await t.runAsync(() async => fam = await sample());
    for (final n in [for (final (g, _, p) in shelves) ...[g, for (final (_, l) in p) ...l], ...shopKinds, ...morning, ...evening, ...chores, ...bag, ...subjects, ...homeNeeds, ...places, ...churchPlaces, ...deeds, ...churchDeeds, ...praises, ...olderNames, ...extraPictures, for (final (_, n, l) in placeGroups) ...[n, ...l]]) {
      expect(pictureOf(n), isNotNull, reason: n);
      expect(File('assets/pics/${pictureOf(n)}.png').existsSync(), true, reason: n);
    }
    expect(pictureOf('2 brown breads'), pictureOf('Bread'));
    expect(pictureOf('chicken thigh, 1 kg'), pictureOf('Chicken thighs'));
    expect(pictureOf('Sesame dip'), isNotNull);
    expect(groupOf('Cake'), 'Cakes and sweets');
    expect(pictureOf('Wuzzel'), isNull);
    expect(likelyPictures('Chocolat spread').first, 'chocolate-bar');
    choosePicture('Wuzzel', 'jar');
    expect(pictureOf('wuzzel'), 'jar');
    expect(pictureOf('Big supermarket'), pictureOf('Supermarket'));
  });
  testWidgets('changing the theme changes the open page at once, and it is kept', (t) async {
    await t.runAsync(() async {
      final d = await Directory.systemTemp.createTemp('agenda'), a = Family(d);
      await a.load();
      await a.start(christian: false);
      a.look = 'navy';
      a.shade = 2;
      await a.saveNow();
      final b = Family(d);
      await b.load();
      expect((b.look, b.shade), ('navy', 2));
      await d.delete(recursive: true);
      fam = await sample();
    });
    fam.shade = 1;
    await t.pumpWidget(const FamilyAgenda());
    await t.pumpAndSettle();
    nav.currentState!.push(MaterialPageRoute<void>(builder: (_) => const Settings()));
    await t.pumpAndSettle();
    Color back() => t.widget<Scaffold>(find.byType(Scaffold).last).backgroundColor!;
    expect(back(), looks.first.light.ground);
    await t.scrollUntilVisible(find.text('Dark'), 200, scrollable: find.byType(Scrollable).last);
    await t.tap(find.text('Dark'));
    await t.pumpAndSettle();
    expect(back(), looks.first.dark.ground);
    await t.scrollUntilVisible(find.text('Sepia'), 200, scrollable: find.byType(Scrollable).last);
    await t.tap(find.text('Sepia'));
    await t.pumpAndSettle();
    expect(back(), lookOf('sepia').dark.ground);
    expect(find.text('Sepia'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
  });
  testWidgets('favourite list and a new version', (t) => shot(t, 'favs', after: () async {
        updater.ready('9.9.9');
        addTearDown(() => updater.ready(''));
        fam.put(fam.mainId, 'fav', {'title': 'Barbecue', 'goods': ['2\tBurgers', '\tHalloumi', '\tBarbecue charcoal']});
        nav.currentState!.push(MaterialPageRoute<void>(builder: (_) => const AddGoods()));
        await t.pumpAndSettle();
        await t.tap(find.text('Barbecue'));
        await t.pumpAndSettle();
        expect(fam.onList('Halloumi'), isNotNull);
        await t.enterText(find.byType(TextField).last, 'tea, sugar, 2 rice');
        await t.testTextInput.receiveAction(TextInputAction.next);
        await t.pumpAndSettle();
        expect(fam.onList('Rice')!.s('qty'), '2');
        await t.tap(find.text('Cheese'));
      }));
  testWidgets('one tap says who does it', (t) async {
    t.view.physicalSize = const Size(800, 4200);
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    await t.runAsync(() async => fam = await sample());
    await t.pumpWidget(const FamilyAgenda());
    await t.pumpAndSettle();
    final tap = find.byWidgetPredicate((w) => w is WhoTap && !w.everyone).first, had = t.widget<WhoTap>(tap).who;
    await t.tap(tap);
    await t.pumpAndSettle();
    await t.tap(find.text(had.contains(fam.people[1].id) ? 'Mum' : 'Dad').last);
    await t.pumpAndSettle();
    expect(t.widget<WhoTap>(tap).who, isNot(had));
  });
  testWidgets('a phone or computer of a child, from its page', (t) => shot(t, 'kid-device', after: () async {
        nav.currentState!.push(MaterialPageRoute<void>(builder: (_) => AddPhone(kid: fam.kids.first.id)));
        await t.pumpAndSettle();
        expect(find.textContaining('This phone gets only what belongs to Mary'), findsOneWidget);
        nav.currentState!.pop();
        await t.pumpAndSettle();
        await tab(t, 'Kids');
        await t.tap(find.text('Mary').last);
        await t.pumpAndSettle();
        await t.tap(find.text('Add a phone or computer'));
        await t.pumpAndSettle();
        // Nothing is shared yet: this comes first.
        expect(find.text('Start sharing'), findsOneWidget);
        await t.tap(find.byTooltip('Back'));
      }));
  testWidgets('goods in parts, with a frame and − 1 +', (t) => shot(t, 'goods-open', size: const Size(390, 1500), after: () async {
        nav.currentState!.push(MaterialPageRoute<void>(builder: (_) => const AddGoods()));
        await t.pumpAndSettle();
        await t.tap(find.text('Bread').first);
        await t.pumpAndSettle();
        await t.tap(find.text('Lebanese bread'));
        await t.pumpAndSettle();
        await t.tap(find.byTooltip('One more: Lebanese bread'));
        await t.pumpAndSettle();
        expect(fam.onList('Pita')!.s('qty'), '2');
        await t.tap(find.textContaining('See all').first);
        await t.pumpAndSettle();
        expect(find.text('Arabic breads'), findsOneWidget);
        expect(t.takeException(), isNull);
      }));
  testWidgets('every ready-made thing can be added from the list and by typing its name', (t) => t.runAsync(() async {
        final bad = <String>[];
        for (final l in languages.keys) {
          fam = await sample();
          await useLanguage(l);
          for (final g in {for (final (_, l) in goods) ...l}) {
            final n = tr(g);
            if (keyOf(n) != g || splitMany(n).length != 1 || splitQuantity(n) != (n, '') || fam.splitFor(n).$1 != n) bad.add('$l $n');
            fam.addToShopping(n);
            if (fam.onList(g) == null) bad.add('$l $n is not on the list');
          }
        }
        await useLanguage('en');
        expect(bad, isEmpty);
      }));
  test('the same list of licences everywhere', () {
    for (final f in ['README.md', 'NOTICE']) {
      final text = File(f).readAsStringSync();
      expect(text, contains('The code is free to use. The KJT names and logos are not.'));
      expect(text, contains('Texts, translations, icons, music, pictures and data from others keep their own licences.'));
      for (final (_, l) in parts) {
        for (final (n, licence) in l) {
          expect(text, contains('- $n: $licence\n'));
        }
      }
    }
  });
  testWidgets('far down the list a tap adds too, on a computer', (t) => shot(t, 'goods-boots', size: const Size(1000, 700), after: () async {
        nav.currentState!.push(MaterialPageRoute<void>(builder: (_) => const AddGoods()));
        await t.pumpAndSettle();
        final list = find.descendant(of: find.byType(ListView).last, matching: find.byType(Scrollable)).first;
        await t.scrollUntilVisible(find.text('Clothes'), 200, scrollable: list);
        await t.pumpAndSettle();
        await t.tap(find.text('Clothes'));
        await t.pumpAndSettle();
        if (find.text('Boots').evaluate().isEmpty) {
          await t.scrollUntilVisible(find.textContaining('See all'), 120, scrollable: list);
          await t.pumpAndSettle();
          await t.tap(find.textContaining('See all'));
          await t.pumpAndSettle();
        }
        await t.scrollUntilVisible(find.text('Boots'), 120, scrollable: list);
        // In the middle, not under the name of the group that stays on top.
        await Scrollable.ensureVisible(t.element(find.text('Boots')), alignment: .5);
        await t.pumpAndSettle();
        expect(find.byType(QuickAdd), findsNothing);
        await t.tap(find.text('Boots'));
        await t.pumpAndSettle();
        expect(fam.onList('Boots'), isNotNull);
        await t.tap(find.byTooltip('One more: Boots'));
        await t.pumpAndSettle();
        expect(fam.onList('Boots')!.s('qty'), '2');
      }));
  for (final l in ['en', 'ar']) {
    testWidgets('licences $l', (t) => shot(t, 'licences-$l', size: const Size(390, 1500), inLang: l, after: () async {
          nav.currentState!.push(MaterialPageRoute<void>(builder: (_) => const Licences()));
          await t.pumpAndSettle();
        }));
  }
  testWidgets('the name of the open group stays', (t) => shot(t, 'goods-stays', after: () async {
        nav.currentState!.push(MaterialPageRoute<void>(builder: (_) => const AddGoods()));
        await t.pumpAndSettle();
        await t.tap(find.text('Vegetables').first);
        await t.pumpAndSettle();
        await t.scrollUntilVisible(find.textContaining('See all').first, 120, scrollable: find.byType(Scrollable).last);
        await t.pumpAndSettle();
        await t.tap(find.textContaining('See all').first);
        await t.pumpAndSettle();
        await t.drag(find.byType(ListView).last, const Offset(0, -700));
        await t.pumpAndSettle();
        expect(find.byIcon(Icons.expand_less), findsWidgets);
      }));
  testWidgets('choosing a face', (t) => shot(t, 'faces', size: const Size(390, 1500), after: () async {
        chooseFace(nav.currentContext!, 12, of: fam.people.first);
      }));
  testWidgets('every week on several days', (t) => shot(t, 'days', size: const Size(390, 1500), after: () async {
        final id = fam.saveEvent({...named('Karate'), 'who': [fam.kids.first.id, fam.people.first.id], 'day': '2027-02-10', 'time': '16:00', 'rep': 'week', 'days': 20, 'times': ['5 17:30 -'], 'type': 'go'});
        editEvent(nav.currentContext!, e: fam.main.items[id]);
      }));
  testWidgets('a repair for somebody, and search in places', (t) => shot(t, 'for-luke', after: () async {
        nav.currentState!.push(MaterialPageRoute<void>(builder: (_) => const Places()));
        await t.pumpAndSettle();
        await t.enterText(find.byType(TextField).first, 'rest');
        await t.pumpAndSettle();
        expect(find.text('Restaurant'), findsOneWidget);
        nav.currentState!.pop();
        await t.pumpAndSettle();
        editNeed(nav.currentContext!);
        await t.pumpAndSettle();
        await t.enterText(find.byType(TextField).last, 'Fix Luke’s cabinet');
        await t.pumpAndSettle();
        expect(find.text('for Luke'), findsOneWidget);
      }));
  testWidgets('settings on top', (t) => shot(t, 'settings-top', after: () async {
        nav.currentState!.push(MaterialPageRoute<void>(builder: (_) => const Settings()));
        await t.pumpAndSettle();
        expect(find.text('Check now'), findsOneWidget);
      }));
  testWidgets('all places', (t) => shot(t, 'all-places', size: const Size(390, 2600), after: () async {
        await t.tap(find.byTooltip('Add').last);
        await t.pumpAndSettle();
        await t.tap(find.text('Appointment or outing'));
        await t.pumpAndSettle();
        await t.tap(find.text('See all').last);
      }));
  testWidgets('a child sees when a new version is ready', (t) async {
    await t.runAsync(() async => fam = await sample());
    fam.kidNow = fam.kids.first.id;
    fam.lent = true;
    updater.ready('9.9.9');
    await t.pumpWidget(const FamilyAgenda());
    await t.pumpAndSettle();
    expect(find.text('New version 9.9.9'), findsWidgets);
    updater.ready('');
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('the main page is a list: places and shops are ticked off there', (t) async {
    t.view.physicalSize = const Size(800, 4200);
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    await t.runAsync(() async => fam = await sample());
    await t.pumpWidget(const FamilyAgenda());
    await t.pumpAndSettle();
    expect(find.text('Appointments and places'), findsOneWidget);
    expect(find.text('To buy'), findsNothing);
    Finder tick(String n) => find.byWidgetPredicate((w) => w is Tick && w.name == n);
    await t.tap(tick('Bank').first);
    await t.pumpAndSettle();
    expect(fam.eventsOn(clock()).firstWhere((e) => e.s('title') == 'Bank').b('d:2027-02-10'), true);
    // A weekly place is ticked for this day only.
    await t.tap(tick('Soccer').first);
    await t.pumpAndSettle();
    expect(fam.eventsOn(plus(clock(), 7)).single.b('d:2027-02-17'), false);
    expect(find.text('Pharmacy'), findsNothing, reason: 'it has another day');
    await t.tap(tick('Chicken thighs'));
    await t.pumpAndSettle();
    await t.tap(tick('Finished at Butcher'));
    await t.pumpAndSettle();
    expect(find.widgetWithText(ShopBlock, 'Butcher'), findsNothing);
    await t.tap(tick('Finished at Big supermarket'));
    await t.pumpAndSettle();
    await t.tap(find.text('Yes, everything was bought'));
    await t.pumpAndSettle();
    expect(find.text('Lentils'), findsNothing);
    await t.tap(find.text('Undo'));
    await t.pumpAndSettle();
    expect(find.text('Lentils'), findsOneWidget);
    // Yes to a child: on a list, once, and never on the last shop that was open.
    fam.lastShop = fam.shops.last.id;
    await t.tap(find.text('Yes').first);
    await t.pumpAndSettle();
    expect(fam.main.of('buy').where((i) => i.s('title') == 'Glue stick').single.s('shop'), '', reason: 'no shop here sells it');
    await t.pump(const Duration(seconds: 6));
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('the child is taken out while the phone is lent: only the lock is there', (t) async {
    await t.runAsync(() async => fam = await sample());
    final k = fam.kids.first;
    fam.kidNow = k.id;
    fam.lent = true;
    await t.pumpWidget(const FamilyAgenda());
    await t.pumpAndSettle();
    await t.runAsync(() => fam.removePerson(k.id));
    await t.pumpAndSettle();
    expect(find.text('Who is using it?'), findsOneWidget);
    for (final w in ['Agenda', 'Home', 'Add homework', 'Bank', 'Mary']) {
      expect(find.text(w), findsNothing);
    }
    expect(nextReminders(clock()), isEmpty);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('a distant appointment is found, changed and removed', (t) async {
    await t.runAsync(() async => fam = await sample());
    for (final n in [12, 500]) {
      fam.saveEvent({'title': 'In $n days', 'who': <String>[], 'day': dayKey(plus(clock(), n)), 'time': '10:00', 'rep': '', 'type': 'go'});
    }
    t.view.physicalSize = const Size(800, 3000);
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    await t.pumpWidget(const FamilyAgenda());
    await t.pumpAndSettle();
    await t.tap(find.text('Month'));
    await t.pumpAndSettle();
    await t.scrollUntilVisible(find.text('Everything planned'), 300, scrollable: find.byType(Scrollable).first);
    await t.tap(find.text('Everything planned'));
    await t.pumpAndSettle();
    expect(find.text('In 12 days'), findsOneWidget);
    await t.tap(find.text('In 500 days'));
    await t.pumpAndSettle();
    await t.ensureVisible(find.text('Delete'));
    await t.tap(find.text('Delete'));
    await t.pumpAndSettle();
    expect(find.text('In 500 days'), findsNothing);
    await t.pump(const Duration(seconds: 6));
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('a printed page never loses a row', (t) async {
    for (final l in ['a4', 'letter']) {
      await t.runAsync(() async => fam = await sample());
      fam.paper = l;
      for (var i = 0; i < 100; i++) {
        fam.addToShopping('Thing number $i ${i % 9 == 0 ? 'with a very long name that needs more than one line on the paper' : ''}', shop: fam.shops[i % 2].id);
      }
      for (var i = 0; i < 30; i++) {
        fam.saveEvent({'title': 'Place $i', 'why': i == 7 ? 'word ' * 120 : '', 'who': <String>[], 'day': '2027-02-10', 'time': '${two(8 + i ~/ 3)}:${two(i % 3 * 20)}', 'rep': '', 'type': 'go'});
      }
      final b = fam.boxOf(fam.kids.first)!;
      for (var i = 0; i < 45; i++) {
        fam.addTask(b, 'morning', 'Morning thing $i ${i % 7 == 0 ? 'with a name that needs more than one line' : ''}', i.isEven ? 127 : 31);
      }
      for (final s in [daySheet(clock()), daySheet(plus(clock(), 1)), weekSheet(clock()), shopSheet(clock()), homeSheet(clock()), workSheet(fam.kids.toList(), clock()), tickSheet(fam.kids.toList(), 'x', [('morning', 'Morning'), ('bag', 'Bag'), ('evening', 'Evening')]), tickSheet(fam.kids.toList(), 'x', [('chore', 'Chores')])]) {
        final a = fitted(s), want = [for (final t in s.tables) for (final r in t.rows) r.$1, for (final b in [...s.wide, ...s.blocks]) ...b.rows];
        expect([for (final r in a.rows) identityHashCode(r.$4)], unorderedEquals([for (final r in want) identityHashCode(r)]), reason: 'every row once');
        expect(a.rows.length, want.length, reason: 'no row missing');
        final h = l == 'a4' ? 1123 : 1056;
        for (final (p, top, end, r) in a.rows) {
          expect(p < a.pages && top >= 50 && end <= h - 60, true, reason: '${r.text} on page $p from $top to $end');
        }
        final text = [for (final r in want) r.text].join('\n');
        expect(text, isNot(contains('Plasters')), reason: 'it lies in the trolley already');
        expect(text, isNot(contains('A day at the sea')), reason: 'secret');
      }
      // A full day of the month stands in full behind it.
      final m = fitted(monthSheet(clock())), all = [for (final r in m.rows) r.$4.text].join('\n');
      for (var i = 0; i < 30; i++) {
        expect(all, contains('Place $i'));
      }
      expect([for (final b in daySheet(clock()).blocks) for (final r in b.rows) if (r.text.startsWith('Thing number')) r].length, 100);
    }
    await t.runAsync(() async {
      await Directory('shots').create();
      await File('shots/long.pdf').writeAsBytes(await pdfOf(daySheet(clock())));
    });
  }, timeout: const Timeout(Duration(minutes: 5)));

  testWidgets('the pages to print', (t) async {
    await t.runAsync(() async {
      fam = await sample();
      await Directory('shots').create();
      await File('shots/day.pdf').writeAsBytes(await pdfOf(daySheet(clock())));
      await File('shots/month.pdf').writeAsBytes(await pdfOf(monthSheet(clock())));
      await File('shots/routine.pdf').writeAsBytes(await pdfOf(tickSheet(fam.kids.toList(), 'x', [('morning', 'Morning')])));
      await File('shots/week.pdf').writeAsBytes(await pdfOf(weekSheet(clock())));
      await File('shots/code.pdf').writeAsBytes(await pdfOf(codeSheet('ABCDEFGHJKLMNPQRSTUVWXYZ23456789', true)));
    });
    expect(churchDay(clock()).name, 'Saint Haralambos');
  }, timeout: const Timeout(Duration(minutes: 3)));
}
