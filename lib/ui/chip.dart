// Чип состояния. Нужен tokens.dart.
import 'package:flutter/material.dart';
import 'tokens.dart';

enum Tone { ok, run, bad }

class Chip2 extends StatelessWidget {
  const Chip2(this.text, {super.key, this.tone = Tone.ok});
  final String text;
  final Tone tone;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final c = switch (tone) { Tone.ok => p.ok, Tone.run => p.run, Tone.bad => p.bad };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(color: c.withValues(alpha: .16), borderRadius: BorderRadius.circular(Radii.pill)),
      child: Text(text, style: TextStyle(color: c, fontSize: FontSize.small, fontWeight: FontWeight.w700)),
    );
  }
}
