import '../../reminders/domain/reminder_settings.dart';

/// Declared from lowest to highest, so `index` grows with importance.
enum TaskPriority { low, medium, high }

enum TaskStatus { notStarted, inProgress, completed }

/// Values entered by the user when creating or editing a task.
class TaskInput {
  const TaskInput({
    required this.title,
    this.description = '',
    required this.priority,
    required this.status,
    this.dueDate,
    this.reminder = ReminderSettings.off,
  });

  final String title;
  final String description;
  final TaskPriority priority;
  final TaskStatus status;
  final DateTime? dueDate;
  final ReminderSettings reminder;
}

/// A task stored in the database. Every task belongs to one goal.
class Task {
  const Task({
    required this.id,
    required this.goalId,
    required this.title,
    required this.description,
    required this.priority,
    required this.status,
    required this.dueDate,
    required this.createdAt,
    required this.updatedAt,
    this.reminder = ReminderSettings.off,
    this.completedAt,
  });

  final int id;
  final int goalId;
  final String title;
  final String description;
  final TaskPriority priority;
  final TaskStatus status;
  final DateTime? dueDate;
  final DateTime createdAt;
  final DateTime updatedAt;
  final ReminderSettings reminder;

  /// When the task was completed, as recorded by the app. Null for tasks that
  /// are not completed, and for tasks completed before completion dates were
  /// tracked (their real date is unknown and is never guessed).
  final DateTime? completedAt;

  bool get isCompleted => status == TaskStatus.completed;

  /// Not completed and past its due date (the due day itself is not overdue).
  bool isOverdue(DateTime now) {
    final due = dueDate;
    if (due == null || isCompleted) return false;
    final today = DateTime(now.year, now.month, now.day);
    return DateTime(due.year, due.month, due.day).isBefore(today);
  }

  TaskInput toInput() => TaskInput(
        title: title,
        description: description,
        priority: priority,
        status: status,
        dueDate: dueDate,
        reminder: reminder,
      );
}
