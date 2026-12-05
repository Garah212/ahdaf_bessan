import 'package:ahdafi/features/activity/domain/activity_event.dart';
import 'package:ahdafi/features/activity/presentation/providers/activity_provider.dart';
import 'package:ahdafi/features/goals/domain/goal.dart';
import 'package:ahdafi/features/goals/presentation/providers/goals_provider.dart';
import 'package:ahdafi/features/tasks/domain/task.dart';
import 'package:ahdafi/features/tasks/presentation/providers/tasks_provider.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/in_memory_activity_repository.dart';
import 'helpers/in_memory_goals_repository.dart';
import 'helpers/in_memory_tasks_repository.dart';

GoalInput _goalInput(String title, {GoalStatus status = GoalStatus.notStarted}) {
  return GoalInput(
    title: title,
    category: GoalCategory.other,
    priority: GoalPriority.medium,
    startDate: DateTime(2026, 6, 1),
    deadline: DateTime(2026, 7, 1),
    status: status,
  );
}

TaskInput _taskInput(String title, {TaskStatus status = TaskStatus.notStarted}) {
  return TaskInput(
    title: title,
    priority: TaskPriority.medium,
    status: status,
  );
}

void main() {
  late InMemoryActivityRepository activityRepository;
  late ActivityProvider activity;
  late InMemoryGoalsRepository goalsRepository;
  late GoalsProvider goals;
  late TasksProvider tasks;

  setUp(() async {
    // A clock that moves forward on every call keeps the order predictable.
    var tick = 0;
    activityRepository = InMemoryActivityRepository(
      now: () => DateTime(2026, 6, 10, 9).add(Duration(minutes: tick++)),
    );
    activity = ActivityProvider(activityRepository);
    goalsRepository = InMemoryGoalsRepository();
    goals = GoalsProvider(goalsRepository, activity: activity);
    tasks = TasksProvider(
      InMemoryTasksRepository(goalsRepository),
      activity: activity,
    );
    await activity.load();
    await goals.load();
    await tasks.load();
  });

  List<ActivityType> types() => activity.events.map((e) => e.type).toList();

  test('there is no history before something happens', () {
    expect(activity.events, isEmpty);
    expect(activity.state, ActivityLoadState.ready);
  });

  test('existing data does not create history', () async {
    final seeded = InMemoryGoalsRepository(seedGoalInputs());
    final seededActivity = ActivityProvider(InMemoryActivityRepository());
    final provider = GoalsProvider(seeded, activity: seededActivity);

    await seededActivity.load();
    await provider.load();

    expect(provider.goals.length, 5);
    expect(seededActivity.events, isEmpty);
  });

  group('goals', () {
    test('creating a goal records it', () async {
      expect(await goals.add(_goalInput('Run a 10k')), isTrue);

      expect(types(), [ActivityType.goalCreated]);
      expect(activity.events.single.itemTitle, 'Run a 10k');
    });

    test('a status change is recorded, a plain edit is not', () async {
      await goals.add(_goalInput('Run'));
      final id = goals.goals.single.id;

      await goals.update(id, _goalInput('Run daily')); // Title only.
      expect(types(), [ActivityType.goalCreated]);

      await goals.update(
        id,
        _goalInput('Run daily', status: GoalStatus.inProgress),
      );
      expect(types().first, ActivityType.goalStatusChanged);
      expect(activity.events.first.oldValue, 'notStarted');
      expect(activity.events.first.newValue, 'inProgress');

      await goals.update(
        id,
        _goalInput('Run daily', status: GoalStatus.completed),
      );
      expect(types().first, ActivityType.goalCompleted);
    });

    test('deleting a goal records it with the title it had', () async {
      await goals.add(_goalInput('Temporary'));
      final id = goals.goals.single.id;

      await goals.delete(id);

      expect(types().first, ActivityType.goalDeleted);
      expect(activity.events.first.itemTitle, 'Temporary');
    });
  });

  group('tasks', () {
    late int goalId;

    setUp(() async {
      await goals.add(_goalInput('Get fit'));
      goalId = goals.goals.single.id;
    });

    test('creating, completing, changing and deleting a task', () async {
      await tasks.add(goalId, _taskInput('Run 5 km'));
      final id = tasks.tasksFor(goalId).single.id;
      expect(types().first, ActivityType.taskCreated);

      await tasks.setStatus(id, TaskStatus.inProgress);
      expect(types().first, ActivityType.taskStatusChanged);

      await tasks.setStatus(id, TaskStatus.completed);
      expect(types().first, ActivityType.taskCompleted);

      await tasks.setStatus(id, TaskStatus.completed); // No change.
      expect(
        types().where((t) => t == ActivityType.taskCompleted).length,
        1,
      );

      await tasks.delete(id);
      expect(types().first, ActivityType.taskDeleted);
      expect(activity.events.first.itemTitle, 'Run 5 km');
    });

    test('editing a task status through the form is recorded too', () async {
      await tasks.add(goalId, _taskInput('Stretch'));
      final id = tasks.tasksFor(goalId).single.id;

      await tasks.update(id, _taskInput('Stretch', status: TaskStatus.completed));

      expect(types().first, ActivityType.taskCompleted);
    });
  });

  test('the history is newest first', () async {
    await goals.add(_goalInput('First'));
    await goals.add(_goalInput('Second'));
    await goals.add(_goalInput('Third'));

    expect(
      activity.events.map((e) => e.itemTitle),
      ['Third', 'Second', 'First'],
    );
  });

  test('the history keeps only the newest events in memory', () async {
    final small = ActivityProvider(activityRepository, limit: 2);
    await small.load();
    for (final title in ['A', 'B', 'C']) {
      await small.record(
        ActivityEventInput(
          type: ActivityType.goalCreated,
          itemId: 1,
          itemTitle: title,
        ),
      );
    }
    expect(small.events.map((e) => e.itemTitle), ['C', 'B']);
  });

  test('a failing history never makes the user action fail', () async {
    activityRepository.failing = true;

    expect(await goals.add(_goalInput('Still saved')), isTrue);

    expect(goals.goals.single.title, 'Still saved');
    expect(activity.events, isEmpty);
  });

  test('a failed load shows an error and can be retried', () async {
    activityRepository.failing = true;
    await activity.load();
    expect(activity.hasError, isTrue);

    activityRepository.failing = false;
    await activity.load();
    expect(activity.state, ActivityLoadState.ready);
  });
}
