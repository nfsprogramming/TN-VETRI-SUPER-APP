import 'package:flutter/material.dart';
import 'data.dart';
import 'ui.dart';
import 'auth.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});
  @override
  State<SearchScreen> createState() => _SearchS();
}

class _SearchS extends State<SearchScreen> {
  String q = '';
  @override
  Widget build(BuildContext c) {
    final r = svcs.where((s) => q.isEmpty || s.en.toLowerCase().contains(q.toLowerCase()) || s.ta.contains(q)).toList();
    return Scaffold(
        body: SafeArea(
            child: Column(children: [
      const FlagStripe(),
      Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 8),
          child: Row(children: [
            InkWell(customBorder: const CircleBorder(), onTap: () => Navigator.pop(c), child: Container(width: 36, height: 36, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c.line)), child: Icon(Icons.arrow_back_ios_new, size: 16, color: c.txt))),
            wgap(12),
            Expanded(child: TextField(autofocus: true, onChanged: (v) => setState(() => q = v), decoration: deco(c, tr('Search services'), prefix: const Icon(Icons.search, size: 20)).copyWith(isDense: true))),
          ])),
      Expanded(
          child: r.isEmpty
              ? StateView(icon: Icons.search_off, kind: 2, title: 'No matches', msg: 'Try a different word, or browse all services.', btn: tr('Browse services'), onBtn: () {
                  Navigator.pop(c);
                  tabIdx.value = 1;
                })
              : ListView(padding: const EdgeInsets.fromLTRB(20, 4, 20, 20), children: [
                  CardList([for (final s in r) LRow(s.icon, s.name, sub: tr(groupNames[s.group]), kind: s.group == 0 ? 1 : (s.group == 1 ? 0 : 2), trail: Icon(Icons.chevron_right, color: c.sub), onTap: () => go(c, s.id == 'grievance' ? const GrievanceScreen() : s.id == 'citizen' ? const CitizenCardScreen() : ServiceDetail(s)))]),
                ])),
    ])));
  }
}

class ServiceDetail extends StatelessWidget {
  final Svc s;
  const ServiceDetail(this.s, {super.key});
  @override
  Widget build(BuildContext c) {
    Widget stat(String a, String b) => Expanded(child: Cd(pad: const EdgeInsets.symmetric(vertical: 10), child: Column(children: [Tx(a, size: 11, c: c.sub), Tx(b, size: 13, w: FontWeight.w600)])));
    return Pg(tr('Service details'), trailing: Tag(tr(groupNames[s.group]), s.group == 0 ? 1 : (s.group == 1 ? 0 : 2)), bottom: Btn(tr('Apply now'), () => go(c, ApplyScreen(s))), children: [
      Cd(child: Row(children: [IconCircle(s.icon, kind: 1), wgap(12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Tx(s.name, size: 14, w: FontWeight.w600), Tx(s.desc, size: 12, c: c.sub)]))])),
      gap(12),
      Row(children: [stat('Fee', 'Demo'), wgap(8), stat('Time', 'Per notice'), wgap(8), stat('Mode', 'Online')]),
      gap(16),
      Tx(tr('Documents needed'), size: 15, w: FontWeight.w600),
      gap(8),
      CardList([for (final d in s.docs) LRow(Icons.description_outlined, d, sub: 'Required', kind: 1)]),
      gap(16),
      const Tx('How it works', size: 15, w: FontWeight.w600),
      gap(6),
      Tx('1 · Fill details   2 · Upload documents   3 · Pay and submit   4 · Track to delivery', size: 12, c: c.sub),
      if (s.group != 0) ...[gap(12), Tx('This service is a ${groupNames[s.group].toLowerCase()} item, not yet confirmed as live.', size: 11, c: c.sub)],
    ]);
  }
}

class ApplyScreen extends StatefulWidget {
  final Svc svc;
  final AppItem? draft;
  const ApplyScreen(this.svc, {this.draft, super.key});
  @override
  State<ApplyScreen> createState() => _ApplyS();
}

