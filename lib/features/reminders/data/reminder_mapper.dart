import '../domain/reminder_settings.dart';

/// Converts [ReminderSettings] to and from the reminder columns that the
/// `goals` and `tasks` tables share.
abstract final class ReminderMapper {
  static ReminderSettings fromMap(Map<String, Object?> map) {
    final minutes = map['reminderMinutes'] as int?;
    return ReminderSettings(
      enabled: _flag(map['reminderEnabled'], false),
      dayBefore: _flag(map['reminderDayBefore'], true),
      onDate: _flag(map['reminderOnDate'], true),
      // An invalid value falls back to the default time.
      minutesOfDay: minutes != null && minutes >= 0 && minutes < 24 * 60
          ? minutes
          : null,
    );
  }

  static Map<String, Object?> toMap(ReminderSettings settings) {
    return {
      'reminderEnabled': settings.enabled ? 1 : 0,
      'reminderDayBefore': settings.dayBefore ? 1 : 0,
      'reminderOnDate': settings.onDate ? 1 : 0,
      'reminderMinutes': settings.minutesOfDay,
    };
  }

  static bool _flag(Object? value, bool fallback) =>
      value == null ? fallback : value == 1;
}
