// Тумблер. Нужен tokens.dart.
import 'package:flutter/material.dart';
import 'tokens.dart';

class Toggle extends StatelessWidget {
  const Toggle({super.key, required this.value, required this.onChanged});
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: Motion.normal,
        width: 52,
        height: 32,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(color: value ? p.accent : p.off, borderRadius: BorderRadius.circular(Radii.pill)),
        child: AnimatedAlign(
          duration: Motion.normal,
          curve: Motion.curve,
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(shape: BoxShape.circle, color: value ? p.onAccent : Colors.white),
          ),
        ),
      ),
    );
  }
}
