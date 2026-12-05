import 'package:ahdafi/features/goals/domain/goal.dart';
import 'package:ahdafi/features/tasks/domain/task.dart';
import 'package:ahdafi/features/tasks/presentation/providers/tasks_provider.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/in_memory_goals_repository.dart';
import 'helpers/in_memory_tasks_repository.dart';

TaskInput _input(
  String title, {
  TaskStatus status = TaskStatus.notStarted,
  DateTime? dueDate,
}) {
  return TaskInput(
    title: title,
    priority: TaskPriority.medium,
    status: status,
    dueDate: dueDate,
  );
}

void main() {
  late InMemoryGoalsRepository goals;
  late InMemoryTasksRepository repository;
  late TasksProvider provider;

  setUp(() async {
    goals = InMemoryGoalsRepository(seedGoalInputs());
    repository = InMemoryTasksRepository(goals, seed: seedTasks());
    provider = TasksProvider(repository);
    await provider.load();
  });

  test('load reads the stored tasks', () {
    expect(provider.state, TasksLoadState.ready);
    expect(provider.tasksFor(3).length, 3);
    expect(provider.tasksFor(1), isEmpty);
  });

  test('a task is created for an existing goal and listed under it', () async {
    expect(await provider.add(4, _input('Pick a book')), isTrue);

    final tasks = provider.tasksFor(4);
    expect(tasks.single.title, 'Pick a book');
    expect(tasks.single.goalId, 4);
    expect(provider.tasksFor(3).length, 3); // Other goals are untouched.
  });

  test('a task cannot be created for a goal that does not exist', () async {
    expect(await provider.add(999, _input('Orphan')), isFalse);
    expect(provider.tasksFor(999), isEmpty);
  });

  test('editing a task keeps its goal and creation time', () async {
    final original = provider.tasksFor(3).firstWhere((t) => t.title == 'Run 5 km');

    expect(await provider.update(original.id, _input('Run 10 km')), isTrue);

    final edited = provider.byId(original.id)!;
    expect(edited.title, 'Run 10 km');
    expect(edited.goalId, 3);
    expect(edited.createdAt, original.createdAt);
  });

  test('status changes immediately change the goal progress', () async {
    expect(provider.progressFor(3).completed, 1);
    expect(provider.progressFor(3).total, 3);

    final run = provider.tasksFor(3).firstWhere((t) => t.title == 'Run 5 km');
    expect(await provider.setStatus(run.id, TaskStatus.completed), isTrue);
    expect(provider.progressFor(3).completed, 2);
    expect(provider.progressFor(3).percent, 67);

    expect(await provider.setStatus(run.id, TaskStatus.inProgress), isTrue);
    expect(provider.progressFor(3).completed, 1);
  });

  test('deleting a task updates the progress', () async {
    final gym = provider.tasksFor(3).firstWhere((t) => t.title == 'Join a gym');

    expect(await provider.delete(gym.id), isTrue);

    expect(provider.byId(gym.id), isNull);
    expect(provider.progressFor(3).total, 2);
    expect(provider.progressFor(3).percent, 50);
  });

  test('a goal without tasks has zero progress', () {
    final progress = provider.progressFor(1);
    expect(progress.total, 0);
    expect(progress.percent, 0);
  });

  test('completing every task does not complete the goal', () async {
    for (final task in provider.tasksFor(3)) {
      await provider.setStatus(task.id, TaskStatus.completed);
    }

    expect(provider.progressFor(3).percent, 100);
    final goal = await goals.getById(3);
    expect(goal!.status, GoalStatus.inProgress);
  });

  test('open tasks come first, earliest due date first', () async {
    await provider.add(4, _input('No date'));
    await provider.add(
      4,
      _input('Later', dueDate: DateTime(2026, 9, 1)),
    );
    await provider.add(
      4,
      _input('Sooner', dueDate: DateTime(2026, 7, 1)),
    );
    await provider.add(
      4,
      _input('Done', status: TaskStatus.completed, dueDate: DateTime(2026, 6, 1)),
    );

    final titles = provider.tasksFor(4).map((t) => t.title).toList();
    expect(titles, ['Sooner', 'Later', 'No date', 'Done']);
  });

  test('tasks of a deleted goal disappear after a reload', () async {
    await goals.delete(3);
    await provider.load();

    expect(provider.tasksFor(3), isEmpty);
    expect(provider.progressFor(3).total, 0);
  });

  test('failed writes return false and keep the current tasks', () async {
    repository.failing = true;

    expect(await provider.add(4, _input('Nope')), isFalse);
    expect(await provider.setStatus(1, TaskStatus.completed), isFalse);
    expect(provider.tasksFor(3).length, 3);
  });

  test('a failed load shows an error and can be retried', () async {
    repository.failing = true;
    await provider.load();
    expect(provider.hasError, isTrue);

    repository.failing = false;
    await provider.load();
    expect(provider.state, TasksLoadState.ready);
  });
}
