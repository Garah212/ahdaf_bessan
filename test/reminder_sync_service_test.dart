import 'dart:ui' show Locale;

import 'package:ahdafi/features/goals/domain/goal.dart';
import 'package:ahdafi/features/reminders/application/reminder_sync_service.dart';
import 'package:ahdafi/features/reminders/domain/notification_scheduler.dart';
import 'package:ahdafi/features/reminders/domain/notification_settings.dart';
import 'package:ahdafi/features/reminders/domain/reminder_planner.dart';
import 'package:ahdafi/features/reminders/domain/reminder_settings.dart';
import 'package:ahdafi/features/tasks/domain/task.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_notification_scheduler.dart';

final _now = DateTime(2026, 6, 10, 8);

Goal _goal(
  int id, {
  GoalStatus status = GoalStatus.inProgress,
  DateTime? deadline,
  ReminderSettings reminder = ReminderSettings.off,
}) {
  return Goal(
    id: id,
    title: 'Goal $id',
    description: '',
    category: GoalCategory.other,
    priority: GoalPriority.medium,
    startDate: DateTime(2026, 6, 1),
    deadline: deadline ?? DateTime(2026, 7, 1),
    status: status,
    createdAt: _now,
    updatedAt: _now,
    reminder: reminder,
  );
}

Task _task(
  int id, {
  int goalId = 1,
  TaskStatus status = TaskStatus.notStarted,
  DateTime? dueDate,
  ReminderSettings reminder = ReminderSettings.standard,
}) {
  return Task(
    id: id,
    goalId: goalId,
    title: 'Task $id',
    description: '',
    priority: TaskPriority.medium,
    status: status,
    dueDate: dueDate,
    createdAt: _now,
    updatedAt: _now,
    reminder: reminder,
  );
}

ReminderSnapshot _snapshot({
  List<Goal>? goals,
  List<Task> tasks = const [],
  NotificationSettings settings = const NotificationSettings(),
  Locale locale = const Locale('en'),
}) {
  return ReminderSnapshot(
    goals: goals ?? [_goal(1)],
    tasks: tasks,
    settings: settings,
    locale: locale,
  );
}

