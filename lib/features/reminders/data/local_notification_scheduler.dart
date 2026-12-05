import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../domain/notification_scheduler.dart';

/// Android implementation based on flutter_local_notifications.
///
/// * Works offline: everything is scheduled on the device.
/// * Uses `inexactAllowWhileIdle`, so no exact-alarm permission is needed.
///   Android may deliver a reminder a few minutes late to save battery.
/// * The local date and time are turned into an exact moment in time
///   (via [DateTime], which knows the device's time zone and daylight
///   saving), so the reminder fires at the right local time.
/// * Every call is wrapped in try/catch: a notification problem must never
///   crash the app.
class LocalNotificationScheduler implements NotificationScheduler {
  LocalNotificationScheduler({FlutterLocalNotificationsPlugin? plugin})
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _ready = false;

  static const String _channelId = 'ahdafi_reminders';

  bool get _supported => !kIsWeb && Platform.isAndroid;

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

  @override
  Future<void> initialize() async {
    if (!_supported) return;
    try {
      const settings = InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      );
      await _plugin.initialize(settings);
      _ready = true;
    } catch (error) {
      debugPrint('Notifications could not be initialised: $error');
    }
  }

  @override
  Future<NotificationPermission> permissionStatus() async {
    if (!_supported) return NotificationPermission.unsupported;
    if (!_ready) return NotificationPermission.denied;
    try {
      final enabled = await _android?.areNotificationsEnabled();
      return enabled == true
          ? NotificationPermission.granted
          : NotificationPermission.denied;
    } catch (_) {
      return NotificationPermission.denied;
    }
  }

  @override
  Future<NotificationPermission> requestPermission() async {
    if (!_supported) return NotificationPermission.unsupported;
    if (!_ready) return NotificationPermission.denied;
    try {
      await _android?.requestNotificationsPermission();
    } catch (error) {
      debugPrint('Notification permission request failed: $error');
    }
    return permissionStatus();
  }

  @override
  Future<void> schedule(ScheduledReminder reminder) async {
    if (!_supported || !_ready) return;
    try {
      await _plugin.zonedSchedule(
        reminder.id,
        reminder.title,
        reminder.body,
        tz.TZDateTime.from(reminder.when, tz.UTC),
        NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId,
            reminder.channelName,
            channelDescription: reminder.channelDescription,
            importance: Importance.high,
            priority: Priority.high,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: reminder.payload,
      );
    } catch (error) {
      debugPrint('Could not schedule reminder ${reminder.id}: $error');
    }
  }

  @override
  Future<void> cancel(int id) async {
    if (!_supported || !_ready) return;
    try {
      await _plugin.cancel(id);
    } catch (error) {
      debugPrint('Could not cancel reminder $id: $error');
    }
  }

  @override
  Future<void> cancelAll() async {
    if (!_supported || !_ready) return;
    try {
      await _plugin.cancelAll();
    } catch (error) {
      debugPrint('Could not cancel reminders: $error');
    }
  }

  @override
  Future<Set<int>> pendingIds() async {
    if (!_supported || !_ready) return <int>{};
    try {
      final pending = await _plugin.pendingNotificationRequests();
      return pending.map((request) => request.id).toSet();
    } catch (_) {
      return <int>{};
    }
  }
}
