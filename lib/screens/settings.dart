import 'dart:io';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data.dart';
import '../day.dart';
import '../device.dart';
import '../family.dart';
import '../lists.dart' show goods;
import '../look.dart';
import '../parts.dart';
import '../remind.dart';
import '../themes.dart';
import '../version.dart';
import '../words.dart';
import 'child.dart';
import 'paper.dart';
import 'phones.dart';
import 'start.dart' show askCode, fileWhy, parents;
import 'today.dart' show VersionLine, open;

String stateText() => switch (fam.state) {
      SyncState.off => tr('Only on this device'),
      SyncState.working => tr('Syncing …'),
      // True only when nothing waits here any more.
      SyncState.fine => fam.waiting > 0 ? tr('Syncing …') : tr('All phones are up to date'),
      SyncState.offline => tr('Saved here. Waiting for internet'),
      SyncState.notYet => tr('The website does not answer yet. Nothing is lost.'),
      SyncState.removed => tr('This phone was taken out of the family'),
      SyncState.trouble => fam.stuck > 0 ? tr('Saved here. {0} changes could not be sent yet.', [fam.stuck]) : tr('Saved here. Syncing did not work, the app tries again.'),
    };

/// Something waits that a tap can help with.
bool get syncWaits => const {SyncState.offline, SyncState.trouble, SyncState.notYet}.contains(fam.state);

String personKind(Item p) => p.b('child') ? tr('Child') : tr(parents[p.s('role')]?.$1 ?? 'Grown-up');

