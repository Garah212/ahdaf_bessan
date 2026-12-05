import 'package:ahdafi/features/goals/domain/goal.dart';
import 'package:ahdafi/features/reminders/data/notification_settings_repository.dart';
import 'package:ahdafi/features/reminders/domain/notification_scheduler.dart';
import 'package:ahdafi/features/reminders/domain/reminder_settings.dart';
import 'package:ahdafi/features/tasks/domain/task.dart';
import 'package:ahdafi/features/tasks/presentation/widgets/task_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_notification_scheduler.dart';
import 'helpers/in_memory_goals_repository.dart';
import 'helpers/in_memory_tasks_repository.dart';
import 'helpers/test_app.dart';

DateTime _day(int offset) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day + offset);
}

GoalInput _goal(String title, {ReminderSettings reminder = ReminderSettings.off}) {
  return GoalInput(
    title: title,
    category: GoalCategory.career,
    priority: GoalPriority.medium,
    startDate: _day(-1),
    deadline: _day(10),
    status: GoalStatus.inProgress,
    reminder: reminder,
  );
}

Future<void> _openNotificationSettings(WidgetTester tester) async {
  await tester.tap(find.text('Settings'));
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.text('Notifications'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Notifications'));
  await tester.pumpAndSettle();
}

Future<void> _openGoalsTab(WidgetTester tester) async {
  await tester.tap(find.text('Goals'));
  await tester.pumpAndSettle();
}

Future<void> _openGoalDetails(WidgetTester tester, String title) async {
  await _openGoalsTab(tester);
  await tester.ensureVisible(find.text(title));
  await tester.pumpAndSettle();
  await tester.tap(find.text(title));
  await tester.pumpAndSettle();
}

Finder _switch(String title) => find.widgetWithText(SwitchListTile, title);

void main() {
  group('notification settings screen', () {
    testWidgets('shows the master, task, goal and time settings',
        (tester) async {
      useTallScreen(tester);
      await pumpApp(tester, scheduler: FakeNotificationScheduler());

      await _openNotificationSettings(tester);

      expect(_switch('Enable notifications'), findsOneWidget);
      expect(_switch('Task reminders'), findsOneWidget);
      expect(_switch('Goal reminders'), findsOneWidget);
      expect(find.text('Reminder time'), findsOneWidget);
      expect(find.text('9:00 AM'), findsOneWidget);
      expect(find.text('How reminders work'), findsOneWidget);
      expect(find.text('Notifications are allowed'), findsOneWidget);
    });

    testWidgets('settings are saved and restored after a restart',
        (tester) async {
      useTallScreen(tester);
      final prefs = await pumpApp(tester, scheduler: FakeNotificationScheduler());

      await _openNotificationSettings(tester);
      await tester.tap(_switch('Task reminders'));
      await tester.pumpAndSettle();
      expect(prefs.getBool(NotificationSettingsRepository.tasksKey), isFalse);

      // Restart the app with what was saved.
      final saved = <String, Object>{
        for (final key in prefs.getKeys()) key: prefs.get(key)!,
      };
      await pumpApp(tester, prefs: saved, scheduler: FakeNotificationScheduler());
      await _openNotificationSettings(tester);

      expect(tester.widget<SwitchListTile>(_switch('Task reminders')).value, isFalse);
      expect(tester.widget<SwitchListTile>(_switch('Goal reminders')).value, isTrue);
    });

    testWidgets('turning the master switch off disables the other switches',
        (tester) async {
      useTallScreen(tester);
      final prefs = await pumpApp(tester, scheduler: FakeNotificationScheduler());

      await _openNotificationSettings(tester);
      await tester.tap(_switch('Enable notifications'));
      await tester.pumpAndSettle();

      expect(prefs.getBool(NotificationSettingsRepository.masterKey), isFalse);
      expect(tester.widget<SwitchListTile>(_switch('Task reminders')).onChanged, isNull);
      expect(tester.widget<SwitchListTile>(_switch('Goal reminders')).onChanged, isNull);
    });

    testWidgets('explains a denied permission and lets the user allow it',
        (tester) async {
      useTallScreen(tester);
      final scheduler = FakeNotificationScheduler(
        permission: NotificationPermission.denied,
      );
      await pumpApp(tester, scheduler: scheduler);

      await _openNotificationSettings(tester);
      expect(find.text('Notifications are blocked'), findsOneWidget);
      expect(find.text('Allow notifications'), findsOneWidget);

      await tester.tap(find.text('Allow notifications'));
      await tester.pumpAndSettle();

      expect(scheduler.permissionRequests, 1);
      expect(find.text('Notifications are allowed'), findsOneWidget);
      expect(find.text('Allow notifications'), findsNothing);
    });

    testWidgets('an unsupported platform is explained without errors',
        (tester) async {
      useTallScreen(tester);
      await pumpApp(tester); // Default scheduler: unsupported.

      await _openNotificationSettings(tester);

      expect(
        find.text('Reminders are only available on Android for now.'),
        findsOneWidget,
      );
    });
  });

  group('reminder options in the forms', () {
    testWidgets('a task without a due date cannot have reminders',
        (tester) async {
      useTallScreen(tester);
      await pumpApp(tester, scheduler: FakeNotificationScheduler());

      await _openGoalDetails(tester, 'Read 12 books');
      await tester.tap(find.text('Add Task'));
      await tester.pumpAndSettle();

      expect(find.text('Remind me'), findsOneWidget);
      expect(find.text('Add a due date to turn on reminders'), findsOneWidget);
      expect(tester.widget<SwitchListTile>(_switch('Remind me')).onChanged, isNull);
      expect(find.text('1 day before'), findsNothing);
    });

    testWidgets('a goal form offers the reminder options', (tester) async {
      useTallScreen(tester);
      final goals = InMemoryGoalsRepository([_goal('Launch site')]);
      await pumpApp(
        tester,
        goals: goals,
        tasks: InMemoryTasksRepository(goals),
        scheduler: FakeNotificationScheduler(),
      );

      await _openGoalsTab(tester);
      await tester.tap(find.byIcon(Icons.more_vert).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Edit'));
      await tester.pumpAndSettle();

      // The goal has a deadline and reminders are off: turn them on.
      await tester.ensureVisible(_switch('Remind me'));
      await tester.pumpAndSettle();
      await tester.tap(_switch('Remind me'));
      await tester.pumpAndSettle();

      expect(find.text('1 day before'), findsOneWidget);
      expect(find.text('On the deadline'), findsOneWidget);
      expect(find.text('Reminder time'), findsOneWidget);
      expect(find.text('9:00 AM (default)'), findsOneWidget);
    });

    testWidgets('turning reminders on asks for the notification permission',
        (tester) async {
      useTallScreen(tester);
      final goals = InMemoryGoalsRepository([_goal('Launch site')]);
      final scheduler = FakeNotificationScheduler(
        permission: NotificationPermission.denied,
      );
      await pumpApp(
        tester,
        goals: goals,
        tasks: InMemoryTasksRepository(goals),
        scheduler: scheduler,
      );

      await _openGoalsTab(tester);
      await tester.tap(find.byIcon(Icons.more_vert).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Edit'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(_switch('Remind me'));
      await tester.pumpAndSettle();

      expect(scheduler.permissionRequests, 0);
      await tester.tap(_switch('Remind me'));
      await tester.pumpAndSettle();

      expect(scheduler.permissionRequests, 1);
    });
  });

  group('scheduling follows the data', () {
    testWidgets('reminders are scheduled at start-up and follow task changes',
        (tester) async {
      useTallScreen(tester);
      final goals = InMemoryGoalsRepository([_goal('Launch site')]);
      final tasks = InMemoryTasksRepository(
        goals,
        seed: [
          (
            1,
            TaskInput(
              title: 'Plan route',
              priority: TaskPriority.medium,
              status: TaskStatus.notStarted,
              dueDate: _day(5),
              reminder: ReminderSettings.standard,
            ),
          ),
        ],
      );
      final scheduler = FakeNotificationScheduler();

      await pumpApp(tester, goals: goals, tasks: tasks, scheduler: scheduler);

      // Reconciled when the app started.
      expect(scheduler.scheduled.length, 2);
      expect(
        scheduler.scheduled.values.every(
          (r) => r.when.hour == 9 && r.when.minute == 0,
        ),
        isTrue,
      );

      await _openGoalDetails(tester, 'Launch site');
      final checkbox = find.descendant(
        of: find.widgetWithText(TaskTile, 'Plan route'),
        matching: find.byType(Checkbox),
      );

      // Completing the task cancels its reminders.
      await tester.tap(checkbox);
      await tester.pumpAndSettle();
      expect(scheduler.scheduled, isEmpty);

      // Re-opening it schedules them again.
      await tester.tap(checkbox);
      await tester.pumpAndSettle();
      expect(scheduler.scheduled.length, 2);

      // Deleting it cancels them.
      await tester.tap(
        find.descendant(
          of: find.widgetWithText(TaskTile, 'Plan route'),
          matching: find.byIcon(Icons.more_vert),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete').last);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
      await tester.pumpAndSettle();
      expect(scheduler.scheduled, isEmpty);
    });

    testWidgets('completing a goal removes its reminders', (tester) async {
      useTallScreen(tester);
      final goals = InMemoryGoalsRepository([
        _goal('Launch site', reminder: ReminderSettings.standard),
      ]);
      final scheduler = FakeNotificationScheduler();
      await pumpApp(
        tester,
        goals: goals,
        tasks: InMemoryTasksRepository(goals),
        scheduler: scheduler,
      );
      expect(scheduler.scheduled.length, 2);

      await _openGoalsTab(tester);
      await tester.tap(find.byIcon(Icons.more_vert).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Edit'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Completed'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Completed'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Save'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(scheduler.scheduled, isEmpty);
    });

    testWidgets('deleting a goal removes its reminders', (tester) async {
      useTallScreen(tester);
      final goals = InMemoryGoalsRepository([
        _goal('Launch site', reminder: ReminderSettings.standard),
      ]);
      final scheduler = FakeNotificationScheduler();
      await pumpApp(
        tester,
        goals: goals,
        tasks: InMemoryTasksRepository(goals),
        scheduler: scheduler,
      );
      expect(scheduler.scheduled.length, 2);

      await _openGoalsTab(tester);
      await tester.tap(find.byIcon(Icons.more_vert).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
      await tester.pumpAndSettle();

      expect(scheduler.scheduled, isEmpty);
    });

    testWidgets('nothing is scheduled when notifications are denied',
        (tester) async {
      useTallScreen(tester);
      final goals = InMemoryGoalsRepository([
        _goal('Launch site', reminder: ReminderSettings.standard),
      ]);
      final scheduler = FakeNotificationScheduler(
        permission: NotificationPermission.denied,
      );
      await pumpApp(
        tester,
        goals: goals,
        tasks: InMemoryTasksRepository(goals),
        scheduler: scheduler,
      );

      expect(scheduler.scheduled, isEmpty);
      expect(scheduler.scheduleCalls, 0);
    });

    testWidgets('the default reminder time can be changed in settings',
        (tester) async {
      useTallScreen(tester);
      final goals = InMemoryGoalsRepository([
        _goal('Launch site', reminder: ReminderSettings.standard),
      ]);
      final scheduler = FakeNotificationScheduler();
      final prefs = await pumpApp(
        tester,
        goals: goals,
        tasks: InMemoryTasksRepository(goals),
        scheduler: scheduler,
      );

      // Save a new default time (as the time picker would) and restart.
      await prefs.setInt(NotificationSettingsRepository.minutesKey, 18 * 60 + 30);
      final saved = <String, Object>{
        for (final key in prefs.getKeys()) key: prefs.get(key)!,
      };
      final restarted = FakeNotificationScheduler();
      await pumpApp(
        tester,
        prefs: saved,
        goals: goals,
        tasks: InMemoryTasksRepository(goals),
        scheduler: restarted,
      );

      expect(restarted.scheduled.length, 2);
      expect(
        restarted.scheduled.values.every(
          (r) => r.when.hour == 18 && r.when.minute == 30,
        ),
        isTrue,
      );
    });
  });
}
