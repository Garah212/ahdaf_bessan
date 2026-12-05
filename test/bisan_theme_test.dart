import 'dart:math' as math;

import 'package:ahdafi/core/constants/app_constants.dart';
import 'package:ahdafi/core/theme/app_colors.dart';
import 'package:ahdafi/core/theme/app_theme.dart';
import 'package:ahdafi/features/settings/data/settings_repository.dart';
import 'package:ahdafi/features/settings/presentation/providers/settings_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

double _contrast(Color a, Color b) {
  final first = a.computeLuminance();
  final second = b.computeLuminance();
  return (math.max(first, second) + 0.05) / (math.min(first, second) + 0.05);
}

Future<(SharedPreferences, SettingsRepository)> _setup([
  Map<String, Object> values = const {},
]) async {
  SharedPreferences.setMockInitialValues(values);
  final prefs = await SharedPreferences.getInstance();
  return (prefs, SettingsRepository(prefs));
}

void main() {
  group('Bisan theme data', () {
    final bisan = AppTheme.bisan;
    final scheme = bisan.colorScheme;

    test('uses the Bisan palette on the shared light layout', () {
      expect(bisan.useMaterial3, isTrue);
      expect(scheme.brightness, Brightness.light);
      expect(scheme.primary, AppColors.bisanPink);
      expect(scheme.primaryContainer, AppColors.bisanRose);
      expect(scheme.secondary, AppColors.bisanLavender);
      expect(scheme.tertiary, AppColors.bisanPeach);
      expect(scheme.tertiaryContainer, AppColors.bisanButter);
      expect(scheme.onSurface, AppColors.bisanText);
      expect(bisan.scaffoldBackgroundColor, AppColors.bisanBackground);
      expect(scheme.surfaceContainerLowest, AppColors.bisanCard);
    });

    test('styles cards and navigation from the Bisan scheme', () {
      expect(bisan.cardTheme.color, AppColors.bisanCard);
      expect(bisan.navigationBarTheme.indicatorColor, AppColors.bisanRose);
      expect(bisan.extension<AppPalette>(), same(AppPalette.bisan));
    });

    test('text and controls have comfortable contrast', () {
      expect(_contrast(scheme.onSurface, scheme.surface), greaterThan(7));
      expect(_contrast(scheme.onSurface, scheme.surfaceContainerLowest), greaterThan(7));
      expect(_contrast(scheme.onSurfaceVariant, scheme.surface), greaterThan(4.5));
      expect(_contrast(scheme.onSurfaceVariant, scheme.surfaceContainerHighest), greaterThan(4.5));
      expect(_contrast(scheme.onPrimaryContainer, scheme.primaryContainer), greaterThan(4.5));
      expect(_contrast(scheme.onSecondary, scheme.secondary), greaterThan(4.5));
      expect(_contrast(scheme.onTertiary, scheme.tertiary), greaterThan(4.5));
      // White text on the pink primary buttons meets the 4.5:1 target.
      expect(_contrast(scheme.onPrimary, scheme.primary), greaterThan(4.5));
      expect(_contrast(scheme.primary, scheme.surfaceContainerLowest), greaterThan(3));
    });

    test('status colours are readable on the pink background', () {
      for (final color in [
        AppPalette.bisan.success,
        AppPalette.bisan.warning,
        AppPalette.bisan.danger,
        AppPalette.bisan.info,
      ]) {
        expect(_contrast(color, scheme.surface), greaterThan(3.5));
      }
    });

    test('Light and Dark themes are unchanged', () {
      final light = AppTheme.light;
      expect(light.colorScheme.brightness, Brightness.light);
      expect(light.colorScheme.primary, isNot(AppColors.bisanPink));
      expect(light.extension<AppPalette>(), same(AppPalette.light));

      final dark = AppTheme.dark;
      expect(dark.colorScheme.brightness, Brightness.dark);
      expect(dark.extension<AppPalette>(), same(AppPalette.dark));
    });
  });

  group('saved preference', () {
    test('the existing values still load as before', () async {
      for (final (saved, mode) in [
        ('light', ThemeMode.light),
        ('dark', ThemeMode.dark),
        ('system', ThemeMode.system),
      ]) {
        final (_, repository) = await _setup({AppConstants.themeModeKey: saved});
        expect(repository.loadThemeMode(), mode, reason: saved);
        expect(repository.loadBisan(), isFalse, reason: saved);
      }
    });

    test('nothing saved or an unknown value means system', () async {
      final (_, empty) = await _setup();
      expect(empty.loadThemeMode(), ThemeMode.system);
      expect(empty.loadBisan(), isFalse);

      final (_, unknown) = await _setup({AppConstants.themeModeKey: 'purple'});
      expect(unknown.loadThemeMode(), ThemeMode.system);
      expect(unknown.loadBisan(), isFalse);
    });

    test('Bisan is stored under the same key and loads as a light theme',
        () async {
      final (prefs, repository) = await _setup();

      await repository.saveBisan();

      expect(prefs.getString(AppConstants.themeModeKey), 'bisan');
      expect(repository.loadBisan(), isTrue);
      expect(repository.loadThemeMode(), ThemeMode.light);
    });
  });

  group('settings provider', () {
    test('starts without Bisan', () async {
      final (_, repository) = await _setup();
      final provider = SettingsProvider(repository);

      expect(provider.isBisan, isFalse);
      expect(provider.themeMode, ThemeMode.system);
    });

    test('selecting Bisan applies and saves it', () async {
      final (prefs, repository) = await _setup();
      final provider = SettingsProvider(repository);
      var notifications = 0;
      provider.addListener(() => notifications++);

      await provider.setBisan();

      expect(provider.isBisan, isTrue);
      expect(provider.themeMode, ThemeMode.light);
      expect(prefs.getString(AppConstants.themeModeKey), 'bisan');
      expect(notifications, 1);

      await provider.setBisan(); // Selecting it again changes nothing.
      expect(notifications, 1);
    });

    test('Bisan is restored after a restart', () async {
      final (prefs, repository) = await _setup();
      await SettingsProvider(repository).setBisan();

      final restarted = SettingsProvider(SettingsRepository(prefs));

      expect(restarted.isBisan, isTrue);
      expect(restarted.themeMode, ThemeMode.light);
    });

    test('choosing Light, Dark or System leaves Bisan', () async {
      for (final mode in ThemeMode.values) {
        final (prefs, repository) = await _setup();
        final provider = SettingsProvider(repository);
        await provider.setBisan();

        await provider.setThemeMode(mode);

        expect(provider.isBisan, isFalse, reason: mode.name);
        expect(provider.themeMode, mode);
        expect(prefs.getString(AppConstants.themeModeKey), mode.name);
      }
    });

    test('the existing options behave as before', () async {
      final (prefs, repository) = await _setup();
      final provider = SettingsProvider(repository);

      await provider.setThemeMode(ThemeMode.dark);
      expect(provider.isBisan, isFalse);
      expect(prefs.getString(AppConstants.themeModeKey), 'dark');

      final restarted = SettingsProvider(SettingsRepository(prefs));
      expect(restarted.themeMode, ThemeMode.dark);
      expect(restarted.isBisan, isFalse);
    });

    test('changing the language does not change the theme', () async {
      final (prefs, repository) = await _setup();
      final provider = SettingsProvider(repository);
      await provider.setBisan();

      await provider.setLocale(AppConstants.english);
      await provider.setLocale(AppConstants.arabic);

      expect(provider.isBisan, isTrue);
      expect(prefs.getString(AppConstants.themeModeKey), 'bisan');
    });
  });
}
