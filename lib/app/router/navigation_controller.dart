import 'package:flutter/foundation.dart';

/// Indexes of the bottom navigation destinations.
abstract final class AppTab {
  static const int home = 0;
  static const int goals = 1;
  static const int achievements = 2;
  static const int insights = 3;
  static const int settings = 4;
}

/// Holds the selected tab so any screen can switch tabs.
class NavigationController extends ChangeNotifier {
  int _selectedIndex = AppTab.home;

  int get selectedIndex => _selectedIndex;

  void select(int index) {
    if (index == _selectedIndex) return;
    _selectedIndex = index;
    notifyListeners();
  }
}
