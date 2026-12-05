import 'package:ahdafi/features/goals/domain/goal.dart';
import 'package:ahdafi/features/insights/domain/overview_stats.dart';
import 'package:ahdafi/features/tasks/domain/task.dart';
import 'package:flutter_test/flutter_test.dart';

final _now = DateTime(2026, 6, 10, 12);

Goal _goal(int id, GoalStatus status, {int deadlineInDays = 5}) {
  return Goal(
    id: id,
    title: 'Goal $id',
    description: '',
    category: GoalCategory.other,
    priority: GoalPriority.medium,
    startDate: DateTime(2026, 5, 1),
    deadline: DateTime(2026, 6, 10 + deadlineInDays),
    status: status,
    createdAt: _now,
    updatedAt: _now,
  );
}

Task _task(int id, TaskStatus status) {
  return Task(
    id: id,
    goalId: 1,
    title: 'Task $id',
    description: '',
    priority: TaskPriority.medium,
    status: status,
    dueDate: null,
    createdAt: _now,
    updatedAt: _now,
  );
}

void main() {
  test('counts goals by status', () {
    final stats = OverviewStats.from([
      _goal(1, GoalStatus.completed),
      _goal(2, GoalStatus.inProgress),
      _goal(3, GoalStatus.notStarted),
      _goal(4, GoalStatus.paused),
      _goal(5, GoalStatus.cancelled),
    ], const [], _now);

    expect(stats.totalGoals, 5);
    expect(stats.completedGoals, 1);
    expect(stats.activeGoals, 3); // Not started, in progress and paused.
    expect(stats.cancelledGoals, 1);
  });

  test('cancelled goals are never active or overdue', () {
    final stats = OverviewStats.from([
      _goal(1, GoalStatus.cancelled, deadlineInDays: -30),
      _goal(2, GoalStatus.completed, deadlineInDays: -30),
    ], const [], _now);

    expect(stats.activeGoals, 0);
    expect(stats.overdueGoals, 0);
  });

  test('only open goals past their deadline are overdue', () {
    final stats = OverviewStats.from([
      _goal(1, GoalStatus.inProgress, deadlineInDays: -1),
      _goal(2, GoalStatus.notStarted, deadlineInDays: -10),
      _goal(3, GoalStatus.paused, deadlineInDays: -2),
      _goal(4, GoalStatus.inProgress, deadlineInDays: 0), // Due today.
      _goal(5, GoalStatus.inProgress, deadlineInDays: 3),
    ], const [], _now);

    expect(stats.overdueGoals, 3);
    expect(stats.activeGoals, 5);
  });

  test('counts tasks and the completion rate', () {
    final stats = OverviewStats.from(const [], [
      _task(1, TaskStatus.completed),
      _task(2, TaskStatus.completed),
      _task(3, TaskStatus.inProgress),
      _task(4, TaskStatus.notStarted),
    ], _now);

    expect(stats.totalTasks, 4);
    expect(stats.completedTasks, 2);
    expect(stats.pendingTasks, 2);
    expect(stats.taskCompletionRate, 0.5);
  });

  test('goal completion and task completion are independent', () {
    final stats = OverviewStats.from(
      [_goal(1, GoalStatus.inProgress)],
      [_task(1, TaskStatus.completed), _task(2, TaskStatus.completed)],
      _now,
    );

    expect(stats.taskCompletionRate, 1);
    expect(stats.completedGoals, 0);
    expect(stats.activeGoals, 1);
  });

  test('empty data is safe and gives zeros', () {
    final stats = OverviewStats.from(const [], const [], _now);

    expect(stats.totalGoals, 0);
    expect(stats.activeGoals, 0);
    expect(stats.overdueGoals, 0);
    expect(stats.totalTasks, 0);
    expect(stats.pendingTasks, 0);
    expect(stats.taskCompletionRate, 0);
  });
}
