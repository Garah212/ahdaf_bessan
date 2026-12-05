import 'package:ahdafi/core/constants/app_constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/in_memory_goals_repository.dart';
import 'helpers/test_app.dart';

TextDirection _direction(WidgetTester tester) {
  final context = tester.element(find.byType(NavigationBar));
  return Directionality.of(context);
}

Future<void> _openGoalsTab(WidgetTester tester) async {
  await tester.tap(find.text('Goals'));
  await tester.pumpAndSettle();
}

Future<void> _openFirstGoalMenu(WidgetTester tester) async {
  await tester.tap(find.byIcon(Icons.more_vert).first);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('starts in Arabic with RTL layout by default', (tester) async {
    await pumpApp(tester, prefs: const {});

    expect(find.text('الرئيسية'), findsOneWidget);
    expect(_direction(tester), TextDirection.rtl);
  });

  testWidgets('restores saved English language with LTR layout',
      (tester) async {
    await pumpApp(tester);

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Goals'), findsOneWidget);
    expect(find.text('Achievements'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
    expect(_direction(tester), TextDirection.ltr);
  });

  testWidgets('language and theme can be switched and are persisted',
      (tester) async {
    final prefs = await pumpApp(tester);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(prefs.getString(AppConstants.themeModeKey), 'dark');

    await tester.tap(find.text('العربية'));
    await tester.pumpAndSettle();
    expect(prefs.getString(AppConstants.localeKey), 'ar');
    expect(find.text('الرئيسية'), findsOneWidget);
    expect(_direction(tester), TextDirection.rtl);
  });

  testWidgets('dashboard shows sections and statistics from stored goals',
      (tester) async {
    useTallScreen(tester);
    await pumpApp(tester);

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Total Goals'), findsOneWidget);
    expect(find.text('Completed Goals'), findsOneWidget);
    expect(find.text('Overdue Goals'), findsOneWidget);
    expect(find.text('Overall Progress'), findsOneWidget);
    expect(find.text('Add Goal'), findsOneWidget);
    // 5 stored goals, 2 completed => "2 of 5".
    expect(find.text('2 of 5 goals completed'), findsOneWidget);
  });

  testWidgets('empty database shows a friendly empty state', (tester) async {
    useTallScreen(tester);
    await pumpApp(tester, goals: InMemoryGoalsRepository());

    expect(find.text('No active goals yet. Tap Add Goal to create one.'),
        findsOneWidget);

    await _openGoalsTab(tester);
    expect(find.text('No goals yet'), findsOneWidget);
  });

  testWidgets('goals search shows an empty state that can be cleared',
      (tester) async {
    useTallScreen(tester);
    await pumpApp(tester);

    await _openGoalsTab(tester);
    expect(find.text('My Goals'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'zzzz');
    await tester.pumpAndSettle();
    expect(find.text('No goals found'), findsOneWidget);

    await tester.tap(find.text('Clear filters'));
    await tester.pumpAndSettle();
    expect(find.text('No goals found'), findsNothing);
    expect(find.text('zzzz'), findsNothing);
    expect(find.text('Pay off the credit card'), findsOneWidget);
  });

  testWidgets('achievements lists completed goals', (tester) async {
    useTallScreen(tester);
    await pumpApp(tester);

    await tester.tap(find.text('Achievements'));
    await tester.pumpAndSettle();

    expect(find.text('2 goals completed'), findsOneWidget);
    expect(find.text('Pay off the credit card'), findsOneWidget);
  });

  testWidgets('add goal form validates required fields', (tester) async {
    useTallScreen(tester);
    await pumpApp(tester);

    await tester.tap(find.text('Add Goal'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Save'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Please enter a title'), findsOneWidget);
    expect(find.text('Please choose a deadline'), findsOneWidget);
  });

  testWidgets('a new goal is saved and listed', (tester) async {
    useTallScreen(tester);
    final repository = InMemoryGoalsRepository(seedGoalInputs());
    await pumpApp(tester, goals: repository);

    await tester.tap(find.text('Add Goal'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).first, 'Learn to cook');
    await tester.tap(find.text('Select date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Save'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Goal saved'), findsOneWidget);
    expect((await repository.getAll()).length, 6);

    // Let the snack bars (saved + skipped reminders) disappear.
    await tester.pump(const Duration(seconds: 6));
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();

    await _openGoalsTab(tester);
    expect(find.text('Learn to cook'), findsOneWidget);
  });

  testWidgets('editing a goal updates it', (tester) async {
    useTallScreen(tester);
    await pumpApp(tester);

    await _openGoalsTab(tester);
    await _openFirstGoalMenu(tester);
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).first, 'Debt paid');
    await tester.ensureVisible(find.text('Save'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Goal saved'), findsOneWidget);
    expect(find.text('Debt paid'), findsOneWidget);
    expect(find.text('Pay off the credit card'), findsNothing);
  });

  testWidgets('deleting a goal asks for confirmation first', (tester) async {
    useTallScreen(tester);
    final repository = InMemoryGoalsRepository(seedGoalInputs());
    await pumpApp(tester, goals: repository);

    await _openGoalsTab(tester);

    // Cancel keeps the goal.
    await _openFirstGoalMenu(tester);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Delete this goal?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Pay off the credit card'), findsOneWidget);
    expect((await repository.getAll()).length, 5);

    // Confirm removes it.
    await _openFirstGoalMenu(tester);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Goal deleted'), findsOneWidget);
    expect(find.text('Pay off the credit card'), findsNothing);
    expect((await repository.getAll()).length, 4);
  });
}
