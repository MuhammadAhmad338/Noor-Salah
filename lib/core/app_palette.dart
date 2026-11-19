import 'package:flutter/material.dart';

import 'theme.dart';

@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.scaffold,
    required this.card,
    required this.cream,
    required this.ink,
    required this.muted,
    required this.line,
    required this.arabic,
    required this.accent,
    required this.sheet,
    required this.navBar,
  });

  final Color scaffold;
  final Color card;
  final Color cream;
  final Color ink;
  final Color muted;
  final Color line;
  final Color arabic;
  final Color accent;
  final Color sheet;
  final Color navBar;

  static const light = AppPalette(
    scaffold: AppColors.cream,
    card: AppColors.parchment,
    cream: AppColors.cream,
    ink: AppColors.ink,
    muted: AppColors.muted,
    line: AppColors.line,
    arabic: AppColors.forest,
    accent: AppColors.emerald,
    sheet: AppColors.parchment,
    navBar: AppColors.parchment,
  );

  static const dark = AppPalette(
    scaffold: Color(0xFF071610),
    card: Color(0xFF16382C),
    cream: Color(0xFF10281F),
    ink: Colors.white,
    muted: Color(0xFFE4DDD0),
    line: Color(0x33E7D08A),
    arabic: AppColors.goldSoft,
    accent: AppColors.gold,
    sheet: Color(0xFF10281F),
    navBar: Color(0xFF0C1F18),
  );

  @override
  AppPalette copyWith({
    Color? scaffold,
    Color? card,
    Color? cream,
    Color? ink,
    Color? muted,
    Color? line,
    Color? arabic,
    Color? accent,
    Color? sheet,
    Color? navBar,
  }) {
    return AppPalette(
      scaffold: scaffold ?? this.scaffold,
      card: card ?? this.card,
      cream: cream ?? this.cream,
      ink: ink ?? this.ink,
      muted: muted ?? this.muted,
      line: line ?? this.line,
      arabic: arabic ?? this.arabic,
      accent: accent ?? this.accent,
      sheet: sheet ?? this.sheet,
      navBar: navBar ?? this.navBar,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppPalette(
      scaffold: l(scaffold, other.scaffold),
      card: l(card, other.card),
      cream: l(cream, other.cream),
      ink: l(ink, other.ink),
      muted: l(muted, other.muted),
      line: l(line, other.line),
      arabic: l(arabic, other.arabic),
      accent: l(accent, other.accent),
      sheet: l(sheet, other.sheet),
      navBar: l(navBar, other.navBar),
    );
  }
}

extension AppPaletteContext on BuildContext {
  AppPalette get palette =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.light;
}
