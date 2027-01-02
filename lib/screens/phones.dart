import 'dart:async';
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zxing_lib/common.dart';
import 'package:zxing_lib/qrcode.dart';
import 'package:zxing_lib/zxing.dart';

import '../data.dart' show Item;
import '../device.dart';
import '../family.dart';
import '../locks.dart';
import '../look.dart';
import '../words.dart';
import 'child.dart' show newPin;
import 'paper.dart';
import 'settings.dart';
import 'today.dart' show open;

String whyNot(Object e) => e is SyncError
    ? e.code == 404 && e.word == 'none'
        ? tr('The website does not answer yet. Please try again later.')
        : e.word == 'no code'
            ? tr('This code is not known. Please look at the new phone again.')
            : e.word == 'full' || e.word == 'slow'
                ? tr('Too much at once. Please try again later.')
                : e.word == 'last_parent'
                    ? tr('The last parent’s phone cannot be taken out.')
                    : tr('That did not work ({0}). Please try again.', [e.word])
    : tr('No internet, or the website does not answer. Please try again later.');

/// From the page of a child: straight to its own phone or computer. Sharing is started on the way, if it is not on yet.
Future<void> addDevice(BuildContext context, Item kid) => Navigator.push<void>(context, MaterialPageRoute(builder: (_) => fam.shared ? AddPhone(kid: kid.id) : Phones(kid: kid.id)));

class Phones extends StatefulWidget {
  /// Opened to add the phone of this child.
  final String kid;
  const Phones({super.key, this.kid = ''});
  @override
  State<Phones> createState() => _PhonesState();
}

class _PhonesState extends State<Phones> with Live {
  bool busy = false;

  Future<void> run(Future<void> Function() work) async {
    setState(() => busy = true);
    try {
      await work();
    } catch (e) {
      say(whyNot(e));
    }
    if (mounted) setState(() => busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final all = fam.devices.where((d) => !d.b('paper')).toList()..sort((a, b) => a.s('since').compareTo(b.s('since')));
    return Page1(tr('Share with other phones'), wheel: false, bottom: busy
        ? Padding(padding: const EdgeInsets.all(14), child: Center(child: CircularProgressIndicator(color: brand)))
        : fam.shared
            ? Big.green(tr('Add a phone or computer'), () => open(context, const AddPhone()), icon: Icons.qr_code_scanner)
            : Big.green(tr('Start sharing'), () => run(() async {
                final code = await fam.turnOn(tr('This phone'));
                if (context.mounted) await open(context, CodePaper(code));
                if (context.mounted && widget.kid.isNotEmpty) await Navigator.pushReplacement<void, void>(context, MaterialPageRoute(builder: (_) => AddPhone(kid: widget.kid)));
              }), icon: Icons.sync_lock), [
      if (!fam.shared) ...[
        Hint(tr('Everything is locked on this phone first, then kept on our website for the other phones. The website cannot open it.'), icon: Icons.lock_outline),
        Hint(tr('The website can only see that some phones use it, when, and how much is stored.'), icon: Icons.visibility_outlined, color: tint),
        Hint(tr('After that you get a code for your paper. It opens the family again if all phones are lost.'), icon: Icons.print_outlined, color: note),
      ] else ...[
        Rows([Line(stateText(), lead: Icon(Icons.sync_lock, color: brand), right: syncWaits ? tr('Try again') : tr('Sync now'), rightColor: brand, tap: fam.sync)]),
        Head(tr('Phones')),
        Rows([
          for (final d in all)
            Line(d.s('name'),
                sub: [d.s('for').isEmpty ? tr('Parent') : tr('Child: {0}', [[for (final k in d.s('for').split(',')) fam.person(k)?.s('name') ?? ''].join(', ')]), if (d.id == fam.me.id) tr('this one')].join(', '),
                lead: Icon(d.s('for').isEmpty ? Icons.smartphone : Icons.child_care, color: brand),
                right: d.id == fam.me.id || busy ? '' : tr('Take out'), rightColor: warn,
                tap: d.id == fam.me.id || busy ? null : () async {
                  if (await sure(context, tr('Take out {0}?', [d.s('name')]), tr('It gets nothing new from now on, and forgets the family as soon as it goes online. What somebody already saw on it cannot be taken back.'), tr('Yes, take out'))) await run(() => fam.removeDevice(d.id));
                }),
        ]),
        Head(tr('If all phones are lost')),
        Rows([
          Line(tr('New code for the paper'), sub: tr('The old paper stops working'), lead: Icon(Icons.print_outlined, color: brand), tap: busy ? null : () => run(() async {
                final code = await fam.newPaper();
                if (context.mounted) await open(context, CodePaper(code));
              })),
          Line(tr('Stop sharing'), sub: tr('Deletes everything on the website'), lead: Icon(Icons.cloud_off_outlined, color: warn), tap: busy ? null : () async {
            if (await sure(context, tr('Stop sharing?'), tr('The locked boxes on the website are deleted. This phone keeps everything. The other phones get nothing new.'), tr('Yes, stop'))) await run(fam.deleteOnline);
          }),
        ]),
      ],
    ]);
  }
}

/// On a parent's phone: reads the code that the new phone shows.
class AddPhone extends StatefulWidget {
  /// The child that is chosen already; another one can be added.
  final String kid;
  const AddPhone({super.key, this.kid = ''});
  @override
  State<AddPhone> createState() => _AddPhoneState();
}

class _AddPhoneState extends State<AddPhone> with Live {
  /// 'parent', 'all', or the children who share it.
  String who = '';
  late final Set<String> kids = {if (widget.kid.isNotEmpty) widget.kid};
  bool get chosen => who.isNotEmpty || kids.isNotEmpty;
  Uint8List? code;
  bool typing = !Device.hasCamera, busy = false;
  final text = TextEditingController(), name = TextEditingController();

