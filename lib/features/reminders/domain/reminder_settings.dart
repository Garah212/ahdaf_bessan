/// Reminder options stored with a goal or a task.
class ReminderSettings {
  const ReminderSettings({
    this.enabled = false,
    this.dayBefore = true,
    this.onDate = true,
    this.minutesOfDay,
  });

  /// No reminders (used for data created before reminders existed).
  static const ReminderSettings off = ReminderSettings();

  /// Default for new goals and tasks: both reminders on, default time.
  static const ReminderSettings standard = ReminderSettings(enabled: true);

  final bool enabled;

  /// Remind one day before the due date or deadline.
  final bool dayBefore;

  /// Remind on the due date or deadline.
  final bool onDate;

  /// Own reminder time as minutes after midnight (0–1439).
  /// Null means "use the default time from the notification settings".
  final int? minutesOfDay;

  ReminderSettings copyWith({
    bool? enabled,
    bool? dayBefore,
    bool? onDate,
    int? minutesOfDay,
    bool useDefaultTime = false,
  }) {
    return ReminderSettings(
      enabled: enabled ?? this.enabled,
      dayBefore: dayBefore ?? this.dayBefore,
      onDate: onDate ?? this.onDate,
      minutesOfDay: useDefaultTime ? null : (minutesOfDay ?? this.minutesOfDay),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ReminderSettings &&
      other.enabled == enabled &&
      other.dayBefore == dayBefore &&
      other.onDate == onDate &&
      other.minutesOfDay == minutesOfDay;

  @override
  int get hashCode => Object.hash(enabled, dayBefore, onDate, minutesOfDay);
}
