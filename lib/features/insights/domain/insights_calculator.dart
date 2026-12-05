import '../../goals/domain/goal.dart';
import '../../tasks/domain/goal_progress.dart';
import '../../tasks/domain/task.dart';
import 'overview_stats.dart';

class StatusCount {
  const StatusCount({required this.status, required this.count});

  final TaskStatus status;
  final int count;
}

class CategoryCount {
  const CategoryCount({required this.category, required this.count});

  final GoalCategory category;
  final int count;
}

class GoalProgressEntry {
  const GoalProgressEntry({required this.goal, required this.progress});

  final Goal goal;

  /// Completed tasks ÷ total tasks of this goal (0 when it has no tasks).
  final GoalProgress progress;
}

/// Everything the Insights screen shows except the time-based chart.
class InsightsData {
  const InsightsData({
    required this.overview,
    required this.statusCounts,
    required this.categoryCounts,
    required this.goalProgress,
  });

  final OverviewStats overview;

  /// Always three entries (not started, in progress, completed); they add up
  /// to the total number of tasks, so no task is counted twice.
  final List<StatusCount> statusCounts;

  /// Goals per category, largest first. Each goal is in exactly one category,
  /// so the counts add up to the total number of goals. Empty categories are
  /// left out.
  final List<CategoryCount> categoryCounts;

  /// Goals that are not cancelled: open goals first (nearest deadline first),
  /// then completed goals.
  final List<GoalProgressEntry> goalProgress;

  int get totalTasks => statusCounts.fold(0, (sum, item) => sum + item.count);
}

abstract final class InsightsCalculator {
  static InsightsData compute({
    required List<Goal> goals,
    required List<Task> tasks,
    required DateTime now,
  }) {
    final statusCounts = [
      for (final status in TaskStatus.values)
        StatusCount(
          status: status,
          count: tasks.where((task) => task.status == status).length,
        ),
    ];

    final categoryCounts = <CategoryCount>[
      for (final category in GoalCategory.values)
        CategoryCount(
          category: category,
          count: goals.where((goal) => goal.category == category).length,
        ),
    ].where((item) => item.count > 0).toList()
      ..sort((a, b) => b.count.compareTo(a.count));

    final entries = <GoalProgressEntry>[
      for (final goal in goals)
        if (goal.status != GoalStatus.cancelled)
          GoalProgressEntry(
            goal: goal,
            progress: GoalProgress.fromTasks(
              tasks.where((task) => task.goalId == goal.id),
            ),
          ),
    ]..sort((a, b) {
        final aDone = a.goal.status == GoalStatus.completed;
        final bDone = b.goal.status == GoalStatus.completed;
        if (aDone != bDone) return aDone ? 1 : -1;
        final byDeadline = a.goal.deadline.compareTo(b.goal.deadline);
        return byDeadline != 0 ? byDeadline : a.goal.id.compareTo(b.goal.id);
      });

    return InsightsData(
      overview: OverviewStats.from(goals, tasks, now),
      statusCounts: statusCounts,
      categoryCounts: categoryCounts,
      goalProgress: entries,
    );
  }
}
