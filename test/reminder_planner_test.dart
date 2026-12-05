import 'package:ahdafi/features/reminders/domain/reminder_planner.dart';
import 'package:ahdafi/features/reminders/domain/reminder_settings.dart';
import 'package:flutter_test/flutter_test.dart';

const int _nineAm = 9 * 60;

ReminderPlan _plan(
  DateTime? date,
  ReminderSettings settings, {
  DateTime? now,
  int defaultMinutes = _nineAm,
}) {
  return ReminderPlanner.plan(
    date: date,
    settings: settings,
    defaultMinutes: defaultMinutes,
    now: now ?? DateTime(2026, 6, 1, 8),
  );
}

void main() {
  test('schedules one day before and on the date at 9:00 by default', () {
    final plan = _plan(DateTime(2026, 6, 12), ReminderSettings.standard);

    expect(plan.upcoming.length, 2);
    expect(plan.upcoming[0].slot, ReminderSlot.dayBefore);
    expect(plan.upcoming[0].when, DateTime(2026, 6, 11, 9));
    expect(plan.upcoming[1].slot, ReminderSlot.onDate);
    expect(plan.upcoming[1].when, DateTime(2026, 6, 12, 9));
    expect(plan.skippedPast, 0);
  });

  test('an item without a date has no reminders', () {
    final plan = _plan(null, ReminderSettings.standard);
    expect(plan.upcoming, isEmpty);
    expect(plan.skippedPast, 0);
  });

  test('disabled reminders produce nothing', () {
    expect(_plan(DateTime(2026, 6, 12), ReminderSettings.off).upcoming, isEmpty);
  });

  test('each reminder can be switched off separately', () {
    final dayBeforeOnly = _plan(
      DateTime(2026, 6, 12),
      const ReminderSettings(enabled: true, onDate: false),
    );
    expect(dayBeforeOnly.upcoming.map((r) => r.slot), [ReminderSlot.dayBefore]);

    final onDateOnly = _plan(
      DateTime(2026, 6, 12),
      const ReminderSettings(enabled: true, dayBefore: false),
    );
    expect(onDateOnly.upcoming.map((r) => r.slot), [ReminderSlot.onDate]);

    final neither = _plan(
      DateTime(2026, 6, 12),
      const ReminderSettings(enabled: true, dayBefore: false, onDate: false),
    );
    expect(neither.upcoming, isEmpty);
  });

  test('the default time comes from the settings, an own time overrides it',
      () {
    final byDefault = _plan(
      DateTime(2026, 6, 12),
      ReminderSettings.standard,
      defaultMinutes: 18 * 60 + 30,
    );
    expect(byDefault.upcoming.last.when, DateTime(2026, 6, 12, 18, 30));

    final own = _plan(
      DateTime(2026, 6, 12),
      const ReminderSettings(enabled: true, minutesOfDay: 7 * 60 + 15),
      defaultMinutes: 18 * 60 + 30,
    );
    expect(own.upcoming.last.when, DateTime(2026, 6, 12, 7, 15));
  });

  test('reminders in the past are never scheduled and are counted', () {
    // Due today; now is 10:00, so today's 9:00 reminder has passed.
    final plan = _plan(
      DateTime(2026, 6, 1),
      ReminderSettings.standard,
      now: DateTime(2026, 6, 1, 10),
    );
    expect(plan.upcoming, isEmpty);
    expect(plan.skippedPast, 2);
  });

  test('a reminder that is still ahead today is kept', () {
    final plan = _plan(
      DateTime(2026, 6, 1),
      ReminderSettings.standard,
      now: DateTime(2026, 6, 1, 8),
    );
    expect(plan.upcoming.map((r) => r.slot), [ReminderSlot.onDate]);
    expect(plan.skippedPast, 1);
  });

  test('a reminder exactly at the current time counts as passed', () {
    final plan = _plan(
      DateTime(2026, 6, 1),
      const ReminderSettings(enabled: true, dayBefore: false),
      now: DateTime(2026, 6, 1, 9),
    );
    expect(plan.upcoming, isEmpty);
    expect(plan.skippedPast, 1);
  });

  test('the day before crosses month and year boundaries', () {
    expect(
      _plan(
        DateTime(2026, 3, 1),
        ReminderSettings.standard,
        now: DateTime(2026, 1, 1),
      ).upcoming.first.when,
      DateTime(2026, 2, 28, 9),
    );
    expect(
      _plan(
        DateTime(2027, 1, 1),
        ReminderSettings.standard,
        now: DateTime(2026, 12, 1),
      ).upcoming.first.when,
      DateTime(2026, 12, 31, 9),
    );
  });

  test('only the date matters, not the time stored with it', () {
    final plan = _plan(DateTime(2026, 6, 12, 23, 59), ReminderSettings.standard);
    expect(plan.upcoming.last.when, DateTime(2026, 6, 12, 9));
  });

  group('notification ids', () {
    test('are stable', () {
      expect(
        NotificationIds.task(7, ReminderSlot.onDate),
        NotificationIds.task(7, ReminderSlot.onDate),
      );
      expect(
        NotificationIds.goal(7, ReminderSlot.dayBefore),
        NotificationIds.goal(7, ReminderSlot.dayBefore),
      );
    });

    test('are unique across tasks, goals and slots', () {
      final ids = <int>{};
      var count = 0;
      for (var id = 1; id <= 2000; id++) {
        for (final slot in ReminderSlot.values) {
          ids.add(NotificationIds.task(id, slot));
          ids.add(NotificationIds.goal(id, slot));
          count += 2;
        }
      }
      expect(ids.length, count);
    });

    test('fit in a signed 32-bit integer', () {
      final biggest = NotificationIds.goal(100000000, ReminderSlot.onDate);
      expect(biggest, lessThan(2147483647));
    });
  });
}
