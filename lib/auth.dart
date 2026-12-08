import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'data.dart';
import 'ui.dart';
import 'tabs.dart';

Future<void> loader(BuildContext c, {int ms = 900}) async {
  showDialog(context: c, barrierDismissible: false, builder: (_) => const Center(child: CircularProgressIndicator(color: yellow)));
  await Future.delayed(Duration(milliseconds: ms));
  if (c.mounted) Navigator.of(c).pop();
}

void enterApp(BuildContext c) => Navigator.of(c).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const Shell()), (r) => false);

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginS();
}

class _LoginS extends State<LoginScreen> {
  final ph = TextEditingController();
  @override
  void dispose() {
    ph.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext c) => ListenableBuilder(
      listenable: st,
      builder: (c, _) => Scaffold(
          body: SafeArea(
              child: Column(children: [
        const FlagStripe(),
        Expanded(
            child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: MediaQuery.of(c).size.height - MediaQuery.of(c).padding.vertical - 6),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      gap(48),
                      const IconCircle(Icons.local_florist, kind: 3, size: 56),
                      gap(22),
                      Tx(tr('Welcome to\nVetri Tamil Nadu'), size: 26, w: FontWeight.w700),
                      gap(6),
                      Tx('வெற்றி தமிழ்நாடு', size: 14, w: FontWeight.w600, c: c.prim),
                      gap(10),
                      SizedBox(width: 280, child: Tx(tr('Access government services with one secure sign-in.'), size: 12, c: c.sub)),
                      gap(34),
                      ValueListenableBuilder<TextEditingValue>(
                          valueListenable: ph,
                          builder: (c, v, _) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                                TextField(
                                    controller: ph,
                                    keyboardType: TextInputType.phone,
                                    maxLength: 10,
                                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                                    decoration: deco(c, tr('Mobile number'), prefix: Padding(padding: const EdgeInsets.only(left: 14, right: 8), child: Center(widthFactor: 1, child: Tx('+91', w: FontWeight.w700)))).copyWith(counterText: '')),
                                gap(12),
                                Btn(tr('Send OTP'), v.text.length == 10 ? () => go(c, OtpScreen(ph.text)) : null),
                              ])),
                      gap(12),
                      Center(child: Tx('or', size: 12, c: c.sub)),
                      gap(12),
                      Btn('DigiLocker', () async {
                        await loader(c);
                        if (c.mounted) enterApp(c);
                      }, kind: 2, icon: Icons.shield_outlined),
                      gap(32),
                      const Center(child: LangSwitch()),
                      gap(12),
                      Center(child: Tx('Independent concept · demo data · not endorsed by TVK or the Government', size: 10.5, c: c.sub, al: TextAlign.center)),
                      gap(16),
                    ])))),
      ]))));
}

class OtpScreen extends StatefulWidget {
  final String phone;
  const OtpScreen(this.phone, {super.key});
  @override
  State<OtpScreen> createState() => _OtpS();
}

class _OtpS extends State<OtpScreen> {
  final ctrl = TextEditingController();
  final fn = FocusNode();
  int secs = 30;
  bool err = false;
  Timer? tm;
  @override
  void initState() {
    super.initState();
    tick();
  }

  void tick() {
    tm?.cancel();
    secs = 30;
    tm = Timer.periodic(const Duration(seconds: 1), (t) {
      if (secs == 0) {
        t.cancel();
      } else if (mounted) {
        setState(() => secs--);
      }
    });
  }

  @override
  void dispose() {
    tm?.cancel();
    ctrl.dispose();
    fn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext c) {
    final n = ctrl.text.length;
    return Pg(tr('Verify'), bottom: Btn(tr('Verify'), n == 6 ? () async {
      await loader(c, ms: 700);
      if (!c.mounted) return;
      if (ctrl.text == '000000') {
        setState(() => err = true);
      } else {
        enterApp(c);
      }
    } : null), children: [
      gap(8),
      const Tx('Enter the 6-digit code', size: 22, w: FontWeight.w700),
      gap(4),
      Tx('Sent to +91 ${widget.phone}', size: 12, c: c.sub),
      gap(24),
      GestureDetector(
          onTap: () => fn.requestFocus(),
          child: Stack(children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              for (var i = 0; i < 6; i++)
                Container(
                    width: 46,
                    height: 54,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                        color: i == n ? c.card : c.fill,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: err ? Colors.red : (i == n ? c.prim : Colors.transparent), width: 2)),
                    child: Tx(i < n ? ctrl.text[i] : '', size: 20, w: FontWeight.w600)),
            ]),
            Positioned.fill(
                child: Opacity(
                    opacity: 0,
                    child: TextField(
                        controller: ctrl,
                        focusNode: fn,
                        autofocus: true,
                        keyboardType: TextInputType.number,
                        maxLength: 6,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        onChanged: (_) => setState(() => err = false)))),
          ])),
      gap(14),
      if (err) const Center(child: Tx('Incorrect code. Try again.', size: 12, c: Colors.red)),
      Center(
          child: secs > 0
              ? Tx('Resend code in 00:${secs.toString().padLeft(2, '0')}', size: 12, c: c.sub)
              : GestureDetector(onTap: () => setState(tick), child: Tx('Resend code', size: 12, w: FontWeight.w600, c: c.prim))),
      gap(6),
      Center(child: Tx('Demo: any 6 digits work, except 000000', size: 10.5, c: c.sub)),
    ]);
  }
}
