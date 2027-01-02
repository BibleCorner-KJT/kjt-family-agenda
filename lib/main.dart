import 'dart:async';
import 'dart:io';
import 'dart:ui' show AppExitResponse;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:path_provider/path_provider.dart';

import 'device.dart';
import 'family.dart';
import 'look.dart';
import 'news.dart';
import 'remind.dart';
import 'screens/child.dart';
import 'screens/home.dart';
import 'screens/kids.dart';
import 'screens/settings.dart';
import 'screens/start.dart';
import 'screens/today.dart';
import 'screens/who.dart';
import 'themes.dart';
import 'update.dart';
import 'vault.dart';
import 'words.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(['KJT Family Agenda'], await rootBundle.loadString('LICENSE'));
    final apache = await rootBundle.loadString('assets/pics/LICENSE.txt');
    yield LicenseEntryWithLineBreaks(['Noto Emoji'], apache);
    yield LicenseEntryWithLineBreaks(const ['AndroidX', 'CameraX', 'Kotlin', 'Guava', 'ReLinker', 'Material Icons'], apache.substring(apache.indexOf('Apache License\n')));
    yield LicenseEntryWithLineBreaks(const ['libyuv'], await rootBundle.loadString('assets/licences/libyuv.txt'));
    yield LicenseEntryWithLineBreaks(['flag-icons'], await rootBundle.loadString('assets/flags/LICENSE.txt'));
    for (final (f, n) in [('OFL-Nunito', 'Nunito'), ('OFL-NotoSans', 'Noto Sans'), ('OFL-NotoSansArabic', 'Noto Sans Arabic')]) {
      yield LicenseEntryWithLineBreaks([n], await rootBundle.loadString('fonts/$f.txt'));
    }
  });
  final d = await getApplicationSupportDirectory();
  await d.create(recursive: true);
  Vault.wrap = Device.wrap;
  Vault.unwrap = Device.unwrap;
  fam = Family(d)..alsoClean = Device.clean;
  await fam.load();
  // A device for everyone begins with the question who is there.
  if (fam.everyone || fam.ready && !fam.parent) await fam.leave();
  await useLanguage(fam.language);
  // Pages that were printed the last time are not kept.
  unawaited(Device.clean().catchError((_) {}));
  runApp(const FamilyAgenda());
  unawaited(fam.sync());
  unawaited(updater.look());
  unawaited(Device.linuxUpdates(updater.waits));
}

/// Started by Android for a moment while the app is closed: reads what is new, tells it, and ends. Nothing is drawn.
@pragma('vm:entry-point')
Future<void> background() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    Vault.wrap = Device.wrap;
    Vault.unwrap = Device.unwrap;
    fam = Family(await getApplicationSupportDirectory());
    await fam.load();
    if (!fam.shared) return;
    await useLanguage(fam.language);
    final told = <Future<void>>[];
    fam.onNews = () => told.add(Future(() async {
          // The list of reminders first: an empty one also takes old messages away.
          await planReminders();
          await tellNews(open: false);
        }));
    await fam.sync(show: false);
    await Future.wait(told);
    await fam.saveNow();
  } catch (_) {
  } finally {
    await Device.done();
  }
}

class FamilyAgenda extends StatefulWidget {
  /// Only for tests of writing from right to left.
  final TextDirection? direction;
  const FamilyAgenda({super.key, this.direction});
  @override
  State<FamilyAgenda> createState() => _FamilyAgendaState();
}

class _FamilyAgendaState extends State<FamilyAgenda> with WidgetsBindingObserver {
  Timer? timer, plan, news;
  String _was = '', _lang = '';

  /// The child of this phone, or the lock, or the parents. When that changes, every open page closes.
  void follow() {
    final is_ = !fam.ready ? 'start' : !fam.parent ? 'child ${fam.asking ? '' : fam.myBox}' : !fam.lent ? 'open' : 'lent ${fam.asking ? '' : fam.kidNow}';
    if (is_ != _was) {
      if (_was.startsWith('lent') || is_.startsWith('lent') || _was.startsWith('child') && is_.startsWith('child')) {
        nav.currentState?.popUntil((r) => r.isFirst);
        bar.currentState?.clearSnackBars();
      }
      unawaited(Device.hide(is_.startsWith('lent') || fam.ready && fam.sharedDevice));
      // What a parent was reminded of is not left for the next one.
      if (fam.lent || !fam.parent) unawaited(planReminders());
      _was = is_;
    }
    plan ??= Timer(const Duration(seconds: 2), () {
      plan = null;
      unawaited(watch());
      unawaited(planReminders());
    });
  }

  bool? _watched;

  /// Android looks for news now and then while the app is closed, as long as the family shares and wants it.
  Future<void> watch() async {
    final on = fam.shared && fam.telling;
    if (on != _watched) {
      _watched = on;
      await Device.watch(on);
    }
    // Once, Android asks the person whether this app may send messages.
    if (!on || !Device.canRemind || fam.askedTell || fam.lent || fam.asking || WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) return;
    fam.askedTell = true;
    fam.changed();
    await Device.mayRemind();
  }

