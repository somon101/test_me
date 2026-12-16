import 'package:flutter/material.dart';
import '../ui/tokens.dart';

/// Круглая кнопка со значком (второстепенная).
class Circ extends StatelessWidget {
  const Circ(this.icon, this.label, this.onTap, {super.key, this.size = 44});
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final double size;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Semantics(
      button: true,
      label: label,
      child: Tooltip(
        message: label,
        child: GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: Opacity(
            opacity: onTap == null ? .35 : 1,
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(color: p.card, shape: BoxShape.circle, border: Border.all(color: p.line)),
              child: Icon(icon, size: 20, color: p.ink),
            ),
          ),
        ),
      ),
    );
  }
}

/// Текстовая ссылка под главной кнопкой.
class LinkBtn extends StatelessWidget {
  const LinkBtn(this.text, this.onTap, {super.key, this.danger = false});
  final String text;
  final VoidCallback onTap;
  final bool danger;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(minimumSize: const Size.fromHeight(44), foregroundColor: danger ? p.bad : p.mut),
      child: Text(text, style: const TextStyle(fontSize: FontSize.body, fontWeight: FontWeight.w600)),
    );
  }
}

/// Пусто: ноль и подсказка.
class Empty extends StatelessWidget {
  const Empty(this.title, this.hint, {super.key});
  final String title;
  final String hint;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
      child: Column(children: [
        Text('0', style: TextStyle(fontSize: 44, fontWeight: FontWeight.w800, color: p.ink, letterSpacing: -1)),
        const SizedBox(height: 6),
        Text(title, textAlign: TextAlign.center, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: p.ink)),
        const SizedBox(height: 6),
        Text(hint, textAlign: TextAlign.center, style: TextStyle(fontSize: FontSize.small, color: p.mut, height: 1.4)),
      ]),
    );
  }
}

/// Шторка снизу, оформленная токенами.
Future<T?> openSheet<T>(BuildContext context, Widget Function(BuildContext) builder) {
  final p = context.pal;
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: p.bg,
    barrierColor: const Color(0x99000000),
    shape: RoundedRectangleBorder(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(Radii.menu)),
      side: BorderSide(color: p.line),
    ),
    builder: (c) => Padding(
      padding: EdgeInsets.fromLTRB(16, 10, 16, 16 + MediaQuery.of(c).viewInsets.bottom),
      child: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Center(child: Container(width: 40, height: 4, margin: const EdgeInsets.only(bottom: 14), decoration: BoxDecoration(color: p.line, borderRadius: BorderRadius.circular(2)))),
          builder(c),
        ]),
      ),
    ),
  );
}

Widget sheetTitle(BuildContext c, String t) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(t, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: c.pal.ink, letterSpacing: -.3)),
    );

/// Основной экран с отступами и прокруткой.
class Body extends StatelessWidget {
  const Body({super.key, required this.children, this.bottom = 0});
  final List<Widget> children;
  final double bottom;
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.fromLTRB(16, 8, 16, 24 + bottom),
      children: children,
    );
  }
}

Widget gap([double h = 12]) => SizedBox(height: h);
