// Полоса прогресса (из GuYo). Нужен tokens.dart.
import 'package:flutter/material.dart';
import 'tokens.dart';

class ProgressLine extends StatelessWidget {
  const ProgressLine({super.key, required this.value, required this.target, this.showLabel = true, this.height = 8});
  final int value;
  final int target;
  final bool showLabel;
  final double height;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    // Цель 0: полоса пустая, а не полная.
    final f = target <= 0 ? 0.0 : (value / target).clamp(0.0, 1.0);
    final done = target > 0 && value >= target;
    final c = done ? p.ok : p.brand;
    return Row(children: [
      Expanded(
        child: Container(
          height: height,
          decoration: BoxDecoration(color: p.track, borderRadius: BorderRadius.circular(Radii.pill)),
          alignment: Alignment.centerLeft,
          child: AnimatedFractionallySizedBox(
            duration: Motion.normal,
            widthFactor: f,
            heightFactor: 1,
            child: Container(decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(Radii.pill))),
          ),
        ),
      ),
      if (showLabel) ...[
        const SizedBox(width: 10),
        Text('$value/$target', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: done ? p.ok : p.mut)),
      ],
    ]);
  }
}

/// Карточка с названием и полосой: так полоса стоит в квестах.
class ProgressCard extends StatelessWidget {
  const ProgressCard({super.key, required this.title, required this.value, required this.target});
  final String title;
  final int value;
  final int target;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Container(
      padding: const EdgeInsets.all(Space.lg),
      decoration: BoxDecoration(color: p.card, border: Border.all(color: p.line), borderRadius: BorderRadius.circular(Radii.card)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
        Text(title, style: TextStyle(fontSize: FontSize.body, fontWeight: FontWeight.w700, color: p.ink)),
        const SizedBox(height: 10),
        ProgressLine(value: value, target: target),
      ]),
    );
  }
}