class _ApplyS extends State<ApplyScreen> {
  int step = 0, pay = 0;
  bool agree = false;
  final name = TextEditingController(text: 'Priya Kumar');
  final addr = TextEditingController();
  final got = <String>{};
  @override
  void dispose() {
    name.dispose();
    addr.dispose();
    super.dispose();
  }

  void next(BuildContext c) {
    if (step == 0 && (name.text.trim().isEmpty || addr.text.trim().length < 5)) return snack(c, 'Enter your name and address');
    if (step == 1 && got.length < widget.svc.docs.length) return snack(c, 'Add all required documents');
    if (step == 3) {
      if (!agree) return snack(c, 'Please confirm the details');
      final a = AppItem(st.nextRef(), widget.svc, 0);
      st.change(() {
        if (widget.draft != null) st.apps.remove(widget.draft);
        st.apps.insert(0, a);
        st.notices.insert(0, Notice('Application submitted', '${a.svc.en} · ${a.ref}', true));
      });
      Navigator.of(c).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => SuccessScreen(title: 'Application submitted', ref: a.ref, msg: 'An officer reviews it. You get updates here.')), (r) => r.isFirst);
      return;
    }
    setState(() => step++);
  }

  @override
  Widget build(BuildContext c) {
    const titles = ['Your details', 'Upload documents', 'Pay fee', 'Review & submit'];
    final s = widget.svc;
    Widget body;
    if (step == 0) {
      body = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Tx('Full name', size: 12, c: c.sub), gap(6), TextField(controller: name, decoration: deco(c, 'Full name')), gap(14),
        Tx('Address', size: 12, c: c.sub), gap(6), TextField(controller: addr, minLines: 3, maxLines: 3, decoration: deco(c, 'Door no., street, district')), gap(10),
        Tx('Details are pre-filled from your profile where possible.', size: 11, c: c.sub),
      ]);
    } else if (step == 1) {
      body = Column(children: [
        for (final d in s.docs)
          Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Cd(
                  onTap: () => setState(() => got.contains(d) ? got.remove(d) : got.add(d)),
                  child: Row(children: [IconCircle(got.contains(d) ? Icons.check : Icons.upload_file, kind: got.contains(d) ? 1 : 0, size: 36), wgap(12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Tx(d, size: 13.5, w: FontWeight.w600), Tx(got.contains(d) ? 'Added · tap to remove' : 'Tap to add · Required', size: 12, c: c.sub)])), if (got.contains(d)) const Tag('Added', 1)]))),
        Tx('Demo: tapping simulates attaching a file.', size: 11, c: c.sub),
      ]);
    } else if (step == 2) {
      body = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(width: double.infinity, padding: const EdgeInsets.all(20), decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), gradient: const LinearGradient(colors: [Color(0xFF8F2639), deep])), child: Column(children: [const Tx('Amount payable (demo)', size: 12, c: Colors.white70), gap(4), const Tx('₹120', size: 30, w: FontWeight.w700, c: Colors.white), Tx(s.name, size: 11.5, c: Colors.white70)])),
        gap(16), const Tx('Pay with', size: 15, w: FontWeight.w600), gap(8),
        CardList([
          for (var i = 0; i < 3; i++) LRow([Icons.bolt, Icons.credit_card, Icons.account_balance][i], ['UPI', 'Debit / credit card', 'Net banking'][i], sub: i == 0 ? 'Pay using any UPI app' : '', onTap: () => setState(() => pay = i), trail: Icon(pay == i ? Icons.radio_button_checked : Icons.radio_button_off, color: pay == i ? c.prim : c.sub, size: 20)),
        ]),
        gap(10), Tx('Demo screen. No real payment is made.', size: 11, c: c.sub),
      ]);
    } else {
      body = Column(children: [
        CardList([
          LRow(s.icon, 'Service', sub: s.name, trail: GestureDetector(onTap: () => setState(() => step = 0), child: Tx('Edit', size: 12, w: FontWeight.w600, c: c.prim))),
          LRow(Icons.person_outline, 'Applicant', sub: name.text, trail: GestureDetector(onTap: () => setState(() => step = 0), child: Tx('Edit', size: 12, w: FontWeight.w600, c: c.prim))),
          LRow(Icons.upload_file, 'Documents', sub: '${got.length} uploaded', trail: GestureDetector(onTap: () => setState(() => step = 1), child: Tx('Edit', size: 12, w: FontWeight.w600, c: c.prim))),
          LRow(Icons.payments_outlined, 'Fee', sub: '₹120 demo · ${['UPI', 'Card', 'Net banking'][pay]}'),
        ]),
        gap(12),
        Cd(onTap: () => setState(() => agree = !agree), child: Row(children: [Icon(agree ? Icons.check_box : Icons.check_box_outline_blank, color: agree ? c.prim : c.sub), wgap(10), const Expanded(child: Tx('I confirm the details are correct.', size: 12.5))])),
      ]);
    }
    return Scaffold(
        body: SafeArea(
            child: Column(children: [
      const FlagStripe(),
      Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 8),
          child: Row(children: [
            InkWell(customBorder: const CircleBorder(), onTap: () => step > 0 ? setState(() => step--) : Navigator.pop(c), child: Container(width: 36, height: 36, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c.line)), child: Icon(Icons.arrow_back_ios_new, size: 16, color: c.txt))),
            wgap(12),
            Expanded(child: Tx(s.name, size: 15, w: FontWeight.w600)),
            Tx('Step ${step + 1} of 4', size: 12, c: c.sub),
          ])),
      Padding(padding: const EdgeInsets.fromLTRB(20, 0, 20, 14), child: Row(children: [for (var i = 0; i < 4; i++) Expanded(child: Container(height: 4, margin: EdgeInsets.only(right: i < 3 ? 4 : 0), decoration: BoxDecoration(color: i <= step ? maroon : c.line, borderRadius: BorderRadius.circular(2))))])),
      Expanded(child: ListView(padding: const EdgeInsets.fromLTRB(20, 0, 20, 20), children: [Tx(tr(titles[step]), size: 22, w: FontWeight.w700), gap(14), body])),
      Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Btn(step == 3 ? tr('Submit application') : tr('Continue'), () => next(c)),
            if (step == 1) ...[
              gap(8),
              GestureDetector(
                  onTap: () {
                    st.change(() => st.apps.insert(0, AppItem(st.nextRef(), s, 0, draft: true)));
                    Navigator.pop(c);
                    snack(c, 'Draft saved');
                  },
                  child: Tx('Save draft', size: 12.5, w: FontWeight.w600, c: c.prim)),
            ],
          ])),
    ])));
  }
}

