// Сообщение снизу: toast(context, 'Текст'). Нужен tokens.dart.
import 'dart:async';
import 'package:flutter/material.dart';
import 'tokens.dart';

OverlayEntry? _toastEntry;
Timer? _toastTimer;

void toast(BuildContext context, String text) {
  _toastTimer?.cancel();
  _toastEntry?.remove();
  final entry = OverlayEntry(builder: (_) => _Toast(text));
  _toastEntry = entry;
  Overlay.of(context).insert(entry);
  _toastTimer = Timer(const Duration(seconds: 2), () {
    if (_toastEntry == entry) {
      entry.remove();
      _toastEntry = null;
    }
  });
}

class _Toast extends StatelessWidget {
  const _Toast(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Positioned(
      left: 0,
      right: 0,
      bottom: 24,
      child: SafeArea(
        child: Center(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: Motion.normal,
            curve: Motion.curve,
            builder: (context, v, child) => Opacity(
              opacity: v.clamp(0.0, 1.0),
              child: Transform.translate(offset: Offset(0, 12 * (1 - v)), child: child),
            ),
            child: Material(
              color: Colors.transparent,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                decoration: BoxDecoration(color: p.ink, borderRadius: BorderRadius.circular(Radii.pill)),
                child: Text(text, style: TextStyle(color: p.bg, fontSize: 14, fontWeight: FontWeight.w600)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
