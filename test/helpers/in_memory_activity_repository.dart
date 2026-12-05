import 'package:ahdafi/features/activity/domain/activity_event.dart';
import 'package:ahdafi/features/activity/domain/activity_repository.dart';

/// Fake activity history for tests.
class InMemoryActivityRepository implements ActivityRepository {
  InMemoryActivityRepository({DateTime Function()? now})
      : _now = now ?? DateTime.now;

  final DateTime Function() _now;
  final List<ActivityEvent> _events = [];
  int _nextId = 1;

  /// When true every call throws, to test error handling.
  bool failing = false;

  @override
  Future<ActivityEvent> add(ActivityEventInput input) async {
    if (failing) throw StateError('Repository failure');
    final event = ActivityEvent(
      id: _nextId++,
      type: input.type,
      itemId: input.itemId,
      itemTitle: input.itemTitle,
      oldValue: input.oldValue,
      newValue: input.newValue,
      createdAt: _now(),
    );
    _events.add(event);
    return event;
  }

  @override
  Future<List<ActivityEvent>> getRecent({int limit = 200}) async {
    if (failing) throw StateError('Repository failure');
    final sorted = List<ActivityEvent>.of(_events)
      ..sort((a, b) {
        final byTime = b.createdAt.compareTo(a.createdAt);
        return byTime != 0 ? byTime : b.id.compareTo(a.id);
      });
    return sorted.take(limit).toList();
  }
}
