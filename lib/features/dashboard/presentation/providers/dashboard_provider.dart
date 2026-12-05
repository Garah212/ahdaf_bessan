import 'package:flutter/foundation.dart';

import '../../domain/dashboard_summary.dart';

/// Supplies dashboard data. Placeholder data until goals are implemented.
class DashboardProvider extends ChangeNotifier {
  DashboardSummary get summary => DashboardSummary.placeholder;
}
