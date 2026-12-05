import 'package:ahdafi/features/goals/domain/goals_repository.dart';
import 'package:ahdafi/features/tasks/domain/task.dart';
import 'package:ahdafi/features/tasks/domain/task_completion.dart';
import 'package:ahdafi/features/tasks/domain/tasks_repository.dart';

/// Fake task repository for widget and provider tests.
/// Like the real database, it only returns tasks whose goal still exists
/// and refuses to create tasks for a goal that does not exist.
class InMemoryTasksRepository implements TasksRepository {
  InMemoryTasksRepository(
    this._goals, {
    Iterable<(int, TaskInput)> seed = const [],
  }) {
    for (final (goalId, input) in seed) {
      _insert(goalId, input);
    }
  }

  final GoalsRepository _goals;
  final List<Task> _tasks = [];
  int _nextId = 1;

  /// When true every call throws, to test error handling.
  bool failing = false;

  void _check() {
    if (failing) throw StateError('Repository failure');
  }

  Task _insert(int goalId, TaskInput input) {
    final now = DateTime.now();
    final task = _build(
      _nextId++,
      goalId,
      input,
      createdAt: now,
      updatedAt: now,
      completedAt: resolveCompletedAt(
        previousStatus: null,
        previousCompletedAt: null,
        nextStatus: input.status,
        now: now,
      ),
    );
    _tasks.add(task);
    return task;
  }

  static Task _build(
    int id,
    int goalId,
    TaskInput input, {
    required DateTime createdAt,
    required DateTime updatedAt,
    DateTime? completedAt,
  }) {
    return Task(
      id: id,
      goalId: goalId,
      title: input.title,
      description: input.description,
      priority: input.priority,
      status: input.status,
      dueDate: input.dueDate,
      createdAt: createdAt,
      updatedAt: updatedAt,
      reminder: input.reminder,
      completedAt: completedAt,
    );
  }

  @override
  Future<List<Task>> getAll() async {
    _check();
    final goalIds = (await _goals.getAll()).map((g) => g.id).toSet();
    final result = _tasks.where((t) => goalIds.contains(t.goalId)).toList();
    result.sort((a, b) {
      final byDate = a.createdAt.compareTo(b.createdAt);
      return byDate != 0 ? byDate : a.id.compareTo(b.id);
    });
    return result;
  }

  @override
  Future<List<Task>> getByGoal(int goalId) async {
    final all = await getAll();
    return all.where((t) => t.goalId == goalId).toList();
  }

  @override
  Future<Task?> getById(int id) async {
    _check();
    for (final task in _tasks) {
      if (task.id == id) return task;
    }
    return null;
  }

  @override
  Future<Task> create(int goalId, TaskInput input) async {
    _check();
    if (await _goals.getById(goalId) == null) {
      throw StateError('Goal $goalId does not exist');
    }
    return _insert(goalId, input);
  }

  @override
  Future<Task> update(int id, TaskInput input) async {
    _check();
    final index = _tasks.indexWhere((t) => t.id == id);
    if (index < 0) throw StateError('Task $id does not exist');
    final old = _tasks[index];
    final now = DateTime.now();
    final updated = _build(
      id,
      old.goalId,
      input,
      createdAt: old.createdAt,
      updatedAt: now,
      completedAt: resolveCompletedAt(
        previousStatus: old.status,
        previousCompletedAt: old.completedAt,
        nextStatus: input.status,
        now: now,
      ),
    );
    _tasks[index] = updated;
    return updated;
  }

  @override
  Future<Task> setStatus(int id, TaskStatus status) async {
    _check();
    final index = _tasks.indexWhere((t) => t.id == id);
    if (index < 0) throw StateError('Task $id does not exist');
    return update(id, _tasks[index].toInput().withStatus(status));
  }

  @override
  Future<void> delete(int id) async {
    _check();
    _tasks.removeWhere((t) => t.id == id);
  }
}

extension on TaskInput {
  TaskInput withStatus(TaskStatus status) => TaskInput(
        title: title,
        description: description,
        priority: priority,
        status: status,
        dueDate: dueDate,
        reminder: reminder,
      );
}

/// Three tasks for goal 3 ("Exercise three times a week" in
/// [seedGoalInputs]): 1 of 3 completed.
List<(int, TaskInput)> seedTasks() => const [
      (
        3,
        TaskInput(
          title: 'Buy running shoes',
          priority: TaskPriority.low,
          status: TaskStatus.completed,
        ),
      ),
      (
        3,
        TaskInput(
          title: 'Run 5 km',
          priority: TaskPriority.high,
          status: TaskStatus.inProgress,
        ),
      ),
      (
        3,
        TaskInput(
          title: 'Join a gym',
          priority: TaskPriority.medium,
          status: TaskStatus.notStarted,
        ),
      ),
    ];