  @override
  void dispose() {
    text.dispose();
    name.dispose();
    super.dispose();
  }

  Future<void> add() async {
    // A device for everyone keeps the parents' pages behind the PIN, so there has to be one.
    if (who == 'all' && fam.pin.isEmpty && !await newPin(context)) return;
    if (!mounted) return;
    setState(() => busy = true);
    final n = name.text.trim().isNotEmpty ? name.text.trim() : who == 'all' ? tr('Device for everyone') : kids.isEmpty ? tr('Phone of a parent') : tr('Phone of {0}', [[for (final k in fam.kids) if (kids.contains(k.id)) k.s('name')].join(', ')]);
    try {
      await fam.welcome(code!, name: n, kid: [for (final k in fam.kids) if (kids.contains(k.id)) k.id].join(','), all: who == 'all');
      if (mounted) Navigator.pop(context);
      say(tr('Welcome! The new phone opens in a few seconds.'));
    } catch (e) {
      say(whyNot(e));
      if (mounted) {
        setState(() {
          busy = false;
          code = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => Secret(Page1(tr('Add a phone or computer'), wheel: false, bottom: code == null || !chosen ? null : Big.green(busy ? tr('One moment …') : tr('Let it in'), busy ? null : add), [
        Head(tr('1. On the new phone')),
        Text(tr('Open the app there and choose "Join my family". It shows a code.')),
        Head(tr('2. Whose is it?')),
        Pick([('parent', tr('A parent')), ('all', tr('Everyone')), for (final k in fam.kids) (k.id, k.s('name'))], (k) => k == who || kids.contains(k), (k) => setState(() {
              if (k == 'parent' || k == 'all') {
                who = k;
                kids.clear();
              } else {
                who = '';
                kids.contains(k) ? kids.remove(k) : kids.add(k);
              }
            })),
        if (who == 'all') Hint(tr('For a tablet or computer that stays at home. It asks who is there. Parents need their PIN.'), icon: Icons.people_outline),
        if (who == 'parent') Hint(tr('A parent sees and changes everything.'), icon: Icons.visibility_outlined),
        if (kids.isNotEmpty) Hint(tr('This phone gets only what belongs to {0}.', [[for (final k in fam.kids) if (kids.contains(k.id)) k.s('name')].join(', ')]), icon: Icons.lock_outline),
        if (fam.kids.length > 1 && who.isEmpty) Text(tr('Several children can share one device: tap each of them. They can open each other’s pages.'), style: small),
        if (chosen) ...[
          Head(code == null ? tr('3. Scan the code') : tr('3. The code is read')),
          if (code == null && !typing) ...[
            Scanner((s) => setState(() => code = readCode(s))),
            Big.plain(tr('Type the code instead'), () => setState(() => typing = true)),
          ],
          if (code == null && typing) ...[
            TextField(controller: text, textCapitalization: TextCapitalization.characters, autocorrect: false, decoration: InputDecoration(hintText: tr('The 32 letters under the picture')), onChanged: (t) => setState(() => code = readCode(t))),
            if (Device.hasCamera) Big.plain(tr('Scan instead'), () => setState(() => typing = false)),
          ],
          if (code != null) ...[
            Rows([Line(tr('Code read'), lead: Icon(Icons.check_circle, color: brand))]),
            TextField(controller: name, decoration: InputDecoration(hintText: tr('Name of the phone, if you like'))),
          ],
        ],
      ]));
}

/// The text of a QR code in one camera picture, or null.
String? readQr(Uint8List grey, int w, int h, int row) {
  // The middle square, at most about 700 points wide, keeps slow phones quick.
  final side = w < h ? w : h, step = (side / 700).ceil(), n = side ~/ step, x0 = (w - side) ~/ 2, y0 = (h - side) ~/ 2, o = Uint8List(n * n);
  for (var y = 0; y < n; y++) {
    final r = (y0 + y * step) * row + x0;
    for (var x = 0; x < n; x++) {
      o[y * n + x] = grey[r + x * step];
    }
  }
  try {
    return QRCodeReader().decode(BinaryBitmap(HybridBinarizer(RGBLuminanceSource.orig(n, n, o)))).text;
  } catch (_) {
    return null;
  }
}

class Scanner extends StatefulWidget {
  final void Function(String) found;
  const Scanner(this.found, {super.key});
  @override
  State<Scanner> createState() => _ScannerState();
}

class _ScannerState extends State<Scanner> with WidgetsBindingObserver {
  CameraController? cam;
  String trouble = '';
  DateTime last = DateTime(2000);
  bool done = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    start();
  }

  Future<void> start() async {
    try {
      final all = await availableCameras(), c = CameraController(all.firstWhere((c) => c.lensDirection == CameraLensDirection.back, orElse: () => all.first), ResolutionPreset.high, enableAudio: false, imageFormatGroup: ImageFormatGroup.yuv420);
      await c.initialize();
      if (!mounted) {
        await c.dispose();
        return;
      }
      setState(() {
        cam = c;
        trouble = '';
      });
      await c.startImageStream((i) {
        // Three looks a second are enough and keep the picture smooth.
        final now = DateTime.now();
        if (done || now.difference(last).inMilliseconds < 330) return;
        last = now;
        final s = readQr(i.planes.first.bytes, i.width, i.height, i.planes.first.bytesPerRow);
        if (s == null || readCode(s) == null) return;
        done = true;
        HapticFeedback.mediumImpact();
        widget.found(s);
      });
    } catch (_) {
      if (mounted) setState(() => trouble = tr('The camera cannot be used. Please allow it in the settings of the phone, or type the code.'));
    }
  }

  void stop() {
    cam?.dispose();
    cam = null;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s == AppLifecycleState.paused) {
      stop();
    } else if (s == AppLifecycleState.resumed && cam == null) {
      start();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => trouble.isNotEmpty
      ? Hint(trouble, color: note)
      : AspectRatio(
          aspectRatio: 1,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: ColoredBox(
              color: Colors.black,
              child: cam == null
                  ? Center(child: CircularProgressIndicator(color: gold))
                  : FittedBox(fit: BoxFit.cover, clipBehavior: Clip.hardEdge, child: SizedBox(width: 300, child: CameraPreview(cam!))),
            ),
          ),
        );
}

class QrPicture extends CustomPainter {
  final BitMatrix m;
  QrPicture(String s) : m = QRCodeWriter().encode(s, BarcodeFormat.qrCode, 0, 0, const EncodeHint(margin: 2));
  @override
  void paint(Canvas canvas, Size s) {
    canvas.drawRect(Offset.zero & s, Paint()..color = Colors.white);
    final k = s.width / m.width, p = Paint()..color = Colors.black..isAntiAlias = false;
    for (var y = 0; y < m.height; y++) {
      for (var x = 0; x < m.width; x++) {
        if (m.get(x, y)) canvas.drawRect(Rect.fromLTWH(x * k, y * k, k + .4, k + .4), p);
      }
    }
  }

  @override
  bool shouldRepaint(QrPicture o) => false;
}

/// On the new phone: shows the code and waits for a parent.
class Join extends StatefulWidget {
  const Join({super.key});
  @override
  State<Join> createState() => _JoinState();
}

class _JoinState extends State<Join> {
  Uint8List code = randomBytes(20);
  Timer? timer;
  String trouble = '';
  bool there = false, busy = false;
  DateTime born = DateTime.now();

  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(seconds: 3), (_) => look());
    look();
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  Future<void> look() async {
    if (busy) return;
    busy = true;
    try {
      if (DateTime.now().difference(born).inMinutes >= 13) {
        code = randomBytes(20);
        there = false;
        born = DateTime.now();
      }
      if (!there) {
        await fam.offer(code);
        there = true;
      }
      if (await fam.letIn(code)) {
        timer?.cancel();
        nav.currentState?.popUntil((r) => r.isFirst);
        say(tr('Welcome to the family!'));
        return;
      }
      trouble = '';
    } catch (e) {
      trouble = whyNot(e);
    } finally {
      busy = false;
    }
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final c = codeOf(code);
    return Secret(Page1(tr('Join my family'), [
      Text(tr('On a parent’s phone: Settings, Share with other phones, Add a phone. Then scan this.')),
      const SizedBox(height: 14),
      if (trouble.isNotEmpty) Hint(trouble, color: note),
      Center(
        child: Opacity(
          opacity: there ? 1 : .15,
          child: Container(
            constraints: const BoxConstraints(maxWidth: 320), padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
            child: AspectRatio(aspectRatio: 1, child: CustomPaint(key: ValueKey(c), painter: QrPicture('KJTFA1:$c'))),
          ),
        ),
      ),
      const SizedBox(height: 14),
      Center(child: Text(tr('Or type these letters there:'), style: TextStyle(color: soft))),
      Directionality(textDirection: TextDirection.ltr, child: SelectableText(prettyCode(c), textAlign: TextAlign.center, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, letterSpacing: 1))),
      const SizedBox(height: 14),
      Center(child: Text(there ? tr('Waiting for the parent’s phone …') : tr('One moment …'), style: TextStyle(color: soft))),
    ]));
  }
}