class Settings extends Screen {
  const Settings({super.key});
  @override
  Widget view(BuildContext context) {
    Widget toggle(String t, String sub, bool on, void Function(bool) f) => Line(t, sub: sub, end: Switch(value: on, onChanged: f, activeTrackColor: brand), tap: () => f(!on));
    return Page1(tr('Settings'), wheel: false, [
      const VersionLine(),
      if (fam.parent) ...[
        Head(tr('Family'), more: tr('Add'), tap: () => editPerson(context)),
        Rows([for (final p in fam.people) Line(p.s('name'), lead: Dot.of(p), sub: personKind(p), end: Icon(Icons.chevron_right, color: soft), tap: () => editPerson(context, p: p))]),
      ],
      Head(tr('Phones of the family')),
      Rows([
        if (fam.parent && fam.shared && fam.compared.isNotEmpty) Line(tr('The phones hold the same'), sub: tr('Compared: {0}', [nearDay(readDay(fam.compared.values.reduce((a, b) => a.compareTo(b) < 0 ? a : b))!, clock())]), lead: Icon(Icons.verified_outlined, color: good)),
        Line(stateText(), sub: fam.shared && fam.lastGood != null ? tr('Last time: {0}', [TimeOfDay.fromDateTime(fam.lastGood!).format(context)]) : '', lead: Icon(fam.shared ? Icons.sync_lock : Icons.phonelink_off, color: brand),
            right: !fam.shared ? '' : syncWaits ? tr('Try again') : !fam.parent ? tr('Sync now') : '', rightColor: brand, tap: fam.shared ? fam.sync : null),
        if (fam.parent) Line(tr('Share with other phones'), lead: Icon(Icons.phonelink_ring, color: brand), end: Icon(Icons.chevron_right, color: soft), tap: () => open(context, const Phones())),
      ]),
      if (fam.parent) ...[
        Head(tr('School days')),
        Pick([(31, tr('Monday to Friday')), (79, tr('Sunday to Thursday')), if (!const {31, 79}.contains(fam.schoolDays)) (fam.schoolDays, [for (var i = 0; i < 7; i++) if (fam.schoolDays >> i & 1 == 1) weekday(i + 1)].join(', ')), (0, tr('Other days'))], (n) => n == fam.schoolDays, (n) => n == 0 ? _school(context) : fam.setSchoolDays(n)),
        Head(tr('Christian mode')),
        Rows([
          toggle(tr('Christian mode'), tr('Feasts, fasts, name days and prayers'), fam.christian, (v) => fam.saveSettings({'christian': v})),
          if (fam.christian) toggle(tr('Old calendar'), tr('Christmas on 7 January'), fam.oldCalendar, (v) => fam.saveSettings({'calendar': v ? 'old' : 'new'})),
        ]),
      ],
      if (fam.parent) ...[
        Head(tr('Shopping')),
        Rows([Line(tr('What we never buy'), sub: fam.hidden.isEmpty ? tr('For example Baby or Pets. These groups are then not shown.') : fam.hidden.map(tr).join(', '), lead: Icon(Icons.visibility_off_outlined, color: brand), end: Icon(Icons.chevron_right, color: soft), tap: () => _never(context)),
          Line(tr('Weights'), sub: tr('For meat, cheese, vegetables'), lead: Icon(Icons.scale_outlined, color: brand), right: fam.pounds ? 'lb' : 'kg, g', rightColor: brand, tap: () => fam.saveSettings({'weight': fam.pounds ? 'kg' : 'lb'}))]),
      ],
      if (languages.length > 1) ...[
        Head(tr('Language')),
        Pick([('auto', tr('Like the phone')), for (final e in languages.entries) (e.key, e.value)], (l) => l == fam.language, (l) async {
          fam.language = l;
          await useLanguage(l);
          fam.changed();
        }),
      ],
      Head(tr('Colours')),
      Pick([(0, tr('Like the phone')), (1, tr('Light')), (2, tr('Dark'))], (n) => n == fam.shade, (n) {
        fam.shade = n;
        fam.changed();
      }),
      const SizedBox(height: 10),
      Rows([
        for (final l in looks)
          Line(tr(l.name), lead: Swatch3(l), end: l.id == lookOf(fam.look).id ? Icon(Icons.check_circle, color: brand, semanticLabel: tr('Chosen')) : null, tap: () {
            fam.look = l.id;
            fam.changed();
          }),
      ]),
      Head(tr('This device')),
      Rows([
        Line(tr('Letters'), sub: tr('How big'), end: Pick([(0, 'A'), (1, 'A+'), (2, 'A++')], (n) => n == fam.bigger, (n) {
          fam.bigger = n;
          fam.changed();
        })),
        Line(tr('Paper for printing'), end: Pick([('a4', 'A4'), ('letter', 'Letter')], (p) => p == paperNow, (p) {
          fam.paper = p;
          fam.changed();
        })),
        if (fam.parent)
          Line(fam.pin.isEmpty ? tr('Choose a PIN for parents') : tr('Change the PIN'), lead: Icon(Icons.pin_outlined, color: brand), tap: () async {
            if (!await parentOnly(context) || !context.mounted) return;
            if (await newPin(context)) say(tr('Saved'));
          }),
        if (fam.parent)
          toggle(tr('A device for everyone'), tr('It asks who is there when it opens, and when it was left for a while. Parents need their PIN.'), fam.everyone, (v) async {
            if (v && fam.pin.isEmpty && !await newPin(context)) return;
            fam.everyone = v;
            fam.changed();
          }),
        if (fam.sharedDevice)
          Line(tr('Ask again after'), sub: tr('minutes without use'), end: Pick([for (final m in [1, 5, 15]) (m, '$m')], (m) => m == fam.minutes, (m) {
            fam.minutes = m;
            fam.changed();
          })),
        if (fam.parent && Device.canRemind) ...[
          const RemindLine(),
          toggle(tr('Reminders with names on the locked screen'), tr('Otherwise only the time can be read there'), fam.remindAll, (v) {
            fam.remindAll = v;
            fam.changed();
          }),
        ],
        if (fam.shared)
          toggle(tr('Tell me what others add'), Device.canRemind ? tr('Appointments, homework, things to buy or to do. With the app closed it can take half an hour or longer.') : tr('Appointments, homework, things to buy or to do. Only while the app runs.'), fam.telling, (v) {
            fam.telling = v;
            fam.askedTell = false;
            fam.changed();
          }),
        if (!Platform.isLinux)
          toggle(Platform.isMacOS ? tr('Tell me about new versions') : tr('New versions by themselves'), tr('Only the public page of the app is asked'), fam.autoUpdate, (v) {
            fam.autoUpdate = v;
            fam.changed();
          }),
      ]),
      if (fam.parent) ...[
        Head(tr('A safe copy')),
        Rows([
          Line(tr('Save a locked copy in a file'), sub: readDay(fam.lastBackup) == null ? tr('You get a code for it. Only that code opens the file.') : tr('Last time: {0}', [longDay(readDay(fam.lastBackup)!)]), lead: Icon(Icons.save_outlined, color: brand), tap: () => _backup(context)),
          Line(tr('Check a saved file'), sub: tr('Nothing is changed by this'), lead: Icon(Icons.fact_check_outlined, color: brand), tap: () => _check(context)),
        ]),
      ],
      Head(tr('About')),
      Rows([
        Line(tr('Private'), sub: tr('No ads, no account, no tracking, no chat. What leaves this device is locked first, and only your family has the keys.'), lead: Icon(Icons.verified_user_outlined, color: brand), end: Icon(Icons.chevron_right, color: soft), tap: () => open(context, const Privacy())),
        Line(tr('Open source'), sub: tr('Everyone may read how this app is made, check it and make it better.'), lead: Icon(Icons.code, color: brand), end: Icon(Icons.chevron_right, color: soft), tap: () => open(context, const Licences())),
        Line('KJT Family Agenda™ $appVersion', sub: tr('by Knowing Jesus Today'), lead: ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.asset('assets/icon.png', width: 36)),
            end: Icon(Icons.chevron_right, color: soft), tap: () => open(context, const Licences())),
      ]),
      const SizedBox(height: 10),
      Big.plain(tr('Take the family off this device'), () async {
        if (!await sure(context, tr('Take the family off this device?'), '${fam.shared ? tr('Everything here is deleted. The other phones keep everything.') : tr('Everything is deleted. This is the only copy, unless you saved one in a file.')} ${tr('Files and papers that you saved yourself stay where they are.')}', tr('Delete everything here'))) return;
        if (!context.mounted || fam.parent && !await parentOnly(context)) return;
        nav.currentState?.popUntil((r) => r.isFirst);
        if (!await fam.forget()) say(tr('Some of it could not be deleted yet. The app finishes this at the next start.'));
      }),
    ]);
  }

  Future<void> _backup(BuildContext context) async {
    final (b, code) = await fam.backup();
    if (!await Device.save(b, 'family-agenda-${dayKey(clock())}.kjtfamily', 'application/octet-stream')) return;
    fam.lastBackup = dayKey(clock());
    fam.changed();
    if (context.mounted) await open(context, CodePaper(code, recovery: false));
  }

  Future<void> _check(BuildContext context) async {
    final b = await Device.open();
    if (b == null || !context.mounted) return;
    await askCode(context, tr('The code for this file'), (code) async {
      final (main, l) = await fam.readBackup(b, code);
      final m = l.firstWhere((b) => b.id == main);
      say(tr('The file is good. In the family: {0}', [[for (final p in m.of('person')) p.s('name')].join(', ')]));
    }, fileWhy, yes: tr('Check'));
  }

  Future<void> _never(BuildContext context) {
    final no = {...fam.hidden};
    return sheet(context, tr('What we never buy'), foot: (c, _) => Big.green(tr('Save'), () {
          fam.saveSettings({'hide': no.toList()});
          Navigator.pop(c);
        }), (c, set) => [
          Text(tr('Tap what your family does not need. It can still be found by typing.'), style: TextStyle(color: soft)),
          const SizedBox(height: 12),
          Pick([for (final (g, _) in goods) (g, tr(g))], no.contains, (g) => set(() => no.contains(g) ? no.remove(g) : no.add(g)), pics: true),
        ]);
  }

  Future<void> _school(BuildContext context) {
    var d = fam.schoolDays;
    return sheet(context, tr('School days'), (c, set) => [
          Pick([for (var i = 0; i < 7; i++) (i, weekday(i + 1))], (i) => d >> i & 1 == 1, (i) => set(() => d = d ^ 1 << i)),
          const SizedBox(height: 12),
          Big.green(tr('Save'), d == 0 ? null : () {
            fam.setSchoolDays(d);
            Navigator.pop(c);
          }),
        ]);
  }
}