  bool get _seen => WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed || Platform.isWindows || Platform.isMacOS;

  /// The last moment that somebody touched the app or pressed a key.
  DateTime _touched = DateTime.now();
  bool _key(KeyEvent _) {
    _touched = DateTime.now();
    return false;
  }

  /// A device for everyone does not stay open on somebody's page.
  void idle() {
    if (!fam.sharedDevice || fam.asking) return;
    // Who writes on a keyboard of glass does not touch the app itself.
    final writing = WidgetsBinding.instance.platformDispatcher.views.any((v) => v.viewInsets.bottom > 0);
    if (DateTime.now().difference(_touched) >= Duration(minutes: writing && fam.minutes < 15 ? 15 : fam.minutes)) unawaited(fam.leave());
  }

  @override
  void initState() {
    super.initState();
    warning = () => const SaveLine();
    onTop = () => const UpdateBar();
    openSettings = (c) => open<void>(c, const Settings());
    HardwareKeyboard.instance.addHandler(_key);
    fam.addListener(follow);
    fam.onNews = () => unawaited(tellNews(open: _seen));
    Device.onLook(() async {
      hangUp();
      await fam.sync(show: false);
    });
    follow();
    WidgetsBinding.instance.addObserver(this);
    news = Timer.periodic(const Duration(seconds: 2), (_) => listen());
    timer = Timer.periodic(const Duration(minutes: 1), (_) {
      idle();
      // A new day begins by itself.
      if (mounted) setState(() {});
    });
  }

  /// Looks for news of the other phones: often while somebody uses the app, seldom when it only lies there, and never more than a slow website can bear.
  void listen() {
    if (!fam.shared || fam.busy || Platform.isAndroid && WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) return;
    final now = DateTime.now(), rest = now.difference(_touched).inMinutes, gap = (rest < 2 ? 5 : rest < 10 ? 15 : 40) * (1 + fam.fails.clamp(0, 5)), slow = fam.took.inMilliseconds * 2 ~/ 1000;
    if (now.difference(fam.lastTry).inSeconds >= (slow > gap ? slow : gap)) fam.sync(show: false);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_key);
    timer?.cancel();
    news?.cancel();
    plan?.cancel();
    fam.removeListener(follow);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s == AppLifecycleState.resumed) {
      unawaited(back());
      unawaited(planReminders());
      _touched = DateTime.now();
      if (_slept) hangUp();
      _slept = false;
      fam.sync(show: false);
      updater.look();
      setState(() {});
    } else if (s == AppLifecycleState.paused || s == AppLifecycleState.hidden) {
      _away ??= DateTime.now();
      // On a device of several people nothing of the last one is there when it is opened again.
      if (fam.ready && fam.sharedDevice && !fam.asking && !_cover) setState(() => _cover = true);
      if (s == AppLifecycleState.hidden) return;
      _slept = true;
      fam.saveNow();
      updater.putAway();
    }
  }

  /// Windows: the window is being closed. Everything is saved, and a new version that is ready is put in place.
  @override
  Future<AppExitResponse> didRequestAppExit() async {
    try {
      if (Platform.isWindows) await updater.closing().timeout(const Duration(seconds: 8));
    } catch (_) {}
    return AppExitResponse.exit;
  }

  DateTime? _away;
  bool _slept = false;
  bool _cover = false;

  /// After half a minute away a shared device asks who is there; after less the same person goes on where it was.
  Future<void> back() async {
    final a = _away;
    _away = null;
    if (a != null && fam.ready && fam.sharedDevice && DateTime.now().difference(a) >= const Duration(seconds: 30)) await fam.leave();
    idle();
    if (_cover && mounted) setState(() => _cover = false);
  }

  @override
  void didChangePlatformBrightness() => setState(() {});

  /// Takes the colours that were chosen. Open pages are drawn again when they change.
  void paint() {
    final l = lookOf(fam.look), dark = fam.shade == 2 || fam.shade == 0 && WidgetsBinding.instance.platformDispatcher.platformBrightness == Brightness.dark, p = dark ? l.dark : l.light;
    if (identical(p, colours) && _lang == lang) return;
    colours = p;
    _lang = lang;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      void again(Element e) {
        e.markNeedsBuild();
        e.visitChildren(again);
      }

      if (mounted) (context as Element).visitChildren(again);
    });
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: fam,
        builder: (context, _) {
          paint();
          return _app();
        },
      );

  Widget _app() => MaterialApp(
          title: 'KJT Family Agenda', debugShowCheckedModeBanner: false, theme: theme(), navigatorKey: nav, scaffoldMessengerKey: bar,
          locale: Locale(lang), supportedLocales: [for (final l in languages.keys) Locale(l)],
          localizationsDelegates: const [GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
          scrollBehavior: const MaterialScrollBehavior().copyWith(dragDevices: PointerDeviceKind.values.toSet()),
          builder: (c, w) {
            final m = MediaQuery.of(c);
            final t = MediaQuery(data: m.copyWith(textScaler: TextScaler.linear((m.textScaler.scale(16) / 16 * const [1.0, 1.15, 1.3][fam.bigger.clamp(0, 2)]).clamp(.9, 2.0))), child: w!);
            return AnnotatedRegion<SystemUiOverlayStyle>(
              value: SystemUiOverlayStyle(statusBarColor: Colors.transparent, statusBarBrightness: Brightness.dark, statusBarIconBrightness: Brightness.light, systemNavigationBarColor: card, systemNavigationBarIconBrightness: colours.dark ? Brightness.light : Brightness.dark),
              child: Listener(behavior: HitTestBehavior.translucent, onPointerDown: (_) => _touched = DateTime.now(), child: Stack(fit: StackFit.expand, textDirection: TextDirection.ltr, children: [widget.direction == null ? t : Directionality(textDirection: widget.direction!, child: t), if (_cover) ColoredBox(color: deep, child: Center(child: Image.asset('assets/icon.png', width: 120)))])),
            );
          },
          home: const Front(),
        );
}

