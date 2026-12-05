import '../../../core/database/app_database.dart';
import '../domain/goal.dart';
import '../domain/goals_repository.dart';
import 'goal_mapper.dart';

class SqliteGoalsRepository implements GoalsRepository {
  SqliteGoalsRepository(this._database);

  final AppDatabase _database;

  static const String _table = 'goals';

  @override
  Future<List<Goal>> getAll() async {
    final db = await _database.database;
    final rows = await db.query(_table, orderBy: 'createdAt DESC, id DESC');
    return rows.map(GoalMapper.fromMap).toList();
  }

  @override
  Future<Goal?> getById(int id) async {
    final db = await _database.database;
    final rows = await db.query(
      _table,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isEmpty ? null : GoalMapper.fromMap(rows.first);
  }

  @override
  Future<Goal> create(GoalInput input) async {
    final db = await _database.database;
    final now = DateTime.now();
    final id = await db.insert(
      _table,
      GoalMapper.toMap(input, createdAt: now, updatedAt: now),
    );
    return (await getById(id))!;
  }

  @override
  Future<Goal> update(int id, GoalInput input) async {
    final existing = await getById(id);
    if (existing == null) throw StateError('Goal $id does not exist');
    final db = await _database.database;
    await db.update(
      _table,
      GoalMapper.toMap(
        input,
        createdAt: existing.createdAt,
        updatedAt: DateTime.now(),
      ),
      where: 'id = ?',
      whereArgs: [id],
    );
    return (await getById(id))!;
  }

  @override
  Future<void> delete(int id) async {
    final db = await _database.database;
    // A goal's tasks are removed with it (also enforced by the foreign key).
    await db.transaction((txn) async {
      await txn.delete('tasks', where: 'goalId = ?', whereArgs: [id]);
      await txn.delete(_table, where: 'id = ?', whereArgs: [id]);
    });
  }
}
