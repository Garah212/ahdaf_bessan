import '../domain/activity_event.dart';

/// Converts between [ActivityEvent] and database rows. The time is stored as
/// milliseconds since the epoch (an exact moment, sorted numerically) and is
/// shown in the device's local time.
abstract final class ActivityMapper {
  static ActivityEvent fromMap(Map<String, Object?> map) {
    final typeName = map['type'] as String?;
    return ActivityEvent(
      id: map['id'] as int,
      type: ActivityType.values.firstWhere(
        (type) => type.name == typeName,
        orElse: () => ActivityType.goalStatusChanged,
      ),
      itemId: map['itemId'] as int,
      itemTitle: (map['itemTitle'] as String?) ?? '',
      oldValue: map['oldValue'] as String?,
      newValue: map['newValue'] as String?,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] as int),
    );
  }

  static Map<String, Object?> toMap(
    ActivityEventInput input, {
    required DateTime createdAt,
  }) {
    return {
      'type': input.type.name,
      'itemId': input.itemId,
      'itemTitle': input.itemTitle,
      'oldValue': input.oldValue,
      'newValue': input.newValue,
      'createdAt': createdAt.millisecondsSinceEpoch,
    };
  }
}
