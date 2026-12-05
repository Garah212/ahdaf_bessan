import 'package:ahdafi/core/constants/app_constants.dart';
import 'package:ahdafi/core/theme/app_colors.dart';
import 'package:ahdafi/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/test_app.dart';

const _bisanLabel = 'Bisan Theme 🌸';

MaterialApp _app(WidgetTester tester) =>
    tester.widget<MaterialApp>(find.byType(MaterialApp));

Future<void> _openSettings(WidgetTester tester) async {
  await tester.tap(find.text('Settings'));
  await tester.pumpAndSettle();
}

/// Whether the settings tile with this title shows the selected check mark.
bool _isSelected(WidgetTester tester, String title) {
  final tile = find.widgetWithText(ListTile, title);
  expect(tile, findsOneWidget, reason: title);
  return find
      .descendant(of: tile, matching: find.byIcon(Icons.check_circle))
      .evaluate()
      .isNotEmpty;
}

void main() {
  testWidgets('Settings offers Bisan next to Light, Dark and System',
      (tester) async {
    useTallScreen(tester);
    await pumpApp(tester);
    await _openSettings(tester);

    expect(find.text('Light'), findsOneWidget);
    expect(find.text('Dark'), findsOneWidget);
    expect(find.text('System default'), findsOneWidget);
    expect(find.text(_bisanLabel), findsOneWidget);
    expect(find.byIcon(Icons.local_florist_outlined), findsOneWidget);
  });

  testWidgets('selecting Bisan applies it immediately and saves it',
      (tester) async {
    useTallScreen(tester);
    final prefs = await pumpApp(tester);
    expect(
      _app(tester).theme!.colorScheme.primary,
      AppTheme.light.colorScheme.primary,
    );

    await _openSettings(tester);
    await tester.tap(find.text(_bisanLabel));
    await tester.pumpAndSettle();

    expect(_app(tester).theme!.colorScheme.primary, AppColors.bisanPink);
    expect(prefs.getString(AppConstants.themeModeKey), 'bisan');

    // The whole app uses the Bisan colours.
    final context = tester.element(find.byType(NavigationBar));
    expect(Theme.of(context).scaffoldBackgroundColor, AppColors.bisanBackground);
    expect(Theme.of(context).extension<AppPalette>(), same(AppPalette.bisan));
  });

  testWidgets('only the Bisan tile shows as selected', (tester) async {
    useTallScreen(tester);
    await pumpApp(tester);
    await _openSettings(tester);

    await tester.tap(find.text(_bisanLabel));
    await tester.pumpAndSettle();

    expect(_isSelected(tester, _bisanLabel), isTrue);
    expect(_isSelected(tester, 'Light'), isFalse);
    expect(_isSelected(tester, 'Dark'), isFalse);
    expect(_isSelected(tester, 'System default'), isFalse);
  });

  testWidgets('Bisan is still selected after a restart', (tester) async {
    useTallScreen(tester);
    final prefs = await pumpApp(tester);
    await _openSettings(tester);
    await tester.tap(find.text(_bisanLabel));
    await tester.pumpAndSettle();

    final saved = <String, Object>{
      for (final key in prefs.getKeys()) key: prefs.get(key)!,
    };
    await pumpApp(tester, prefs: saved);

    expect(_app(tester).theme!.colorScheme.primary, AppColors.bisanPink);
    await _openSettings(tester);
    expect(_isSelected(tester, _bisanLabel), isTrue);
    expect(_isSelected(tester, 'Light'), isFalse);
  });

  testWidgets('choosing Light after Bisan switches back and saves Light',
      (tester) async {
    useTallScreen(tester);
    final prefs = await pumpApp(tester);
    await _openSettings(tester);
    await tester.tap(find.text(_bisanLabel));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Light'));
    await tester.pumpAndSettle();

    expect(
      _app(tester).theme!.colorScheme.primary,
      AppTheme.light.colorScheme.primary,
    );
    expect(prefs.getString(AppConstants.themeModeKey), 'light');
    expect(_isSelected(tester, 'Light'), isTrue);
    expect(_isSelected(tester, _bisanLabel), isFalse);
  });

  testWidgets('switching the language keeps the Bisan theme',
      (tester) async {
    useTallScreen(tester);
    final prefs = await pumpApp(tester);
    await _openSettings(tester);
    await tester.tap(find.text(_bisanLabel));
    await tester.pumpAndSettle();

    await tester.tap(find.text('العربية'));
    await tester.pumpAndSettle();

    expect(prefs.getString(AppConstants.themeModeKey), 'bisan');
    expect(_app(tester).theme!.colorScheme.primary, AppColors.bisanPink);
    // The Arabic label is shown, and it is still selected.
    expect(find.text('ثيم بيسان 🌸'), findsOneWidget);
    expect(_isSelected(tester, 'ثيم بيسان 🌸'), isTrue);
  });

  testWidgets('earlier saved theme values still work', (tester) async {
    useTallScreen(tester);
    for (final (saved, mode) in [
      ('light', ThemeMode.light),
      ('dark', ThemeMode.dark),
      ('system', ThemeMode.system),
    ]) {
      await pumpApp(
        tester,
        prefs: {
          AppConstants.localeKey: 'en',
          AppConstants.themeModeKey: saved,
        },
      );

      expect(_app(tester).themeMode, mode, reason: saved);
      expect(
        _app(tester).theme!.colorScheme.primary,
        isNot(AppColors.bisanPink),
        reason: saved,
      );

      await _openSettings(tester);
      expect(_isSelected(tester, _bisanLabel), isFalse, reason: saved);
    }
  });
}
