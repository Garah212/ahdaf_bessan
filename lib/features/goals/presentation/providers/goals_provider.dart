import 'package:flutter/foundation.dart';

import '../../../activity/domain/activity_event.dart';
import '../../../activity/domain/activity_event_factory.dart';
import '../../../activity/domain/activity_repository.dart';
import '../../domain/goal.dart';
import '../../domain/goals_repository.dart';

enum GoalsLoadState { loading, ready, error }

/// Holds the stored goals and performs create/update/delete through the
/// repository. Write methods return `false` instead of throwing, so the UI
/// can show a friendly message. Successful changes are logged to the
/// activity history (when a recorder is given).
class GoalsProvider extends ChangeNotifier {
  GoalsProvider(this._repository, {ActivityRecorder? activity})
      : _activity = activity;

  final GoalsRepository _repository;
  final ActivityRecorder? _activity;

  List<Goal> _goals = const [];
  GoalsLoadState _state = GoalsLoadState.loading;

  List<Goal> get goals => _goals;
  GoalsLoadState get state => _state;
  bool get isLoading => _state == GoalsLoadState.loading;
  bool get hasError => _state == GoalsLoadState.error;

  Goal? byId(int id) {
    for (final goal in _goals) {
      if (goal.id == id) return goal;
    }
    return null;
  }

  Future<void> load() async {
    if (_state != GoalsLoadState.loading) {
      _state = GoalsLoadState.loading;
      notifyListeners();
    }
    try {
      _goals = await _repository.getAll();
      _state = GoalsLoadState.ready;
    } catch (_) {
      _state = GoalsLoadState.error;
    }
    notifyListeners();
  }

  Future<bool> add(GoalInput input) async {
    try {
      final created = await _repository.create(input);
      await _refresh();
      await _log(ActivityEventFactory.goalCreated(created));
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> update(int id, GoalInput input) async {
    final before = byId(id);
    try {
      final updated = await _repository.update(id, input);
      await _refresh();
      if (before != null) {
        await _log(ActivityEventFactory.goalUpdated(before, updated));
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> delete(int id) async {
    final before = byId(id);
    try {
      await _repository.delete(id);
      await _refresh();
      if (before != null) {
        await _log([ActivityEventFactory.goalDeleted(before)]);
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> _refresh() async {
    _goals = await _repository.getAll();
    _state = GoalsLoadState.ready;
    notifyListeners();
  }

  Future<void> _log(List<ActivityEventInput> events) async {
    final recorder = _activity;
    if (recorder == null) return;
    for (final event in events) {
      await recorder.record(event);
    }
  }
}
