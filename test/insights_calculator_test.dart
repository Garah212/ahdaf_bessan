import 'package:ahdafi/features/goals/domain/goal.dart';
import 'package:ahdafi/features/insights/domain/insights_calculator.dart';
import 'package:ahdafi/features/tasks/domain/task.dart';
import 'package:flutter_test/flutter_test.dart';

final _now = DateTime(2026, 6, 10, 12);

Goal _goal(
  int id,
  GoalCategory category,
  GoalStatus status, {
  int deadlineInDays = 5,
}) {
  return Goal(
    id: id,
    title: 'Goal $id',
    description: '',
    category: category,
    priority: GoalPriority.medium,
    startDate: DateTime(2026, 5, 1),
    deadline: DateTime(2026, 6, 10 + deadlineInDays),
    status: status,
    createdAt: _now,
    updatedAt: _now,
  );
}

Task _task(int id, int goalId, TaskStatus status) {
  return Task(
    id: id,
    goalId: goalId,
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
  test('status counts always list the three statuses and add up', () {
    final data = InsightsCalculator.compute(
      goals: const [],
      tasks: [
        _task(1, 1, TaskStatus.completed),
        _task(2, 1, TaskStatus.completed),
        _task(3, 1, TaskStatus.inProgress),
        _task(4, 1, TaskStatus.notStarted),
        _task(5, 1, TaskStatus.notStarted),
      ],
      now: _now,
    );

    expect(data.statusCounts.map((s) => s.status), TaskStatus.values);
    expect(data.statusCounts.map((s) => s.count), [2, 1, 2]);
    expect(data.totalTasks, 5);
  });

  test('status counts are zero without tasks', () {
    final data = InsightsCalculator.compute(
      goals: const [],
      tasks: const [],
      now: _now,
    );

    expect(data.statusCounts.length, 3);
    expect(data.totalTasks, 0);
  });

  test('categories are counted once per goal, largest first, zeros left out',
      () {
    final data = InsightsCalculator.compute(
      goals: [
        _goal(1, GoalCategory.health, GoalStatus.inProgress),
        _goal(2, GoalCategory.finance, GoalStatus.completed),
        _goal(3, GoalCategory.health, GoalStatus.cancelled),
        _goal(4, GoalCategory.health, GoalStatus.notStarted),
        _goal(5, GoalCategory.travel, GoalStatus.paused),
      ],
      tasks: const [],
      now: _now,
    );

    expect(data.categoryCounts.map((c) => c.category).first, GoalCategory.health);
    expect(data.categoryCounts.first.count, 3);
    expect(data.categoryCounts.map((c) => c.category), isNot(contains(GoalCategory.career)));
    // Every goal is in exactly one category.
    expect(data.categoryCounts.fold<int>(0, (sum, c) => sum + c.count), 5);
  });

  test('no goals means no categories', () {
    final data = InsightsCalculator.compute(
      goals: const [],
      tasks: const [],
      now: _now,
    );
    expect(data.categoryCounts, isEmpty);
    expect(data.goalProgress, isEmpty);
  });

  test('goal progress is task based and handles goals without tasks', () {
    final data = InsightsCalculator.compute(
      goals: [
        _goal(1, GoalCategory.other, GoalStatus.inProgress),
        _goal(2, GoalCategory.other, GoalStatus.inProgress),
      ],
      tasks: [
        _task(1, 1, TaskStatus.completed),
        _task(2, 1, TaskStatus.notStarted),
        _task(3, 1, TaskStatus.notStarted),
        _task(4, 1, TaskStatus.notStarted),
      ],
      now: _now,
    );

    final first = data.goalProgress.firstWhere((e) => e.goal.id == 1);
    final second = data.goalProgress.firstWhere((e) => e.goal.id == 2);
    expect(first.progress.fraction, 0.25);
    expect(first.progress.completed, 1);
    expect(first.progress.total, 4);
    expect(second.progress.fraction, 0);
    expect(second.progress.hasTasks, isFalse);
  });

  test('goal progress skips cancelled goals and lists open goals first', () {
    final data = InsightsCalculator.compute(
      goals: [
        _goal(1, GoalCategory.other, GoalStatus.completed, deadlineInDays: -5),
        _goal(2, GoalCategory.other, GoalStatus.cancelled),
        _goal(3, GoalCategory.other, GoalStatus.inProgress, deadlineInDays: 9),
        _goal(4, GoalCategory.other, GoalStatus.notStarted, deadlineInDays: 2),
      ],
      tasks: const [],
      now: _now,
    );

    expect(data.goalProgress.map((e) => e.goal.id), [4, 3, 1]);
  });

  test('completing all tasks does not change the goal status', () {
    final data = InsightsCalculator.compute(
      goals: [_goal(1, GoalCategory.other, GoalStatus.inProgress)],
      tasks: [_task(1, 1, TaskStatus.completed), _task(2, 1, TaskStatus.completed)],
      now: _now,
    );

    expect(data.goalProgress.single.progress.fraction, 1);
    expect(data.goalProgress.single.goal.status, GoalStatus.inProgress);
    expect(data.overview.completedGoals, 0);
  });
}
