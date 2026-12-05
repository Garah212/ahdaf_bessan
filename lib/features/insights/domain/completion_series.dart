import '../../tasks/domain/task.dart';
import 'insights_period.dart';

/// Completed tasks inside one bar of the chart: `[start, end)`.
class CompletionBucket {
  const CompletionBucket({
    required this.start,
    required this.end,
    required this.count,
  });

  /// Local midnight at the start of the day, week or month.
  final DateTime start;

  /// Start of the next bucket (exclusive).
  final DateTime end;
  final int count;
}

class CompletionSeries {
  const CompletionSeries({
    required this.period,
    required this.buckets,
    required this.previousTotal,
    required this.undatedCompleted,
  });

  final InsightsPeriod period;

  /// Oldest first; the last bucket contains today.
  final List<CompletionBucket> buckets;

  /// Tasks completed in the equally long period just before this one.
  final int previousTotal;

  /// Completed tasks without a recorded completion date. They are not part of
  /// any bar, because their real date is unknown.
  final int undatedCompleted;

  int get total => buckets.fold(0, (sum, bucket) => sum + bucket.count);

  /// Positive: more than the previous period; negative: fewer.
  int get trend => total - previousTotal;

  bool get hasActivity => total > 0;

  DateTime get rangeStart => buckets.first.start;
}

/// Groups completed tasks by their real completion date, in the device's local
/// time. Only tasks that are completed now and have a recorded completion date
/// are counted, so a task that was re-opened is never counted twice or at all.
abstract final class CompletionSeriesCalculator {
  static int bucketCount(InsightsPeriod period) => switch (period) {
        InsightsPeriod.daily => 7,
        InsightsPeriod.weekly => 8,
        InsightsPeriod.monthly => 6,
      };

  /// [weekStartDay] uses [DateTime.monday] … [DateTime.sunday].
  static CompletionSeries build({
    required List<Task> tasks,
    required InsightsPeriod period,
    required DateTime now,
    int weekStartDay = DateTime.monday,
  }) {
    final count = bucketCount(period);

    // Bucket starts, oldest first: the previous period, then the current one.
    var cursor = _currentStart(period, now, weekStartDay);
    final starts = <DateTime>[cursor];
    for (var i = 1; i < count * 2; i++) {
      cursor = _previous(period, cursor);
      starts.add(cursor);
    }
    final ordered = starts.reversed.toList();

    final completionTimes = <DateTime>[
      for (final task in tasks)
        if (task.isCompleted && task.completedAt != null) task.completedAt!,
    ];

    int countBetween(DateTime start, DateTime end) => completionTimes
        .where((time) => !time.isBefore(start) && time.isBefore(end))
        .length;

    final buckets = <CompletionBucket>[];
    var previousTotal = 0;
    for (var i = 0; i < ordered.length; i++) {
      final start = ordered[i];
      final end = _next(period, start);
      final bucketCountValue = countBetween(start, end);
      if (i < count) {
        previousTotal += bucketCountValue;
      } else {
        buckets.add(
          CompletionBucket(start: start, end: end, count: bucketCountValue),
        );
      }
    }

    return CompletionSeries(
      period: period,
      buckets: buckets,
      previousTotal: previousTotal,
      undatedCompleted: tasks
          .where((task) => task.isCompleted && task.completedAt == null)
          .length,
    );
  }

  /// Start of the day, week or month that contains [now].
  static DateTime _currentStart(
    InsightsPeriod period,
    DateTime now,
    int weekStartDay,
  ) {
    return switch (period) {
      InsightsPeriod.daily => DateTime(now.year, now.month, now.day),
      InsightsPeriod.weekly => () {
          final daysSinceWeekStart = (now.weekday - weekStartDay + 7) % 7;
          return DateTime(now.year, now.month, now.day - daysSinceWeekStart);
        }(),
      InsightsPeriod.monthly => DateTime(now.year, now.month, 1),
    };
  }

  // Calendar arithmetic (not Duration), so daylight-saving days stay correct.
  static DateTime _previous(InsightsPeriod period, DateTime start) {
    return switch (period) {
      InsightsPeriod.daily => DateTime(start.year, start.month, start.day - 1),
      InsightsPeriod.weekly => DateTime(start.year, start.month, start.day - 7),
      InsightsPeriod.monthly => DateTime(start.year, start.month - 1, 1),
    };
  }

  static DateTime _next(InsightsPeriod period, DateTime start) {
    return switch (period) {
      InsightsPeriod.daily => DateTime(start.year, start.month, start.day + 1),
      InsightsPeriod.weekly => DateTime(start.year, start.month, start.day + 7),
      InsightsPeriod.monthly => DateTime(start.year, start.month + 1, 1),
    };
  }
}
