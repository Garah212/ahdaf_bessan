import 'package:flutter/foundation.dart';

import '../../domain/insights_period.dart';

/// Holds which time filter the Insights screen shows. The numbers themselves
/// are calculated from the goals and tasks providers, so they refresh
/// whenever those change.
class InsightsProvider extends ChangeNotifier {
  InsightsPeriod _period = InsightsPeriod.weekly;

  InsightsPeriod get period => _period;

  void setPeriod(InsightsPeriod value) {
    if (value == _period) return;
    _period = value;
    notifyListeners();
  }
}
