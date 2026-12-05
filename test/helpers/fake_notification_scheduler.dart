import 'package:ahdafi/features/reminders/domain/notification_scheduler.dart';

/// Records what would be scheduled on the device.
class FakeNotificationScheduler implements NotificationScheduler {
  FakeNotificationScheduler({
    this.permission = NotificationPermission.granted,
    this.grantOnRequest = true,
  });

  NotificationPermission permission;

  /// What happens when the user is asked for permission.
  bool grantOnRequest;

  final Map<int, ScheduledReminder> scheduled = {};
  int scheduleCalls = 0;
  int cancelAllCalls = 0;
  int permissionRequests = 0;

  @override
  Future<void> initialize() async {}

  @override
  Future<NotificationPermission> permissionStatus() async => permission;

  @override
  Future<NotificationPermission> requestPermission() async {
    permissionRequests++;
    if (permission == NotificationPermission.denied ||
        permission == NotificationPermission.unknown) {
      permission = grantOnRequest
          ? NotificationPermission.granted
          : NotificationPermission.denied;
    }
    return permission;
  }

  @override
  Future<void> schedule(ScheduledReminder reminder) async {
    scheduleCalls++;
    scheduled[reminder.id] = reminder; // Same id replaces: no duplicates.
  }

  @override
  Future<void> cancel(int id) async => scheduled.remove(id);

  @override
  Future<void> cancelAll() async {
    cancelAllCalls++;
    scheduled.clear();
  }

  @override
  Future<Set<int>> pendingIds() async => scheduled.keys.toSet();
}
