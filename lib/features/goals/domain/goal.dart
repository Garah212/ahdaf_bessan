import '../../reminders/domain/reminder_settings.dart';

enum GoalCategory {
  education,
  career,
  personalDevelopment,
  health,
  finance,
  relationships,
  travel,
  other,
}

/// Declared from lowest to highest, so `index` grows with importance.
enum GoalPriority { low, medium, high }

enum GoalStatus { notStarted, inProgress, completed, paused, cancelled }

enum GoalSort { deadline, priority, newest }

/// Values entered by the user when creating or editing a goal.
class GoalInput {
  const GoalInput({
    required this.title,
    this.description = '',
    required this.category,
    required this.priority,
    required this.startDate,
    required this.deadline,
    required this.status,
    this.reminder = ReminderSettings.off,
  });

  final String title;
  final String description;
  final GoalCategory category;
  final GoalPriority priority;
  final DateTime startDate;
  final DateTime deadline;
  final GoalStatus status;
  final ReminderSettings reminder;
}

/// A goal stored in the database.
class Goal {
  const Goal({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.priority,
    required this.startDate,
    required this.deadline,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.reminder = ReminderSettings.off,
  });

  final int id;
  final String title;
  final String description;
  final GoalCategory category;
  final GoalPriority priority;
  final DateTime startDate;
  final DateTime deadline;
  final GoalStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final ReminderSettings reminder;

  /// Not finished and not given up.
  bool get isOpen =>
      status == GoalStatus.notStarted ||
      status == GoalStatus.inProgress ||
      status == GoalStatus.paused;

  /// Open and past its deadline (the deadline day itself is not overdue).
  bool isOverdue(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    final due = DateTime(deadline.year, deadline.month, deadline.day);
    return isOpen && due.isBefore(today);
  }

  GoalInput toInput() => GoalInput(
        title: title,
        description: description,
        category: category,
        priority: priority,
        startDate: startDate,
        deadline: deadline,
        status: status,
        reminder: reminder,
      );
}
