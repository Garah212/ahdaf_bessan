import 'package:ahdafi/features/tasks/presentation/widgets/task_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/test_app.dart';

Future<void> _openGoalDetails(WidgetTester tester, String title) async {
  await tester.tap(find.text('Goals'));
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.text(title));
  await tester.pumpAndSettle();
  await tester.tap(find.text(title));
  await tester.pumpAndSettle();
}

Finder _tile(String title) => find.widgetWithText(TaskTile, title);

void main() {
  testWidgets('goal cards show task based progress', (tester) async {
    useTallScreen(tester);
    await pumpApp(tester);

    await tester.tap(find.text('Goals'));
    await tester.pumpAndSettle();

    // Goal 3 has 1 completed task out of 3.
    expect(find.text('1 of 3 tasks completed'), findsOneWidget);
    expect(find.text('33%'), findsOneWidget);
    // The other goals have no tasks and show 0% safely.
    expect(find.text('No tasks yet'), findsWidgets);
    expect(find.text('0%'), findsWidgets);
  });

  testWidgets('goal details lists its tasks and progress', (tester) async {
    useTallScreen(tester);
    await pumpApp(tester);

    await _openGoalDetails(tester, 'Exercise three times a week');

    expect(find.text('Tasks'), findsOneWidget);
    expect(find.text('Buy running shoes'), findsOneWidget);
    expect(find.text('Run 5 km'), findsOneWidget);
    expect(find.text('Join a gym'), findsOneWidget);
    expect(find.text('1 of 3 tasks completed'), findsOneWidget);
  });

  testWidgets('a goal without tasks shows an empty state and 0%',
      (tester) async {
    useTallScreen(tester);
    await pumpApp(tester);

    await _openGoalDetails(tester, 'Read 12 books');

    expect(find.text('No tasks for this goal yet'), findsOneWidget);
    expect(find.text('No tasks yet'), findsOneWidget);
    expect(find.text('0%'), findsOneWidget);
  });

  testWidgets('a task can be added to a goal', (tester) async {
    useTallScreen(tester);
    await pumpApp(tester);

    await _openGoalDetails(tester, 'Read 12 books');
    await tester.tap(find.text('Add Task'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).first, 'Write chapter 1');
    await tester.ensureVisible(find.text('Save'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Task saved'), findsOneWidget);

    // Let the snack bar disappear.
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();

    expect(find.text('Write chapter 1'), findsOneWidget);
    expect(find.text('0 of 1 tasks completed'), findsOneWidget);
  });

  testWidgets('the task form validates the title', (tester) async {
    useTallScreen(tester);
    await pumpApp(tester);

    await _openGoalDetails(tester, 'Read 12 books');
    await tester.tap(find.text('Add Task'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Save'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Please enter a title'), findsOneWidget);
  });

  testWidgets('completing a task updates the progress immediately',
      (tester) async {
    useTallScreen(tester);
    await pumpApp(tester);

    await _openGoalDetails(tester, 'Exercise three times a week');
    expect(find.text('1 of 3 tasks completed'), findsOneWidget);

    await tester.tap(
      find.descendant(of: _tile('Run 5 km'), matching: find.byType(Checkbox)),
    );
    await tester.pumpAndSettle();

    expect(find.text('2 of 3 tasks completed'), findsOneWidget);
    expect(find.text('67%'), findsOneWidget);
  });

  testWidgets('a task can be deleted after confirming', (tester) async {
    useTallScreen(tester);
    await pumpApp(tester);

    await _openGoalDetails(tester, 'Exercise three times a week');

    Future<void> openMenuAndChooseDelete() async {
      await tester.tap(
        find.descendant(
          of: _tile('Join a gym'),
          matching: find.byIcon(Icons.more_vert),
        ),
      );
      await tester.pumpAndSettle();
      // The goal's own "Delete" button is below the menu in the tree.
      await tester.tap(find.text('Delete').last);
      await tester.pumpAndSettle();
    }

    // Cancel keeps the task.
    await openMenuAndChooseDelete();
    expect(find.text('Delete this task?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Join a gym'), findsOneWidget);

    // Confirm removes it and updates the progress.
    await openMenuAndChooseDelete();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Task deleted'), findsOneWidget);
    expect(find.text('Join a gym'), findsNothing);
    expect(find.text('1 of 2 tasks completed'), findsOneWidget);
  });
}
