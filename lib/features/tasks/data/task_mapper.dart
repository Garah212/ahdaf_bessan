import '../../reminders/data/reminder_mapper.dart';
import '../domain/task.dart';

/// Converts between [Task] and database rows.
/// Enums are stored by name and dates as ISO-8601 text.
abstract final class TaskMapper {
  static Task fromMap(Map<String, Object?> map) {
    final due = map['dueDate'] as String?;
    return Task(
      id: map['id'] as int,
      goalId: map['goalId'] as int,
      title: map['title'] as String,
      description: (map['description'] as String?) ?? '',
      priority: _enumByName(
        TaskPriority.values,
        map['priority'] as String?,
        TaskPriority.medium,
      ),
      status: _enumByName(
        TaskStatus.values,
        map['status'] as String?,
        TaskStatus.notStarted,
      ),
      dueDate: due == null ? null : DateTime.parse(due),
      createdAt: DateTime.parse(map['createdAt'] as String),
      updatedAt: DateTime.parse(map['updatedAt'] as String),
      reminder: ReminderMapper.fromMap(map),
      completedAt: _fromMillis(map['completedAt']),
    );
  }

  static Map<String, Object?> toMap(
    int goalId,
    TaskInput input, {
    required DateTime createdAt,
    required DateTime updatedAt,
    DateTime? completedAt,
  }) {
    final due = input.dueDate;
    return {
      'goalId': goalId,
      'title': input.title.trim(),
      'description': input.description.trim(),
      'priority': input.priority.name,
      'status': input.status.name,
      'dueDate':
          due == null ? null : DateTime(due.year, due.month, due.day).toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      ...ReminderMapper.toMap(input.reminder),
      // Stored as milliseconds since the epoch: an exact moment in time that
      // is converted back to the device's local time when it is read.
      'completedAt': completedAt?.millisecondsSinceEpoch,
    };
  }

  static DateTime? _fromMillis(Object? value) =>
      value is int ? DateTime.fromMillisecondsSinceEpoch(value) : null;

  /// Unknown values fall back safely instead of crashing.
  static T _enumByName<T extends Enum>(
    List<T> values,
    String? name,
    T fallback,
  ) {
    for (final value in values) {
      if (value.name == name) return value;
    }
    return fallback;
  }
}
