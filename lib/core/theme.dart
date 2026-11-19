import 'package:flutter/material.dart';

import 'app_palette.dart';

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

  static List<FontVariation> flex(FontWeight weight, double size) {
    return [
      FontVariation('wght', weight.value.toDouble()),
      FontVariation('opsz', size.clamp(1, 144)),
      FontVariation('wdth', 100),
    ];
  }

  static TextStyle style({
    double size = 14,
    FontWeight weight = FontWeight.w400,
    Color? color,
    double height = 1.25,
    double letterSpacing = 0,
  }) {
    return TextStyle(
      fontFamily: font,
      fontSize: size,
      fontWeight: weight,
      fontVariations: flex(weight, size),
      height: height,
      letterSpacing: letterSpacing,
      color: color,
    );
  }

  static ThemeData get light => _build(Brightness.light, AppPalette.light);

  static ThemeData get dark => _build(Brightness.dark, AppPalette.dark);

  static ThemeData _build(Brightness brightness, AppPalette palette) {
    final isDark = brightness == Brightness.dark;
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.forest,
      brightness: brightness,
    ).copyWith(
      primary: isDark ? AppColors.sage : AppColors.emerald,
      onPrimary: Colors.white,
      secondary: AppColors.gold,
      onSecondary: AppColors.forest,
      surface: palette.scaffold,
      onSurface: palette.ink,
      onSurfaceVariant: palette.muted,
      outline: palette.line,
      outlineVariant: palette.line,
      surfaceTint: Colors.transparent,
      surfaceContainerLowest: palette.scaffold,
      surfaceContainerLow: palette.card,
      surfaceContainer: palette.card,
      surfaceContainerHigh: palette.sheet,
      surfaceContainerHighest: palette.sheet,
    );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      brightness: brightness,
      fontFamily: font,
      scaffoldBackgroundColor: palette.scaffold,
    );

    final text = _textTheme(base.textTheme, palette);
    final tabIndicator = isDark ? AppColors.gold : AppColors.forest;

    return base.copyWith(
      textTheme: text,
      primaryTextTheme: text,
      extensions: [palette],
      tabBarTheme: TabBarThemeData(
        labelColor: tabIndicator,
        unselectedLabelColor: palette.muted,
        indicatorColor: tabIndicator,
        dividerColor: palette.line,
        labelStyle: style(size: 13, weight: FontWeight.w600, color: tabIndicator),
        unselectedLabelStyle: style(size: 13, weight: FontWeight.w500, color: palette.muted),
      ),
      iconTheme: IconThemeData(color: palette.ink),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: AppColors.gold),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: palette.sheet,
        surfaceTintColor: Colors.transparent,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: palette.sheet,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: style(size: 18, weight: FontWeight.w600, color: palette.ink),
        contentTextStyle: style(size: 14, color: palette.ink, height: 1.4),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.card,
        hintStyle: style(size: 14, color: palette.muted),
        labelStyle: style(size: 14, color: palette.muted),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: palette.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: palette.line),
        ),
      ),
      listTileTheme: ListTileThemeData(
        titleTextStyle: style(size: 15, weight: FontWeight.w600, color: palette.ink),
        subtitleTextStyle: style(size: 12, color: palette.muted, height: 1.35),
        iconColor: palette.accent,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: palette.ink,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: style(size: 18, weight: FontWeight.w600, color: palette.ink),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: palette.navBar,
        surfaceTintColor: Colors.transparent,
        indicatorColor: AppColors.goldSoft.withValues(alpha: isDark ? 0.28 : 0.55),
        elevation: 0,
        height: 72,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? AppColors.gold : palette.muted,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return style(
            size: 11,
            weight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected
                ? (isDark ? AppColors.goldSoft : AppColors.forest)
                : palette.muted,
          );
        }),
      ),
      cardTheme: CardThemeData(
        color: palette.card,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: palette.line),
        ),
      ),
      dividerTheme: DividerThemeData(color: palette.line, space: 1),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.forest,
        contentTextStyle: style(size: 13, color: Colors.white),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? AppColors.gold
              : (isDark ? palette.card : Colors.white),
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? AppColors.emerald
              : (isDark ? const Color(0xFF3D5249) : const Color(0xFFCDD5D0)),
        ),
      ),
    );
  }

  static TextTheme _textTheme(TextTheme base, AppPalette palette) {
    TextStyle role(
      double size, {
      FontWeight weight = FontWeight.w400,
      double letterSpacing = 0,
      double height = 1.25,
      Color? color,
    }) {
      return AppTheme.style(
        size: size,
        weight: weight,
        letterSpacing: letterSpacing,
        height: height,
        color: color ?? palette.ink,
      );
    }

    return base.copyWith(
      displayLarge: role(34, weight: FontWeight.w700, letterSpacing: -1),
      displayMedium: role(28, weight: FontWeight.w700, letterSpacing: -0.6),
      headlineLarge: role(22, weight: FontWeight.w600),
      headlineMedium: role(18, weight: FontWeight.w600),
      titleLarge: role(16, weight: FontWeight.w600),
      titleMedium: role(14, weight: FontWeight.w600),
      titleSmall: role(13, weight: FontWeight.w600),
      bodyLarge: role(14, height: 1.4),
      bodyMedium: role(13, height: 1.4, color: palette.muted),
      bodySmall: role(11, height: 1.35, color: palette.muted),
      labelLarge: role(13, weight: FontWeight.w600),
      labelMedium: role(11, weight: FontWeight.w600),
      labelSmall: role(10, weight: FontWeight.w600),
    );
  }
}
