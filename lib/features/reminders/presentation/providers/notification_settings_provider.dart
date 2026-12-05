import 'package:flutter/foundation.dart';

import '../../data/notification_settings_repository.dart';
import '../../domain/notification_scheduler.dart';
import '../../domain/notification_settings.dart';

/// Holds the notification preferences and the system permission state.
/// Preferences are saved immediately; permission is asked from the user only
/// when they turn something on (never silently at start-up).
class NotificationSettingsProvider extends ChangeNotifier {
  NotificationSettingsProvider(this._repository, this._scheduler)
      : _settings = _repository.load();

  final NotificationSettingsRepository _repository;
  final NotificationScheduler _scheduler;

  NotificationSettings _settings;
  NotificationPermission _permission = NotificationPermission.unknown;

  NotificationSettings get settings => _settings;
  NotificationPermission get permission => _permission;

  /// Reminders can actually appear: switched on and allowed by Android.
  bool get canNotify =>
      _settings.masterEnabled && _permission == NotificationPermission.granted;

  /// Reads the current permission (call at start-up and when the app resumes,
  /// because the user can change it in the system settings).
  Future<void> refreshPermission() async {
    final current = await _scheduler.permissionStatus();
    if (current != _permission) {
      _permission = current;
      notifyListeners();
    }
  }

  Future<void> requestPermission() async {
    _permission = await _scheduler.requestPermission();
    notifyListeners();
  }

  /// Asks for permission unless it is already granted or not applicable.
  Future<void> ensurePermission() async {
    await refreshPermission();
    if (_permission == NotificationPermission.denied ||
        _permission == NotificationPermission.unknown) {
      await requestPermission();
    }
  }

  Future<void> setMasterEnabled(bool value) async {
    await _update(_settings.copyWith(masterEnabled: value));
    if (value) await ensurePermission();
  }

  Future<void> setTaskReminders(bool value) =>
      _update(_settings.copyWith(taskReminders: value));

  Future<void> setGoalReminders(bool value) =>
      _update(_settings.copyWith(goalReminders: value));

  Future<void> setDefaultMinutes(int minutes) =>
      _update(_settings.copyWith(defaultMinutes: minutes));

  Future<void> _update(NotificationSettings next) async {
    if (next == _settings) return;
    _settings = next;
    notifyListeners();
    await _repository.save(next);
  }
}
