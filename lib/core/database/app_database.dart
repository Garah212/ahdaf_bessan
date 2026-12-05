import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Opens (and creates or migrates) the app's SQLite database.
/// The file lives in the app's private storage and works fully offline.
///
/// Schema versions:
///  1. `goals` table (Phase 3).
///  2. adds the `tasks` table with a foreign key to `goals` (Phase 4).
///  3. adds reminder columns to `goals` and `tasks` (Phase 5).
///  4. adds `tasks.completedAt` and the `activity_events` table (Phase 6).
class AppDatabase {
  AppDatabase({
    this.fileName = 'ahdafi.db',
    this.path,
    DatabaseFactory? factory,
  }) : _factory = factory;

  final String fileName;

  /// Full path override (used by tests). Defaults to the app's database folder.
  final String? path;
  final DatabaseFactory? _factory;
  Future<Database>? _opening;

  static const int version = 4;

  Future<Database> get database async {
    try {
      return await (_opening ??= _open());
    } catch (_) {
      _opening = null; // Allow a retry after a failed open.
      rethrow;
    }
  }

  Future<Database> _open() async {
    final dbFactory = _factory ?? databaseFactory;
    final dbPath =
        path ?? p.join(await dbFactory.getDatabasesPath(), fileName);
    return dbFactory.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
        version: version,
        onConfigure: _onConfigure,
        onCreate: _onCreate,
        onUpgrade: _onUpgrade,
      ),
    );
  }

  /// SQLite ignores foreign keys unless they are switched on per connection.
  static Future<void> _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  /// A fresh install runs every migration in order, so it ends up with exactly
  /// the same schema as an upgraded database.
  static Future<void> _onCreate(Database db, int version) async {
    await _migrate(db, 0, version);
  }

  /// Runs inside a transaction: either every step succeeds or none is kept,
  /// and existing goals and tasks are never deleted.
  static Future<void> _onUpgrade(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    await _migrate(db, oldVersion, newVersion);
  }

  static Future<void> _migrate(Database db, int from, int to) async {
    for (var step = from + 1; step <= to; step++) {
      switch (step) {
        case 1:
          await _createGoalsTable(db);
        case 2:
          await _createTasksTable(db);
        case 3:
          await _addReminderColumns(db);
        case 4:
          await _addInsightsSupport(db);
      }
    }
  }

  static Future<void> _createGoalsTable(DatabaseExecutor db) async {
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
    await db.execute('CREATE INDEX idx_goals_deadline ON goals (deadline)');
  }

  static Future<void> _createTasksTable(DatabaseExecutor db) async {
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
    await db.execute('CREATE INDEX idx_tasks_goalId ON tasks (goalId)');
  }

  /// Version 3. Existing rows get reminders switched off, so upgrading never
  /// starts notifications the user did not ask for.
  static Future<void> _addReminderColumns(DatabaseExecutor db) async {
    for (final table in ['goals', 'tasks']) {
      await db.execute(
        'ALTER TABLE $table ADD COLUMN reminderEnabled INTEGER NOT NULL DEFAULT 0',
      );
      await db.execute(
        'ALTER TABLE $table ADD COLUMN reminderDayBefore INTEGER NOT NULL DEFAULT 1',
      );
      await db.execute(
        'ALTER TABLE $table ADD COLUMN reminderOnDate INTEGER NOT NULL DEFAULT 1',
      );
      // Minutes after midnight; NULL means "use the default reminder time".
      await db.execute('ALTER TABLE $table ADD COLUMN reminderMinutes INTEGER');
    }
  }

  /// Version 4. No history is invented: existing tasks keep a NULL
  /// `completedAt` (their real completion date is unknown) and the activity
  /// table starts empty.
  static Future<void> _addInsightsSupport(DatabaseExecutor db) async {
    // Milliseconds since the epoch (UTC based), set when a task is completed.
    await db.execute('ALTER TABLE tasks ADD COLUMN completedAt INTEGER');
    await db.execute('''
      CREATE TABLE activity_events (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        type TEXT NOT NULL,
        itemId INTEGER NOT NULL,
        itemTitle TEXT NOT NULL,
        oldValue TEXT,
        newValue TEXT,
        createdAt INTEGER NOT NULL
      )
    ''');
    await db.execute(
      'CREATE INDEX idx_activity_createdAt ON activity_events (createdAt DESC, id DESC)',
    );
    await db.execute(
      'CREATE INDEX idx_tasks_completedAt ON tasks (completedAt)',
    );
  }

  Future<void> close() async {
    final opening = _opening;
    if (opening == null) return;
    _opening = null;
    await (await opening).close();
  }
}
