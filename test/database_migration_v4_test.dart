import 'dart:io';

import 'package:ahdafi/core/database/app_database.dart';
import 'package:ahdafi/features/activity/data/sqlite_activity_repository.dart';
import 'package:ahdafi/features/activity/domain/activity_event.dart';
import 'package:ahdafi/features/goals/data/sqlite_goals_repository.dart';
import 'package:ahdafi/features/reminders/domain/reminder_settings.dart';
import 'package:ahdafi/features/tasks/data/sqlite_tasks_repository.dart';
import 'package:ahdafi/features/tasks/domain/task.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// The database exactly as the Phase 5 app left it (version 3).
Future<void> _createVersionThreeSchema(Database db) async {
  await db.execute('''
    CREATE TABLE goals (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      title TEXT NOT NULL,
      description TEXT NOT NULL DEFAULT '',
      category TEXT NOT NULL,
      priority TEXT NOT NULL,
      startDate TEXT NOT NULL,
      deadline TEXT NOT NULL,
      status TEXT NOT NULL,
      createdAt TEXT NOT NULL,
      updatedAt TEXT NOT NULL
    )
  ''');
  await db.execute('''
    CREATE TABLE tasks (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      goalId INTEGER NOT NULL,
      title TEXT NOT NULL,
      description TEXT NOT NULL DEFAULT '',
      priority TEXT NOT NULL,
      status TEXT NOT NULL,
      dueDate TEXT,
      createdAt TEXT NOT NULL,
      updatedAt TEXT NOT NULL,
      FOREIGN KEY (goalId) REFERENCES goals (id) ON DELETE CASCADE
    )
  ''');
  for (final table in ['goals', 'tasks']) {
    await db.execute('ALTER TABLE $table ADD COLUMN reminderEnabled INTEGER NOT NULL DEFAULT 0');
    await db.execute('ALTER TABLE $table ADD COLUMN reminderDayBefore INTEGER NOT NULL DEFAULT 1');
    await db.execute('ALTER TABLE $table ADD COLUMN reminderOnDate INTEGER NOT NULL DEFAULT 1');
    await db.execute('ALTER TABLE $table ADD COLUMN reminderMinutes INTEGER');
  }
}

Future<bool> _tableExists(Database db, String name) async {
  final rows = await db.rawQuery(
    "SELECT name FROM sqlite_master WHERE type = 'table' AND name = ?",
    [name],
  );
  return rows.isNotEmpty;
}

Future<Set<String>> _columns(Database db, String table) async {
  final rows = await db.rawQuery('PRAGMA table_info($table)');
  return rows.map((row) => row['name'] as String).toSet();
}

Future<Set<String>> _indexes(Database db, String table) async {
  final rows = await db.rawQuery('PRAGMA index_list($table)');
  return rows.map((row) => row['name'] as String).toSet();
}

