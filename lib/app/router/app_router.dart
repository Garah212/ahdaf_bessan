import 'package:flutter/material.dart';

import 'main_shell.dart';

abstract final class AppRoutes {
  static const String home = '/';
}

abstract final class AppRouter {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    // Only one top-level route for now; feature routes arrive in later phases.
    return MaterialPageRoute<void>(
      settings: settings,
      builder: (_) => const MainShell(),
    );
  }
}
