import 'package:ahdafi/features/tasks/domain/goal_progress.dart';
import 'package:ahdafi/features/tasks/domain/task.dart';
import 'package:flutter_test/flutter_test.dart';

Task _task(int id, TaskStatus status) {
  final now = DateTime(2026, 6, 15);
  return Task(
    id: id,
    goalId: 1,
    title: 'Task $id',
    description: '',
    priority: TaskPriority.medium,
    status: status,
    dueDate: null,
    createdAt: now,
    updatedAt: now,
  );
}

void main() {
  test('a goal without tasks has 0% progress and does not divide by zero', () {
    final progress = GoalProgress.fromTasks(const []);

    expect(progress.total, 0);
    expect(progress.completed, 0);
    expect(progress.hasTasks, isFalse);
    expect(progress.fraction, 0);
    expect(progress.percent, 0);
  });

  test('only completed tasks count as progress', () {
    final progress = GoalProgress.fromTasks([
      _task(1, TaskStatus.completed),
      _task(2, TaskStatus.inProgress),
      _task(3, TaskStatus.notStarted),
      _task(4, TaskStatus.notStarted),
    ]);

    expect(progress.completed, 1);
    expect(progress.total, 4);
    expect(progress.fraction, 0.25);
    expect(progress.percent, 25);
  });

  test('all tasks completed is 100%', () {
    final progress = GoalProgress.fromTasks([
      _task(1, TaskStatus.completed),
      _task(2, TaskStatus.completed),
    ]);

    expect(progress.percent, 100);
    expect(progress.fraction, 1);
  });

  test('percent is rounded to a whole number', () {
    expect(
      GoalProgress.fromTasks([
        _task(1, TaskStatus.completed),
        _task(2, TaskStatus.notStarted),
        _task(3, TaskStatus.notStarted),
      ]).percent,
      33,
    );
    expect(
      GoalProgress.fromTasks([
        _task(1, TaskStatus.completed),
        _task(2, TaskStatus.completed),
        _task(3, TaskStatus.notStarted),
      ]).percent,
      67,
    );
  });
}