/// What protects what, in plain words.
/// Whether Android lets the app remind, and when the next time is.
class RemindLine extends StatefulWidget {
  const RemindLine({super.key});
  @override
  State<RemindLine> createState() => _RemindLineState();
}

class _RemindLineState extends State<RemindLine> with WidgetsBindingObserver {
  bool? may;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    look();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) look();
  }

  Future<void> look() async {
    final m = await Device.reminds();
    if (mounted) setState(() => may = m);
  }

  @override
  Widget build(BuildContext context) {
    final l = nextReminders(DateTime.now()), on = l.isEmpty ? '' : '${l.first['on']}';
    return Line(tr('Reminders on this phone'),
        sub: may == false ? tr('This phone does not let the app remind you.') : on.isEmpty ? tr('None is planned. You set them in an appointment.') : tr('Next: {0}', ['${nearDay(DateTime.parse(on), clock())}, ${on.substring(11)}']),
        lead: Icon(may == false ? Icons.notifications_off_outlined : Icons.notifications_outlined, color: may == false ? warn : brand), end: Icon(Icons.chevron_right, color: soft), tap: Device.remindSettings);
  }
}

class Privacy extends StatelessWidget {
  const Privacy({super.key});
  @override
  Widget build(BuildContext context) => Page1(tr('Private'), wheel: false, [
        for (final (i, t, s) in [
          (Icons.smartphone, tr('On this device'), tr('What is saved is locked, and lies in the closed folder of this app. Please use the lock of your phone too. On a computer, give children a login of their own.')),
          (Icons.pin_outlined, tr('The PIN for parents'), tr('It keeps children on their own page. It does not lock the device itself.')),
          (Icons.sync_lock, tr('Between your phones'), tr('Everything is locked before it leaves the phone. The website only keeps closed boxes and cannot open them.')),
          (Icons.save_outlined, tr('The saved file'), tr('It is locked. Only the code that was printed for it opens it.')),
          (Icons.print_outlined, tr('Printed pages'), tr('Everyone can read them, also as a PDF file. Gift ideas are never printed.')),
        ]) ...[Head(t), Hint(s, icon: i)],
      ]);
}

