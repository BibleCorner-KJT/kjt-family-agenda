// Reminders on this phone only. They are worked out here for a year and handed to Android as a list;
// Android's side always waits for the next one, also when the app is not opened for weeks.
import 'dart:convert';

import 'data.dart';
import 'day.dart';
import 'device.dart';
import 'look.dart';
import 'words.dart';

const reminders = [(0, 'No reminder'), (15, '15 minutes before'), (60, '1 hour before'), (1440, '1 day before')];

String _last = '';

/// How far reminders are planned ahead.
const remindDays = 370;

/// The next reminders, by the clock on the wall, so that they stay right in another time zone and in summer time.
/// A phone that was lent to a child shows none.
List<Map<String, Object>> nextReminders(DateTime now) {
  if (!fam.parent || fam.lent) return const [];
  final l = <Map<String, Object>>[];
  for (final e in fam.main.of('event')) {
    final before = fam.remind[e.id] ?? 0;
    if (before == 0) continue;
    var d = dayOf(now);
    while (true) {
      final n = nextFall(e.s('day'), e.s('rep'), d, skip: e.l('skip'));
      if (n == null || daysBetween(now, n) > remindDays) break;
      // Without a time the morning of that day is meant. Counted without summer time: an hour before three is two.
      final t = e.s('time').isEmpty ? '09:00' : e.s('time'), at = DateTime.utc(n.year, n.month, n.day, int.parse(t.substring(0, 2)), int.parse(t.substring(3)) - before);
      final here = DateTime(at.year, at.month, at.day, at.hour, at.minute);
      if (here.isAfter(now)) {
        final when = [nearDay(n, here), e.s('time')].where((s) => s.isNotEmpty).join(', ');
        l.add({'on': at.toIso8601String().substring(0, 16), 'id': e.id, 'title': label(e), 'text': [when, fam.whoText(e)].where((s) => s.isNotEmpty).join(', '), 'short': when});
      }
      d = plus(n, 1);
    }
  }
  return l..sort((a, b) => '${a['on']}'.compareTo('${b['on']}'));
}

Future<void> _queue = Future.value();

/// One after the other, and always with what is true at that moment.
Future<void> planReminders() => _queue = _queue.then((_) => _plan()).catchError((_) {});

Future<void> _plan() async {
  if (!Device.canRemind) return;
  final t = jsonEncode({'group': tr('Reminders'), 'all': fam.remindAll, 'l': nextReminders(DateTime.now()).take(600).toList()});
  if (t == _last) return;
  _last = await Device.remind(t) ? t : '';
}
