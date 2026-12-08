import 'package:flutter/material.dart';
import 'data.dart';

const maroon = Color(0xFF791E2D), deep = Color(0xFF5A1421), yellow = Color(0xFFF4C430);

extension Pal on BuildContext {
  bool get dk => Theme.of(this).brightness == Brightness.dark;
  Color get bg => dk ? const Color(0xFF171011) : Colors.white;
  Color get card => dk ? const Color(0xFF221719) : Colors.white;
  Color get fill => dk ? const Color(0xFF2B2022) : const Color(0xFFF5F3F3);
  Color get line => dk ? const Color(0xFF3A2D30) : const Color(0xFFECE9EA);
  Color get txt => dk ? const Color(0xFFF4EDEE) : const Color(0xFF1F1A1B);
  Color get sub => dk ? const Color(0xFFB7A9AB) : const Color(0xFF6B6466);
  Color get prim => dk ? const Color(0xFFE0788C) : maroon;
  Color get tint => dk ? const Color(0xFF3A1B22) : const Color(0xFFF8E9EC);
  Color get ytint => dk ? const Color(0xFF3B3216) : const Color(0xFFFDF0C4);
  Color get ytxt => dk ? yellow : const Color(0xFF6B4A00);
}

Widget gap(double h) => SizedBox(height: h);
Widget wgap(double w) => SizedBox(width: w);
Future<T?> go<T>(BuildContext c, Widget w) => Navigator.of(c).push<T>(MaterialPageRoute(builder: (_) => w));
void snack(BuildContext c, String m) => ScaffoldMessenger.of(c)
  ..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(content: Text(m), behavior: SnackBarBehavior.floating, margin: EdgeInsets.fromLTRB(20, 0, 20, 88 + MediaQuery.paddingOf(c).bottom)));

class Tx extends StatelessWidget {
  final String s;
  final double size;
  final FontWeight w;
  final Color? c;
  final int? lines;
  final TextAlign? al;
  const Tx(this.s, {this.size = 13, this.w = FontWeight.w500, this.c, this.lines, this.al, super.key});
  @override
  Widget build(BuildContext ctx) => Text(s,
      maxLines: lines,
      overflow: lines != null ? TextOverflow.ellipsis : null,
      textAlign: al,
      style: TextStyle(fontSize: size, fontWeight: w, color: c ?? ctx.txt, height: 1.35));
}

class FlagStripe extends StatelessWidget {
  const FlagStripe({super.key});
  @override
  Widget build(BuildContext c) => const SizedBox(
      height: 6,
      child: Column(children: [
        Expanded(child: ColoredBox(color: maroon, child: SizedBox.expand())),
        Expanded(child: ColoredBox(color: yellow, child: SizedBox.expand())),
        Expanded(child: ColoredBox(color: maroon, child: SizedBox.expand())),
      ]));
}

class IconCircle extends StatelessWidget {
  final IconData icon;
  final int kind; // 0 maroon tint, 1 yellow tint, 2 grey, 3 solid maroon
  final double size;
  const IconCircle(this.icon, {this.kind = 0, this.size = 44, super.key});
  @override
  Widget build(BuildContext c) {
    final bg = kind == 1 ? c.ytint : kind == 2 ? c.fill : kind == 3 ? maroon : c.tint;
    final fg = kind == 1 ? c.ytxt : kind == 2 ? c.sub : kind == 3 ? yellow : c.prim;
    return Container(width: size, height: size, decoration: BoxDecoration(color: bg, shape: BoxShape.circle), child: Icon(icon, size: size * .5, color: fg));
  }
}

class Tag extends StatelessWidget {
  final String s;
  final int kind; // 0 maroon tint, 1 yellow tint, 2 grey, 3 solid maroon, 4 solid yellow
  const Tag(this.s, [this.kind = 0]);
  @override
  Widget build(BuildContext c) {
    final bg = [c.tint, c.ytint, c.fill, maroon, yellow][kind];
    final fg = [c.prim, c.ytxt, c.sub, Colors.white, const Color(0xFF3A0D15)][kind];
    return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(99)),
        child: Text(s, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: fg)));
  }
}