/// The licence of the app, and everything in it that others made.
class Licences extends StatelessWidget {
  const Licences({super.key});
  @override
  Widget build(BuildContext context) => Page1(tr('Open source'), wheel: false, [
        Text('KJT Family Agenda™ $appVersion', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
        Text('© 2026-2027 The KJT team, Knowing Jesus Today\nGNU GPL 2.0-or-later', style: small, textDirection: TextDirection.ltr),
        const SizedBox(height: 12),
        Text(tr('The code is free to use. The KJT names and logos are not.'), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        Text(tr('Texts, translations, icons, music, pictures and data from others keep their own licences.'), style: const TextStyle(fontSize: 17)),
        for (final (t, l) in parts) ...[Head(tr(t)), Rows([for (final (n, licence) in l) Line(n, sub: licence == 'Public domain' ? tr(licence) : licence)])],
        const SizedBox(height: 8),
        Rows([
          Line(tr('All licences in full'), lead: Icon(Icons.description_outlined, color: brand), end: Icon(Icons.chevron_right, color: soft),
              tap: () => showLicensePage(context: context, applicationName: 'KJT Family Agenda', applicationVersion: appVersion, applicationLegalese: '© 2026-2027 The KJT team, Knowing Jesus Today. GNU GPL 2.0-or-later.\n${tr('The code is free to use. The KJT names and logos are not.')}\n${tr('Texts, translations, icons, music, pictures and data from others keep their own licences.')}')),
          Line(tr('The code'), sub: 'github.com/BibleCorner-KJT/kjt-family-agenda', lead: Icon(Icons.code, color: brand), end: Icon(Icons.open_in_new, color: soft), tap: () => launchUrl(Uri.parse('https://github.com/BibleCorner-KJT/kjt-family-agenda'), mode: LaunchMode.externalApplication)),
        ]),
      ]);
}

/// Shows the colours of a theme.
class Swatch3 extends StatelessWidget {
  final Look l;
  const Swatch3(this.l, {super.key});
  @override
  Widget build(BuildContext context) {
    final p = colours.dark ? l.dark : l.light;
    Widget c(Color c) => Expanded(child: ColoredBox(color: c));
    return Container(
      width: 66, height: 34, clipBehavior: Clip.antiAlias, decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), border: Border.all(color: soft)),
      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [c(p.head), c(p.gold), c(p.tint)]),
    );
  }
}

