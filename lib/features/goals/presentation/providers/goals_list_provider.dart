import 'package:flutter/foundation.dart';

import '../../domain/goal.dart';
import '../../domain/goals_query.dart';

/// UI state of the goals list: search text, filters and sort order.
/// It does not own any goals; it only decides how a list is shown.
class GoalsListProvider extends ChangeNotifier {
  String _query = '';
  GoalCategory? _category;
  GoalStatus? _status;
  GoalSort _sort = GoalSort.deadline;

  String get query => _query;
  GoalCategory? get category => _category;
  GoalStatus? get status => _status;
  GoalSort get sort => _sort;

  bool get hasActiveFilters =>
      _query.trim().isNotEmpty || _category != null || _status != null;

  void setQuery(String value) {
    if (value == _query) return;
    _query = value;
    notifyListeners();
  }

  void setCategory(GoalCategory? value) {
    if (value == _category) return;
    _category = value;
    notifyListeners();
  }

  void setStatus(GoalStatus? value) {
    if (value == _status) return;
    _status = value;
    notifyListeners();
  }

  void setSort(GoalSort value) {
    if (value == _sort) return;
    _sort = value;
    notifyListeners();
  }

  void clearFilters() {
    _query = '';
    _category = null;
    _status = null;
    notifyListeners();
  }

  List<Goal> apply(List<Goal> goals) => GoalsQuery.filterAndSort(
        goals,
        query: _query,
        category: _category,
        status: _status,
        sort: _sort,
      );
}
