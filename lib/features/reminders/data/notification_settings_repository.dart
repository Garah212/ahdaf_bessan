import 'package:shared_preferences/shared_preferences.dart';

import '../domain/notification_settings.dart';

/// Saves the notification preferences so they survive an app restart.
class NotificationSettingsRepository {
  NotificationSettingsRepository(this._prefs);

  final SharedPreferences _prefs;

  static const String masterKey = 'notifications.enabled';
  static const String tasksKey = 'notifications.tasks';
  static const String goalsKey = 'notifications.goals';
  static const String minutesKey = 'notifications.minutes';

  NotificationSettings load() {
    const defaults = NotificationSettings();
    final minutes = _prefs.getInt(minutesKey);
    return NotificationSettings(
      masterEnabled: _prefs.getBool(masterKey) ?? defaults.masterEnabled,
      taskReminders: _prefs.getBool(tasksKey) ?? defaults.taskReminders,
      goalReminders: _prefs.getBool(goalsKey) ?? defaults.goalReminders,
      defaultMinutes: minutes != null && minutes >= 0 && minutes < 24 * 60
          ? minutes
          : defaults.defaultMinutes,
    );
  }

  Future<void> save(NotificationSettings settings) async {
    await Future.wait([
      _prefs.setBool(masterKey, settings.masterEnabled),
      _prefs.setBool(tasksKey, settings.taskReminders),
      _prefs.setBool(goalsKey, settings.goalReminders),
      _prefs.setInt(minutesKey, settings.defaultMinutes),
    ]);
  }
}