class SuccessScreen extends StatelessWidget {
  final String title, ref, msg;
  const SuccessScreen({required this.title, required this.ref, required this.msg, super.key});
  @override
  Widget build(BuildContext c) => Scaffold(
      body: SafeArea(
          child: Column(children: [
    const FlagStripe(),
    Expanded(
        child: Center(
            child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const IconCircle(Icons.check, kind: 1, size: 84),
                  gap(16),
                  Tx(tr(title), size: 22, w: FontWeight.w700, al: TextAlign.center),
                  gap(4),
                  Tx('Reference $ref', size: 12, c: c.sub),
                  gap(18),
                  Cd(child: Row(children: [const IconCircle(Icons.schedule, size: 36), wgap(12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Tx('What happens next', size: 13.5, w: FontWeight.w600), Tx(msg, size: 12, c: c.sub)]))])),
                ])))),
    Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: Column(children: [
          Btn(tr('Track application'), () {
            Navigator.of(c).popUntil((r) => r.isFirst);
            tabIdx.value = 2;
          }),
          gap(10),
          Btn(tr('Back to home'), () {
            Navigator.of(c).popUntil((r) => r.isFirst);
            tabIdx.value = 0;
          }, kind: 1),
        ])),
  ])));
}

class TrackScreen extends StatelessWidget {
  final AppItem a;
  const TrackScreen(this.a, {super.key});
  @override
  Widget build(BuildContext context) => ListenableBuilder(
      listenable: st,
      builder: (c, _) {
        final cur = a.stage == 3 ? 4 : a.stage;
        Widget step(int i, String t, String s) {
          final done = i < cur, now = i == cur;
          return IntrinsicHeight(
              child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            SizedBox(
                width: 24,
                child: Column(children: [
                  Container(width: 24, height: 24, decoration: BoxDecoration(shape: BoxShape.circle, color: done ? maroon : (now ? yellow : c.fill), boxShadow: now ? [BoxShadow(color: c.ytint, spreadRadius: 4)] : null), child: done ? const Icon(Icons.check, size: 14, color: Colors.white) : null),
                  if (i < 3) Expanded(child: Container(width: 2, color: done ? maroon : c.line)),
                ])),
            wgap(14),
            Expanded(child: Padding(padding: const EdgeInsets.only(bottom: 18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Tx(t, size: 13.5, w: FontWeight.w600, c: i > cur ? c.sub : null), if (s.isNotEmpty) Tx(s, size: 12, c: c.sub)]))),
          ]));
        }

        if (a.draft) {
          return Pg(a.svc.name, children: [
            gap(40),
            StateView(icon: Icons.edit_note, title: 'Draft saved', msg: 'You can pick up where you left off.', btn: 'Resume application', onBtn: () => Navigator.of(c).pushReplacement(MaterialPageRoute(builder: (_) => ApplyScreen(a.svc, draft: a)))),
          ]);
        }
        return Pg(tr('Track'), bottom: Column(mainAxisSize: MainAxisSize.min, children: [
          if (a.stage < 3) ...[Btn('Advance status (demo)', () => st.change(() { a.stage++; st.notices.insert(0, Notice('Status updated', '${a.svc.en} · ${a.label}', true)); }), kind: 1), gap(10)],
          Btn(tr('Raise a grievance'), () => go(c, GrievanceScreen(app: a))),
        ]), children: [
          Cd(child: Row(children: [IconCircle(a.svc.icon, kind: 1), wgap(12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Tx(a.svc.name, size: 13.5, w: FontWeight.w600), Tx(a.ref, size: 12, c: c.sub)])), Tag(tr(a.label), a.kind)])),
          gap(12),
          Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: c.ytint, borderRadius: BorderRadius.circular(14)), child: Row(children: [Icon(Icons.schedule, size: 18, color: c.ytxt), wgap(10), Tx(a.stage >= 3 ? 'Ready for download' : 'Expected in ${9 - a.stage * 3} days', size: 13, w: FontWeight.w600, c: c.ytxt)])),
          gap(14),
          Cd(pad: const EdgeInsets.fromLTRB(14, 16, 14, 0), child: Column(children: [step(0, 'Submitted', 'Documents received'), step(1, 'Under review', 'Officer assigned'), step(2, 'Approved', ''), step(3, 'Certificate ready', '')])),
          gap(10),
          Tx('Delayed beyond the deadline? It escalates automatically.', size: 11.5, c: c.sub, al: TextAlign.center),
        ]);
      });
}

