import '../../../core/database/app_database.dart';
import '../domain/activity_event.dart';
import '../domain/activity_repository.dart';
import 'activity_mapper.dart';

class SqliteActivityRepository implements ActivityRepository {
  SqliteActivityRepository(this._database, {DateTime Function()? now})
      : _now = now ?? DateTime.now;

  final AppDatabase _database;
  final DateTime Function() _now;

  static const String _table = 'activity_events';

  @override
  Future<ActivityEvent> add(ActivityEventInput input) async {
    final db = await _database.database;
    final createdAt = _now();
    final id = await db.insert(
      _table,
      ActivityMapper.toMap(input, createdAt: createdAt),
    );
    final rows = await db.query(_table, where: 'id = ?', whereArgs: [id]);
    return ActivityMapper.fromMap(rows.first);
  }

  @override
  Future<List<ActivityEvent>> getRecent({int limit = 200}) async {
    final db = await _database.database;
    final rows = await db.query(
      _table,
      orderBy: 'createdAt DESC, id DESC',
      limit: limit,
    );
    return rows.map(ActivityMapper.fromMap).toList();
  }
}
