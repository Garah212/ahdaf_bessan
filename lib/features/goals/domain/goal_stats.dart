import 'goal.dart';

/// Dashboard figures calculated from the stored goals.
class GoalStats {
  const GoalStats({
    required this.total,
    required this.completed,
    required this.inProgress,
    required this.overdue,
    required this.cancelled,
  });

  factory GoalStats.from(List<Goal> goals, DateTime now) {
    var completed = 0;
    var inProgress = 0;
    var overdue = 0;
    var cancelled = 0;
    for (final goal in goals) {
      switch (goal.status) {
        case GoalStatus.completed:
          completed++;
        case GoalStatus.inProgress:
          inProgress++;
        case GoalStatus.cancelled:
          cancelled++;
        case GoalStatus.notStarted:
        case GoalStatus.paused:
          break;
      }
      if (goal.isOverdue(now)) overdue++;
    }
    return GoalStats(
      total: goals.length,
      completed: completed,
      inProgress: inProgress,
      overdue: overdue,
      cancelled: cancelled,
    );
  }

  final int total;
  final int completed;
  final int inProgress;
  final int overdue;
  final int cancelled;

  /// Goals that still count toward progress (cancelled ones do not).
  int get tracked => total - cancelled;

  /// Completed share of tracked goals, between 0.0 and 1.0.
  double get completionRate => tracked <= 0 ? 0 : completed / tracked;
}
