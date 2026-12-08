import 'package:flutter/material.dart';
import 'data.dart';
import 'ui.dart';
import 'auth.dart';
import 'flows.dart';

void openSvc(BuildContext c, Svc s) => go(c, s.id == 'grievance' ? const GrievanceScreen() : s.id == 'citizen' ? const CitizenCardScreen() : ServiceDetail(s));

class Shell extends StatelessWidget {
  const Shell({super.key});
  static const tabs = [HomeTab(), ServicesTab(), MyAppsTab(), ProfileTab()];
  @override
  Widget build(BuildContext c) => ListenableBuilder(
      listenable: Listenable.merge([tabIdx, st]),
      builder: (c, _) {
        final i = tabIdx.value;
        return Scaffold(
            body: Stack(children: [
          Positioned.fill(child: SafeArea(bottom: false, child: IndexedStack(index: i, children: tabs))),
          Positioned(left: 16, right: 16, bottom: MediaQuery.paddingOf(c).bottom + 12, child: NavBar(i)),
        ]));
      });
}

class NavBar extends StatelessWidget {
  final int i;
  const NavBar(this.i, {super.key});
  @override
  Widget build(BuildContext c) {
    const items = [
      (Icons.home_outlined, Icons.home_rounded, 'Home'),
      (Icons.grid_view_outlined, Icons.grid_view_rounded, 'Services'),
      (Icons.schedule_outlined, Icons.watch_later_rounded, 'Track'),
      (Icons.person_outline, Icons.person_rounded, 'Profile'),
    ];
    final active = i.clamp(0, items.length - 1);
    return Container(
        height: 64,
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
            color: c.card,
            borderRadius: BorderRadius.circular(32),
            border: Border.all(color: c.line),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: c.dk ? .35 : .10), blurRadius: 18, offset: const Offset(0, 6))]),
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          for (var k = 0; k < items.length; k++)
            Expanded(
                child: Semantics(
                    selected: k == active,
                    button: true,
                    label: tr(items[k].$3),
                    child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                            borderRadius: BorderRadius.circular(26),
                            onTap: () => tabIdx.value = k,
                            child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                curve: Curves.easeOutCubic,
                                padding: const EdgeInsets.symmetric(horizontal: 4),
                                decoration: BoxDecoration(color: k == active ? maroon : Colors.transparent, borderRadius: BorderRadius.circular(26)),
                                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                                  Icon(k == active ? items[k].$2 : items[k].$1, size: 21, color: k == active ? yellow : c.sub),
                                  gap(2),
                                  Flexible(
                                      child: FittedBox(
                                          fit: BoxFit.scaleDown,
                                          child: Text(tr(items[k].$3), maxLines: 1, softWrap: false, style: TextStyle(color: k == active ? Colors.white : c.sub, fontSize: 11, height: 1.15, fontWeight: k == active ? FontWeight.w700 : FontWeight.w500)))),
                                ])))))),
        ]));
  }
}

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});
  @override
  Widget build(BuildContext context) => ListenableBuilder(
      listenable: st,
      builder: (c, _) {
        if (st.offline) {
          return Column(children: [
            const FlagStripe(),
            Expanded(child: StateView(icon: Icons.wifi_off, kind: 2, title: tr("You're offline"), msg: 'Check your connection and try again. Saved drafts are still available.', btn: tr('Try again'), onBtn: () => snack(c, 'Still offline. Turn off "Simulate offline" in Settings.'), btn2: 'View saved drafts', onBtn2: () => tabIdx.value = 2)),
          ]);
        }
        final cur = st.apps.where((a) => !a.draft && a.stage < 3).toList();
        return Column(children: [
          const FlagStripe(),
          Expanded(
              child: ListView(padding: EdgeInsets.fromLTRB(20, 8, 20, 100 + MediaQuery.paddingOf(c).bottom), children: [
            Row(children: [
              const CircleAvatar(radius: 18, backgroundColor: maroon, child: Text('P', style: TextStyle(color: yellow, fontWeight: FontWeight.w700))),
              wgap(12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Tx('${tr('Hello')} · வணக்கம்', size: 11, c: c.sub), const Tx('Priya Kumar', size: 14, w: FontWeight.w600)])),
              InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => go(c, const NotifsScreen()),
                  child: Container(width: 40, height: 40, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c.line)), child: Badge(isLabelVisible: st.unread > 0, label: Text('${st.unread}'), child: Icon(Icons.notifications_none, size: 20, color: c.txt)))),
            ]),
            gap(14),
            GestureDetector(
                onTap: () => go(c, const SearchScreen()),
                child: Container(height: 48, padding: const EdgeInsets.symmetric(horizontal: 16), decoration: BoxDecoration(color: c.fill, borderRadius: BorderRadius.circular(24)), child: Row(children: [Icon(Icons.search, size: 20, color: c.sub), wgap(10), Expanded(child: Tx(tr('Search 500+ services'), c: c.sub, lines: 1))]))),
            gap(14),
            if (cur.isNotEmpty)
              GestureDetector(
                  onTap: () => go(c, TrackScreen(cur.first)),
                  child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), gradient: const LinearGradient(colors: [Color(0xFF8F2639), deep], begin: Alignment.topLeft, end: Alignment.bottomRight)),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [Tag(tr(cur.first.label), 4), const Spacer(), Tx('${9 - cur.first.stage * 3} days left', size: 12, w: FontWeight.w700, c: yellow)]),
                        gap(8),
                        Tx(cur.first.svc.name, size: 16, w: FontWeight.w600, c: Colors.white),
                        Tx('${cur.first.ref} · Step ${cur.first.stage + 1} of 4', size: 11.5, c: Colors.white70),
                        gap(10),
                        ClipRRect(borderRadius: BorderRadius.circular(3), child: LinearProgressIndicator(value: (cur.first.stage + 1) / 4, minHeight: 6, backgroundColor: Colors.white24, valueColor: const AlwaysStoppedAnimation(yellow))),
                      ]))),
            gap(16),
            Row(children: [Expanded(child: Tx(tr('Services'), size: 15, w: FontWeight.w600)), GestureDetector(onTap: () => tabIdx.value = 1, child: Tx(tr('See all'), size: 12, w: FontWeight.w600, c: c.prim))]),
            gap(10),
            SvcGrid([for (final k in [0, 1, 2, 3, 4, 5, 11, 14]) svcs[k]], (s) => openSvc(c, s)),
            gap(8),
            Row(children: [
              Expanded(child: Cd(onTap: () => go(c, const CitizenCardScreen()), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const IconCircle(Icons.credit_card, size: 36), gap(8), Tx(tr('Citizen Card'), size: 13.5, w: FontWeight.w600), Tx('4 schemes matched', size: 12, c: c.sub)]))),
              wgap(10),
              Expanded(child: Cd(onTap: () => showModalBottomSheet(context: c, builder: (_) => const Padding(padding: EdgeInsets.all(24), child: Text('Right to Service: every request carries a deadline, and delays escalate automatically. (Concept screen: no live data.)'))), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const IconCircle(Icons.schedule, kind: 1, size: 36), gap(8), const Tx('Right to Service', size: 13.5, w: FontWeight.w600), Tx('Deadline on every request', size: 12, c: c.sub)]))),
            ]),
            gap(16),
            Tx(tr('Recent activity'), size: 15, w: FontWeight.w600),
            gap(10),
            CardList([for (final a in st.apps.take(2)) LRow(a.svc.icon, a.svc.name, sub: '${a.ref} · ${tr(a.label)}', kind: a.kind == 1 ? 1 : 0, onTap: () => go(c, TrackScreen(a)))]),
          ])),
        ]);
      });
}