class Btn extends StatelessWidget {
  final String s;
  final VoidCallback? onTap;
  final int kind; // 0 filled, 1 tint, 2 outline
  final IconData? icon;
  final double w;
  const Btn(this.s, this.onTap, {this.kind = 0, this.icon, this.w = double.infinity, super.key});
  @override
  Widget build(BuildContext c) {
    final fg = kind == 0 ? Colors.white : c.prim;
    return Opacity(
        opacity: onTap == null ? .45 : 1,
        child: Material(
            color: kind == 0 ? maroon : kind == 1 ? c.tint : Colors.transparent,
            shape: StadiumBorder(side: kind == 2 ? BorderSide(color: c.prim, width: 1.5) : BorderSide.none),
            child: InkWell(
                customBorder: const StadiumBorder(),
                onTap: onTap,
                child: SizedBox(
                    width: w,
                    height: 46,
                    child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      if (icon != null) ...[Icon(icon, size: 18, color: fg), wgap(8)],
                      Text(s, style: TextStyle(color: fg, fontWeight: FontWeight.w600, fontSize: 14)),
                    ])))));
  }
}

class Cd extends StatelessWidget {
  final Widget child;
  final EdgeInsets pad;
  final VoidCallback? onTap;
  final Color? color;
  const Cd({required this.child, this.pad = const EdgeInsets.symmetric(horizontal: 14, vertical: 12), this.onTap, this.color, super.key});
  @override
  Widget build(BuildContext c) => Material(
      color: color ?? c.card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: color == null ? c.line : Colors.transparent)),
      child: InkWell(borderRadius: BorderRadius.circular(16), onTap: onTap, child: Padding(padding: pad, child: child)));
}

class LRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? sub;
  final Widget? trail;
  final VoidCallback? onTap;
  final int kind;
  const LRow(this.icon, this.title, {this.sub, this.trail, this.onTap, this.kind = 0, super.key});
  @override
  Widget build(BuildContext c) => InkWell(
      onTap: onTap,
      child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(children: [
            IconCircle(icon, kind: kind, size: 36),
            wgap(12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Tx(title, size: 13.5, w: FontWeight.w600),
              if (sub != null && sub!.isNotEmpty) Tx(sub!, size: 12, c: c.sub),
            ])),
            if (trail != null) trail!,
          ])));
}

class CardList extends StatelessWidget {
  final List<Widget> rows;
  const CardList(this.rows, {super.key});
  @override
  Widget build(BuildContext c) => Cd(
      pad: const EdgeInsets.symmetric(horizontal: 14),
      child: Column(children: [
        for (var i = 0; i < rows.length; i++) ...[rows[i], if (i < rows.length - 1) Divider(height: 1, color: c.line)],
      ]));
}

InputDecoration deco(BuildContext c, String hint, {Widget? prefix, Widget? suffix, String? err}) => InputDecoration(
    hintText: hint,
    errorText: err,
    filled: true,
    fillColor: c.fill,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    prefixIcon: prefix,
    suffixIcon: suffix,
    hintStyle: TextStyle(color: c.sub, fontSize: 13.5));

class Skel extends StatefulWidget {
  final double? w, h;
  final double r;
  const Skel({this.w, this.h, this.r = 8, super.key});
  @override
  State<Skel> createState() => _SkelS();
}

class _SkelS extends State<Skel> with SingleTickerProviderStateMixin {
  late final AnimationController a = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat(reverse: true);
  @override
  void dispose() {
    a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext c) => FadeTransition(
      opacity: Tween(begin: .45, end: 1.0).animate(a),
      child: Container(width: widget.w, height: widget.h, decoration: BoxDecoration(color: c.dk ? const Color(0xFF3A2D30) : const Color(0xFFEFECEC), borderRadius: BorderRadius.circular(widget.r))));
}

