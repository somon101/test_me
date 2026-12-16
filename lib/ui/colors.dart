// Сгенерировано из tokens/tokens.json. Руками не менять: node tools/build.js
import 'package:flutter/material.dart';

class Pal extends ThemeExtension<Pal> {
  const Pal({required this.bg, required this.card, required this.card2, required this.ink, required this.mut, required this.line, required this.accent, required this.onAccent, required this.ok, required this.bad, required this.run, required this.info, required this.plan, required this.off, required this.brand, required this.brandSoft, required this.onBrand, required this.track, required this.blue, required this.pink, required this.orange, required this.teal, required this.cyan, required this.indigo, required this.edit});
  final Color bg; // фон экрана
  final Color card; // карточки, меню
  final Color card2; // вложенные поверхности
  final Color ink; // основной текст
  final Color mut; // подписи
  final Color line; // рамки, разделители
  final Color accent; // главная кнопка, активный пункт
  final Color onAccent; // текст на accent
  final Color ok; // успех
  final Color bad; // ошибка, удаление
  final Color run; // идёт, ожидание
  final Color info; // только данные (графики)
  final Color plan; // только данные (метки)
  final Color off; // выключенный тумблер
  final Color brand; // фиолетовый GuYo: выбранное, прогресс
  final Color brandSoft; // мягкий фиолетовый: фон выбранного
  final Color onBrand; // знак и текст на brand (логотипы)
  final Color track; // дорожка прогресса, заготовки загрузки
  final Color blue; // синий: радар, выделение текста, маркер
  final Color pink; // розовый: значки, маркер, аватары
  final Color orange; // оранжевый: плеер, значки, маркер
  final Color teal; // бирюзовый: выполнено в календаре задач, аватары
  final Color cyan; // голубой: аватары
  final Color indigo; // индиго: значок Word, аватары
  final Color edit; // правили в проекте (метка файла)

  static const dark = Pal(
    bg: Color(0xFF0B0B0D),
    card: Color(0xFF17171A),
    card2: Color(0xFF1D1D21),
    ink: Color(0xFFF4F5F7),
    mut: Color(0xFF8D929C),
    line: Color(0x14FFFFFF),
    accent: Color(0xFFF4F5F7),
    onAccent: Color(0xFF0B0C0E),
    ok: Color(0xFF3DDC7A),
    bad: Color(0xFFFF6B7D),
    run: Color(0xFFFFD25F),
    info: Color(0xFF6FB0FF),
    plan: Color(0xFFB99DFF),
    off: Color(0xFF3A3A40),
    brand: Color(0xFF7C84F0),
    brandSoft: Color(0xFF262A46),
    onBrand: Color(0xFFFFFFFF),
    track: Color(0xFF2C3150),
    blue: Color(0xFF5B86F5),
    pink: Color(0xFFFF7AB6),
    orange: Color(0xFFFF9F45),
    teal: Color(0xFF2DD4BF),
    cyan: Color(0xFF5CE1E6),
    indigo: Color(0xFF8B93FF),
    edit: Color(0xFFFF9A5F),
  );
  static const light = Pal(
    bg: Color(0xFFECECEF),
    card: Color(0xFFFFFFFF),
    card2: Color(0xFFF4F4F6),
    ink: Color(0xFF0D0F12),
    mut: Color(0xFF6B7280),
    line: Color(0x170D0F12),
    accent: Color(0xFF0D0F12),
    onAccent: Color(0xFFFFFFFF),
    ok: Color(0xFF16A34A),
    bad: Color(0xFFD7334A),
    run: Color(0xFFC88A00),
    info: Color(0xFF2F6BFF),
    plan: Color(0xFF7C5CFF),
    off: Color(0xFFC9CBD3),
    brand: Color(0xFF5862DD),
    brandSoft: Color(0xFFEEF0FF),
    onBrand: Color(0xFFFFFFFF),
    track: Color(0xFFE4E7F5),
    blue: Color(0xFF2F5DE0),
    pink: Color(0xFFD6337A),
    orange: Color(0xFFD9730D),
    teal: Color(0xFF0F9488),
    cyan: Color(0xFF0E9AA7),
    indigo: Color(0xFF4F46E5),
    edit: Color(0xFFE0702A),
  );

  @override
  Pal copyWith() => this;

  @override
  Pal lerp(ThemeExtension<Pal>? other, double t) => t < .5 || other is! Pal ? this : other;
}

extension PalX on BuildContext {
  Pal get pal => Theme.of(this).extension<Pal>() ?? Pal.dark;
}

/// Тема приложения: Theme(data: studioTheme(Brightness.dark))
ThemeData studioTheme(Brightness b) {
  final p = b == Brightness.dark ? Pal.dark : Pal.light;
  return ThemeData(
    brightness: b,
    scaffoldBackgroundColor: p.bg,
    fontFamily: 'Inter',
    colorScheme: ColorScheme.fromSeed(seedColor: p.accent, brightness: b),
    extensions: [p],
  );
}