class ServicesTab extends StatefulWidget {
  const ServicesTab({super.key});
  @override
  State<ServicesTab> createState() => _ServicesS();
}

class _ServicesS extends State<ServicesTab> {
  bool loading = true;
  @override
  void initState() {
    super.initState();
    reload(900);
  }

  Future<void> reload(int ms) async {
    setState(() => loading = true);
    await Future.delayed(Duration(milliseconds: ms));
    if (mounted) setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
      listenable: st,
      builder: (c, _) => Column(children: [
            const FlagStripe(),
            Padding(padding: const EdgeInsets.fromLTRB(20, 14, 20, 12), child: Row(children: [Expanded(child: Tx(tr('Services'), size: 20, w: FontWeight.w700)), Tx(st.tamil ? 'Services' : 'சேவைகள்', size: 12, c: c.sub)])),
            Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: GestureDetector(
                    onTap: () => go(c, const SearchScreen()),
                    child: Container(
                        height: 48,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(color: c.fill, borderRadius: BorderRadius.circular(24)),
                        child: Row(children: [
                          Icon(Icons.search, size: 20, color: c.sub),
                          wgap(10),
                          Expanded(child: Tx(tr('Search services'), c: c.sub, lines: 1)),
                        ])))),
            Expanded(
                child: loading
                    ? ListView(padding: EdgeInsets.fromLTRB(20, 18, 20, 100 + MediaQuery.paddingOf(c).bottom), physics: const NeverScrollableScrollPhysics(), children: [
                        const Skel(w: 110, h: 16),
                        gap(14),
                        GridView.count(crossAxisCount: 4, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), mainAxisSpacing: 14, childAspectRatio: .9, children: [for (var i = 0; i < 8; i++) const Column(children: [Skel(w: 44, h: 44, r: 22), SizedBox(height: 8), Skel(w: 48, h: 10)])]),
                        gap(10),
                        const Skel(h: 64, r: 16),
                        gap(10),
                        const Skel(h: 64, r: 16),
                      ])
                    : RefreshIndicator(
                        onRefresh: () => reload(900),
                        child: ListView(physics: const AlwaysScrollableScrollPhysics(), padding: EdgeInsets.fromLTRB(20, 16, 20, 100 + MediaQuery.paddingOf(c).bottom), children: [
                          for (var g = 0; g < 3; g++) ...[
                            Row(children: [Tx(tr(groupNames[g]), size: 15, w: FontWeight.w600), wgap(8), Flexible(child: Tx(groupSub[g], size: 12, c: c.sub, lines: 1))]),
                            gap(10),
                            SvcGrid([for (final s in svcs) if (s.group == g) s], (s) => openSvc(c, s)),
                            gap(10),
                          ],
                          Tx('Tags show what was named in the Assembly announcement or campaign plan. "Concept" services are design suggestions.', size: 11, c: c.sub),
                        ]))),
          ]));
}

