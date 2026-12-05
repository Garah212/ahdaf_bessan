import 'reminder_settings.dart';

/// Which reminder of an item: the day before, or on the day itself.
enum ReminderSlot { dayBefore, onDate }

class PlannedReminder {
  const PlannedReminder({required this.slot, required this.when});

  final ReminderSlot slot;

  /// Local device time.
  final DateTime when;
}

class ReminderPlan {
  const ReminderPlan({required this.upcoming, required this.skippedPast});

  static const ReminderPlan none = ReminderPlan(upcoming: [], skippedPast: 0);

  /// Reminders that are still in the future.
  final List<PlannedReminder> upcoming;

  /// Wanted reminders that were left out because their time has passed.
  final int skippedPast;
}

/// Works out when reminders should fire. Pure functions, no plugin involved.
abstract final class ReminderPlanner {
  /// 9:00 AM.
  static const int defaultMinutesOfDay = 9 * 60;

  /// [date] is the due date or deadline (only the day matters).
  /// Times are built from local calendar fields, so daylight-saving changes
  /// and month boundaries are handled by [DateTime] itself.
  static ReminderPlan plan({
    required DateTime? date,
    required ReminderSettings settings,
    required int defaultMinutes,
    required DateTime now,
  }) {
    if (date == null || !settings.enabled) return ReminderPlan.none;

    final minutes = settings.minutesOfDay ?? defaultMinutes;
    final hour = minutes ~/ 60;
    final minute = minutes % 60;

    final wanted = <PlannedReminder>[
      if (settings.dayBefore)
        PlannedReminder(
          slot: ReminderSlot.dayBefore,
          when: DateTime(date.year, date.month, date.day - 1, hour, minute),
        ),
      if (settings.onDate)
        PlannedReminder(
          slot: ReminderSlot.onDate,
          when: DateTime(date.year, date.month, date.day, hour, minute),
        ),
    ];

    final upcoming = wanted.where((r) => r.when.isAfter(now)).toList();
    return ReminderPlan(
      upcoming: upcoming,
      skippedPast: wanted.length - upcoming.length,
    );
  }
}

/// Stable notification ids. The same goal/task and slot always map to the
/// same id, so scheduling again replaces the old notification instead of
/// creating a duplicate. Ids fit in 32 bits for goal/task ids below 500 million.
abstract final class NotificationIds {
  static const int _goalOffset = 1000000000;

  static int task(int taskId, ReminderSlot slot) => taskId * 2 + slot.index;

  static int goal(int goalId, ReminderSlot slot) =>
      _goalOffset + goalId * 2 + slot.index;
}
