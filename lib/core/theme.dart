import 'package:flutter/material.dart';

class AppColors {
  static const forest = Color(0xFF0C3328);
  static const pine = Color(0xFF164A3A);
  static const emerald = Color(0xFF1F6B4F);
  static const sage = Color(0xFF3C8F6C);
  static const gold = Color(0xFFC6A035);
  static const goldSoft = Color(0xFFE7D08A);
  static const cream = Color(0xFFF6F1E6);
  static const parchment = Color(0xFFFFFBF4);
  static const ink = Color(0xFF13241C);
  static const muted = Color(0xFF5B6E64);
  static const line = Color(0x1A0C3328);
}

class AppTheme {
  static const font = 'GoogleSansFlex';
  static const arabicFont = 'Amiri';

  static ThemeData get light {
    const scheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.emerald,
      onPrimary: Colors.white,
      secondary: AppColors.gold,
      onSecondary: AppColors.forest,
      tertiary: AppColors.pine,
      onTertiary: Colors.white,
      error: Color(0xFFB3261E),
      onError: Colors.white,
      surface: AppColors.cream,
      onSurface: AppColors.ink,
      outline: AppColors.line,
    );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      brightness: Brightness.light,
      fontFamily: font,
      scaffoldBackgroundColor: AppColors.cream,
    );

    return base.copyWith(
      textTheme: _textTheme(base.textTheme),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.ink,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: font,
          fontSize: 22,
          fontWeight: FontWeight.w600,
          color: AppColors.ink,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.parchment,
        indicatorColor: AppColors.goldSoft.withValues(alpha: 0.55),
        elevation: 0,
        height: 72,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontFamily: font,
            fontSize: 12,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected ? AppColors.forest : AppColors.muted,
          );
        }),
      ),
      cardTheme: CardThemeData(
        color: AppColors.parchment,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: AppColors.line),
        ),
      ),
      dividerTheme: const DividerThemeData(color: AppColors.line, space: 1),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.forest,
        contentTextStyle: const TextStyle(
          fontFamily: font,
          color: Colors.white,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? AppColors.gold
              : Colors.white,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? AppColors.emerald
              : const Color(0xFFCDD5D0),
        ),
      ),
    );
  }

  static TextTheme _textTheme(TextTheme base) {
    TextStyle style(
      double size, {
      FontWeight weight = FontWeight.w400,
      double letterSpacing = 0,
      double height = 1.25,
      Color color = AppColors.ink,
    }) {
      return TextStyle(
        fontFamily: font,
        fontSize: size,
        fontWeight: weight,
        letterSpacing: letterSpacing,
        height: height,
        color: color,
      );
    }

    return base.copyWith(
      displayLarge: style(44, weight: FontWeight.w700, letterSpacing: -1.2),
      displayMedium: style(36, weight: FontWeight.w700, letterSpacing: -0.8),
      headlineLarge: style(28, weight: FontWeight.w600),
      headlineMedium: style(22, weight: FontWeight.w600),
      titleLarge: style(20, weight: FontWeight.w600),
      titleMedium: style(16, weight: FontWeight.w600),
      titleSmall: style(14, weight: FontWeight.w600),
      bodyLarge: style(16, height: 1.45),
      bodyMedium: style(14, height: 1.45, color: AppColors.muted),
      bodySmall: style(12, height: 1.4, color: AppColors.muted),
      labelLarge: style(14, weight: FontWeight.w600),
    );
  }
}