void main() {
  late Directory directory;
  late String path;

  setUpAll(sqfliteFfiInit);

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('ahdafi_migration_v4');
    path = p.join(directory.path, 'ahdafi.db');
  });

  tearDown(() async {
    if (await directory.exists()) await directory.delete(recursive: true);
  });

  /// Two goals and two tasks (one completed) saved by the Phase 5 app, with
  /// reminder settings on the first goal and the first task.
  Future<void> createVersionThreeDatabase() async {
    final db = await databaseFactoryFfi.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 3,
        onCreate: (db, version) async {
          await _createVersionThreeSchema(db);
          for (final (title, enabled, minutes) in [
            ('Run a 10k', 1, 450),
            ('Read 12 books', 0, null),
          ]) {
            await db.insert('goals', {
              'title': title,
              'description': 'Saved before the upgrade',
              'category': 'health',
              'priority': 'high',
              'startDate': DateTime(2026, 1, 1).toIso8601String(),
              'deadline': DateTime(2026, 12, 31).toIso8601String(),
              'status': 'inProgress',
              'createdAt': DateTime(2026, 1, 1, 9).toIso8601String(),
              'updatedAt': DateTime(2026, 1, 2, 9).toIso8601String(),
              'reminderEnabled': enabled,
              'reminderDayBefore': 0,
              'reminderOnDate': 1,
              'reminderMinutes': minutes,
            });
          }
          for (final (title, status, enabled) in [
            ('Buy shoes', 'completed', 1),
            ('Run 5 km', 'inProgress', 0),
          ]) {
            await db.insert('tasks', {
              'goalId': 1,
              'title': title,
              'description': 'Saved before the upgrade',
              'priority': 'high',
              'status': status,
              'dueDate': DateTime(2026, 3, 1).toIso8601String(),
              'createdAt': DateTime(2026, 1, 3, 9).toIso8601String(),
              // A recent update time must never become a completion date.
              'updatedAt': DateTime(2026, 6, 9, 18).toIso8601String(),
              'reminderEnabled': enabled,
              'reminderDayBefore': 1,
              'reminderOnDate': 0,
              'reminderMinutes': 600,
            });
          }
        },
      ),
    );
    await db.close();
  }

  test('the current version adds completion dates and activity history', () {
    expect(AppDatabase.version, 4);
  });

  group('upgrade from version 3 (Phase 5)', () {
    test('keeps every goal and task', () async {
      await createVersionThreeDatabase();

      final appDatabase = AppDatabase(factory: databaseFactoryFfi, path: path);
      final db = await appDatabase.database;

      expect(await db.getVersion(), 4);
      final goals = await db.query('goals', orderBy: 'id');
      final tasks = await db.query('tasks', orderBy: 'id');
      expect(goals.map((g) => g['title']), ['Run a 10k', 'Read 12 books']);
      expect(goals.first['description'], 'Saved before the upgrade');
      expect(tasks.map((t) => t['title']), ['Buy shoes', 'Run 5 km']);
      expect(tasks.first['status'], 'completed');
      expect(tasks.first['goalId'], 1);
      await appDatabase.close();
    });

    test('keeps the reminder settings', () async {
      await createVersionThreeDatabase();
      final appDatabase = AppDatabase(factory: databaseFactoryFfi, path: path);

      final goals = await SqliteGoalsRepository(appDatabase).getAll();
      final tasks = await SqliteTasksRepository(appDatabase).getAll();

      final run = goals.firstWhere((g) => g.title == 'Run a 10k');
      expect(
        run.reminder,
        const ReminderSettings(
          enabled: true,
          dayBefore: false,
          onDate: true,
          minutesOfDay: 450,
        ),
      );
      final shoes = tasks.firstWhere((t) => t.title == 'Buy shoes');
      expect(
        shoes.reminder,
        const ReminderSettings(
          enabled: true,
          dayBefore: true,
          onDate: false,
          minutesOfDay: 600,
        ),
      );
      await appDatabase.close();
    });

    test('adds the completion date column without inventing dates', () async {
      await createVersionThreeDatabase();
      final appDatabase = AppDatabase(factory: databaseFactoryFfi, path: path);
      final db = await appDatabase.database;

      expect(await _columns(db, 'tasks'), contains('completedAt'));
      for (final row in await db.query('tasks')) {
        expect(row['completedAt'], isNull);
      }

      final tasks = await SqliteTasksRepository(appDatabase).getAll();
      final shoes = tasks.firstWhere((t) => t.title == 'Buy shoes');
      expect(shoes.isCompleted, isTrue);
      expect(shoes.completedAt, isNull); // Unknown, not guessed from updatedAt.
      await appDatabase.close();
    });

    test('creates an empty activity table with indexes', () async {
      await createVersionThreeDatabase();
      final appDatabase = AppDatabase(factory: databaseFactoryFfi, path: path);
      final db = await appDatabase.database;

      expect(await _tableExists(db, 'activity_events'), isTrue);
      expect(await db.query('activity_events'), isEmpty);
      expect(
        await _indexes(db, 'activity_events'),
        contains('idx_activity_createdAt'),
      );
      expect(await _indexes(db, 'tasks'), contains('idx_tasks_completedAt'));
      await appDatabase.close();
    });

    test('the upgraded database works with the new features', () async {
      await createVersionThreeDatabase();
      final appDatabase = AppDatabase(factory: databaseFactoryFfi, path: path);
      final tasks = SqliteTasksRepository(appDatabase);
      final activity = SqliteActivityRepository(appDatabase);

      final open = (await tasks.getAll()).firstWhere((t) => t.title == 'Run 5 km');
      final done = await tasks.setStatus(open.id, TaskStatus.completed);
      expect(done.completedAt, isNotNull);

      await activity.add(
        ActivityEventInput(
          type: ActivityType.taskCompleted,
          itemId: done.id,
          itemTitle: done.title,
        ),
      );
      expect((await activity.getRecent()).single.itemTitle, 'Run 5 km');
      await appDatabase.close();
    });

    test('reopening the upgraded database keeps everything', () async {
      await createVersionThreeDatabase();

      final first = AppDatabase(factory: databaseFactoryFfi, path: path);
      await SqliteActivityRepository(first).add(
        const ActivityEventInput(
          type: ActivityType.goalCreated,
          itemId: 1,
          itemTitle: 'Run a 10k',
        ),
      );
      await first.close();

      final second = AppDatabase(factory: databaseFactoryFfi, path: path);
      final db = await second.database;
      expect(await db.getVersion(), 4);
      expect((await db.query('goals')).length, 2);
      expect((await db.query('tasks')).length, 2);
      expect((await db.query('activity_events')).length, 1);
      await second.close();
    });
  });

  test('a brand new database has every table and column', () async {
    final appDatabase = AppDatabase(factory: databaseFactoryFfi, path: path);
    final db = await appDatabase.database;

    expect(await db.getVersion(), 4);
    expect(await _tableExists(db, 'goals'), isTrue);
    expect(await _tableExists(db, 'tasks'), isTrue);
    expect(await _tableExists(db, 'activity_events'), isTrue);
    expect(await _columns(db, 'tasks'), contains('completedAt'));
    await appDatabase.close();
  });
}
