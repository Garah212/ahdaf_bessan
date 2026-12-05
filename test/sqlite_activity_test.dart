import 'package:ahdafi/core/database/app_database.dart';
import 'package:ahdafi/features/activity/data/sqlite_activity_repository.dart';
import 'package:ahdafi/features/activity/domain/activity_event.dart';
import 'package:ahdafi/features/goals/data/sqlite_goals_repository.dart';
import 'package:ahdafi/features/goals/domain/goal.dart';
import 'package:ahdafi/features/tasks/data/sqlite_tasks_repository.dart';
import 'package:ahdafi/features/tasks/domain/task.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Real SQLite (in memory) through sqflite_common_ffi.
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

TaskInput _task(String title, {TaskStatus status = TaskStatus.notStarted}) {
  return TaskInput(
    title: title,
    priority: TaskPriority.medium,
    status: status,
  );
}

void main() {
  late AppDatabase database;
  late SqliteGoalsRepository goals;
  late SqliteTasksRepository tasks;
  late List<DateTime> times;
  late int timeIndex;
  late SqliteActivityRepository activity;

  setUpAll(sqfliteFfiInit);

  setUp(() {
    database = AppDatabase(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
    goals = SqliteGoalsRepository(database);
    tasks = SqliteTasksRepository(database);
    times = [
      for (var i = 0; i < 10; i++) DateTime(2026, 6, 10, 9, i),
    ];
    timeIndex = 0;
    activity = SqliteActivityRepository(
      database,
      now: () => times[timeIndex++],
    );
  });

  tearDown(() => database.close());

  group('activity history', () {
    test('an event is stored with its details and the time', () async {
      final event = await activity.add(
        const ActivityEventInput(
          type: ActivityType.taskStatusChanged,
          itemId: 4,
          itemTitle: 'Run 5 km',
          oldValue: 'notStarted',
          newValue: 'inProgress',
        ),
      );

      expect(event.id, isPositive);
      expect(event.type, ActivityType.taskStatusChanged);
      expect(event.itemId, 4);
      expect(event.itemTitle, 'Run 5 km');
      expect(event.oldValue, 'notStarted');
      expect(event.newValue, 'inProgress');
      expect(event.createdAt, DateTime(2026, 6, 10, 9));
    });

    test('the history starts empty', () async {
      expect(await activity.getRecent(), isEmpty);
    });

    test('events come back newest first', () async {
      for (final title in ['first', 'second', 'third']) {
        await activity.add(
          ActivityEventInput(
            type: ActivityType.goalCreated,
            itemId: 1,
            itemTitle: title,
          ),
        );
      }

      final events = await activity.getRecent();
      expect(events.map((e) => e.itemTitle), ['third', 'second', 'first']);
    });

    test('events with the same time are ordered by when they were added',
        () async {
      final sameTime = SqliteActivityRepository(
        database,
        now: () => DateTime(2026, 6, 10, 9),
      );
      for (final title in ['a', 'b', 'c']) {
        await sameTime.add(
          ActivityEventInput(
            type: ActivityType.goalCreated,
            itemId: 1,
            itemTitle: title,
          ),
        );
      }

      expect(
        (await sameTime.getRecent()).map((e) => e.itemTitle),
        ['c', 'b', 'a'],
      );
    });

    test('the limit returns only the newest events', () async {
      for (var i = 1; i <= 5; i++) {
        await activity.add(
          ActivityEventInput(
            type: ActivityType.goalCreated,
            itemId: i,
            itemTitle: 'Goal $i',
          ),
        );
      }

      final events = await activity.getRecent(limit: 2);
      expect(events.map((e) => e.itemTitle), ['Goal 5', 'Goal 4']);
    });

    test('history survives deleting the goal it is about', () async {
      final goal = await goals.create(_goal('Temporary goal'));
      await activity.add(
        ActivityEventInput(
          type: ActivityType.goalCreated,
          itemId: goal.id,
          itemTitle: goal.title,
        ),
      );

      await goals.delete(goal.id);

      final events = await activity.getRecent();
      expect(events.single.itemTitle, 'Temporary goal');
      expect(events.single.itemId, goal.id);
    });
  });

  group('task completion dates', () {
    late int goalId;

    setUp(() async {
      goalId = (await goals.create(_goal('Get fit'))).id;
    });

    test('a task created as completed gets a completion date', () async {
      // Stored with millisecond precision, so allow a little slack.
      final before = DateTime.now().subtract(const Duration(seconds: 1));
      final task = await tasks.create(
        goalId,
        _task('Done already', status: TaskStatus.completed),
      );

      expect(task.completedAt, isNotNull);
      expect(task.completedAt!.isBefore(before), isFalse);
    });

    test('an open task has no completion date', () async {
      final task = await tasks.create(goalId, _task('Open'));
      expect(task.completedAt, isNull);
    });

    test('completing sets the date and re-opening clears it', () async {
      final task = await tasks.create(goalId, _task('Run'));

      final done = await tasks.setStatus(task.id, TaskStatus.completed);
      expect(done.completedAt, isNotNull);

      final reopened = await tasks.setStatus(task.id, TaskStatus.inProgress);
      expect(reopened.completedAt, isNull);

      final again = await tasks.setStatus(task.id, TaskStatus.completed);
      expect(again.completedAt, isNotNull);
    });

    test('completing through an edit also records the date', () async {
      final task = await tasks.create(goalId, _task('Run'));

      final updated = await tasks.update(
        task.id,
        _task('Run', status: TaskStatus.completed),
      );

      expect(updated.completedAt, isNotNull);
    });

    test('saving an already completed task keeps its date', () async {
      final task = await tasks.create(
        goalId,
        _task('Run', status: TaskStatus.completed),
      );

      final edited = await tasks.update(
        task.id,
        _task('Run faster', status: TaskStatus.completed),
      );

      expect(edited.completedAt, task.completedAt);
    });

    test('a task completed before dates were tracked stays undated', () async {
      // A row as the old app left it: completed, no completion date.
      final db = await database.database;
      final id = await db.insert('tasks', {
        'goalId': goalId,
        'title': 'Old completed task',
        'description': '',
        'priority': 'medium',
        'status': 'completed',
        'createdAt': DateTime(2026, 1, 1).toIso8601String(),
        'updatedAt': DateTime(2026, 2, 1).toIso8601String(),
      });

      final old = (await tasks.getById(id))!;
      expect(old.isCompleted, isTrue);
      expect(old.completedAt, isNull);

      // Editing it must not invent a date.
      final edited = await tasks.update(
        id,
        _task('Old completed task renamed', status: TaskStatus.completed),
      );
      expect(edited.completedAt, isNull);
    });
  });
}
