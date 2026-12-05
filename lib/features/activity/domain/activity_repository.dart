import 'activity_event.dart';

/// Storage contract for the activity history.
abstract interface class ActivityRepository {
  /// Stores an event, stamped with the current time.
  Future<ActivityEvent> add(ActivityEventInput input);

  /// The newest events first.
  Future<List<ActivityEvent>> getRecent({int limit = 200});
}

/// What the goal and task providers use to log events. Logging must never
/// break the action that triggered it, so implementations never throw.
abstract interface class ActivityRecorder {
  Future<void> record(ActivityEventInput input);
}
