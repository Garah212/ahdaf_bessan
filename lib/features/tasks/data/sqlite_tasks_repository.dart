import '../../../core/database/app_database.dart';
import '../domain/task.dart';
import '../domain/task_completion.dart';
import '../domain/tasks_repository.dart';
import 'task_mapper.dart';

class SqliteTasksRepository implements TasksRepository {
  SqliteTasksRepository(this._database);

  final AppDatabase _database;

  static const String _table = 'tasks';

  @override
  Future<List<Task>> getAll() async {
    final db = await _database.database;
    final rows = await db.query(_table, orderBy: 'createdAt ASC, id ASC');
    return rows.map(TaskMapper.fromMap).toList();
  }

  @override
  Future<List<Task>> getByGoal(int goalId) async {
    final db = await _database.database;
    final rows = await db.query(
      _table,
      where: 'goalId = ?',
      whereArgs: [goalId],
      orderBy: 'createdAt ASC, id ASC',
    );
    return rows.map(TaskMapper.fromMap).toList();
  }

  @override
  Future<Task?> getById(int id) async {
    final db = await _database.database;
    final rows = await db.query(
      _table,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isEmpty ? null : TaskMapper.fromMap(rows.first);
  }

  @override
  Future<Task> create(int goalId, TaskInput input) async {
    final db = await _database.database;
    final now = DateTime.now();
    // The foreign key rejects a goalId that does not exist.
    final id = await db.insert(
      _table,
      TaskMapper.toMap(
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
      ),
    );
    return (await getById(id))!;
  }

  @override
  Future<Task> update(int id, TaskInput input) async {
    final existing = await getById(id);
    if (existing == null) throw StateError('Task $id does not exist');
    final db = await _database.database;
    final now = DateTime.now();
    await db.update(
      _table,
      TaskMapper.toMap(
        existing.goalId,
        input,
        createdAt: existing.createdAt,
        updatedAt: now,
        completedAt: resolveCompletedAt(
          previousStatus: existing.status,
          previousCompletedAt: existing.completedAt,
          nextStatus: input.status,
          now: now,
        ),
      ),
      where: 'id = ?',
      whereArgs: [id],
    );
    return (await getById(id))!;
  }

  @override
  Future<Task> setStatus(int id, TaskStatus status) async {
    final existing = await getById(id);
    if (existing == null) throw StateError('Task $id does not exist');
    final db = await _database.database;
    final now = DateTime.now();
    final completedAt = resolveCompletedAt(
      previousStatus: existing.status,
      previousCompletedAt: existing.completedAt,
      nextStatus: status,
      now: now,
    );
    await db.update(
      _table,
      {
        'status': status.name,
        'updatedAt': now.toIso8601String(),
        'completedAt': completedAt?.millisecondsSinceEpoch,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
    return (await getById(id))!;
  }

  @override
  Future<void> delete(int id) async {
    final db = await _database.database;
    await db.delete(_table, where: 'id = ?', whereArgs: [id]);
  }
}
