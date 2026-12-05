import 'package:ahdafi/features/insights/domain/completion_series.dart';
import 'package:ahdafi/features/insights/domain/insights_period.dart';
import 'package:ahdafi/features/tasks/domain/task.dart';
import 'package:flutter_test/flutter_test.dart';

/// Wednesday 10 June 2026.
final _now = DateTime(2026, 6, 10, 15, 30);

Task _task(
  int id,
  DateTime? completedAt, {
  TaskStatus status = TaskStatus.completed,
}) {
  return Task(
    id: id,
    goalId: 1,
    title: 'Task $id',
    description: '',
    priority: TaskPriority.medium,
    status: status,
    dueDate: null,
    createdAt: DateTime(2026, 1, 1),
    updatedAt: DateTime(2026, 1, 1),
    completedAt: completedAt,
  );
}

CompletionSeries _build(
  List<Task> tasks,
  InsightsPeriod period, {
  DateTime? now,
  int weekStartDay = DateTime.monday,
}) {
  return CompletionSeriesCalculator.build(
    tasks: tasks,
    period: period,
    now: now ?? _now,
    weekStartDay: weekStartDay,
  );
}

List<int> _counts(CompletionSeries series) =>
    series.buckets.map((bucket) => bucket.count).toList();

void main() {
  group('daily (last 7 days)', () {
    test('has seven day buckets ending today', () {
      final series = _build(const [], InsightsPeriod.daily);

      expect(series.buckets.length, 7);
      expect(series.buckets.first.start, DateTime(2026, 6, 4));
      expect(series.buckets.last.start, DateTime(2026, 6, 10));
      expect(series.buckets.last.end, DateTime(2026, 6, 11));
      expect(series.rangeStart, DateTime(2026, 6, 4));
    });

    test('groups completed tasks by local day', () {
      final series = _build([
        _task(1, DateTime(2026, 6, 10, 8)),
        _task(2, DateTime(2026, 6, 10, 14)),
        _task(3, DateTime(2026, 6, 9, 21)),
        _task(4, DateTime(2026, 6, 4, 6)),
      ], InsightsPeriod.daily);

      expect(_counts(series), [1, 0, 0, 0, 0, 1, 2]);
      expect(series.total, 4);
    });

    test('day boundaries are exact: midnight belongs to the new day', () {
      final series = _build([
        _task(1, DateTime(2026, 6, 10)), // 00:00:00 -> today
        _task(2, DateTime(2026, 6, 9, 23, 59, 59)), // yesterday
      ], InsightsPeriod.daily);

      expect(series.buckets.last.count, 1);
      expect(series.buckets[5].count, 1);
    });

    test('tasks before the window count only for the previous period', () {
      final series = _build([
        _task(1, DateTime(2026, 6, 3, 23, 59, 59)),
        _task(2, DateTime(2026, 5, 28)),
        _task(3, DateTime(2026, 5, 27, 23, 59)), // Older than both periods.
      ], InsightsPeriod.daily);

      expect(series.total, 0);
      expect(series.previousTotal, 2);
      expect(series.trend, -2);
    });
  });

  group('weekly (last 8 weeks)', () {
    test('has eight week buckets starting on the chosen weekday', () {
      final series = _build(const [], InsightsPeriod.weekly);

      expect(series.buckets.length, 8);
      expect(series.buckets.last.start, DateTime(2026, 6, 8)); // Monday.
      expect(series.buckets.last.end, DateTime(2026, 6, 15));
      expect(series.buckets.first.start, DateTime(2026, 4, 20));
    });

    test('Sunday night and Monday morning fall in different weeks', () {
      final series = _build([
        _task(1, DateTime(2026, 6, 7, 23, 59)), // Sunday
        _task(2, DateTime(2026, 6, 8)), // Monday
      ], InsightsPeriod.weekly);

      expect(series.buckets.last.count, 1);
      expect(series.buckets[6].count, 1);
    });

    test('the first day of the week can be Saturday or Sunday', () {
      final saturday = _build(
        [_task(1, DateTime(2026, 6, 6, 9))],
        InsightsPeriod.weekly,
        weekStartDay: DateTime.saturday,
      );
      expect(saturday.buckets.last.start, DateTime(2026, 6, 6));
      expect(saturday.buckets.last.count, 1);

      final monday = _build(
        [_task(1, DateTime(2026, 6, 6, 9))],
        InsightsPeriod.weekly,
      );
      expect(monday.buckets.last.count, 0);
      expect(monday.buckets[6].count, 1);

      final sunday = _build(
        const [],
        InsightsPeriod.weekly,
        weekStartDay: DateTime.sunday,
      );
      expect(sunday.buckets.last.start, DateTime(2026, 6, 7));
    });

    test('a week that starts on the reference weekday itself', () {
      // Monday 8 June with weeks starting on Monday.
      final series = _build(
        const [],
        InsightsPeriod.weekly,
        now: DateTime(2026, 6, 8, 10),
      );
      expect(series.buckets.last.start, DateTime(2026, 6, 8));
    });
  });

  group('monthly (last 6 months)', () {
    test('has six calendar month buckets', () {
      final series = _build(const [], InsightsPeriod.monthly);

      expect(series.buckets.length, 6);
      expect(series.buckets.first.start, DateTime(2026, 1, 1));
      expect(series.buckets.last.start, DateTime(2026, 6, 1));
      expect(series.buckets.last.end, DateTime(2026, 7, 1));
    });

    test('month boundaries are exact', () {
      final series = _build([
        _task(1, DateTime(2026, 5, 31, 23, 59, 59)),
        _task(2, DateTime(2026, 6, 1)),
        _task(3, DateTime(2026, 6, 30, 23)),
      ], InsightsPeriod.monthly);

      expect(series.buckets[4].count, 1); // May
      expect(series.buckets[5].count, 2); // June
    });

    test('crosses the year boundary', () {
      final series = _build(
        [_task(1, DateTime(2025, 12, 31, 22)), _task(2, DateTime(2026, 1, 1))],
        InsightsPeriod.monthly,
        now: DateTime(2026, 2, 15),
      );

      expect(series.buckets.first.start, DateTime(2025, 9, 1));
      expect(series.buckets.last.start, DateTime(2026, 2, 1));
      expect(series.buckets[3].count, 1); // December 2025
      expect(series.buckets[4].count, 1); // January 2026
    });
  });

  group('trend and totals', () {
    test('compares with the previous period of the same length', () {
      final series = _build([
        _task(1, DateTime(2026, 6, 9)),
        _task(2, DateTime(2026, 6, 8)),
        _task(3, DateTime(2026, 6, 7)),
        _task(4, DateTime(2026, 6, 1)), // Previous 7 days.
      ], InsightsPeriod.daily);

      expect(series.total, 3);
      expect(series.previousTotal, 1);
      expect(series.trend, 2);
    });

    test('a period without activity is handled', () {
      final series = _build(const [], InsightsPeriod.weekly);

      expect(series.hasActivity, isFalse);
      expect(series.total, 0);
      expect(series.previousTotal, 0);
      expect(series.trend, 0);
      expect(_counts(series), everyElement(0));
    });
  });

  group('only real completion dates are used', () {
    test('a completed task without a date is not placed in any bucket', () {
      final series = _build([
        _task(1, null), // Completed before dates were tracked.
        _task(2, DateTime(2026, 6, 10, 9)),
      ], InsightsPeriod.daily);

      expect(series.total, 1);
      expect(series.undatedCompleted, 1);
    });

    test('a task that is not completed any more is not counted', () {
      final series = _build([
        _task(1, DateTime(2026, 6, 10, 9), status: TaskStatus.inProgress),
      ], InsightsPeriod.daily);

      expect(series.total, 0);
      expect(series.undatedCompleted, 0);
    });

    test('updatedAt is never used as a completion date', () {
      final task = Task(
        id: 1,
        goalId: 1,
        title: 'Old task',
        description: '',
        priority: TaskPriority.low,
        status: TaskStatus.completed,
        dueDate: null,
        createdAt: DateTime(2026, 6, 1),
        updatedAt: DateTime(2026, 6, 10, 9), // Edited today.
      );

      final series = _build([task], InsightsPeriod.daily);

      expect(series.total, 0);
      expect(series.undatedCompleted, 1);
    });
  });
}
