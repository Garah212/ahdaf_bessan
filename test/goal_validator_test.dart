import 'package:ahdafi/features/goals/domain/goal_validator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('title is required and limited in length', () {
    expect(GoalValidator.title(null), GoalFormError.titleRequired);
    expect(GoalValidator.title('   '), GoalFormError.titleRequired);
    expect(GoalValidator.title('Run'), isNull);
    expect(
      GoalValidator.title('a' * (GoalValidator.titleMaxLength + 1)),
      GoalFormError.titleTooLong,
    );
    expect(GoalValidator.title('a' * GoalValidator.titleMaxLength), isNull);
  });

  test('description is optional but limited in length', () {
    expect(GoalValidator.description(null), isNull);
    expect(GoalValidator.description(''), isNull);
    expect(
      GoalValidator.description('a' * (GoalValidator.descriptionMaxLength + 1)),
      GoalFormError.descriptionTooLong,
    );
  });

  test('deadline is required and cannot be before the start date', () {
    final start = DateTime(2026, 6, 15);
    expect(GoalValidator.deadline(start, null), GoalFormError.deadlineRequired);
    expect(
      GoalValidator.deadline(start, DateTime(2026, 6, 14)),
      GoalFormError.deadlineBeforeStart,
    );
    expect(GoalValidator.deadline(start, DateTime(2026, 6, 15)), isNull);
    expect(GoalValidator.deadline(start, DateTime(2026, 7, 1)), isNull);
  });

  test('time of day is ignored when comparing dates', () {
    final start = DateTime(2026, 6, 15, 23, 30);
    final deadline = DateTime(2026, 6, 15, 8);
    expect(GoalValidator.deadline(start, deadline), isNull);
  });
}
