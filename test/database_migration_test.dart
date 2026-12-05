import 'dart:io';

import 'package:ahdafi/core/database/app_database.dart';
import 'package:ahdafi/features/goals/data/sqlite_goals_repository.dart';
import 'package:ahdafi/features/goals/domain/goal.dart';
import 'package:ahdafi/features/reminders/domain/reminder_settings.dart';
import 'package:ahdafi/features/tasks/data/sqlite_tasks_repository.dart';
import 'package:ahdafi/features/tasks/domain/task.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// The `goals` table as created by Phase 3 (database version 1).
const _versionOneGoals = '''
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
''';

/// The `tasks` table as created by Phase 4 (database version 2).
const _versionTwoTasks = '''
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
''';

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

const _reminderColumns = {
  'reminderEnabled',
  'reminderDayBefore',
  'reminderOnDate',
  'reminderMinutes',
};

void main() {
  late Directory directory;
  late String path;

  setUpAll(sqfliteFfiInit);

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('ahdafi_migration');
    path = p.join(directory.path, 'ahdafi.db');
  });

  tearDown(() async {
    if (await directory.exists()) await directory.delete(recursive: true);
  });

  Future<void> insertGoals(DatabaseExecutor db) async {
    for (final title in ['Run a 10k', 'Read 12 books']) {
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
      });
    }
  }

  /// A database exactly as the Phase 3 app left it, with two goals.
  Future<void> createVersionOneDatabase() async {
    final db = await databaseFactoryFfi.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, version) async {
          await db.execute(_versionOneGoals);
          await insertGoals(db);
        },
      ),
    );
    await db.close();
  }

  /// A database exactly as the Phase 4 app left it: two goals and two tasks.
  Future<void> createVersionTwoDatabase() async {
    final db = await databaseFactoryFfi.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 2,
        onCreate: (db, version) async {
          await db.execute(_versionOneGoals);
          await db.execute(_versionTwoTasks);
          await insertGoals(db);
          for (final (goalId, title, status) in [
            (1, 'Buy shoes', 'completed'),
            (1, 'Run 5 km', 'inProgress'),
          ]) {
            await db.insert('tasks', {
              'goalId': goalId,
              'title': title,
              'description': 'Saved before the upgrade',
              'priority': 'high',
              'status': status,
              'dueDate': DateTime(2026, 3, 1).toIso8601String(),
              'createdAt': DateTime(2026, 1, 3, 9).toIso8601String(),
              'updatedAt': DateTime(2026, 1, 4, 9).toIso8601String(),
            });
          }
        },
      ),
    );
    await db.close();
  }

  test('the current schema version is 4', () {
    expect(AppDatabase.version, 4);
  });

  group('upgrade from version 1 (Phase 3)', () {
    test('adds tasks and reminder columns and keeps every goal', () async {
      await createVersionOneDatabase();

      final appDatabase = AppDatabase(factory: databaseFactoryFfi, path: path);
      final db = await appDatabase.database;

      expect(await db.getVersion(), AppDatabase.version);
      expect(await _tableExists(db, 'tasks'), isTrue);
      expect(await _columns(db, 'goals'), containsAll(_reminderColumns));
      expect(await _columns(db, 'tasks'), containsAll(_reminderColumns));

      final goals = await db.query('goals', orderBy: 'id');
      expect(goals.length, 2);
      expect(goals.first['title'], 'Run a 10k');
      expect(goals.first['description'], 'Saved before the upgrade');
      expect(goals.last['title'], 'Read 12 books');
      await appDatabase.close();
    });

    test('the foreign key is enforced after the upgrade', () async {
      await createVersionOneDatabase();
      final appDatabase = AppDatabase(factory: databaseFactoryFfi, path: path);
      final tasks = SqliteTasksRepository(appDatabase);

      await expectLater(
        tasks.create(
          999,
          const TaskInput(
            title: 'Orphan',
            priority: TaskPriority.low,
            status: TaskStatus.notStarted,
          ),
        ),
        throwsA(anything),
      );

      final db = await appDatabase.database;
      final foreignKeys = await db.rawQuery('PRAGMA foreign_keys');
      expect(foreignKeys.first.values.first, 1);
      await appDatabase.close();
    });
  });

  group('upgrade from version 2 (Phase 4)', () {
    test('keeps every goal and task', () async {
      await createVersionTwoDatabase();

      final appDatabase = AppDatabase(factory: databaseFactoryFfi, path: path);
      final db = await appDatabase.database;

      expect(await db.getVersion(), AppDatabase.version);
      final goals = await db.query('goals', orderBy: 'id');
      final tasks = await db.query('tasks', orderBy: 'id');
      expect(goals.map((g) => g['title']), ['Run a 10k', 'Read 12 books']);
      expect(tasks.map((t) => t['title']), ['Buy shoes', 'Run 5 km']);
      expect(tasks.first['status'], 'completed');
      expect(tasks.first['goalId'], 1);
      expect(tasks.first['dueDate'], DateTime(2026, 3, 1).toIso8601String());
      await appDatabase.close();
    });

    test('adds the reminder columns with reminders switched off', () async {
      await createVersionTwoDatabase();

      final appDatabase = AppDatabase(factory: databaseFactoryFfi, path: path);
      final db = await appDatabase.database;

      expect(await _columns(db, 'goals'), containsAll(_reminderColumns));
      expect(await _columns(db, 'tasks'), containsAll(_reminderColumns));

      for (final table in ['goals', 'tasks']) {
        for (final row in await db.query(table)) {
          expect(row['reminderEnabled'], 0, reason: '$table reminders off');
          expect(row['reminderDayBefore'], 1);
          expect(row['reminderOnDate'], 1);
          expect(row['reminderMinutes'], isNull);
        }
      }
      await appDatabase.close();
    });

    test('old rows are read as goals and tasks without reminders', () async {
      await createVersionTwoDatabase();
      final appDatabase = AppDatabase(factory: databaseFactoryFfi, path: path);

      final goals = await SqliteGoalsRepository(appDatabase).getAll();
      final tasks = await SqliteTasksRepository(appDatabase).getAll();

      expect(goals.length, 2);
      expect(goals.every((g) => g.reminder == ReminderSettings.off), isTrue);
      expect(tasks.length, 2);
      expect(tasks.every((t) => t.reminder == ReminderSettings.off), isTrue);
      await appDatabase.close();
    });

    test('reminders can be saved on old and new rows after the upgrade',
        () async {
      await createVersionTwoDatabase();
      final appDatabase = AppDatabase(factory: databaseFactoryFfi, path: path);
      final goals = SqliteGoalsRepository(appDatabase);
      final tasks = SqliteTasksRepository(appDatabase);

      const reminder = ReminderSettings(
        enabled: true,
        dayBefore: false,
        minutesOfDay: 8 * 60 + 15,
      );

      final oldGoal = (await goals.getAll()).last;
      final updatedGoal = await goals.update(
        oldGoal.id,
        GoalInput(
          title: oldGoal.title,
          category: oldGoal.category,
          priority: oldGoal.priority,
          startDate: oldGoal.startDate,
          deadline: oldGoal.deadline,
          status: oldGoal.status,
          reminder: reminder,
        ),
      );
      expect(updatedGoal.reminder, reminder);

      final oldTask = (await tasks.getAll()).first;
      final updatedTask = await tasks.update(
        oldTask.id,
        TaskInput(
          title: oldTask.title,
          priority: oldTask.priority,
          status: oldTask.status,
          dueDate: oldTask.dueDate,
          reminder: reminder,
        ),
      );
      expect(updatedTask.reminder, reminder);

      final newTask = await tasks.create(
        1,
        const TaskInput(
          title: 'New task',
          priority: TaskPriority.low,
          status: TaskStatus.notStarted,
          reminder: ReminderSettings.standard,
        ),
      );
      expect(newTask.reminder, ReminderSettings.standard);
      await appDatabase.close();
    });

    test('reopening an upgraded database keeps the data', () async {
      await createVersionTwoDatabase();

      final first = AppDatabase(factory: databaseFactoryFfi, path: path);
      await first.database;
      await first.close();

      final second = AppDatabase(factory: databaseFactoryFfi, path: path);
      final db = await second.database;
      expect(await db.getVersion(), AppDatabase.version);
      expect((await db.query('goals')).length, 2);
      expect((await db.query('tasks')).length, 2);
      await second.close();
    });
  });

  test('a brand new database has every table and reminder column', () async {
    final appDatabase = AppDatabase(factory: databaseFactoryFfi, path: path);
    final db = await appDatabase.database;

    expect(await db.getVersion(), AppDatabase.version);
    expect(await _tableExists(db, 'goals'), isTrue);
    expect(await _tableExists(db, 'tasks'), isTrue);
    expect(await _columns(db, 'goals'), containsAll(_reminderColumns));
    expect(await _columns(db, 'tasks'), containsAll(_reminderColumns));
    await appDatabase.close();
  });
}
