// Runs on a Mac and on Windows: uses the real app as a family would.
// A line "SHOT name" tells the computer beside it to take a picture of the screen.
import 'package:family_agenda/day.dart';
import 'package:family_agenda/device.dart';
import 'package:family_agenda/family.dart';
import 'package:family_agenda/look.dart';
import 'package:family_agenda/main.dart' as app;
import 'package:family_agenda/screens/paper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path_provider/path_provider.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized().framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('a family begins, shops, prints and comes back', (t) async {
    Future<void> wait([int ms = 900]) async {
      await Future<void>.delayed(Duration(milliseconds: ms));
      await t.pump();
    }

    Future<void> shot(String n) async {
      await wait();
      // ignore: avoid_print
      print('SHOT $n');
      await wait(4000);
    }

    Future<void> tap(Finder f) async {
      await t.tap(f);
      await wait();
    }

    await app.main();
    await wait(2500);
    await shot('1-start');
    await tap(find.text('Join my family'));
    await shot('2-join');
    await tap(find.byTooltip('Back'));
    await tap(find.text('Start our family'));
    await tap(find.text('Mother'));
    await t.enterText(find.byType(TextField), 'Mum');
    await wait();
    await tap(find.text('With Orthodox feasts, fasts, name days and short prayers.'));
    await tap(find.text('Begin'));
    await wait(1500);
    await tap(find.text('Add a child'));
    await t.enterText(find.byType(TextField), 'Luke');
    await wait();
    await t.ensureVisible(find.text('Save'));
    await wait();
    await tap(find.text('Save'));
    await tap(find.text('Done'));
    await tap(find.text('Understood'));
    await shot('3-today');
    await tap(find.text('Home').last);
    await tap(find.text('See all').first);
    await t.enterText(find.byType(TextField).last, 'Boneless chicken');
    await t.testTextInput.receiveAction(TextInputAction.next);
    await wait();
    FocusManager.instance.primaryFocus?.unfocus();
    await wait();
    await tap(find.textContaining('Done'));
    expect(find.text('Boneless chicken'), findsWidgets);
    await shot('4-shopping');
    await tap(find.text('Kids').last);
    await shot('5-kids');

    // It is kept on the device and read again.
    await fam.saveNow();
    final again = Family(await getApplicationSupportDirectory());
    await again.load();
    expect(again.kids.single.s('name'), 'Luke');
    expect(again.toBuy(DateTime.now()).single.s('title'), 'Boneless chicken');

    // The print window of the system, with the real page.
    final pdf = await pdfOf(daySheet(DateTime.now()));
    expect(await Device.printPdf(pdf, 'family-today'), true);
    await wait(5000);
    await shot('6-print');
  }, timeout: const Timeout(Duration(minutes: 6)));
}
