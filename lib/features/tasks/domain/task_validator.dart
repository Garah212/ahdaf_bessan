enum TaskFormError {
  titleRequired,
  titleTooLong,
  descriptionTooLong,
  dueDateBeforeGoalStart,
}

/// Validation rules for the task form. Pure functions, no UI.
abstract final class TaskValidator {
  static const int titleMaxLength = 100;
  static const int descriptionMaxLength = 500;

  static TaskFormError? title(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return TaskFormError.titleRequired;
    if (text.length > titleMaxLength) return TaskFormError.titleTooLong;
    return null;
  }

  static TaskFormError? description(String? value) {
    final text = value?.trim() ?? '';
    if (text.length > descriptionMaxLength) {
      return TaskFormError.descriptionTooLong;
    }
    return null;
  }

  /// The due date is optional, but cannot be before the goal's start date.
  static TaskFormError? dueDate(DateTime goalStart, DateTime? dueDate) {
    if (dueDate == null) return null;
    final start = DateTime(goalStart.year, goalStart.month, goalStart.day);
    final due = DateTime(dueDate.year, dueDate.month, dueDate.day);
    return due.isBefore(start) ? TaskFormError.dueDateBeforeGoalStart : null;
  }
}
