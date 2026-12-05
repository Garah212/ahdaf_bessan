import '../../goals/domain/goal.dart';
import '../../tasks/domain/task.dart';

/// Headline numbers. Goal numbers and task numbers are kept separate:
/// a goal's own status is never derived from its tasks.
class OverviewStats {
  const OverviewStats({
    required this.totalGoals,
    required this.completedGoals,
    required this.activeGoals,
    required this.overdueGoals,
    required this.cancelledGoals,
    required this.totalTasks,
    required this.completedTasks,
    required this.pendingTasks,
  });

  factory OverviewStats.from(List<Goal> goals, List<Task> tasks, DateTime now) {
    var completedGoals = 0;
    var activeGoals = 0;
    var overdueGoals = 0;
    var cancelledGoals = 0;
    for (final goal in goals) {
      if (goal.status == GoalStatus.completed) completedGoals++;
      if (goal.status == GoalStatus.cancelled) cancelledGoals++;
      // Active = still open (not completed, not cancelled). Cancelled goals
      // are never active and never overdue.
      if (goal.isOpen) activeGoals++;
      if (goal.isOverdue(now)) overdueGoals++;
    }

    final completedTasks = tasks.where((task) => task.isCompleted).length;
    return OverviewStats(
      totalGoals: goals.length,
      completedGoals: completedGoals,
      activeGoals: activeGoals,
      overdueGoals: overdueGoals,
      cancelledGoals: cancelledGoals,
      totalTasks: tasks.length,
      completedTasks: completedTasks,
      pendingTasks: tasks.length - completedTasks,
    );
  }

  final int totalGoals;
  final int completedGoals;
  final int activeGoals;
  final int overdueGoals;
  final int cancelledGoals;
  final int totalTasks;
  final int completedTasks;

  /// Not started or in progress.
  final int pendingTasks;

  /// Completed tasks ÷ all tasks, between 0.0 and 1.0 (0 when there are none).
  double get taskCompletionRate =>
      totalTasks == 0 ? 0 : completedTasks / totalTasks;
}
