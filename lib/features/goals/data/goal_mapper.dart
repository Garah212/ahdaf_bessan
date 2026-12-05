import '../../reminders/data/reminder_mapper.dart';
import '../domain/goal.dart';

/// Converts between [Goal] and database rows.
/// Enums are stored by name and dates as ISO-8601 text.
abstract final class GoalMapper {
  static Goal fromMap(Map<String, Object?> map) {
    return Goal(
      id: map['id'] as int,
      title: map['title'] as String,
      description: (map['description'] as String?) ?? '',
      category: _enumByName(
        GoalCategory.values,
        map['category'] as String?,
        GoalCategory.other,
      ),
      priority: _enumByName(
        GoalPriority.values,
        map['priority'] as String?,
        GoalPriority.medium,
      ),
      startDate: DateTime.parse(map['startDate'] as String),
      deadline: DateTime.parse(map['deadline'] as String),
      status: _enumByName(
        GoalStatus.values,
        map['status'] as String?,
        GoalStatus.notStarted,
      ),
      createdAt: DateTime.parse(map['createdAt'] as String),
      updatedAt: DateTime.parse(map['updatedAt'] as String),
      reminder: ReminderMapper.fromMap(map),
    );
  }

  static Map<String, Object?> toMap(
    GoalInput input, {
    required DateTime createdAt,
    required DateTime updatedAt,
  }) {
    return {
      'title': input.title.trim(),
      'description': input.description.trim(),
      'category': input.category.name,
      'priority': input.priority.name,
      'startDate': _dayOnly(input.startDate),
      'deadline': _dayOnly(input.deadline),
      'status': input.status.name,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      ...ReminderMapper.toMap(input.reminder),
    };
  }

  static String _dayOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day).toIso8601String();

  /// Unknown values (for example from a future app version) fall back safely.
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
