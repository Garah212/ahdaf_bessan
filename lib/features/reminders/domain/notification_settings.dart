/// App-wide notification preferences (saved in SharedPreferences).
class NotificationSettings {
  const NotificationSettings({
    this.masterEnabled = true,
    this.taskReminders = true,
    this.goalReminders = true,
    this.defaultMinutes = 9 * 60,
  });

  /// Turns every reminder on or off.
  final bool masterEnabled;
  final bool taskReminders;
  final bool goalReminders;

  /// Reminder time (minutes after midnight) for items without their own time.
  final int defaultMinutes;

  NotificationSettings copyWith({
    bool? masterEnabled,
    bool? taskReminders,
    bool? goalReminders,
    int? defaultMinutes,
  }) {
    return NotificationSettings(
      masterEnabled: masterEnabled ?? this.masterEnabled,
      taskReminders: taskReminders ?? this.taskReminders,
      goalReminders: goalReminders ?? this.goalReminders,
      defaultMinutes: defaultMinutes ?? this.defaultMinutes,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is NotificationSettings &&
      other.masterEnabled == masterEnabled &&
      other.taskReminders == taskReminders &&
      other.goalReminders == goalReminders &&
      other.defaultMinutes == defaultMinutes;

  @override
  int get hashCode =>
      Object.hash(masterEnabled, taskReminders, goalReminders, defaultMinutes);
}
