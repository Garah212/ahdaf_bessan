import 'goal.dart';

/// Storage contract for goals. The UI only depends on this interface.
abstract interface class GoalsRepository {
  /// All goals, newest first.
  Future<List<Goal>> getAll();

  Future<Goal?> getById(int id);

  Future<Goal> create(GoalInput input);

  /// Keeps `createdAt` and refreshes `updatedAt`.
  Future<Goal> update(int id, GoalInput input);

  Future<void> delete(int id);
}
