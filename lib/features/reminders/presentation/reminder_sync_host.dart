import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../../goals/presentation/providers/goals_provider.dart';
import '../../settings/presentation/providers/settings_provider.dart';
import '../../tasks/presentation/providers/tasks_provider.dart';
import '../application/reminder_sync_service.dart';
import '../domain/notification_scheduler.dart';
import 'providers/notification_settings_provider.dart';

/// Wraps the app and keeps scheduled notifications in line with the data.
/// It watches goals, tasks, notification settings and the language, so every
/// change (and the first load at app start) triggers a reconciliation.
class ReminderSyncHost extends StatefulWidget {
  const ReminderSyncHost({super.key, required this.child});

  final Widget child;

  @override
  State<ReminderSyncHost> createState() => _ReminderSyncHostState();
}

class _ReminderSyncHostState extends State<ReminderSyncHost>
    with WidgetsBindingObserver {
  late final ReminderSyncService _service;

  @override
  void initState() {
    super.initState();
    _service = ReminderSyncService(context.read<NotificationScheduler>());
    WidgetsBinding.instance.addObserver(this);
    // Find out whether notifications are allowed (does not ask the user).
    context.read<NotificationSettingsProvider>().refreshPermission();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // The user may have changed the permission in the system settings.
    if (state == AppLifecycleState.resumed) {
      context.read<NotificationSettingsProvider>().refreshPermission();
    }
  }

  @override
  Widget build(BuildContext context) {
    final goals = context.watch<GoalsProvider>();
    final tasks = context.watch<TasksProvider>();
    final notifications = context.watch<NotificationSettingsProvider>();
    final locale = context.watch<SettingsProvider>().locale;

    // Wait until the data has really been loaded, so a half-loaded list never
    // cancels reminders by mistake.
    if (goals.state == GoalsLoadState.ready &&
        tasks.state == TasksLoadState.ready) {
      final snapshot = ReminderSnapshot(
        goals: goals.goals,
        tasks: tasks.allTasks,
        settings: notifications.settings,
        locale: locale,
      );
      // The permission is part of the state: when it changes, sync again.
      final permission = notifications.permission;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || permission == NotificationPermission.unknown) return;
        _service.sync(snapshot);
      });
    }
    return widget.child;
  }
}
