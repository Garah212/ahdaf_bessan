import 'goal.dart';

/// Pure list helpers (search, filter, sort, pick). No state, no storage.
abstract final class GoalsQuery {
  static List<Goal> filterAndSort(
    List<Goal> goals, {
    String query = '',
    GoalCategory? category,
    GoalStatus? status,
    GoalSort sort = GoalSort.deadline,
  }) {
    final needle = query.trim().toLowerCase();
    final result = goals.where((goal) {
      final matchesQuery = needle.isEmpty ||
          goal.title.toLowerCase().contains(needle) ||
          goal.description.toLowerCase().contains(needle);
      final matchesCategory = category == null || goal.category == category;
      final matchesStatus = status == null || goal.status == status;
      return matchesQuery && matchesCategory && matchesStatus;
    }).toList();

    final Comparator<Goal> compare = switch (sort) {
      GoalSort.deadline => (a, b) => a.deadline.compareTo(b.deadline),
      GoalSort.priority => (a, b) {
          // Higher priority first, then the nearest deadline.
          final byPriority = b.priority.index.compareTo(a.priority.index);
          return byPriority != 0 ? byPriority : a.deadline.compareTo(b.deadline);
        },
      GoalSort.newest => (a, b) => b.createdAt.compareTo(a.createdAt),
    };
    result.sort(compare);
    return result;
  }

  /// Open goals that need attention, most important first.
  static List<Goal> focus(List<Goal> goals, {int limit = 3}) {
    final open = goals.where((g) => g.isOpen).toList();
    return filterAndSort(open, sort: GoalSort.priority).take(limit).toList();
  }

  /// Not-started or in-progress goals due today or later, nearest first.
  static List<Goal> upcoming(
    List<Goal> goals,
    DateTime now, {
    int limit = 3,
  }) {
    final today = DateTime(now.year, now.month, now.day);
    final candidates = goals.where((g) {
      final active =
          g.status == GoalStatus.notStarted || g.status == GoalStatus.inProgress;
      final due = DateTime(g.deadline.year, g.deadline.month, g.deadline.day);
      return active && !due.isBefore(today);
    }).toList();
    return filterAndSort(candidates).take(limit).toList();
  }

  /// Completed goals, most recently completed first.
  static List<Goal> completed(List<Goal> goals) {
    final done = goals.where((g) => g.status == GoalStatus.completed).toList();
    done.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return done;
  }
}
