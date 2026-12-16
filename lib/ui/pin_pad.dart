// Код-клавиатура: точки и цифры. Нужен tokens.dart.
import 'package:flutter/material.dart';
import 'tokens.dart';

/// Точки кода. error = true: точки красные и один раз встряхиваются.
class PinDots extends StatefulWidget {
  const PinDots({super.key, required this.filled, this.length = 4, this.error = false});
  final int filled;
  final int length;
  final bool error;

  @override
  State<PinDots> createState() => _PinDotsState();
}

class _PinDotsState extends State<PinDots> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 350));

  @override
  void didUpdateWidget(PinDots old) {
    super.didUpdateWidget(old);
    if (widget.error && !old.error) _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return AnimatedBuilder(
      animation: _c,
      builder: (_, child) {
        final t = _c.value;
        final dx = t == 0 || t == 1 ? 0.0 : (t < .25 ? -8 * (t / .25) : t < .75 ? -8 + 16 * ((t - .25) / .5) : 8 - 8 * ((t - .75) / .25));
        return Transform.translate(offset: Offset(dx, 0), child: child);
      },
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        for (var i = 0; i < widget.length; i++)
          Padding(
            padding: EdgeInsets.only(left: i == 0 ? 0 : 16),
            child: AnimatedContainer(
              duration: Motion.fast,
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: widget.error ? p.bad : (i < widget.filled ? p.accent : Colors.transparent),
                border: Border.all(color: widget.error ? p.bad : (i < widget.filled ? p.accent : p.off), width: 2),
              ),
            ),
          ),
      ]),
    );
  }
}

/// Цифры 0–9 и «стереть».
class PinKeys extends StatelessWidget {
  const PinKeys({super.key, required this.onDigit, required this.onDelete});
  final ValueChanged<int> onDigit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    Widget key(Widget child, VoidCallback tap, {bool plain = false}) => GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: tap,
          child: Container(
            width: 72,
            height: 72,
            alignment: Alignment.center,
            decoration: plain ? null : BoxDecoration(shape: BoxShape.circle, color: p.card, border: Border.all(color: p.line)),
            child: child,
          ),
        );
    Widget digit(int d) => key(Text('$d', style: TextStyle(color: p.ink, fontSize: 26, fontWeight: FontWeight.w600)), () => onDigit(d));
    Widget row(List<Widget> c) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(mainAxisSize: MainAxisSize.min, children: [for (var i = 0; i < c.length; i++) Padding(padding: EdgeInsets.only(left: i == 0 ? 0 : 24), child: c[i])]),
        );
    return Column(mainAxisSize: MainAxisSize.min, children: [
      row([digit(1), digit(2), digit(3)]),
      row([digit(4), digit(5), digit(6)]),
      row([digit(7), digit(8), digit(9)]),
      Row(mainAxisSize: MainAxisSize.min, children: [
        const SizedBox(width: 72),
        const SizedBox(width: 24),
        digit(0),
        const SizedBox(width: 24),
        key(Icon(Icons.backspace_outlined, size: 24, color: p.mut), onDelete, plain: true),
      ]),
    ]);
  }
}

/// Точки и цифры вместе.
class PinPad extends StatelessWidget {
  const PinPad({super.key, required this.filled, required this.onDigit, required this.onDelete, this.length = 4, this.error = false});
  final int filled;
  final ValueChanged<int> onDigit;
  final VoidCallback onDelete;
  final int length;
  final bool error;

  @override
  Widget build(BuildContext context) {
    return Column(mainAxisSize: MainAxisSize.min, children: [
      PinDots(filled: filled, length: length, error: error),
      const SizedBox(height: 28),
      PinKeys(onDigit: onDigit, onDelete: onDelete),
    ]);
  }
}
