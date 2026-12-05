import 'package:ahdafi/features/goals/domain/goal.dart';
import 'package:ahdafi/features/goals/domain/goals_query.dart';
import 'package:flutter_test/flutter_test.dart';

final _today = DateTime(2026, 6, 15);

Goal _goal(
  int id,
  String title, {
  String description = '',
  GoalCategory category = GoalCategory.other,
  GoalPriority priority = GoalPriority.medium,
  GoalStatus status = GoalStatus.inProgress,
  int deadlineInDays = 5,
  int createdDaysAgo = 0,
  int updatedDaysAgo = 0,
}) {
  return Goal(
    id: id,
    title: title,
    description: description,
    category: category,
    priority: priority,
    startDate: _today.subtract(const Duration(days: 30)),
    deadline: _today.add(Duration(days: deadlineInDays)),
    status: status,
    createdAt: _today.subtract(Duration(days: createdDaysAgo)),
    updatedAt: _today.subtract(Duration(days: updatedDaysAgo)),
  );
}

void main() {
  final goals = [
    _goal(1, 'Read books',
        category: GoalCategory.education,
        description: 'Fiction and history',
        deadlineInDays: 9,
        createdDaysAgo: 10),
    _goal(2, 'Run daily',
        category: GoalCategory.health,
        priority: GoalPriority.high,
        deadlineInDays: 2,
        createdDaysAgo: 3),
    _goal(3, 'Pay debt',
        category: GoalCategory.finance,
        priority: GoalPriority.low,
        status: GoalStatus.completed,
        deadlineInDays: -4,
        createdDaysAgo: 40,
        updatedDaysAgo: 6),
    _goal(4, 'Update resume',
        status: GoalStatus.notStarted,
        deadlineInDays: -2,
        createdDaysAgo: 1),
    _goal(5, 'Drink water',
        status: GoalStatus.completed,
        priority: GoalPriority.low,
        deadlineInDays: -10,
        createdDaysAgo: 50,
        updatedDaysAgo: 12),
    _goal(6, 'Learn guitar',
        status: GoalStatus.cancelled, deadlineInDays: 20, createdDaysAgo: 5),
  ];

  List<int> ids(List<Goal> list) => list.map((g) => g.id).toList();

  test('search matches title and description, ignoring case', () {
    expect(ids(GoalsQuery.filterAndSort(goals, query: '  READ ')), [1]);
    expect(ids(GoalsQuery.filterAndSort(goals, query: 'history')), [1]);
  });

  test('filters by category and status', () {
    expect(
      ids(GoalsQuery.filterAndSort(goals, category: GoalCategory.health)),
      [2],
    );
    expect(
      ids(GoalsQuery.filterAndSort(goals, status: GoalStatus.completed)),
      [5, 3],
    );
    expect(
      GoalsQuery.filterAndSort(
        goals,
        category: GoalCategory.health,
        status: GoalStatus.completed,
      ),
      isEmpty,
    );
  });

  test('sorts by deadline, priority and newest', () {
    expect(
      ids(GoalsQuery.filterAndSort(goals, sort: GoalSort.deadline)),
      [5, 3, 4, 2, 1, 6],
    );
    expect(
      ids(GoalsQuery.filterAndSort(goals, sort: GoalSort.priority)).first,
      2,
    );
    expect(
      ids(GoalsQuery.filterAndSort(goals, sort: GoalSort.newest)),
      [4, 2, 6, 1, 3, 5],
    );
  });

  test('completed goals are listed most recently completed first', () {
    expect(ids(GoalsQuery.completed(goals)), [3, 5]);
  });

  test('upcoming only has active goals due today or later', () {
    expect(ids(GoalsQuery.upcoming(goals, _today)), [2, 1]);
  });

  test('focus skips completed and cancelled goals', () {
    final focus = GoalsQuery.focus(goals);
    expect(focus.every((g) => g.isOpen), isTrue);
    expect(focus.first.id, 2);
  });
}
