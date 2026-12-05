import 'package:ahdafi/features/goals/data/goal_mapper.dart';
import 'package:ahdafi/features/goals/domain/goal.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final input = GoalInput(
    title: '  Run a 10k  ',
    description: ' Train three times a week ',
    category: GoalCategory.health,
    priority: GoalPriority.high,
    startDate: DateTime(2026, 1, 5, 14, 30),
    deadline: DateTime(2026, 3, 1, 9),
    status: GoalStatus.inProgress,
  );
  final created = DateTime(2026, 1, 5, 14, 30, 12);
  final updated = DateTime(2026, 1, 9, 8, 15, 3);

  test('toMap stores trimmed text, enum names and date-only values', () {
    final map = GoalMapper.toMap(input, createdAt: created, updatedAt: updated);

    expect(map['title'], 'Run a 10k');
    expect(map['description'], 'Train three times a week');
    expect(map['category'], 'health');
    expect(map['priority'], 'high');
    expect(map['status'], 'inProgress');
    expect(map['startDate'], DateTime(2026, 1, 5).toIso8601String());
    expect(map['deadline'], DateTime(2026, 3, 1).toIso8601String());
    expect(map.containsKey('id'), isFalse);
  });

  test('fromMap restores a goal from a row', () {
    final row = <String, Object?>{
      'id': 7,
      ...GoalMapper.toMap(input, createdAt: created, updatedAt: updated),
    };
    final goal = GoalMapper.fromMap(row);

    expect(goal.id, 7);
    expect(goal.title, 'Run a 10k');
    expect(goal.category, GoalCategory.health);
    expect(goal.priority, GoalPriority.high);
    expect(goal.status, GoalStatus.inProgress);
    expect(goal.startDate, DateTime(2026, 1, 5));
    expect(goal.deadline, DateTime(2026, 3, 1));
    expect(goal.createdAt, created);
    expect(goal.updatedAt, updated);
  });

  test('unknown enum values fall back instead of crashing', () {
    final row = <String, Object?>{
      'id': 1,
      ...GoalMapper.toMap(input, createdAt: created, updatedAt: updated),
      'category': 'something-new',
      'priority': null,
      'status': 'archived',
    };
    final goal = GoalMapper.fromMap(row);

    expect(goal.category, GoalCategory.other);
    expect(goal.priority, GoalPriority.medium);
    expect(goal.status, GoalStatus.notStarted);
  });
}
