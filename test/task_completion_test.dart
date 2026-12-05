import 'package:ahdafi/features/tasks/domain/task.dart';
import 'package:ahdafi/features/tasks/domain/task_completion.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 6, 10, 9);
  final earlier = DateTime(2026, 6, 1, 8);

  test('a task that is not completed has no completion date', () {
    for (final status in [TaskStatus.notStarted, TaskStatus.inProgress]) {
      expect(
        resolveCompletedAt(
          previousStatus: null,
          previousCompletedAt: null,
          nextStatus: status,
          now: now,
        ),
        isNull,
      );
    }
  });

  test('a task completed now gets the current time', () {
    expect(
      resolveCompletedAt(
        previousStatus: null,
        previousCompletedAt: null,
        nextStatus: TaskStatus.completed,
        now: now,
      ),
      now,
    );
    expect(
      resolveCompletedAt(
        previousStatus: TaskStatus.inProgress,
        previousCompletedAt: null,
        nextStatus: TaskStatus.completed,
        now: now,
      ),
      now,
    );
  });

  test('re-opening a task clears the completion date', () {
    expect(
      resolveCompletedAt(
        previousStatus: TaskStatus.completed,
        previousCompletedAt: earlier,
        nextStatus: TaskStatus.inProgress,
        now: now,
      ),
      isNull,
    );
  });

  test('completing it again records the new date', () {
    expect(
      resolveCompletedAt(
        previousStatus: TaskStatus.notStarted, // After being re-opened.
        previousCompletedAt: null,
        nextStatus: TaskStatus.completed,
        now: now,
      ),
      now,
    );
  });

  test('saving an already completed task keeps its original date', () {
    expect(
      resolveCompletedAt(
        previousStatus: TaskStatus.completed,
        previousCompletedAt: earlier,
        nextStatus: TaskStatus.completed,
        now: now,
      ),
      earlier,
    );
  });

  test('an old completed task with an unknown date stays unknown', () {
    expect(
      resolveCompletedAt(
        previousStatus: TaskStatus.completed,
        previousCompletedAt: null,
        nextStatus: TaskStatus.completed,
        now: now,
      ),
      isNull,
    );
  });
}