class GrievanceScreen extends StatefulWidget {
  final AppItem? app;
  const GrievanceScreen({this.app, super.key});
  @override
  State<GrievanceScreen> createState() => _GrvS();
}

class _GrvS extends State<GrievanceScreen> {
  String cat = 'Service delay';
  bool ev = false;
  final det = TextEditingController();
  @override
  void dispose() {
    det.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext c) => Pg(tr('Raise a grievance '), bottom: Btn(tr('Submit grievance'), () {
        if (det.text.trim().length < 10) return snack(c, 'Please describe the issue (at least 10 characters)');
        final ref = st.nextGrv();
        st.change(() => st.notices.insert(0, Notice('Grievance submitted', '$ref · $cat', true)));
        Navigator.of(c).pushReplacement(MaterialPageRoute(builder: (_) => SuccessScreen(title: 'Grievance submitted', ref: ref, msg: 'It will be escalated automatically if not resolved in time.')));
      }), children: [
        Tx(widget.app == null ? 'General grievance' : 'About application ${widget.app!.ref}', size: 12, c: c.sub),
        gap(12),
        Tx('Category', size: 12, c: c.sub),
        gap(6),
        DropdownButtonFormField<String>(initialValue: cat, decoration: deco(c, 'Category'), items: [for (final k in ['Service delay', 'Wrong rejection', 'Officer conduct', 'Other']) DropdownMenuItem(value: k, child: Text(k))], onChanged: (v) => setState(() => cat = v ?? cat)),
        gap(14),
        Tx('Details', size: 12, c: c.sub),
        gap(6),
        TextField(controller: det, minLines: 4, maxLines: 4, decoration: deco(c, 'Describe what happened…')),
        gap(14),
        Cd(onTap: () => setState(() => ev = !ev), child: Row(children: [IconCircle(ev ? Icons.check : Icons.add, kind: ev ? 1 : 0, size: 36), wgap(12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Tx('Add evidence', size: 13.5, w: FontWeight.w600), Tx(ev ? 'photo.jpg attached (demo)' : 'Photo or PDF', size: 12, c: c.sub)]))])),
        gap(12),
        Cd(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Tx('Escalation path', size: 13.5, w: FontWeight.w600), gap(8), Wrap(spacing: 6, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [const Tag('Sub-registrar', 0), Tx('›', c: c.sub), const Tag('District officer', 2), Tx('›', c: c.sub), const Tag('Secretary', 2)])])),
      ]);
}

