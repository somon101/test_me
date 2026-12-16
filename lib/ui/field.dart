// Поле ввода. Нужен tokens.dart.
import 'package:flutter/material.dart';
import 'tokens.dart';

class Field extends StatelessWidget {
  const Field(this.label, {super.key, this.hint, this.controller, this.error, this.onChanged});
  final String label;
  final String? hint;
  final TextEditingController? controller;
  final String? error;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    OutlineInputBorder border(Color c) =>
        OutlineInputBorder(borderRadius: BorderRadius.circular(Radii.item), borderSide: BorderSide(color: c));
    return Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
      Text(label, style: TextStyle(color: p.mut, fontSize: FontSize.small)),
      const SizedBox(height: 6),
      TextField(
        controller: controller,
        onChanged: onChanged,
        style: TextStyle(color: p.ink, fontSize: 16),
        cursorColor: p.ink,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: p.mut),
          filled: true,
          fillColor: p.card2,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
          enabledBorder: border(error == null ? p.line : p.bad),
          focusedBorder: border(error == null ? p.accent : p.bad),
        ),
      ),
      if (error != null) ...[
        const SizedBox(height: 6),
        Text(error!, style: TextStyle(color: p.bad, fontSize: FontSize.small)),
      ],
    ]);
  }
}
