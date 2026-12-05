import 'package:ahdafi/features/tasks/domain/task_validator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('title is required and limited in length', () {
    expect(TaskValidator.title(null), TaskFormError.titleRequired);
    expect(TaskValidator.title('  '), TaskFormError.titleRequired);
    expect(TaskValidator.title('Buy shoes'), isNull);
    expect(
      TaskValidator.title('a' * (TaskValidator.titleMaxLength + 1)),
      TaskFormError.titleTooLong,
    );
  });

  test('description is optional but limited in length', () {
    expect(TaskValidator.description(null), isNull);
    expect(
      TaskValidator.description('a' * (TaskValidator.descriptionMaxLength + 1)),
      TaskFormError.descriptionTooLong,
    );
  });

  test('due date is optional and cannot be before the goal start date', () {
    final goalStart = DateTime(2026, 6, 15);
    expect(TaskValidator.dueDate(goalStart, null), isNull);
    expect(
      TaskValidator.dueDate(goalStart, DateTime(2026, 6, 14)),
      TaskFormError.dueDateBeforeGoalStart,
    );
    expect(TaskValidator.dueDate(goalStart, DateTime(2026, 6, 15)), isNull);
    expect(TaskValidator.dueDate(goalStart, DateTime(2026, 8, 1)), isNull);
  });
}
