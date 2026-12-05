import 'package:ahdafi/features/goals/domain/goal.dart';
import 'package:ahdafi/features/goals/domain/goals_repository.dart';

/// Fake repository for tests (SQLite needs a device or emulator).
class InMemoryGoalsRepository implements GoalsRepository {
  InMemoryGoalsRepository([Iterable<GoalInput> seed = const []]) {
    for (final input in seed) {
      _insert(input);
    }
  }

  final List<Goal> _goals = [];
  int _nextId = 1;

  /// When true every call throws, to test error handling.
  bool failing = false;

  void _check() {
    if (failing) throw StateError('Repository failure');
  }

  Goal _insert(GoalInput input) {
    final now = DateTime.now();
    final goal = _build(_nextId++, input, createdAt: now, updatedAt: now);
    _goals.add(goal);
    return goal;
  }

  static Goal _build(
    int id,
    GoalInput input, {
    required DateTime createdAt,
    required DateTime updatedAt,
  }) {
    return Goal(
      id: id,
      title: input.title,
      description: input.description,
      category: input.category,
      priority: input.priority,
      startDate: input.startDate,
      deadline: input.deadline,
      status: input.status,
      createdAt: createdAt,
      updatedAt: updatedAt,
      reminder: input.reminder,
    );
  }

  @override
  Future<List<Goal>> getAll() async {
    _check();
    final sorted = List<Goal>.of(_goals);
    sorted.sort((a, b) {
      final byDate = b.createdAt.compareTo(a.createdAt);
      return byDate != 0 ? byDate : b.id.compareTo(a.id);
    });
    return sorted;
  }

  @override
  Future<Goal?> getById(int id) async {
    _check();
    for (final goal in _goals) {
      if (goal.id == id) return goal;
    }
    return null;
  }

  @override
  Future<Goal> create(GoalInput input) async {
    _check();
    return _insert(input);
  }

  @override
  Future<Goal> update(int id, GoalInput input) async {
    _check();
    final index = _goals.indexWhere((g) => g.id == id);
    if (index < 0) throw StateError('Goal $id does not exist');
    final updated = _build(
      id,
      input,
      createdAt: _goals[index].createdAt,
      updatedAt: DateTime.now(),
    );
    _goals[index] = updated;
    return updated;
  }

  @override
  Future<void> delete(int id) async {
    _check();
    _goals.removeWhere((g) => g.id == id);
  }
}

/// Five goals with dates relative to today.
List<GoalInput> seedGoalInputs() {
  final now = DateTime.now();
  DateTime day(int offset) => DateTime(now.year, now.month, now.day + offset);

  return [
    GoalInput(
      title: 'Pay off the credit card',
      category: GoalCategory.finance,
      priority: GoalPriority.high,
      startDate: day(-60),
      deadline: day(-28),
      status: GoalStatus.completed,
    ),
    GoalInput(
      title: 'Update my resume',
      category: GoalCategory.career,
      priority: GoalPriority.high,
      startDate: day(-20),
      deadline: day(-3),
      status: GoalStatus.notStarted,
    ),
    GoalInput(
      title: 'Exercise three times a week',
      category: GoalCategory.health,
      priority: GoalPriority.high,
      startDate: day(-10),
      deadline: day(2),
      status: GoalStatus.inProgress,
    ),
    GoalInput(
      title: 'Read 12 books',
      category: GoalCategory.education,
      priority: GoalPriority.medium,
      startDate: day(-30),
      deadline: day(5),
      status: GoalStatus.inProgress,
    ),
    GoalInput(
      title: 'Drink more water',
      category: GoalCategory.health,
      priority: GoalPriority.low,
      startDate: day(-20),
      deadline: day(-12),
      status: GoalStatus.completed,
    ),
  ];
}
