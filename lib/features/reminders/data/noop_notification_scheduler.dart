import '../domain/notification_scheduler.dart';

/// Used where scheduled notifications are not available (tests, web, iOS,
/// desktop). Every call is safe and does nothing.
class NoopNotificationScheduler implements NotificationScheduler {
  const NoopNotificationScheduler();

  @override
  Future<void> initialize() async {}

  @override
  Future<NotificationPermission> permissionStatus() async =>
      NotificationPermission.unsupported;

  @override
  Future<NotificationPermission> requestPermission() async =>
      NotificationPermission.unsupported;

  @override
  Future<void> schedule(ScheduledReminder reminder) async {}

  @override
  Future<void> cancel(int id) async {}

  @override
  Future<void> cancelAll() async {}

  @override
  Future<Set<int>> pendingIds() async => <int>{};
}
