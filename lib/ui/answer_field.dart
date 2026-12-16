// Поле ответа с микрофоном. Нужен tokens.dart.
import 'package:flutter/material.dart';
import 'tokens.dart';

class AnswerField extends StatefulWidget {
  const AnswerField({
    super.key,
    this.controller,
    this.hint = 'Напишите или скажите, что приходит в голову',
    this.listening = false,
    this.onMic,
    this.onChanged,
    this.minHeight = 200,
  });
  final TextEditingController? controller;
  final String hint;
  final bool listening; // идёт запись голоса
  final VoidCallback? onMic; // null = микрофона нет
  final ValueChanged<String>? onChanged;
  final double minHeight;

  @override
  State<AnswerField> createState() => _AnswerFieldState();
}

class _AnswerFieldState extends State<AnswerField> with SingleTickerProviderStateMixin {
  final _focus = FocusNode();
  late final AnimationController _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
    if (widget.listening) _pulse.repeat();
  }

  @override
  void didUpdateWidget(AnswerField old) {
    super.didUpdateWidget(old);
    if (widget.listening && !_pulse.isAnimating) _pulse.repeat();
    if (!widget.listening && _pulse.isAnimating) _pulse.stop();
  }

  @override
  void dispose() {
    _focus.dispose();
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Container(
      constraints: BoxConstraints(minHeight: widget.minHeight),
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(Radii.card),
        border: Border.all(color: _focus.hasFocus ? p.accent : p.line),
      ),
      child: Stack(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 64),
          child: TextField(
            controller: widget.controller,
            focusNode: _focus,
            onChanged: widget.onChanged,
            minLines: 6,
            maxLines: null,
            keyboardType: TextInputType.multiline,
            textCapitalization: TextCapitalization.sentences,
            style: TextStyle(color: p.ink, fontSize: 16, height: 1.5),
            cursorColor: p.ink,
            decoration: InputDecoration(
              isCollapsed: true,
              border: InputBorder.none,
              hintText: widget.hint,
              hintStyle: TextStyle(color: p.mut),
            ),
          ),
        ),
        if (widget.listening)
          Positioned(left: 14, bottom: 22, child: Text('Слушаю…', style: TextStyle(color: p.ink, fontSize: 14, fontWeight: FontWeight.w700))),
        if (widget.onMic != null)
          Positioned(
            right: 10,
            bottom: 10,
            child: GestureDetector(
              onTap: widget.onMic,
              child: AnimatedBuilder(
                animation: _pulse,
                builder: (_, child) => Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: widget.listening ? p.accent : p.card2,
                    boxShadow: widget.listening
                        ? [BoxShadow(color: p.accent.withValues(alpha: .4 * (1 - _pulse.value)), spreadRadius: 14 * _pulse.value)]
                        : null,
                  ),
                  child: child,
                ),
                child: Icon(Icons.mic_none_rounded, size: 22, color: widget.listening ? p.onAccent : p.ink),
              ),
            ),
          ),
      ]),
    );
  }
}
