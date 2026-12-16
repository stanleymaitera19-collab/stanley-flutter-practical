import 'dart:ui' show FontFeature;
import 'package:flutter/material.dart';

/// Semantic colour tokens. Every text/background pair passes WCAG AA.
class AppColors {
  const AppColors({
    required this.primary,
    required this.primaryPressed,
    required this.onPrimary,
    required this.background,
    required this.surface,
    required this.textPrimary,
    required this.textSecondary,
    required this.border,
    required this.success,
    required this.warning,
    required this.error,
  });

  final Color primary;
  final Color primaryPressed;
  final Color onPrimary;
  final Color background;
  final Color surface;
  final Color textPrimary;
  final Color textSecondary;
  final Color border;
  final Color success;
  final Color warning;
  final Color error;

  static const light = AppColors(
    primary: Color(0xFF4338CA),
    primaryPressed: Color(0xFF312E81),
    onPrimary: Color(0xFFFFFFFF),
    background: Color(0xFFF6F7FB),
    surface: Color(0xFFFFFFFF),
    textPrimary: Color(0xFF111827),
    textSecondary: Color(0xFF4B5563),
    border: Color(0xFF8A93A5),
    success: Color(0xFF047857),
    warning: Color(0xFFB45309),
    error: Color(0xFFB91C1C),
  );

  static const dark = AppColors(
    primary: Color(0xFF8B93FF),
    primaryPressed: Color(0xFFA5ABFF),
    onPrimary: Color(0xFF0B1020),
    background: Color(0xFF0B1020),
    surface: Color(0xFF151B2E),
    textPrimary: Color(0xFFF3F4F6),
    textSecondary: Color(0xFFA9B2C3),
    border: Color(0xFF5B6785),
    success: Color(0xFF34D399),
    warning: Color(0xFFFBBF24),
    error: Color(0xFFF87171),
  );
}

/// Typography from the brief: Poppins, bundled.
class AppText {
  static const String _family = 'Poppins';

  static const display = TextStyle(
    fontFamily: _family,
    fontSize: 32,
    height: 40 / 32,
    fontWeight: FontWeight.w600,
    fontFeatures: [FontFeature.tabularFigures()],
  );
  static const title = TextStyle(
    fontFamily: _family,
    fontSize: 22,
    height: 28 / 22,
    fontWeight: FontWeight.w600,
  );
  static const heading = TextStyle(
    fontFamily: _family,
    fontSize: 17,
    height: 24 / 17,
    fontWeight: FontWeight.w500,
  );
  static const body = TextStyle(
    fontFamily: _family,
    fontSize: 15,
    height: 22 / 15,
    fontWeight: FontWeight.w400,
  );
  // Not in the (cut-off) brief table: my assumption, noted in the README.
  static const caption = TextStyle(
    fontFamily: _family,
    fontSize: 13,
    height: 18 / 13,
    fontWeight: FontWeight.w400,
  );
}

class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
}

class AppRadius {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
}

/// Lets any widget write `context.colors.primary`.
extension AppThemeContext on BuildContext {
  AppColors get colors => Theme.of(this).brightness == Brightness.dark
      ? AppColors.dark
      : AppColors.light;
}

ThemeData buildTheme(Brightness brightness) {
  final c = brightness == Brightness.dark ? AppColors.dark : AppColors.light;

  final textTheme = const TextTheme(
    displayLarge: AppText.display,
    titleLarge: AppText.title,
    titleMedium: AppText.heading,
    bodyMedium: AppText.body,
    bodySmall: AppText.caption,
  ).apply(bodyColor: c.textPrimary, displayColor: c.textPrimary);

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    fontFamily: 'Poppins',
    scaffoldBackgroundColor: c.background,
    colorScheme: ColorScheme(
      brightness: brightness,
      primary: c.primary,
      onPrimary: c.onPrimary,
      secondary: c.primary,
      onSecondary: c.onPrimary,
      error: c.error,
      onError: c.onPrimary,
      surface: c.surface,
      onSurface: c.textPrimary,
    ),
    textTheme: textTheme,
    dividerColor: c.border,
    appBarTheme: AppBarTheme(
      backgroundColor: c.surface,
      foregroundColor: c.textPrimary,
      elevation: 0,
      titleTextStyle: AppText.heading.copyWith(color: c.textPrimary),
    ),
  );
}