class CitizenCardScreen extends StatelessWidget {
  const CitizenCardScreen({super.key});
  @override
  Widget build(BuildContext c) {
    const schemes = [('Old-age pension', 4, true), ('Education aid', 14, true), ('Ration update', 1, true), ('Women welfare', 5, false)];
    return Pg(tr('Citizen Card'), trailing: const Tag('Concept', 1), children: [
      Container(
          height: 176,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), gradient: const LinearGradient(colors: [Color(0xFF8F2639), deep], begin: Alignment.topLeft, end: Alignment.bottomRight)),
          child: Column(children: [
            const FlagStripe(),
            Expanded(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Row(children: [Expanded(child: Tx('Citizen Privilege Card', size: 12, w: FontWeight.w600, c: yellow)), Icon(Icons.local_florist, color: yellow, size: 22)]), const Spacer(), const Tx('Priya Kumar', size: 19, w: FontWeight.w600, c: Colors.white), const Tx('DEMO 0000 0000 · 4 members', size: 11.5, c: Colors.white70)]))),
          ])),
      gap(16),
      Row(children: [Expanded(child: Tx(tr('Matched schemes'), size: 15, w: FontWeight.w600)), const Tag('4', 0)]),
      gap(8),
      CardList([for (final s in schemes) LRow(svcs[s.$2].icon, s.$1, sub: s.$3 ? 'Eligible' : 'Check eligibility', kind: s.$3 ? 1 : 2, trail: Tag(s.$3 ? 'Apply' : 'View', s.$3 ? 0 : 2), onTap: () => go(c, s.$3 ? ApplyScreen(svcs[s.$2]) : ServiceDetail(svcs[s.$2])))]),
      gap(10),
      Tx('Concept: eligibility shown here is demo data.', size: 11, c: c.sub),
    ]);
  }
}

