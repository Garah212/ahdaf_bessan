enum GoalFormError {
  titleRequired,
  titleTooLong,
  descriptionTooLong,
  deadlineRequired,
  deadlineBeforeStart,
}

/// Validation rules for the goal form. Pure functions, no UI.
abstract final class GoalValidator {
  static const int titleMaxLength = 100;
  static const int descriptionMaxLength = 500;

  static GoalFormError? title(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return GoalFormError.titleRequired;
    if (text.length > titleMaxLength) return GoalFormError.titleTooLong;
    return null;
  }

  static GoalFormError? description(String? value) {
    final text = value?.trim() ?? '';
    if (text.length > descriptionMaxLength) {
      return GoalFormError.descriptionTooLong;
    }
    return null;
  }

  static GoalFormError? deadline(DateTime? start, DateTime? deadline) {
    if (deadline == null) return GoalFormError.deadlineRequired;
    if (start != null) {
      final startDay = DateTime(start.year, start.month, start.day);
      final deadlineDay = DateTime(deadline.year, deadline.month, deadline.day);
      if (deadlineDay.isBefore(startDay)) {
        return GoalFormError.deadlineBeforeStart;
      }
    }
    return null;
  }
}
