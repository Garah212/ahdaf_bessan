import 'dart:ui' show Locale;

import '../../../app/localization/l10n.dart';
import '../../goals/domain/goal.dart';
import '../../tasks/domain/task.dart';
import '../domain/notification_scheduler.dart';
import '../domain/notification_settings.dart';
import '../domain/reminder_planner.dart';

/// Everything the service needs to decide which reminders should exist.
class ReminderSnapshot {
  const ReminderSnapshot({
    required this.goals,
    required this.tasks,
    required this.settings,
    required this.locale,
  });

  final List<Goal> goals;
  final List<Task> tasks;
  final NotificationSettings settings;

  /// Language used for the notification text.
  final Locale locale;
}

/// Keeps the device's scheduled notifications in line with the database.
///
/// [sync] is idempotent: it works out the complete set of reminders that
/// should exist, cancels every scheduled notification that should not, and
/// (re)schedules the rest under stable ids. Calling it again with the same
/// data never creates duplicates. The app calls it at start-up and whenever
/// goals, tasks, settings, language or permission change, which covers:
/// completing or re-opening a task, editing dates, deleting items, and
/// removing reminders of completed or cancelled goals.
class ReminderSyncService {
  ReminderSyncService(this._scheduler, {DateTime Function()? now})
      : _now = now ?? DateTime.now;

  final NotificationScheduler _scheduler;
  final DateTime Function() _now;

  Future<void> _queue = Future.value();
  Map<int, ScheduledReminder>? _lastScheduled;

  /// Runs syncs one after another so two of them never overlap.
  Future<void> sync(ReminderSnapshot snapshot) {
    final run = _queue.then((_) => _syncNow(snapshot));
    _queue = run.catchError((Object _) {});
    return run;
  }

  Future<void> _syncNow(ReminderSnapshot snapshot) async {
    final permission = await _scheduler.permissionStatus();

    if (permission != NotificationPermission.granted) {
      // Nothing can be shown, so make sure nothing stays scheduled.
      if (_lastScheduled == null || _lastScheduled!.isNotEmpty) {
        await _scheduler.cancelAll();
      }
      _lastScheduled = <int, ScheduledReminder>{};
      return;
    }

    final desired = build(snapshot);
    if (_lastScheduled != null && _sameReminders(desired, _lastScheduled!)) {
      return; // Nothing changed since the last sync.
    }

    final pending = await _scheduler.pendingIds();
    for (final id in pending) {
      if (!desired.containsKey(id)) await _scheduler.cancel(id);
    }
    for (final reminder in desired.values) {
      await _scheduler.schedule(reminder);
    }
    _lastScheduled = desired;
  }

  /// The complete set of reminders that should currently exist.
  Map<int, ScheduledReminder> build(ReminderSnapshot snapshot) {
    final result = <int, ScheduledReminder>{};
    final settings = snapshot.settings;
    if (!settings.masterEnabled) return result;

    final l10n = _l10nFor(snapshot.locale);
    final now = _now();

    final goalsById = {for (final goal in snapshot.goals) goal.id: goal};
    bool isFinished(Goal goal) =>
        goal.status == GoalStatus.completed ||
        goal.status == GoalStatus.cancelled;

    if (settings.goalReminders) {
      for (final goal in snapshot.goals) {
        if (isFinished(goal)) continue;
        final plan = ReminderPlanner.plan(
          date: goal.deadline,
          settings: goal.reminder,
          defaultMinutes: settings.defaultMinutes,
          now: now,
        );
        for (final planned in plan.upcoming) {
          final id = NotificationIds.goal(goal.id, planned.slot);
          final tomorrow = planned.slot == ReminderSlot.dayBefore;
          result[id] = ScheduledReminder(
            id: id,
            when: planned.when,
            title: tomorrow
                ? l10n.notifGoalTomorrowTitle
                : l10n.notifGoalTodayTitle,
            body: tomorrow
                ? l10n.notifGoalTomorrowBody(goal.title)
                : l10n.notifGoalTodayBody(goal.title),
            payload: 'goal:${goal.id}',
            channelName: l10n.notifChannelName,
            channelDescription: l10n.notifChannelDescription,
          );
        }
      }
    }

    if (settings.taskReminders) {
      for (final task in snapshot.tasks) {
        if (task.isCompleted) continue;
        // Tasks of a finished or missing goal do not need reminders.
        final goal = goalsById[task.goalId];
        if (goal == null || isFinished(goal)) continue;

        final plan = ReminderPlanner.plan(
          date: task.dueDate,
          settings: task.reminder,
          defaultMinutes: settings.defaultMinutes,
          now: now,
        );
        for (final planned in plan.upcoming) {
          final id = NotificationIds.task(task.id, planned.slot);
          final tomorrow = planned.slot == ReminderSlot.dayBefore;
          result[id] = ScheduledReminder(
            id: id,
            when: planned.when,
            title: tomorrow
                ? l10n.notifTaskTomorrowTitle
                : l10n.notifTaskTodayTitle,
            body: tomorrow
                ? l10n.notifTaskTomorrowBody(task.title)
                : l10n.notifTaskTodayBody(task.title),
            payload: 'task:${task.id}',
            channelName: l10n.notifChannelName,
            channelDescription: l10n.notifChannelDescription,
          );
        }
      }
    }
    return result;
  }

  static bool _sameReminders(
    Map<int, ScheduledReminder> a,
    Map<int, ScheduledReminder> b,
  ) {
    if (a.length != b.length) return false;
    for (final entry in a.entries) {
      if (b[entry.key] != entry.value) return false;
    }
    return true;
  }

  static AppLocalizations _l10nFor(Locale locale) {
    final supported = AppLocalizations.supportedLocales.any(
      (candidate) => candidate.languageCode == locale.languageCode,
    );
    return lookupAppLocalizations(
      supported ? Locale(locale.languageCode) : const Locale('en'),
    );
  }
}
