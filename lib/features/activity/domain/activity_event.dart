enum ActivityType {
  goalCreated,
  goalCompleted,
  goalStatusChanged,
  goalDeleted,
  taskCreated,
  taskCompleted,
  taskStatusChanged,
  taskDeleted;

  bool get isGoal => name.startsWith('goal');
  bool get isTask => name.startsWith('task');
}

/// What happened, before it is stored (the time is added when saving).
class ActivityEventInput {
  const ActivityEventInput({
    required this.type,
    required this.itemId,
    required this.itemTitle,
    this.oldValue,
    this.newValue,
  });

  final ActivityType type;

  /// Id of the goal or task the event is about (it may be deleted later).
  final int itemId;

  /// The item's title at that moment, so the history stays readable after the
  /// item is renamed or deleted.
  final String itemTitle;

  /// For status changes: the previous and the new status (enum names).
  final String? oldValue;
  final String? newValue;
}

/// A stored history entry.
class ActivityEvent {
  const ActivityEvent({
    required this.id,
    required this.type,
    required this.itemId,
    required this.itemTitle,
    required this.oldValue,
    required this.newValue,
    required this.createdAt,
  });

  final int id;
  final ActivityType type;
  final int itemId;
  final String itemTitle;
  final String? oldValue;
  final String? newValue;

  /// Local device time.
  final DateTime createdAt;
}
