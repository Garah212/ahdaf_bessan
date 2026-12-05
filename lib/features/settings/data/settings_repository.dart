import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/app_constants.dart';

/// Reads and writes user preferences (language and theme).
class SettingsRepository {
  SettingsRepository(this._prefs);

  final SharedPreferences _prefs;

  Locale loadLocale() {
    final code = _prefs.getString(AppConstants.localeKey);
    for (final locale in AppConstants.supportedLocales) {
      if (locale.languageCode == code) return locale;
    }
    return AppConstants.defaultLocale;
  }

  Future<void> saveLocale(Locale locale) async {
    await _prefs.setString(AppConstants.localeKey, locale.languageCode);
  }

  ThemeMode loadThemeMode() {
    final name = _prefs.getString(AppConstants.themeModeKey);
    // Bisan is a light theme as far as Flutter's ThemeMode is concerned.
    if (name == AppConstants.bisanThemeValue) return ThemeMode.light;
    return ThemeMode.values.firstWhere(
      (mode) => mode.name == name,
      orElse: () => ThemeMode.system,
    );
  }

  Future<void> saveThemeMode(ThemeMode mode) async {
    await _prefs.setString(AppConstants.themeModeKey, mode.name);
  }

  bool loadBisan() =>
      _prefs.getString(AppConstants.themeModeKey) == AppConstants.bisanThemeValue;

  Future<void> saveBisan() async {
    await _prefs.setString(
      AppConstants.themeModeKey,
      AppConstants.bisanThemeValue,
    );
  }
}
