import 'package:flutter/foundation.dart';

import '../../domain/activity_event.dart';
import '../../domain/activity_repository.dart';

enum ActivityLoadState { loading, ready, error }

/// Holds the activity history (newest first) and records new events.
/// Goals and tasks providers call [record]; it never throws, so logging can
/// never make a goal or task action fail.
class ActivityProvider extends ChangeNotifier implements ActivityRecorder {
  ActivityProvider(this._repository, {this.limit = 200});

  final ActivityRepository _repository;

  /// How many of the newest events are kept in memory.
  final int limit;

  List<ActivityEvent> _events = const [];
  ActivityLoadState _state = ActivityLoadState.loading;

  /// Newest first.
  List<ActivityEvent> get events => _events;
  ActivityLoadState get state => _state;
  bool get isLoading => _state == ActivityLoadState.loading;
  bool get hasError => _state == ActivityLoadState.error;

  Future<void> load() async {
    if (_state != ActivityLoadState.loading) {
      _state = ActivityLoadState.loading;
      notifyListeners();
    }
    try {
      _events = await _repository.getRecent(limit: limit);
      _state = ActivityLoadState.ready;
    } catch (_) {
      _state = ActivityLoadState.error;
    }
    notifyListeners();
  }

  @override
  Future<void> record(ActivityEventInput input) async {
    try {
      final event = await _repository.add(input);
      final next = [event, ..._events];
      _events = next.length > limit ? next.sublist(0, limit) : next;
      notifyListeners();
    } catch (_) {
      // The history is optional; the user's action has already succeeded.
    }
  }
}
