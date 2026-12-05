enum NotificationPermission {
  /// Not checked yet.
  unknown,
  granted,
  denied,

  /// This platform cannot show scheduled notifications (anything but Android).
  unsupported,
}

/// One notification waiting to be shown at [when] (local device time).
class ScheduledReminder {
  const ScheduledReminder({
    required this.id,
    required this.when,
    required this.title,
    required this.body,
    required this.payload,
    required this.channelName,
    required this.channelDescription,
  });

  final int id;
  final DateTime when;
  final String title;
  final String body;

  /// For example `task:12` or `goal:3`.
  final String payload;
  final String channelName;
  final String channelDescription;

  @override
  bool operator ==(Object other) =>
      other is ScheduledReminder &&
      other.id == id &&
      other.when == when &&
      other.title == title &&
      other.body == body &&
      other.payload == payload &&
      other.channelName == channelName &&
      other.channelDescription == channelDescription;

  @override
  int get hashCode => Object.hash(
        id,
        when,
        title,
        body,
        payload,
        channelName,
        channelDescription,
      );
}

/// Contract for the device's notification system. The rest of the app only
/// depends on this interface, so it can be replaced in tests and on
/// platforms without support. Implementations must never throw.
abstract interface class NotificationScheduler {
  Future<void> initialize();

  Future<NotificationPermission> permissionStatus();

  /// Asks the user for permission (a system dialog on Android 13+).
  Future<NotificationPermission> requestPermission();

  /// Schedules (or replaces, when the id already exists) a notification.
  Future<void> schedule(ScheduledReminder reminder);

  Future<void> cancel(int id);

  Future<void> cancelAll();

  /// Ids of notifications that are scheduled and have not fired yet.
  Future<Set<int>> pendingIds();
}
