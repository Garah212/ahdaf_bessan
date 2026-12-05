import 'package:flutter/material.dart';

/// Typography overrides. Only weights and line heights are customised so
/// sizes keep scaling with the user's font settings and work for both
/// Arabic and Latin scripts.
abstract final class AppTypography {
  static const TextTheme textTheme = TextTheme(
    headlineLarge: TextStyle(fontWeight: FontWeight.w700, height: 1.25),
    headlineMedium: TextStyle(fontWeight: FontWeight.w700, height: 1.25),
    headlineSmall: TextStyle(fontWeight: FontWeight.w700, height: 1.3),
    titleLarge: TextStyle(fontWeight: FontWeight.w700, height: 1.3),
    titleMedium: TextStyle(fontWeight: FontWeight.w600, height: 1.35),
    titleSmall: TextStyle(fontWeight: FontWeight.w600, height: 1.35),
    bodyLarge: TextStyle(height: 1.5),
    bodyMedium: TextStyle(height: 1.5),
    bodySmall: TextStyle(height: 1.4),
    labelLarge: TextStyle(fontWeight: FontWeight.w600),
    labelMedium: TextStyle(fontWeight: FontWeight.w600),
  );
}