class MyAppsTab extends StatefulWidget {
  const MyAppsTab({super.key});
  @override
  State<MyAppsTab> createState() => _MyAppsS();
}

class _MyAppsS extends State<MyAppsTab> {
  int f = 0;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
      listenable: st,
      builder: (c, _) {
        const names = ['All', 'In review', 'Approved', 'Drafts'];
        final list = st.apps.where((a) => f == 0 || (f == 1 && !a.draft && a.stage < 2) || (f == 2 && !a.draft && a.stage >= 2) || (f == 3 && a.draft)).toList();
        return Column(children: [
          const FlagStripe(),
          Padding(padding: const EdgeInsets.fromLTRB(20, 14, 20, 12), child: Align(alignment: Alignment.centerLeft, child: Tx(tr('My applications'), size: 20, w: FontWeight.w700))),
          SizedBox(
              height: 36,
              child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 20), children: [
                for (var i = 0; i < 4; i++)
                  Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: GestureDetector(onTap: () => setState(() => f = i), child: Container(padding: const EdgeInsets.symmetric(horizontal: 14), alignment: Alignment.center, decoration: BoxDecoration(color: f == i ? maroon : c.fill, borderRadius: BorderRadius.circular(99)), child: Text(tr(names[i]), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: f == i ? Colors.white : c.sub))))),
              ])),
          Expanded(
              child: list.isEmpty
                  ? StateView(icon: Icons.description_outlined, title: tr('No applications yet'), msg: 'Start a service and you can follow it here, step by step.', btn: tr('Browse services'), onBtn: () => tabIdx.value = 1)
                  : ListView(padding: EdgeInsets.fromLTRB(20, 14, 20, 100 + MediaQuery.paddingOf(c).bottom), children: [
                      for (final a in list)
                        Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Cd(
                                onTap: () => go(c, TrackScreen(a)),
                                child: Row(children: [
                                  IconCircle(a.svc.icon, kind: a.kind == 1 ? 1 : (a.kind == 2 ? 2 : 0)),
                                  wgap(12),
                                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Tx(a.svc.name, size: 13.5, w: FontWeight.w600), Tx('${a.ref} · ${a.date}', size: 12, c: c.sub)])),
                                  Tag(tr(a.label), a.kind),
                                ]))),
                    ])),
        ]);
      });
}

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});
  @override
  Widget build(BuildContext context) => ListenableBuilder(
      listenable: st,
      builder: (c, _) => Column(children: [
            const FlagStripe(),
            Expanded(
                child: ListView(padding: EdgeInsets.fromLTRB(20, 20, 20, 100 + MediaQuery.paddingOf(c).bottom), children: [
              Column(children: [
                const CircleAvatar(radius: 32, backgroundColor: maroon, child: Text('P', style: TextStyle(color: yellow, fontSize: 24, fontWeight: FontWeight.w700))),
                gap(8),
                const Tx('Priya Kumar', size: 17, w: FontWeight.w600),
                Tx('+91 •••• ••1234 · Coimbatore', size: 12, c: c.sub),
              ]),
              gap(18),
              CardList([
                LRow(Icons.folder_outlined, tr('My documents'), sub: '${st.docs.where((d) => d.verified).length} verified', trail: Icon(Icons.chevron_right, color: c.sub), onTap: () => go(c, const DocsScreen())),
                LRow(Icons.language, tr('Language'), trail: const LangSwitch()),
                LRow(Icons.text_fields, tr('Text size'), sub: st.scale < 1 ? 'Small' : (st.scale > 1 ? 'Large' : 'Default'), trail: Icon(Icons.chevron_right, color: c.sub), onTap: () => go(c, const SettingsScreen())),
                LRow(Icons.dark_mode_outlined, tr('Dark mode'), trail: Switch(value: st.dark, onChanged: (v) => st.change(() => st.dark = v))),
                LRow(Icons.lock_outline, tr('Privacy & security'), sub: 'You control what is shared', trail: Icon(Icons.chevron_right, color: c.sub), onTap: () => showModalBottomSheet(context: c, builder: (_) => const Padding(padding: EdgeInsets.all(24), child: Text('You choose which documents are shared with each service. Concept screen: nothing is stored or sent.')))),
                LRow(Icons.settings_outlined, tr('Settings'), trail: Icon(Icons.chevron_right, color: c.sub), onTap: () => go(c, const SettingsScreen())),
                LRow(Icons.help_outline, tr('Help & support'), trail: Icon(Icons.chevron_right, color: c.sub), onTap: () => showModalBottomSheet(context: c, builder: (_) => const Padding(padding: EdgeInsets.all(24), child: Text('Help centre (concept). Contact options would appear here.')))),
              ]),
              gap(18),
              Btn(tr('Sign out'), () async {
                final ok = await showDialog<bool>(context: c, builder: (d) => AlertDialog(title: const Text('Sign out?'), actions: [TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('Cancel')), TextButton(onPressed: () => Navigator.pop(d, true), child: const Text('Sign out'))]));
                if (ok == true && c.mounted) {
                  tabIdx.value = 0;
                  Navigator.of(c).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const LoginScreen()), (r) => false);
                }
              }, kind: 2),
            ])),
          ]));
}
