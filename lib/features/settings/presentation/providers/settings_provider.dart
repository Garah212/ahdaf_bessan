import 'package:flutter/material.dart';

import '../../data/settings_repository.dart';

/// Holds the selected language and theme and persists changes.
class SettingsProvider extends ChangeNotifier {
  SettingsProvider(this._repository)
      : _locale = _repository.loadLocale(),
        _themeMode = _repository.loadThemeMode(),
        _bisan = _repository.loadBisan();

  final SettingsRepository _repository;

  Locale _locale;
  ThemeMode _themeMode;
  bool _bisan;

  Locale get locale => _locale;
  ThemeMode get themeMode => _themeMode;

  /// The Bisan theme is selected. [themeMode] is then [ThemeMode.light].
  bool get isBisan => _bisan;

  Future<void> setLocale(Locale locale) async {
    if (locale == _locale) return;
    _locale = locale;
    notifyListeners();
    await _repository.saveLocale(locale);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (mode == _themeMode && !_bisan) return;
    _themeMode = mode;
    _bisan = false;
    notifyListeners();
    await _repository.saveThemeMode(mode);
  }

  Future<void> setBisan() async {
    if (_bisan) return;
    _bisan = true;
    _themeMode = ThemeMode.light;
    notifyListeners();
    await _repository.saveBisan();
  }
}