class StateView extends StatelessWidget {
  final IconData icon;
  final int kind;
  final String title, msg;
  final String? btn, btn2;
  final VoidCallback? onBtn, onBtn2;
  const StateView({required this.icon, required this.title, required this.msg, this.kind = 1, this.btn, this.onBtn, this.btn2, this.onBtn2, super.key});
  @override
  Widget build(BuildContext c) => Center(
      child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            IconCircle(icon, kind: kind, size: 84),
            gap(16),
            Tx(title, size: 16, w: FontWeight.w700, al: TextAlign.center),
            gap(6),
            Tx(msg, size: 12, c: c.sub, al: TextAlign.center),
            gap(16),
            if (btn != null) Btn(btn!, onBtn, w: 210),
            if (btn2 != null) ...[gap(10), Btn(btn2!, onBtn2, kind: 1, w: 210)],
          ])));
}

class TopBar extends StatelessWidget {
  final String title;
  final Widget? trailing;
  const TopBar(this.title, {this.trailing, super.key});
  @override
  Widget build(BuildContext c) => SizedBox(
      height: 56,
      child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(children: [
            InkWell(
                customBorder: const CircleBorder(),
                onTap: () => Navigator.of(c).maybePop(),
                child: Container(width: 36, height: 36, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c.line)), child: Icon(Icons.arrow_back_ios_new, size: 16, color: c.txt))),
            wgap(12),
            Expanded(child: Tx(title, size: 15, w: FontWeight.w600)),
            if (trailing != null) trailing!,
          ])));
}

class Pg extends StatelessWidget {
  final String title;
  final Widget? trailing, bottom;
  final List<Widget> children;
  const Pg(this.title, {required this.children, this.trailing, this.bottom, super.key});
  @override
  Widget build(BuildContext c) => Scaffold(
      body: SafeArea(
          child: Column(children: [
    const FlagStripe(),
    TopBar(title, trailing: trailing),
    Expanded(child: ListView(padding: const EdgeInsets.fromLTRB(20, 4, 20, 20), children: children)),
    if (bottom != null) Padding(padding: const EdgeInsets.fromLTRB(20, 8, 20, 16), child: bottom),
  ])));
}

class LangSwitch extends StatelessWidget {
  const LangSwitch({super.key});
  @override
  Widget build(BuildContext c) => ListenableBuilder(
      listenable: st,
      builder: (c, _) {
        Widget seg(String s, bool on, bool ta) => GestureDetector(
            onTap: () => st.change(() => st.tamil = ta),
            child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                decoration: BoxDecoration(color: on ? maroon : Colors.transparent, borderRadius: BorderRadius.circular(99)),
                child: Text(s, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: on ? Colors.white : c.sub))));
        return Container(padding: const EdgeInsets.all(3), decoration: BoxDecoration(color: c.fill, borderRadius: BorderRadius.circular(99)), child: Row(mainAxisSize: MainAxisSize.min, children: [seg('English', !st.tamil, false), seg('தமிழ்', st.tamil, true)]));
      });
}

class SvcGrid extends StatelessWidget {
  final List<Svc> items;
  final void Function(Svc) onTap;
  const SvcGrid(this.items, this.onTap, {super.key});
  @override
  Widget build(BuildContext c) => GridView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 4, mainAxisSpacing: 8, crossAxisSpacing: 4, mainAxisExtent: 96),
      children: [
        for (final s in items)
          InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => onTap(s),
              child: Column(children: [
                IconCircle(s.icon, kind: s.group == 0 ? 1 : (s.group == 1 ? 0 : 2)),
                gap(6),
                Tx(s.name, size: 11.5, al: TextAlign.center, lines: 2),
              ])),
      ]);
}