/// Everyone at home. The second parent is known by itself: with a father in the family it is the mother.
Future<void> editPerson(BuildContext context, {Item? p, bool? child, String role = ''}) {
  final name = TextEditingController(text: p?.s('name') ?? '');
  final have = {for (final x in fam.people) x.s('role')};
  var kid = p?.b('child') ?? child ?? true, as = p?.s('role') ?? role, color = p?.n('color') ?? fam.people.length % kidColors.length, face = p == null ? 0 : faceOf(p), bday = p?.s('bday') ?? '', nday = p?.s('nday') ?? '', busy = false;
  return sheet(context, p == null ? (child == true ? tr('New child') : role.isNotEmpty ? tr(parents[role]!.$1) : tr('New in the family')) : p.s('name'), foot: (c, set) => Big.green(tr('Save'), name.text.trim().isEmpty ? null : () {
    final was = p == null ? 0 : faceOf(p), id = fam.savePerson({if (!kid && face != was) 'face': face, 'name': name.text.trim(), 'child': kid, if (as.isNotEmpty || p != null && p.f.containsKey('role')) 'role': as, 'color': color, 'bday': bday, 'nday': nday}, id: p?.id);
    if (kid && face != was) fam.put(fam.boxOf(fam.person(id)!)!.id, 'face', {'n': face}, id: 'face');
    Navigator.pop(c);
  }), (c, set) {
    Widget date(String t, String v, void Function(String) f) => Big.plain(v.isEmpty ? t : '$t: ${monthDay(DateTime(2024, int.parse(v.substring(0, 2)), int.parse(v.substring(3))))}', () async {
          final d = await askDay(c, v.isEmpty ? DateTime(clock().year, 6, 15) : DateTime(clock().year, int.parse(v.substring(0, 2)), int.parse(v.substring(3))));
          // Only the day and the month are kept, never the year of birth.
          if (d != null) set(() => f('${two(d.month)}-${two(d.day)}'));
        }, icon: Icons.cake_outlined);
    return [
      TextField(controller: name, textCapitalization: TextCapitalization.words, decoration: InputDecoration(hintText: kid || parents[as] == null ? tr('Name') : tr(parents[as]!.$2)), onChanged: (_) => set(() {})),
      const SizedBox(height: 12),
      if (child == null && !(p?.b('child') ?? false))
        Pick([if (p == null) ('child', tr('Child')), for (final r in parents.entries) if (!have.contains(r.key) || p?.s('role') == r.key) (r.key, tr(r.value.$1)), ('', tr('Another grown-up'))], (r) => r == (kid ? 'child' : as), (r) => set(() {
              kid = r == 'child';
              as = kid ? '' : r;
            })),
      const SizedBox(height: 12),
      Wrap(spacing: 10, runSpacing: 10, children: [
        for (var i = 0; i < kidColors.length; i++)
          Semantics(
            button: true, selected: i == color, label: tr('Colour {0}', [i + 1]),
            child: InkWell(
              onTap: () => set(() => color = i), customBorder: const CircleBorder(),
              child: Container(width: 48, height: 48, decoration: BoxDecoration(color: kidColors[i], shape: BoxShape.circle, border: i == color ? Border.all(color: ink, width: 3) : null), child: i == color ? const Icon(Icons.check, color: onGold) : null),
            ),
          ),
      ]),
      const SizedBox(height: 10),
      Rows([Line(tr('Face'), lead: Dot(name.text.trim().isEmpty ? '?' : name.text.trim().characters.first.toUpperCase(), kidColors[color], size: 48, face: face), right: face == 0 ? tr('Choose') : tr('Change'), rightColor: brand, tap: () async {
        final n = await chooseFace(c, face, of: p);
        if (n != null && c.mounted) set(() => face = n);
      })]),
      const SizedBox(height: 4),
      date(tr('Birthday'), bday, (v) => bday = v),
      if (fam.christian) date(tr('Name day'), nday, (v) => nday = v),
      if (p != null && (kid || fam.people.length > 1))
        Big.plain(tr('Take out of the family'), busy ? null : () async {
          if (!await sure(c, tr('Take {0} out?', [p.s('name')]), tr('Homework, stars and phones of {0} are taken out too. This cannot be undone.', [p.s('name')]), tr('Yes, take out'))) return;
          set(() => busy = true);
          try {
            await fam.removePerson(p.id);
            if (c.mounted) Navigator.popUntil(c, (r) => r.isFirst);
          } catch (_) {
            say(tr('This needs the internet. Please try again later.'));
            if (c.mounted) set(() => busy = false);
          }
        }),
    ];
  });
}
