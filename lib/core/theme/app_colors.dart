import 'package:flutter/material.dart';

/// Brand colours. Material 3 derives the main palette from [seed].
abstract final class AppColors {
  static const Color seed = Color(0xFF00695C);

  // Bisan theme palette.
  static const Color bisanRose = Color(0xFFF7A8C4);
  static const Color bisanPink = Color(0xFFC83E7D);
  static const Color bisanLavender = Color(0xFFB99AEF);
  static const Color bisanPeach = Color(0xFFFFC6A5);
  static const Color bisanButter = Color(0xFFFFE59A);
  static const Color bisanBackground = Color(0xFFFFF5F9);
  static const Color bisanCard = Color(0xFFFFFFFF);
  static const Color bisanText = Color(0xFF493342);

  /// Light, pink-based colour scheme of the Bisan theme. Cards, menus and
  /// dialogs are white; the page is soft pink; primary actions are pink.
  static const ColorScheme bisanScheme = ColorScheme(
    brightness: Brightness.light,
    primary: bisanPink,
    onPrimary: Colors.white,
    primaryContainer: bisanRose,
    onPrimaryContainer: bisanText,
    secondary: bisanLavender,
    onSecondary: bisanText,
    secondaryContainer: Color(0xFFFADCEB),
    onSecondaryContainer: bisanText,
    tertiary: bisanPeach,
    onTertiary: bisanText,
    tertiaryContainer: bisanButter,
    onTertiaryContainer: bisanText,
    error: Color(0xFFB3261E),
    onError: Colors.white,
    surface: bisanBackground,
    onSurface: bisanText,
    onSurfaceVariant: Color(0xFF6E5A68),
    outline: Color(0xFFC9A3B8),
    outlineVariant: Color(0xFFF1D3E1),
    shadow: Colors.black,
    scrim: Colors.black,
    inverseSurface: bisanText,
    onInverseSurface: bisanBackground,
    inversePrimary: bisanRose,
    surfaceTint: bisanPink,
    surfaceContainerLowest: bisanCard,
    surfaceContainerLow: Color(0xFFFFF0F6),
    surfaceContainer: bisanCard,
    surfaceContainerHigh: bisanCard,
    surfaceContainerHighest: Color(0xFFF8DCE8),
  );
}

/// Semantic colours that Material's ColorScheme does not provide.
/// Read them with `context.palette`.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.success,
    required this.warning,
    required this.danger,
    required this.info,
  });

  static const AppPalette light = AppPalette(
    success: Color(0xFF2E7D32),
    warning: Color(0xFFB26A00),
    danger: Color(0xFFC62828),
    info: Color(0xFF1565C0),
  );

  /// Readable on the soft pink background; "info" is a deep lavender.
  static const AppPalette bisan = AppPalette(
    success: Color(0xFF2E7D32),
    warning: Color(0xFFB26A00),
    danger: Color(0xFFC62828),
    info: Color(0xFF6B4EC0),
  );

  static const AppPalette dark = AppPalette(
    success: Color(0xFF81C784),
    warning: Color(0xFFFFB74D),
    danger: Color(0xFFE57373),
    info: Color(0xFF90CAF9),
  );

  final Color success;
  final Color warning;
  final Color danger;
  final Color info;

  @override
  AppPalette copyWith({
    Color? success,
    Color? warning,
    Color? danger,
    Color? info,
  }) {
    return AppPalette(
      success: success ?? this.success,
      warning: warning ?? this.warning,
      danger: danger ?? this.danger,
      info: info ?? this.info,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      info: Color.lerp(info, other.info, t)!,
    );
  }
}