void main() {
  late FakeNotificationScheduler scheduler;
  late ReminderSyncService service;

  setUp(() {
    scheduler = FakeNotificationScheduler();
    service = ReminderSyncService(scheduler, now: () => _now);
  });

  group('task reminders', () {
    test('a task with a due date gets two reminders at 9:00', () async {
      await service.sync(_snapshot(tasks: [_task(1, dueDate: DateTime(2026, 6, 12))]));

      expect(scheduler.scheduled.keys.toSet(), {
        NotificationIds.task(1, ReminderSlot.dayBefore),
        NotificationIds.task(1, ReminderSlot.onDate),
      });
      expect(
        scheduler.scheduled[NotificationIds.task(1, ReminderSlot.dayBefore)]!.when,
        DateTime(2026, 6, 11, 9),
      );
      expect(
        scheduler.scheduled[NotificationIds.task(1, ReminderSlot.onDate)]!.when,
        DateTime(2026, 6, 12, 9),
      );
    });

    test('the notification text is localized and names the task', () async {
      await service.sync(_snapshot(tasks: [_task(1, dueDate: DateTime(2026, 6, 12))]));
      final english =
          scheduler.scheduled[NotificationIds.task(1, ReminderSlot.dayBefore)]!;
      expect(english.title, 'Task due tomorrow');
      expect(english.body, contains('Task 1'));
      expect(english.payload, 'task:1');

      final arabicScheduler = FakeNotificationScheduler();
      await ReminderSyncService(arabicScheduler, now: () => _now).sync(
        _snapshot(
          tasks: [_task(1, dueDate: DateTime(2026, 6, 12))],
          locale: const Locale('ar'),
        ),
      );
      final arabic = arabicScheduler
          .scheduled[NotificationIds.task(1, ReminderSlot.dayBefore)]!;
      expect(arabic.title, isNot(english.title));
      expect(arabic.body, contains('Task 1'));
    });

    test('a task without a due date gets no reminders', () async {
      await service.sync(_snapshot(tasks: [_task(1)]));
      expect(scheduler.scheduled, isEmpty);
    });

    test('completing a task cancels its reminders', () async {
      final due = DateTime(2026, 6, 12);
      await service.sync(_snapshot(tasks: [_task(1, dueDate: due)]));
      expect(scheduler.scheduled.length, 2);

      await service.sync(
        _snapshot(tasks: [_task(1, dueDate: due, status: TaskStatus.completed)]),
      );
      expect(scheduler.scheduled, isEmpty);
    });

    test('re-opening a completed task schedules its reminders again', () async {
      final due = DateTime(2026, 6, 12);
      await service.sync(
        _snapshot(tasks: [_task(1, dueDate: due, status: TaskStatus.completed)]),
      );
      expect(scheduler.scheduled, isEmpty);

      await service.sync(
        _snapshot(tasks: [_task(1, dueDate: due, status: TaskStatus.inProgress)]),
      );
      expect(scheduler.scheduled.length, 2);
    });

    test('changing the due date reschedules the same notifications', () async {
      await service.sync(_snapshot(tasks: [_task(1, dueDate: DateTime(2026, 6, 12))]));
      await service.sync(_snapshot(tasks: [_task(1, dueDate: DateTime(2026, 6, 20))]));

      expect(scheduler.scheduled.length, 2); // Replaced, not duplicated.
      expect(
        scheduler.scheduled[NotificationIds.task(1, ReminderSlot.onDate)]!.when,
        DateTime(2026, 6, 20, 9),
      );
    });

    test('removing the due date cancels the reminders', () async {
      await service.sync(_snapshot(tasks: [_task(1, dueDate: DateTime(2026, 6, 12))]));
      await service.sync(_snapshot(tasks: [_task(1)]));
      expect(scheduler.scheduled, isEmpty);
    });

    test('switching off one reminder cancels only that notification',
        () async {
      final due = DateTime(2026, 6, 12);
      await service.sync(_snapshot(tasks: [_task(1, dueDate: due)]));
      await service.sync(
        _snapshot(
          tasks: [
            _task(
              1,
              dueDate: due,
              reminder: const ReminderSettings(enabled: true, dayBefore: false),
            ),
          ],
        ),
      );

      expect(scheduler.scheduled.keys, [NotificationIds.task(1, ReminderSlot.onDate)]);
    });

    test('deleting a task cancels its reminders', () async {
      await service.sync(
        _snapshot(
          tasks: [
            _task(1, dueDate: DateTime(2026, 6, 12)),
            _task(2, dueDate: DateTime(2026, 6, 14)),
          ],
        ),
      );
      expect(scheduler.scheduled.length, 4);

      await service.sync(
        _snapshot(tasks: [_task(2, dueDate: DateTime(2026, 6, 14))]),
      );
      expect(scheduler.scheduled.keys.toSet(), {
        NotificationIds.task(2, ReminderSlot.dayBefore),
        NotificationIds.task(2, ReminderSlot.onDate),
      });
    });

    test('tasks of a completed or cancelled goal do not remind', () async {
      final due = DateTime(2026, 6, 12);
      for (final status in [GoalStatus.completed, GoalStatus.cancelled]) {
        final local = FakeNotificationScheduler();
        await ReminderSyncService(local, now: () => _now).sync(
          _snapshot(
            goals: [_goal(1, status: status)],
            tasks: [_task(1, dueDate: due)],
          ),
        );
        expect(local.scheduled, isEmpty);
      }
    });
  });

  group('goal reminders', () {
    final deadline = DateTime(2026, 6, 15);

    test('an open goal gets two reminders', () async {
      await service.sync(
        _snapshot(goals: [_goal(1, deadline: deadline, reminder: ReminderSettings.standard)]),
      );

      expect(scheduler.scheduled.keys.toSet(), {
        NotificationIds.goal(1, ReminderSlot.dayBefore),
        NotificationIds.goal(1, ReminderSlot.onDate),
      });
      expect(
        scheduler.scheduled[NotificationIds.goal(1, ReminderSlot.onDate)]!.payload,
        'goal:1',
      );
    });

    test('goals with reminders turned off get none', () async {
      await service.sync(_snapshot(goals: [_goal(1, deadline: deadline)]));
      expect(scheduler.scheduled, isEmpty);
    });

    test('completed and cancelled goals get no reminders', () async {
      for (final status in [GoalStatus.completed, GoalStatus.cancelled]) {
        final local = FakeNotificationScheduler();
        await ReminderSyncService(local, now: () => _now).sync(
          _snapshot(
            goals: [
              _goal(1, status: status, deadline: deadline, reminder: ReminderSettings.standard),
            ],
          ),
        );
        expect(local.scheduled, isEmpty);
      }
    });

    test('completing a goal cancels its reminders', () async {
      await service.sync(
        _snapshot(goals: [_goal(1, deadline: deadline, reminder: ReminderSettings.standard)]),
      );
      expect(scheduler.scheduled.length, 2);

      await service.sync(
        _snapshot(
          goals: [
            _goal(1, status: GoalStatus.completed, deadline: deadline, reminder: ReminderSettings.standard),
          ],
        ),
      );
      expect(scheduler.scheduled, isEmpty);
    });

    test('changing the deadline updates the reminders', () async {
      await service.sync(
        _snapshot(goals: [_goal(1, deadline: deadline, reminder: ReminderSettings.standard)]),
      );
      await service.sync(
        _snapshot(
          goals: [
            _goal(1, deadline: DateTime(2026, 6, 30), reminder: ReminderSettings.standard),
          ],
        ),
      );

      expect(scheduler.scheduled.length, 2);
      expect(
        scheduler.scheduled[NotificationIds.goal(1, ReminderSlot.onDate)]!.when,
        DateTime(2026, 6, 30, 9),
      );
    });

    test('deleting a goal cancels its reminders', () async {
      await service.sync(
        _snapshot(goals: [_goal(1, deadline: deadline, reminder: ReminderSettings.standard)]),
      );
      await service.sync(_snapshot(goals: const []));
      expect(scheduler.scheduled, isEmpty);
    });
  });

  group('reliability', () {
    test('reminders whose time has passed are not scheduled', () async {
      // Due today, now is 8:00: today's 9:00 is ahead, yesterday's is not.
      await service.sync(_snapshot(tasks: [_task(1, dueDate: DateTime(2026, 6, 10))]));
      expect(scheduler.scheduled.keys, [NotificationIds.task(1, ReminderSlot.onDate)]);

      // Due yesterday: everything has passed.
      final local = FakeNotificationScheduler();
      await ReminderSyncService(local, now: () => _now).sync(
        _snapshot(tasks: [_task(1, dueDate: DateTime(2026, 6, 9))]),
      );
      expect(local.scheduled, isEmpty);
    });

    test('syncing again with the same data does not schedule again', () async {
      final snapshot = _snapshot(tasks: [_task(1, dueDate: DateTime(2026, 6, 12))]);

      await service.sync(snapshot);
      final callsAfterFirst = scheduler.scheduleCalls;
      await service.sync(snapshot);
      await service.sync(snapshot);

      expect(scheduler.scheduleCalls, callsAfterFirst);
      expect(scheduler.scheduled.length, 2);
    });

    test('a new service at app start replaces instead of duplicating',
        () async {
      final snapshot = _snapshot(tasks: [_task(1, dueDate: DateTime(2026, 6, 12))]);
      await service.sync(snapshot);

      // The app restarts: a fresh service sees the notifications that
      // are already scheduled on the device.
      await ReminderSyncService(scheduler, now: () => _now).sync(snapshot);

      expect(scheduler.scheduled.length, 2);
    });

    test('obsolete notifications left on the device are cancelled at start',
        () async {
      scheduler.scheduled[424242] = ScheduledReminder(
        id: 424242,
        when: DateTime(2026, 6, 30, 9),
        title: 'Old',
        body: 'Deleted while the app was closed',
        payload: 'task:99',
        channelName: 'x',
        channelDescription: 'x',
      );

      await service.sync(_snapshot(tasks: [_task(1, dueDate: DateTime(2026, 6, 12))]));

      expect(scheduler.scheduled.containsKey(424242), isFalse);
      expect(scheduler.scheduled.length, 2);
    });

    test('nothing is scheduled while notification permission is denied',
        () async {
      scheduler.permission = NotificationPermission.denied;

      await service.sync(_snapshot(tasks: [_task(1, dueDate: DateTime(2026, 6, 12))]));

      expect(scheduler.scheduled, isEmpty);
      expect(scheduler.scheduleCalls, 0);
    });

    test('reminders appear once permission is granted later', () async {
      final snapshot = _snapshot(tasks: [_task(1, dueDate: DateTime(2026, 6, 12))]);
      scheduler.permission = NotificationPermission.denied;
      await service.sync(snapshot);
      expect(scheduler.scheduled, isEmpty);

      scheduler.permission = NotificationPermission.granted;
      await service.sync(snapshot);
      expect(scheduler.scheduled.length, 2);
    });

    test('revoking permission clears what was scheduled', () async {
      final snapshot = _snapshot(tasks: [_task(1, dueDate: DateTime(2026, 6, 12))]);
      await service.sync(snapshot);
      expect(scheduler.scheduled.length, 2);

      scheduler.permission = NotificationPermission.denied;
      await service.sync(snapshot);
      expect(scheduler.scheduled, isEmpty);
    });

    test('an unsupported platform is handled without errors', () async {
      scheduler.permission = NotificationPermission.unsupported;
      await service.sync(_snapshot(tasks: [_task(1, dueDate: DateTime(2026, 6, 12))]));
      expect(scheduler.scheduled, isEmpty);
    });
  });

  group('notification settings', () {
    final tasks = [_task(1, dueDate: DateTime(2026, 6, 12))];
    final goals = [
      _goal(1, deadline: DateTime(2026, 6, 15), reminder: ReminderSettings.standard),
    ];

    test('the master switch turns everything off', () async {
      await service.sync(
        _snapshot(
          goals: goals,
          tasks: tasks,
          settings: const NotificationSettings(masterEnabled: false),
        ),
      );
      expect(scheduler.scheduled, isEmpty);
    });

    test('task reminders and goal reminders can be switched off separately',
        () async {
      await service.sync(
        _snapshot(
          goals: goals,
          tasks: tasks,
          settings: const NotificationSettings(taskReminders: false),
        ),
      );
      expect(
        scheduler.scheduled.keys.every((id) => id >= 1000000000),
        isTrue,
        reason: 'only goal reminders remain',
      );
      expect(scheduler.scheduled.length, 2);

      await service.sync(
        _snapshot(
          goals: goals,
          tasks: tasks,
          settings: const NotificationSettings(goalReminders: false),
        ),
      );
      expect(
        scheduler.scheduled.keys.every((id) => id < 1000000000),
        isTrue,
        reason: 'only task reminders remain',
      );
      expect(scheduler.scheduled.length, 2);
    });

    test('the default time is used, and an own time overrides it', () async {
      await service.sync(
        _snapshot(
          tasks: [
            _task(1, dueDate: DateTime(2026, 6, 12)),
            _task(
              2,
              dueDate: DateTime(2026, 6, 12),
              reminder: const ReminderSettings(enabled: true, minutesOfDay: 7 * 60 + 15),
            ),
          ],
          settings: const NotificationSettings(defaultMinutes: 18 * 60 + 30),
        ),
      );

      expect(
        scheduler.scheduled[NotificationIds.task(1, ReminderSlot.onDate)]!.when,
        DateTime(2026, 6, 12, 18, 30),
      );
      expect(
        scheduler.scheduled[NotificationIds.task(2, ReminderSlot.onDate)]!.when,
        DateTime(2026, 6, 12, 7, 15),
      );
    });

    test('changing the default time reschedules the reminders', () async {
      await service.sync(_snapshot(tasks: tasks));
      await service.sync(
        _snapshot(
          tasks: tasks,
          settings: const NotificationSettings(defaultMinutes: 20 * 60),
        ),
      );
      expect(
        scheduler.scheduled[NotificationIds.task(1, ReminderSlot.onDate)]!.when,
        DateTime(2026, 6, 12, 20),
      );
    });

    test('changing the language rewrites the notification text', () async {
      await service.sync(_snapshot(tasks: tasks));
      final english =
          scheduler.scheduled[NotificationIds.task(1, ReminderSlot.onDate)]!.title;

      await service.sync(_snapshot(tasks: tasks, locale: const Locale('ar')));
      final arabic =
          scheduler.scheduled[NotificationIds.task(1, ReminderSlot.onDate)]!.title;

      expect(arabic, isNot(english));
      expect(scheduler.scheduled.length, 2);
    });
  });
}