class DocsScreen extends StatelessWidget {
  const DocsScreen({super.key});
  Future<void> add(BuildContext c) async {
    await loader(c, ms: 1100);
    if (!c.mounted) return;
    if (st.docs.any((d) => d.name == 'Community certificate')) return snack(c, 'Already added from DigiLocker');
    st.change(() => st.docs.add(DocItem('Community certificate', 'Fetched just now', true, Icons.people_outline)));
    snack(c, 'Added from DigiLocker (demo)');
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
      listenable: st,
      builder: (c, _) => Pg(tr('My documents'), trailing: InkWell(customBorder: const CircleBorder(), onTap: () => add(c), child: Container(width: 36, height: 36, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c.line)), child: Icon(Icons.add, size: 18, color: c.txt))), children: [
            Cd(color: c.ytint, onTap: () => add(c), child: Row(children: [IconCircle(Icons.shield_outlined, kind: 1, size: 36), wgap(12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Tx('Add from DigiLocker', size: 13.5, w: FontWeight.w600), Tx('Fetch verified documents in one tap', size: 12, c: c.ytxt)])), Icon(Icons.chevron_right, color: c.ytxt)])),
            gap(12),
            CardList([for (final d in st.docs) LRow(d.icon, d.name, sub: d.sub, kind: d.verified ? 1 : 2, trail: Tag(d.verified ? 'Verified' : 'Pending', d.verified ? 1 : 2))]),
          ]));
}

class NotifsScreen extends StatelessWidget {
  const NotifsScreen({super.key});
  @override
  Widget build(BuildContext context) => ListenableBuilder(
      listenable: st,
      builder: (c, _) {
        Widget row(Notice n) => LRow(n.unread ? Icons.notifications_active_outlined : Icons.notifications_none, n.title, sub: n.sub, kind: n.unread ? 1 : 2, onTap: () => st.change(() => n.unread = false), trail: n.unread ? const CircleAvatar(radius: 4, backgroundColor: maroon) : null);
        final un = st.notices.where((n) => n.unread).toList(), rd = st.notices.where((n) => !n.unread).toList();
        return Pg(tr('Notifications'), trailing: GestureDetector(onTap: () => st.change(() { for (final n in st.notices) { n.unread = false; } }), child: Tx(tr('Mark all read'), size: 12, w: FontWeight.w600, c: c.prim)), children: [
          if (un.isNotEmpty) ...[Tx(tr('Today'), size: 15, w: FontWeight.w600), gap(8), CardList([for (final n in un) row(n)]), gap(14)],
          if (rd.isNotEmpty) ...[Tx(tr('Earlier'), size: 15, w: FontWeight.w600), gap(8), CardList([for (final n in rd) row(n)])],
        ]);
      });
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context) => ListenableBuilder(
      listenable: st,
      builder: (c, _) => Pg(tr('Settings'), children: [
            CardList([
              LRow(Icons.language, tr('Language'), trail: const LangSwitch()),
              LRow(Icons.dark_mode_outlined, tr('Dark mode'), trail: Switch(value: st.dark, onChanged: (v) => st.change(() => st.dark = v))),
            ]),
            gap(12),
            Cd(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [IconCircle(Icons.text_fields, size: 36), wgap(12), Expanded(child: Tx(tr('Text size'), size: 13.5, w: FontWeight.w600)), Tx('${(st.scale * 100).round()}%', size: 12, c: c.sub)]),
              Slider(value: st.scale, min: .9, max: 1.2, divisions: 3, onChanged: (v) => st.change(() => st.scale = v)),
            ])),
            gap(12),
            CardList([
              LRow(Icons.notifications_none, 'Push notifications', trail: Switch(value: st.push, onChanged: (v) => st.change(() => st.push = v))),
              LRow(Icons.fingerprint, 'Biometric lock', trail: Switch(value: st.bio, onChanged: (v) => st.change(() => st.bio = v))),
              LRow(Icons.wifi_off, 'Simulate offline', sub: 'For demo', trail: Switch(value: st.offline, onChanged: (v) => st.change(() => st.offline = v))),
            ]),
            gap(12),
            const CardList([LRow(Icons.info_outline, 'About', sub: 'Concept v0.1 · independent, not endorsed by TVK or the Government')]),
          ]));
}
