import 'package:flutter/widgets.dart';

/// App-wide constants that are not tied to a specific feature.
abstract final class AppConstants {
  /// SharedPreferences keys.
  static const String localeKey = 'settings.locale';
  static const String themeModeKey = 'settings.theme_mode';

  /// Saved under [themeModeKey] when the Bisan theme is selected. The older
  /// values ('light', 'dark', 'system') are unchanged.
  static const String bisanThemeValue = 'bisan';

  /// Languages supported by the app (must match the ARB files).
  static const Locale arabic = Locale('ar');
  static const Locale english = Locale('en');
  static const List<Locale> supportedLocales = [arabic, english];

  /// Used when no language has been saved yet.
  static const Locale defaultLocale = arabic;

  /// Keep in sync with `version:` in pubspec.yaml (no extra package is used).
  static const String appVersion = '0.1.0';
}

/// Spacing scale.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;

  /// Horizontal padding shared by every screen.
  static const double screen = 20;
}

/// Corner radius scale.
abstract final class AppRadius {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 20;
  static const double xl = 28;
  static const double pill = 100;

  static const BorderRadius smAll = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius mdAll = BorderRadius.all(Radius.circular(md));
  static const BorderRadius lgAll = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius pillAll = BorderRadius.all(Radius.circular(pill));
}

/// Animation durations.
abstract final class AppMotion {
  static const Duration fast = Duration(milliseconds: 200);
  static const Duration medium = Duration(milliseconds: 300);
  static const Duration slow = Duration(milliseconds: 700);
}
