import 'task.dart';

/// Storage contract for tasks. The UI only depends on this interface.
abstract interface class TasksRepository {
  /// Every task of every goal.
  Future<List<Task>> getAll();

  Future<List<Task>> getByGoal(int goalId);

  Future<Task?> getById(int id);

  /// Throws if [goalId] does not refer to an existing goal.
  Future<Task> create(int goalId, TaskInput input);

  /// Keeps `goalId` and `createdAt`, refreshes `updatedAt`.
  Future<Task> update(int id, TaskInput input);

  Future<Task> setStatus(int id, TaskStatus status);

  Future<void> delete(int id);
}
