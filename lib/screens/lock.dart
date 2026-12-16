import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data.dart';
import '../ui/pin_pad.dart';
import '../ui/tokens.dart';

/// Ввод кода. Один и тот же экран для входа и для установки нового кода.
class LockScreen extends StatefulWidget {
  const LockScreen({super.key, required this.store, required this.onOpen});
  final Store store;
  final VoidCallback onOpen;
  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  String code = '';
  bool bad = false;

  void _digit(int d) {
    if (code.length >= 4) return;
    HapticFeedback.selectionClick();
    setState(() {
      code += '$d';
      bad = false;
    });
    if (code.length == 4) {
      Future.delayed(const Duration(milliseconds: 120), () {
        if (!mounted) return;
        if (widget.store.checkPin(code)) {
          widget.onOpen();
        } else {
          HapticFeedback.heavyImpact();
          setState(() {
            bad = true;
            code = '';
          });
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.lock_outline_rounded, size: 34, color: p.ink),
              const SizedBox(height: 14),
              Text('Введите код', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: p.ink, letterSpacing: -.4)),
              const SizedBox(height: 6),
              Text(bad ? 'Неверный код. Попробуйте ещё раз.' : 'Ответы видны только вам', style: TextStyle(fontSize: FontSize.small, color: bad ? p.bad : p.mut)),
              const SizedBox(height: 24),
              PinPad(filled: code.length, error: bad, onDigit: _digit, onDelete: () => setState(() => code = code.isEmpty ? '' : code.substring(0, code.length - 1))),
            ]),
          ),
        ),
      ),
    );
  }
}

/// Шторка: задать новый код (два раза).
class PinSetup extends StatefulWidget {
  const PinSetup({super.key, required this.onDone});
  final void Function(String pin) onDone;
  @override
  State<PinSetup> createState() => _PinSetupState();
}

class _PinSetupState extends State<PinSetup> {
  String code = '';
  String? first;
  bool bad = false;

  void _digit(int d) {
    if (code.length >= 4) return;
    setState(() {
      code += '$d';
      bad = false;
    });
    if (code.length == 4) {
      Future.delayed(const Duration(milliseconds: 120), () {
        if (!mounted) return;
        if (first == null) {
          setState(() {
            first = code;
            code = '';
          });
        } else if (first == code) {
          widget.onDone(code);
        } else {
          HapticFeedback.heavyImpact();
          setState(() {
            first = null;
            code = '';
            bad = true;
          });
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Column(mainAxisSize: MainAxisSize.min, children: [
      Text(first == null ? 'Придумайте код' : 'Повторите код', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: p.ink)),
      const SizedBox(height: 6),
      Text(bad ? 'Коды не совпали. Начнём заново.' : 'Четыре цифры. Если забудете код, ответы придётся удалить вместе с приложением.',
          textAlign: TextAlign.center, style: TextStyle(fontSize: FontSize.small, color: bad ? p.bad : p.mut)),
      const SizedBox(height: 18),
      PinPad(filled: code.length, error: bad, onDigit: _digit, onDelete: () => setState(() => code = code.isEmpty ? '' : code.substring(0, code.length - 1))),
    ]);
  }
}

/// Клавиатура кода, которая сама хранит набранное: [onChange] получает текущие цифры.
class PinPadShim extends StatelessWidget {
  const PinPadShim({super.key, required this.code, required this.onChange, this.error = false});
  final String code;
  final ValueChanged<String> onChange;
  final bool error;
  @override
  Widget build(BuildContext context) => PinPad(
        filled: code.length,
        error: error,
        onDigit: (d) {
          if (code.length < 4) onChange('$code$d');
        },
        onDelete: () => onChange(code.isEmpty ? '' : code.substring(0, code.length - 1)),
      );
}
