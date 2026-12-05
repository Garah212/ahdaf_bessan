import 'package:flutter/foundation.dart';

import '../../../activity/domain/activity_event.dart';
import '../../../activity/domain/activity_event_factory.dart';
import '../../../activity/domain/activity_repository.dart';
import '../../domain/goal_progress.dart';
import '../../domain/task.dart';
import '../../domain/tasks_repository.dart';

enum TasksLoadState { loading, ready, error }

/// Holds every stored task and performs create/update/status/delete through
/// the repository. Progress is calculated here from the tasks, so it updates
/// the moment a task changes. Write methods return `false` instead of
/// throwing, so the UI can show a friendly message.
class TasksProvider extends ChangeNotifier {
  TasksProvider(this._repository, {ActivityRecorder? activity})
      : _activity = activity;

  final TasksRepository _repository;
  final ActivityRecorder? _activity;

  List<Task> _tasks = const [];
  TasksLoadState _state = TasksLoadState.loading;

  /// Every stored task (used to schedule reminders).
  List<Task> get allTasks => _tasks;

  TasksLoadState get state => _state;
  bool get isLoading => _state == TasksLoadState.loading;
  bool get hasError => _state == TasksLoadState.error;

  Task? byId(int id) {
    for (final task in _tasks) {
      if (task.id == id) return task;
    }
    return null;
  }

  /// Tasks of one goal: open tasks first (earliest due date first, tasks
  /// without a due date last), then completed tasks.
  List<Task> tasksFor(int goalId) {
    final list = _tasks.where((t) => t.goalId == goalId).toList();
    list.sort((a, b) {
      if (a.isCompleted != b.isCompleted) return a.isCompleted ? 1 : -1;
      final dueA = a.dueDate;
      final dueB = b.dueDate;
      if (dueA != null && dueB != null) {
        final byDue = dueA.compareTo(dueB);
        if (byDue != 0) return byDue;
      } else if (dueA != null) {
        return -1;
      } else if (dueB != null) {
        return 1;
      }
      final byCreated = a.createdAt.compareTo(b.createdAt);
      return byCreated != 0 ? byCreated : a.id.compareTo(b.id);
    });
    return list;
  }

  GoalProgress progressFor(int goalId) =>
      GoalProgress.fromTasks(_tasks.where((t) => t.goalId == goalId));

  Future<void> load() async {
    if (_state != TasksLoadState.loading) {
      _state = TasksLoadState.loading;
      notifyListeners();
    }
    try {
      _tasks = await _repository.getAll();
      _state = TasksLoadState.ready;
    } catch (_) {
      _state = TasksLoadState.error;
    }
    notifyListeners();
  }

  Future<bool> add(int goalId, TaskInput input) async {
    try {
      final created = await _repository.create(goalId, input);
      await _refresh();
      await _log(ActivityEventFactory.taskCreated(created));
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> update(int id, TaskInput input) async {
    final before = byId(id);
    try {
      final updated = await _repository.update(id, input);
      await _refresh();
      if (before != null) {
        await _log(ActivityEventFactory.taskUpdated(before, updated));
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> setStatus(int id, TaskStatus status) async {
    final before = byId(id);
    try {
      final updated = await _repository.setStatus(id, status);
      await _refresh();
      if (before != null) {
        await _log(ActivityEventFactory.taskUpdated(before, updated));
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
        await _log([ActivityEventFactory.taskDeleted(before)]);
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> _refresh() async {
    _tasks = await _repository.getAll();
    _state = TasksLoadState.ready;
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
