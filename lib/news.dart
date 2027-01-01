// Telling what somebody else of the family put in: in the app while it is open, otherwise as a message of the phone.
import 'data.dart';
import 'day.dart';
import 'device.dart';
import 'look.dart';
import 'names.dart';
import 'words.dart';

/// Title, lines, and what may be read by anybody. Null when there is nothing worth a message. Forgets what it told.
(String, String, String)? takeNews(DateTime now) {
  final all = [...fam.added], lines = <String>[], buy = <String>[], from = <String>{};
  fam.added.clear();
  for (final (box, id, by) in all) {
    final b = fam.boxes[box], i = b?.items[id];
    if (b == null || i == null || i.gone || i.b('done')) continue;
    final kid = fam.parent && box != fam.mainId ? fam.nameOf(b.child) : '';
    if (i.kind == 'buy') {
      if (i.b('cart') || fam.waits(i, now)) continue;
      buy.add(label(i));
    } else if (i.kind == 'event') {
      // What is over already is no news.
      final d = nextFall(i.s('day'), i.s('rep'), dayOf(now), skip: i.l('skip'));
      if (d == null) continue;
      lines.add([label(i), nearDay(d, now), if (i.s('time').isNotEmpty) i.s('time')].join(', '));
    } else if (i.kind == 'ask') {
      if (i.s('state').isNotEmpty) continue;
      lines.add('${tr('{0} asks', [kid])}: ${i.s('text')}');
    } else if (i.kind == 'homework') {
      final d = readDay(i.s('due'));
      lines.add([kid.isEmpty ? i.s('title') : '$kid: ${i.s('title')}', if (d != null) nearDay(d, now)].join(', '));
    } else {
      lines.add(label(i));
    }
    from.add(fam.parent ? fam.main.items[by]?.s('name') ?? '' : '');
  }
  if (buy.isNotEmpty) lines.add('${tr('To buy')}: ${buy.take(6).join(', ')}${buy.length > 6 ? ', ${tr('{0} more', [buy.length - 6])}' : ''}');
  if (lines.isEmpty) return null;
  final one = from.length == 1 ? from.single : '';
  return (
    one.isEmpty ? tr('New in the Agenda') : tr('New from {0}', [one]),
    [...lines.take(5), if (lines.length > 5) tr('{0} more', [lines.length - 5])].join('\n'),
    tr('Something new in the Agenda'),
  );
}

/// [open]: somebody looks at the app right now.
Future<void> tellNews({required bool open}) async {
  final n = takeNews(clock());
  if (n == null || !fam.telling) return;
  final (title, text, short) = n;
  // On a device of several people nobody reads what is not meant for him.
  final secret = fam.lent || fam.asking || fam.sharedDevice;
  if (open) {
    if (!fam.lent && !fam.asking) tell('$title\n$text');
    return;
  }
  await Device.tell(secret ? 'KJT Family Agenda' : title, secret ? short : text, short, tr('What others add'), all: fam.remindAll && !secret);
}
