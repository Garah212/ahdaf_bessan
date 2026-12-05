import 'package:ahdafi/core/database/app_database.dart';
import 'package:ahdafi/features/goals/data/sqlite_goals_repository.dart';
import 'package:ahdafi/features/goals/domain/goal.dart';
import 'package:ahdafi/features/reminders/domain/reminder_settings.dart';
import 'package:ahdafi/features/tasks/data/sqlite_tasks_repository.dart';
import 'package:ahdafi/features/tasks/domain/task.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// These tests run against a real (in-memory) SQLite engine through
/// sqflite_common_ffi, so they exercise the actual SQL.
GoalInput _goal(String title) {
  return GoalInput(
    title: title,
    category: GoalCategory.health,
    priority: GoalPriority.high,
    startDate: DateTime(2026, 1, 1),
    deadline: DateTime(2026, 12, 31),
    status: GoalStatus.inProgress,
  );
}

TaskInput _task(
  String title, {
  TaskStatus status = TaskStatus.notStarted,
  DateTime? dueDate,
}) {
  return TaskInput(
    title: title,
    description: 'About $title',
    priority: TaskPriority.high,
    status: status,
    dueDate: dueDate,
  );
}

void main() {
  late AppDatabase database;
  late SqliteGoalsRepository goals;
  late SqliteTasksRepository tasks;

  setUpAll(sqfliteFfiInit);

  setUp(() {
    database = AppDatabase(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
    goals = SqliteGoalsRepository(database);
    tasks = SqliteTasksRepository(database);
  });

  tearDown(() => database.close());

  group('goals', () {
    test('create, read, update and delete', () async {
      final created = await goals.create(_goal('Run a 10k'));
      expect(created.id, isPositive);
      expect(created.title, 'Run a 10k');
      expect((await goals.getAll()).single.id, created.id);

      final updated = await goals.update(created.id, _goal('Run a marathon'));
      expect(updated.title, 'Run a marathon');
      expect(updated.createdAt, created.createdAt);

      await goals.delete(created.id);
      expect(await goals.getAll(), isEmpty);
      expect(await goals.getById(created.id), isNull);
    });
  });

  group('tasks', () {
    test('a task is created for a goal and read back', () async {
      final goal = await goals.create(_goal('Get fit'));

      final task = await tasks.create(
        goal.id,
        _task('Buy shoes', dueDate: DateTime(2026, 3, 1, 15)),
      );

      expect(task.id, isPositive);
      expect(task.goalId, goal.id);
      expect(task.title, 'Buy shoes');
      expect(task.status, TaskStatus.notStarted);
      expect(task.dueDate, DateTime(2026, 3, 1));
    });

    test('a task without a due date is stored as null', () async {
      final goal = await goals.create(_goal('Get fit'));

      final task = await tasks.create(goal.id, _task('Stretch'));

      expect(task.dueDate, isNull);
      expect((await tasks.getById(task.id))!.dueDate, isNull);
    });

    test('tasks are listed per goal', () async {
      final fit = await goals.create(_goal('Get fit'));
      final read = await goals.create(_goal('Read more'));
      await tasks.create(fit.id, _task('Run'));
      await tasks.create(fit.id, _task('Swim'));
      await tasks.create(read.id, _task('Pick a book'));

      expect((await tasks.getByGoal(fit.id)).map((t) => t.title), [
        'Run',
        'Swim',
      ]);
      expect((await tasks.getByGoal(read.id)).single.title, 'Pick a book');
      expect((await tasks.getAll()).length, 3);
    });

    test('editing keeps the goal and creation time', () async {
      final goal = await goals.create(_goal('Get fit'));
      final created = await tasks.create(goal.id, _task('Run'));

      final edited = await tasks.update(created.id, _task('Run 10 km'));

      expect(edited.title, 'Run 10 km');
      expect(edited.goalId, goal.id);
      expect(edited.createdAt, created.createdAt);
    });

    test('changing the status only changes the status', () async {
      final goal = await goals.create(_goal('Get fit'));
      final created = await tasks.create(goal.id, _task('Run'));

      final done = await tasks.setStatus(created.id, TaskStatus.completed);

      expect(done.status, TaskStatus.completed);
      expect(done.title, 'Run');
      expect(done.goalId, goal.id);
      expect((await tasks.getById(created.id))!.status, TaskStatus.completed);
    });

    test('a task can be deleted', () async {
      final goal = await goals.create(_goal('Get fit'));
      final created = await tasks.create(goal.id, _task('Run'));

      await tasks.delete(created.id);

      expect(await tasks.getById(created.id), isNull);
      expect(await tasks.getAll(), isEmpty);
    });

    test('a task cannot belong to a goal that does not exist', () async {
      await expectLater(
        tasks.create(999, _task('Orphan')),
        throwsA(anything),
      );
      expect(await tasks.getAll(), isEmpty);
    });
  });

  group('goal and task relationship', () {
    test('deleting a goal deletes its tasks but not other goals tasks',
        () async {
      final fit = await goals.create(_goal('Get fit'));
      final read = await goals.create(_goal('Read more'));
      await tasks.create(fit.id, _task('Run'));
      await tasks.create(fit.id, _task('Swim'));
      await tasks.create(read.id, _task('Pick a book'));

      await goals.delete(fit.id);

      expect(await tasks.getByGoal(fit.id), isEmpty);
      expect((await tasks.getAll()).single.title, 'Pick a book');
      expect((await goals.getAll()).single.id, read.id);
    });

    test('the foreign key itself also removes tasks of a deleted goal',
        () async {
      final goal = await goals.create(_goal('Get fit'));
      await tasks.create(goal.id, _task('Run'));

      final db = await database.database;
      await db.delete('goals', where: 'id = ?', whereArgs: [goal.id]);

      expect(await tasks.getAll(), isEmpty);
    });
  });

  group('reminders', () {
    const reminder = ReminderSettings(
      enabled: true,
      dayBefore: false,
      onDate: true,
      minutesOfDay: 6 * 60 + 45,
    );

    test('a goal keeps its reminder settings', () async {
      final created = await goals.create(
        GoalInput(
          title: 'Run a 10k',
          category: GoalCategory.health,
          priority: GoalPriority.high,
          startDate: DateTime(2026, 1, 1),
          deadline: DateTime(2026, 12, 31),
          status: GoalStatus.inProgress,
          reminder: reminder,
        ),
      );

      expect(created.reminder, reminder);
      expect((await goals.getById(created.id))!.reminder, reminder);

      final edited = await goals.update(
        created.id,
        created.toInput(),
      );
      expect(edited.reminder, reminder);
    });

    test('a task keeps its reminder settings and can change them', () async {
      final goal = await goals.create(_goal('Get fit'));
      final created = await tasks.create(
        goal.id,
        TaskInput(
          title: 'Run',
          priority: TaskPriority.high,
          status: TaskStatus.notStarted,
          dueDate: DateTime(2026, 3, 1),
          reminder: reminder,
        ),
      );
      expect(created.reminder, reminder);

      final changed = await tasks.update(
        created.id,
        TaskInput(
          title: 'Run',
          priority: TaskPriority.high,
          status: TaskStatus.notStarted,
          dueDate: DateTime(2026, 3, 1),
          reminder: ReminderSettings.off,
        ),
      );
      expect(changed.reminder, ReminderSettings.off);
    });

    test('changing a task status keeps its reminder settings', () async {
      final goal = await goals.create(_goal('Get fit'));
      final created = await tasks.create(
        goal.id,
        TaskInput(
          title: 'Run',
          priority: TaskPriority.high,
          status: TaskStatus.notStarted,
          dueDate: DateTime(2026, 3, 1),
          reminder: reminder,
        ),
      );

      final done = await tasks.setStatus(created.id, TaskStatus.completed);

      expect(done.status, TaskStatus.completed);
      expect(done.reminder, reminder);
    });
  });
}
