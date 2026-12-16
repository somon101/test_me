// Кнопки. Нужен tokens.dart.
import 'package:flutter/material.dart';
import 'tokens.dart';

enum BtnKind { primary, secondary, danger }

class Btn extends StatefulWidget {
  const Btn(this.label, {super.key, this.onTap, this.kind = BtnKind.primary, this.loading = false, this.wide = false});
  final String label;
  final VoidCallback? onTap; // null = недоступна
  final BtnKind kind;
  final bool loading;
  final bool wide;

  @override
  State<Btn> createState() => _BtnState();
}

class _BtnState extends State<Btn> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final bg = widget.kind == BtnKind.primary ? p.accent : p.card2;
    final fg = switch (widget.kind) {
      BtnKind.primary => p.onAccent,
      BtnKind.secondary => p.ink,
      BtnKind.danger => p.bad,
    };
    final enabled = widget.onTap != null && !widget.loading;
    return Opacity(
      opacity: widget.onTap == null ? .4 : 1,
      child: GestureDetector(
        onTapDown: enabled ? (_) => setState(() => _down = true) : null,
        onTapUp: enabled ? (_) => setState(() => _down = false) : null,
        onTapCancel: () => setState(() => _down = false),
        onTap: enabled ? widget.onTap : null,
        child: AnimatedScale(
          scale: _down ? .96 : 1,
          duration: Motion.fast,
          curve: Motion.curve,
          child: Container(
            height: 52,
            width: widget.wide ? double.infinity : null,
            padding: const EdgeInsets.symmetric(horizontal: 24),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(Radii.pill),
              border: widget.kind == BtnKind.primary ? null : Border.all(color: p.line),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [
              if (widget.loading) ...[
                SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: fg)),
                const SizedBox(width: 8),
              ],
              Text(widget.label, style: TextStyle(color: fg, fontSize: FontSize.button, fontWeight: FontWeight.w700)),
            ]),
          ),
        ),
      ),
    );
  }
}

/// Маленькая «+ Слово» вверху справа. Единственный способ добавления.
class AddBtn extends StatelessWidget {
  const AddBtn(this.word, this.onTap, {super.key});
  final String word;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 38,
        padding: const EdgeInsets.fromLTRB(10, 0, 14, 0),
        decoration: BoxDecoration(color: p.accent, borderRadius: BorderRadius.circular(Radii.pill)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.add_rounded, size: 18, color: p.onAccent),
          const SizedBox(width: 4),
          Text(word, style: TextStyle(color: p.onAccent, fontSize: 14, fontWeight: FontWeight.w700)),
        ]),
      ),
    );
  }
}
