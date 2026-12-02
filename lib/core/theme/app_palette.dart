import 'package:flutter/material.dart';

// Цвета интерфейса для светлой и тёмной темы. Экраны берут цвета отсюда
// (context.palette.surface и т. д.), а не проверяют isDark сами.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  final Color background; // фон экрана
  final Color surface; // карточки, шторки, нижнее меню
  final Color surfaceAlt; // вложенные блоки внутри карточек, поля, чипы
  final Color border; // разделители и тонкие рамки
  final Color track; // фон полосок прогресса
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted; // подсказки, заблокированные иконки
  final Color accent; // фирменный жёлтый
  final Color onAccent; // текст на жёлтом
  final Color accentSoft; // мягкая жёлтая подложка (активная вкладка, цели)
  final Color accentText; // жёлтый, читаемый как текст на фоне темы
  final Color income;
  final Color incomeSoft;
  final Color expense;
  final Color expenseSoft;

  const AppPalette({
    required this.background,
    required this.surface,
    required this.surfaceAlt,
    required this.border,
    required this.track,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.accent,
    required this.onAccent,
    required this.accentSoft,
    required this.accentText,
    required this.income,
    required this.incomeSoft,
    required this.expense,
    required this.expenseSoft,
  });

  // Светлая: светло-серый фон и белые карточки — карточки отделяются цветом, без рамок
  static const light = AppPalette(
    background: Color(0xFFF2F3F5),
    surface: Color(0xFFFFFFFF),
    surfaceAlt: Color(0xFFF0F1F4),
    border: Color(0xFFE4E6EA),
    track: Color(0xFFE9EBEF),
    textPrimary: Color(0xFF16171A),
    textSecondary: Color(0xFF626975),
    textMuted: Color(0xFFB4B8BF),
    accent: Color(0xFFFFDD2D),
    onAccent: Color(0xFF16171A),
    accentSoft: Color(0xFFFFF4B8),
    accentText: Color(0xFF8A6D00),
    income: Color(0xFF12A15A),
    incomeSoft: Color(0xFFE3F6EC),
    expense: Color(0xFFE5383B),
    expenseSoft: Color(0xFFFDECEC),
  );

  // Тёмная: графит вместо чистого чёрного, приглушённые зелёный и красный
  static const dark = AppPalette(
    background: Color(0xFF0E0F11),
    surface: Color(0xFF1A1B1F),
    surfaceAlt: Color(0xFF25272C),
    border: Color(0xFF2C2E34),
    track: Color(0xFF2A2C31),
    textPrimary: Color(0xFFF1F2F4),
    textSecondary: Color(0xFF9196A0),
    textMuted: Color(0xFF5E626B),
    accent: Color(0xFFFFDD2D),
    onAccent: Color(0xFF16171A),
    accentSoft: Color(0xFF3A3315),
    accentText: Color(0xFFFFDD2D),
    income: Color(0xFF3DD68C),
    incomeSoft: Color(0xFF123825),
    expense: Color(0xFFFF6B6B),
    expenseSoft: Color(0xFF3A1A1C),
  );

  @override
  AppPalette copyWith() => this;

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppPalette(
      background: l(background, other.background),
      surface: l(surface, other.surface),
      surfaceAlt: l(surfaceAlt, other.surfaceAlt),
      border: l(border, other.border),
      track: l(track, other.track),
      textPrimary: l(textPrimary, other.textPrimary),
      textSecondary: l(textSecondary, other.textSecondary),
      textMuted: l(textMuted, other.textMuted),
      accent: l(accent, other.accent),
      onAccent: l(onAccent, other.onAccent),
      accentSoft: l(accentSoft, other.accentSoft),
      accentText: l(accentText, other.accentText),
      income: l(income, other.income),
      incomeSoft: l(incomeSoft, other.incomeSoft),
      expense: l(expense, other.expense),
      expenseSoft: l(expenseSoft, other.expenseSoft),
    );
  }
}

// Короткий доступ к палитре: context.palette.surface
extension AppPaletteContext on BuildContext {
  AppPalette get palette => Theme.of(this).extension<AppPalette>() ?? AppPalette.light;
}
