// The other phone of a made-up family, for the trial with a virtual phone. STEP says what it does.
import 'dart:convert';
import 'dart:io';

import 'package:family_agenda/data.dart';
import 'package:family_agenda/family.dart';
import 'package:family_agenda/locks.dart';
import 'package:flutter_test/flutter_test.dart';

void main() => test('mum', () async {
      final step = Platform.environment['STEP']!, x = Platform.environment['X'] ?? '', d = await Directory('/tmp/mum').create();
      final f = Family(d, post: (b) => postTo('http://127.0.0.1:8077/', b));
      await f.load();
      final day = dayKey(plus(DateTime.now(), 1)), box = f.mainId;
      switch (step) {
        case 'join':
          await f.start(christian: true);
          f.savePerson({'name': 'Mum', 'child': false, 'color': 1});
          final k = f.savePerson({'name': 'Kim', 'child': true, 'color': 2});
          f.put(f.boxOf(f.person(k)!)!.id, 'homework', {'title': 'Was there before', 'due': day});
          await f.turnOn('Phone of Mum');
          await f.sync();
          await f.welcome(readCode(x)!, name: 'Test phone');
        case 'plan':
          f.saveEvent({'title': x, 'day': day, 'time': '15:30', 'who': <String>[]});
        case 'much':
          final s = f.put(box, 'shop', {'title': 'Butcher of the square', 'g': '', 'kinds': ['Butcher']});
          for (final (t, g, at) in [('Prosciutto', 'Prosciutto', s), ('Pistachios', 'Pistachios', ''), ('Lamb chops', 'Lamb chops', s), ('Grandma flour', '', '')]) {
            f.put(box, 'buy', {'title': t, 'g': g, 'shop': at, 'qty': '', 'cart': false, 'until': '', 'every': 0, 'x': false});
          }
          f.put(box, 'need', {'title': 'Shelf is loose', 'g': '', 'type': 'broken', 'due': '', 'done': false});
          f.saveEvent({'title': x, 'day': day, 'time': '', 'who': <String>[]});
      }
      await f.sync();
      expect(f.state, SyncState.fine);
      await f.saveNow();
      // ignore: avoid_print
      print('MUM ${jsonEncode([for (final i in f.main.items.values) if (const {'event', 'need', 'buy', 'shop'}.contains(i.kind)) i.s('title')])}');
      f.dispose();
    }, timeout: const Timeout(Duration(minutes: 3)));