/// Which side of the app is open.
class Front extends StatefulWidget {
  const Front({super.key});
  @override
  State<Front> createState() => FrontState();
}

class FrontState extends State<Front> {
  int tab = 0;

  /// Keeps what is open in the tabs when the screen is folded or turned.
  final _keep = GlobalKey();
  void go(int i) => setState(() => tab = i);

  @override
  Widget build(BuildContext context) => ListenableBuilder(listenable: fam, builder: (context, _) => _build(context));

  Widget _build(BuildContext context) {
    if (!fam.ready) return const Start();
    if (fam.asking) return const WhoPage();
    if (!fam.parent) return ChildHome(fam.boxes[fam.myBox] ?? fam.boxes.values.first);
    if (fam.lent) return ChildHome(fam.boxOf(fam.person(fam.kidNow)!)!);
    final tabs = [
      (tr('Agenda'), Icons.calendar_today_outlined, Agenda(go)), (tr('Home'), Icons.home_outlined, const HomePage()), (tr('Kids'), Icons.child_care_outlined, const Kids()),
    ];
    final width = MediaQuery.sizeOf(context).width, wide = width >= 800;
    Widget button(int i, bool side) {
      final (n, icon, _) = tabs[i];
      final on = i == tab;
      return Semantics(
        button: true, selected: on,
        child: InkWell(
          onTap: () => go(i), borderRadius: BorderRadius.circular(18),
          child: Container(
            constraints: BoxConstraints(minHeight: side ? 54 : 58), padding: side ? const EdgeInsets.symmetric(horizontal: 16) : const EdgeInsets.symmetric(vertical: 5),
            decoration: BoxDecoration(color: on && side ? tint : Colors.transparent, borderRadius: BorderRadius.circular(18)),
            child: side
                ? Row(children: [Icon(icon), const SizedBox(width: 14), Text(n, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17))])
                : Column(mainAxisAlignment: MainAxisAlignment.center, mainAxisSize: MainAxisSize.min, children: [
                    Container(padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 4), margin: const EdgeInsets.only(bottom: 2), decoration: BoxDecoration(color: on ? brand : Colors.transparent, borderRadius: BorderRadius.circular(20)), child: Icon(icon, size: 25, color: on ? onBrand : soft)),
                    FittedBox(fit: BoxFit.scaleDown, child: Text(n, textScaler: TextScaler.linear(MediaQuery.textScalerOf(context).scale(10) / 10 > 1.3 ? 1.3 : MediaQuery.textScalerOf(context).scale(10) / 10), style: TextStyle(fontSize: 13, fontWeight: on ? FontWeight.w800 : FontWeight.w700, color: on ? brand : soft))),
                  ]),
          ),
        ),
      );
    }

    final body = IndexedStack(key: _keep, index: tab, children: [for (final (_, _, w) in tabs) w]);
    return PopScope(
      canPop: tab == 0,
      onPopInvokedWithResult: (did, _) {
        if (!did) go(0);
      },
      child: wide
          ? Material(
              color: ground,
              child: Row(children: [
                Container(
                  width: 220, color: card, padding: const EdgeInsets.all(14),
                  child: SafeArea(child: Column(children: [
                    Padding(padding: const EdgeInsets.fromLTRB(4, 8, 4, 18), child: Row(children: [ClipRRect(borderRadius: BorderRadius.circular(10), child: Image.asset('assets/icon.png', width: 42)), const SizedBox(width: 10), const Expanded(child: Text('Family Agenda', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17, height: 1.15)))])),
                    for (var i = 0; i < tabs.length; i++) Padding(padding: const EdgeInsets.only(bottom: 4), child: button(i, true)),
                  ])),
                ),
                Expanded(child: body),
                // On a wide screen the plan lies beside the day.
                if (width >= 1150 && tab == 0) ...[VerticalDivider(width: 1, color: thin), const SizedBox(width: 400, child: CalendarPage(beside: true))],
              ]),
            )
          : Scaffold(
              body: body,
              bottomNavigationBar: Material(
                color: card,
                child: SafeArea(top: false, child: Padding(padding: const EdgeInsets.fromLTRB(8, 6, 8, 8), child: Row(children: [for (var i = 0; i < tabs.length; i++) Expanded(child: button(i, false))]))),
              ),
            ),
    );
  }
}

