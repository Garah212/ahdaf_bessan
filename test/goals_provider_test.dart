import 'package:ahdafi/features/goals/domain/goal.dart';
import 'package:ahdafi/features/goals/presentation/providers/goals_provider.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/in_memory_goals_repository.dart';

GoalInput _input(String title) {
  return GoalInput(
    title: title,
    category: GoalCategory.other,
    priority: GoalPriority.medium,
    startDate: DateTime(2026, 6, 1),
    deadline: DateTime(2026, 7, 1),
    status: GoalStatus.notStarted,
  );
}

void main() {
  test('load reads the stored goals', () async {
    final provider = GoalsProvider(InMemoryGoalsRepository(seedGoalInputs()));
    expect(provider.isLoading, isTrue);

    await provider.load();

    expect(provider.state, GoalsLoadState.ready);
    expect(provider.goals.length, 5);
  });

  test('add, update and delete change the stored goals', () async {
    final provider = GoalsProvider(InMemoryGoalsRepository());
    await provider.load();

    expect(await provider.add(_input('First')), isTrue);
    expect(provider.goals.single.title, 'First');
    final id = provider.goals.single.id;
    final createdAt = provider.goals.single.createdAt;

    expect(await provider.update(id, _input('Renamed')), isTrue);
    expect(provider.byId(id)!.title, 'Renamed');
    expect(provider.byId(id)!.createdAt, createdAt);

    expect(await provider.delete(id), isTrue);
    expect(provider.goals, isEmpty);
    expect(provider.byId(id), isNull);
  });

  test('failed writes return false and keep the current list', () async {
    final repository = InMemoryGoalsRepository(seedGoalInputs());
    final provider = GoalsProvider(repository);
    await provider.load();

    repository.failing = true;
    expect(await provider.add(_input('Nope')), isFalse);
    expect(await provider.delete(provider.goals.first.id), isFalse);
    expect(provider.goals.length, 5);
  });

  test('a failed load shows an error and can be retried', () async {
    final repository = InMemoryGoalsRepository(seedGoalInputs())
      ..failing = true;
    final provider = GoalsProvider(repository);

    await provider.load();
    expect(provider.hasError, isTrue);

    repository.failing = false;
    await provider.load();
    expect(provider.state, GoalsLoadState.ready);
    expect(provider.goals.length, 5);
  });
}
