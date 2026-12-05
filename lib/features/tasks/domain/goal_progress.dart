import 'task.dart';

/// Task-based progress of one goal: completed tasks ÷ total tasks.
/// This is independent from the goal's own status.
class GoalProgress {
  const GoalProgress({required this.completed, required this.total});

  factory GoalProgress.fromTasks(Iterable<Task> tasks) {
    var completed = 0;
    var total = 0;
    for (final task in tasks) {
      total++;
      if (task.isCompleted) completed++;
    }
    return GoalProgress(completed: completed, total: total);
  }

  static const GoalProgress empty = GoalProgress(completed: 0, total: 0);

  final int completed;
  final int total;

  bool get hasTasks => total > 0;

  /// Between 0.0 and 1.0. A goal without tasks is safely 0.
  double get fraction => total == 0 ? 0 : completed / total;

  /// Between 0 and 100.
  int get percent => (fraction * 100).round();
}
