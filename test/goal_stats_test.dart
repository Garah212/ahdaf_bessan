import 'package:ahdafi/features/goals/domain/goal.dart';
import 'package:ahdafi/features/goals/domain/goal_stats.dart';
import 'package:flutter_test/flutter_test.dart';

Goal _goal(int id, GoalStatus status, int deadlineInDays, DateTime today) {
  return Goal(
    id: id,
    title: 'Goal $id',
    description: '',
    category: GoalCategory.other,
    priority: GoalPriority.medium,
    startDate: today.subtract(const Duration(days: 30)),
    deadline: today.add(Duration(days: deadlineInDays)),
    status: status,
    createdAt: today,
    updatedAt: today,
  );
}

void main() {
  final today = DateTime(2026, 6, 15, 10);

  test('counts statuses and overdue goals', () {
    final stats = GoalStats.from([
      _goal(1, GoalStatus.completed, -5, today),
      _goal(2, GoalStatus.completed, 3, today),
      _goal(3, GoalStatus.inProgress, 4, today),
      _goal(4, GoalStatus.inProgress, -1, today), // overdue
      _goal(5, GoalStatus.notStarted, -2, today), // overdue
      _goal(6, GoalStatus.paused, 0, today), // due today: not overdue
      _goal(7, GoalStatus.cancelled, -9, today), // cancelled: not overdue
    ], today);

    expect(stats.total, 7);
    expect(stats.completed, 2);
    expect(stats.inProgress, 2);
    expect(stats.overdue, 2);
    expect(stats.cancelled, 1);
    expect(stats.tracked, 6);
    expect(stats.completionRate, closeTo(2 / 6, 0.0001));
  });

  test('empty list has zero progress', () {
    final stats = GoalStats.from(const [], today);
    expect(stats.total, 0);
    expect(stats.completionRate, 0);
  });
}
