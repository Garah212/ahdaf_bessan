import 'package:ahdafi/features/tasks/data/task_mapper.dart';
import 'package:ahdafi/features/tasks/domain/task.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final created = DateTime(2026, 1, 5, 14, 30, 12);
  final updated = DateTime(2026, 1, 9, 8, 15, 3);

  test('toMap stores trimmed text, enum names and a date-only due date', () {
    final map = TaskMapper.toMap(
      4,
      TaskInput(
        title: '  Run 5 km ',
        description: ' Easy pace ',
        priority: TaskPriority.high,
        status: TaskStatus.inProgress,
        dueDate: DateTime(2026, 3, 1, 18, 45),
      ),
      createdAt: created,
      updatedAt: updated,
    );

    expect(map['goalId'], 4);
    expect(map['title'], 'Run 5 km');
    expect(map['description'], 'Easy pace');
    expect(map['priority'], 'high');
    expect(map['status'], 'inProgress');
    expect(map['dueDate'], DateTime(2026, 3, 1).toIso8601String());
  });

  test('a task without due date round-trips with a null due date', () {
    final map = TaskMapper.toMap(
      1,
      const TaskInput(
        title: 'Buy shoes',
        priority: TaskPriority.low,
        status: TaskStatus.notStarted,
      ),
      createdAt: created,
      updatedAt: updated,
    );
    expect(map['dueDate'], isNull);

    final task = TaskMapper.fromMap({'id': 9, ...map});
    expect(task.id, 9);
    expect(task.goalId, 1);
    expect(task.dueDate, isNull);
    expect(task.createdAt, created);
    expect(task.updatedAt, updated);
  });

  test('unknown enum values fall back instead of crashing', () {
    final task = TaskMapper.fromMap({
      'id': 1,
      'goalId': 1,
      'title': 'x',
      'description': null,
      'priority': 'urgent',
      'status': 'archived',
      'dueDate': null,
      'createdAt': created.toIso8601String(),
      'updatedAt': updated.toIso8601String(),
    });

    expect(task.priority, TaskPriority.medium);
    expect(task.status, TaskStatus.notStarted);
    expect(task.description, '');
  });
}
