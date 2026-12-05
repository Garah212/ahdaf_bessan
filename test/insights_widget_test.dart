import 'package:ahdafi/features/dashboard/presentation/widgets/stat_card.dart';
import 'package:ahdafi/features/goals/domain/goal.dart';
import 'package:ahdafi/features/tasks/domain/task.dart';
import 'package:ahdafi/features/tasks/domain/tasks_repository.dart';
import 'package:ahdafi/features/tasks/presentation/widgets/task_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/in_memory_activity_repository.dart';
import 'helpers/in_memory_goals_repository.dart';
import 'helpers/in_memory_tasks_repository.dart';
import 'helpers/test_app.dart';

Future<void> _openInsights(WidgetTester tester, {String label = 'Insights'}) async {
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}

/// The number shown on the stat card with this label.
String _stat(WidgetTester tester, String label) {
  final card = find.widgetWithText(StatCard, label);
  expect(card, findsOneWidget, reason: 'stat card "$label"');
  final texts = find.descendant(of: card, matching: find.byType(Text));
  return tester.widget<Text>(texts.first).data!;
}

void main() {
  testWidgets('the Insights tab shows statistics from the stored data',
      (tester) async {
    useTallScreen(tester);
    await pumpApp(tester);

    await _openInsights(tester);

    // Seed goals: 5 total, 2 completed, 3 active, 1 overdue.
    expect(_stat(tester, 'Total Goals'), '5');
    expect(_stat(tester, 'Completed Goals'), '2');
    expect(_stat(tester, 'Active goals'), '3');
    expect(_stat(tester, 'Overdue Goals'), '1');
    // Seed tasks: 3 total, 1 completed, 2 pending.
    expect(_stat(tester, 'Total tasks'), '3');
    expect(_stat(tester, 'Completed tasks'), '1');
    expect(_stat(tester, 'Pending tasks'), '2');
    expect(_stat(tester, 'Completion rate'), '33%');
  });

  testWidgets('cancelled goals are not active and not overdue',
      (tester) async {
    useTallScreen(tester);
    final now = DateTime.now();
    final goals = InMemoryGoalsRepository([
      GoalInput(
        title: 'Dropped',
        category: GoalCategory.other,
        priority: GoalPriority.low,
        startDate: DateTime(now.year, now.month, now.day - 30),
        deadline: DateTime(now.year, now.month, now.day - 5),
        status: GoalStatus.cancelled,
      ),
    ]);
    await pumpApp(tester, goals: goals, tasks: InMemoryTasksRepository(goals));

    await _openInsights(tester);

    expect(_stat(tester, 'Total Goals'), '1');
    expect(_stat(tester, 'Active goals'), '0');
    expect(_stat(tester, 'Overdue Goals'), '0');
  });

  testWidgets('an empty app shows a friendly empty state', (tester) async {
    useTallScreen(tester);
    final goals = InMemoryGoalsRepository();
    await pumpApp(tester, goals: goals, tasks: InMemoryTasksRepository(goals));

    await _openInsights(tester);

    expect(find.text('Nothing to analyze yet'), findsOneWidget);
  });

  testWidgets('the period can be switched and is clearly labelled',
      (tester) async {
    useTallScreen(tester);
    await pumpApp(tester);
    await _openInsights(tester);

    // Weekly is the default.
    expect(find.text('Last 8 weeks'), findsOneWidget);

    await tester.tap(find.text('Daily'));
    await tester.pumpAndSettle();
    expect(find.text('Last 7 days'), findsOneWidget);

    await tester.tap(find.text('Monthly'));
    await tester.pumpAndSettle();
    expect(find.text('Last 6 months'), findsOneWidget);
  });

  testWidgets('completed tasks with a recorded date appear in the chart',
      (tester) async {
    useTallScreen(tester);
    await pumpApp(tester);
    await _openInsights(tester);

    // The seed task "Buy running shoes" was completed (and dated) at start-up.
    expect(find.text('1 task completed'), findsOneWidget);
    // Nothing is placed on the chart for tasks without a completion date.
    expect(find.textContaining('no recorded completion date'), findsNothing);
  });

  testWidgets('tasks completed before dates were tracked are explained',
      (tester) async {
    useTallScreen(tester);
    final goals = InMemoryGoalsRepository(seedGoalInputs());
    final inner = InMemoryTasksRepository(goals);
    await inner.create(
      3,
      const TaskInput(
        title: 'Old task',
        priority: TaskPriority.low,
        status: TaskStatus.completed,
      ),
    );
    // Like a row saved before completion dates were tracked: no date.
    await pumpApp(tester, goals: goals, tasks: _UndatedTasks(inner));

    await _openInsights(tester);

    expect(find.text('No tasks completed'), findsOneWidget);
    expect(find.textContaining('no recorded completion date'), findsOneWidget);
  });

  testWidgets('completing a task updates the insights and the history',
      (tester) async {
    useTallScreen(tester);
    final activity = InMemoryActivityRepository();
    await pumpApp(tester, activity: activity);

    // Complete "Run 5 km" from the goal details.
    await tester.tap(find.text('Goals'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Exercise three times a week'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Exercise three times a week'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.widgetWithText(TaskTile, 'Run 5 km'),
        matching: find.byType(Checkbox),
      ),
    );
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    await _openInsights(tester);

    expect(_stat(tester, 'Completed tasks'), '2');
    expect(_stat(tester, 'Pending tasks'), '1');
    expect(_stat(tester, 'Completion rate'), '67%');
    expect(find.text('2 tasks completed'), findsOneWidget);
    // The action was recorded in the history.
    expect(find.text('Task completed'), findsOneWidget);
    expect((await activity.getRecent()).length, 1);
  });

  testWidgets('the history starts empty and is not invented', (tester) async {
    useTallScreen(tester);
    await pumpApp(tester);
    await _openInsights(tester);

    await tester.ensureVisible(find.text('Recent activity'));
    await tester.pumpAndSettle();

    expect(find.text('Recent activity'), findsOneWidget);
    expect(
      find.text(
        'Changes you make to goals and tasks from now on will appear here.',
      ),
      findsOneWidget,
    );
    expect(find.text('View all'), findsNothing);
  });

  testWidgets('the full history lists events newest first', (tester) async {
    useTallScreen(tester);
    await pumpApp(tester);

    // Create a task, then complete it: two events.
    await tester.tap(find.text('Goals'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Read 12 books'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Read 12 books'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add Task'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Pick a book');
    await tester.ensureVisible(find.text('Save'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.widgetWithText(TaskTile, 'Pick a book'),
        matching: find.byType(Checkbox),
      ),
    );
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    await _openInsights(tester);
    await tester.ensureVisible(find.text('View all'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('View all'));
    await tester.pumpAndSettle();

    expect(find.text('Activity history'), findsOneWidget);
    final completed = tester.getTopLeft(find.text('Task completed')).dy;
    final created = tester.getTopLeft(find.text('Task created')).dy;
    expect(completed, lessThan(created)); // Newest event is on top.
  });

  testWidgets('the Insights screen works in Arabic with RTL layout',
      (tester) async {
    useTallScreen(tester);
    await pumpApp(tester, prefs: const {}); // Arabic by default.

    await _openInsights(tester, label: 'الإحصائيات');

    expect(find.text('نظرة على الأهداف'), findsOneWidget);
    expect(find.text('نظرة على المهام'), findsOneWidget);
    expect(find.text('نشاط إنجاز المهام'), findsOneWidget);
    expect(find.text('آخر 8 أسابيع'), findsOneWidget);
    final direction = Directionality.of(
      tester.element(find.text('نظرة على الأهداف')),
    );
    expect(direction, TextDirection.rtl);
  });

}

/// Returns every task without its completion date, like rows saved before
/// completion dates were tracked.
class _UndatedTasks implements TasksRepository {
  _UndatedTasks(this._inner);

  final TasksRepository _inner;

  Task _strip(Task task) => Task(
        id: task.id,
        goalId: task.goalId,
        title: task.title,
        description: task.description,
        priority: task.priority,
        status: task.status,
        dueDate: task.dueDate,
        createdAt: task.createdAt,
        updatedAt: task.updatedAt,
        reminder: task.reminder,
      );

  @override
  Future<List<Task>> getAll() async =>
      [for (final task in await _inner.getAll()) _strip(task)];

  @override
  Future<List<Task>> getByGoal(int goalId) async =>
      [for (final task in await _inner.getByGoal(goalId)) _strip(task)];

  @override
  Future<Task?> getById(int id) async {
    final task = await _inner.getById(id);
    return task == null ? null : _strip(task);
  }

  @override
  Future<Task> create(int goalId, TaskInput input) async =>
      _strip(await _inner.create(goalId, input));

  @override
  Future<Task> update(int id, TaskInput input) async =>
      _strip(await _inner.update(id, input));

  @override
  Future<Task> setStatus(int id, TaskStatus status) async =>
      _strip(await _inner.setStatus(id, status));

  @override
  Future<void> delete(int id) => _inner.delete(id);
}
