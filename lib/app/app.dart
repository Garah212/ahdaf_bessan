import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_theme.dart';
import '../features/activity/domain/activity_repository.dart';
import '../features/activity/presentation/providers/activity_provider.dart';
import '../features/goals/domain/goals_repository.dart';
import '../features/insights/presentation/providers/insights_provider.dart';
import '../features/goals/presentation/providers/goals_list_provider.dart';
import '../features/goals/presentation/providers/goals_provider.dart';
import '../features/reminders/data/noop_notification_scheduler.dart';
import '../features/reminders/data/notification_settings_repository.dart';
import '../features/reminders/domain/notification_scheduler.dart';
import '../features/reminders/presentation/providers/notification_settings_provider.dart';
import '../features/reminders/presentation/reminder_sync_host.dart';
import '../features/settings/data/settings_repository.dart';
import '../features/tasks/domain/tasks_repository.dart';
import '../features/tasks/presentation/providers/tasks_provider.dart';
import '../features/settings/presentation/providers/settings_provider.dart';
import 'localization/l10n.dart';
import 'router/app_router.dart';
import 'router/navigation_controller.dart';

class AhdafiApp extends StatelessWidget {
  const AhdafiApp({
    super.key,
    required this.settingsRepository,
    required this.goalsRepository,
    required this.tasksRepository,
    required this.notificationSettingsRepository,
    required this.activityRepository,
    this.notificationScheduler = const NoopNotificationScheduler(),
  });

  final SettingsRepository settingsRepository;
  final GoalsRepository goalsRepository;
  final TasksRepository tasksRepository;
  final NotificationSettingsRepository notificationSettingsRepository;
  final ActivityRepository activityRepository;

  /// Android notifications; a do-nothing version is used where unsupported.
  final NotificationScheduler notificationScheduler;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<NotificationScheduler>.value(value: notificationScheduler),
        ChangeNotifierProvider(
          create: (_) => NotificationSettingsProvider(
            notificationSettingsRepository,
            notificationScheduler,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => SettingsProvider(settingsRepository),
        ),
        ChangeNotifierProvider(create: (_) => NavigationController()),
        ChangeNotifierProvider(create: (_) => GoalsListProvider()),
        ChangeNotifierProvider(
          create: (_) => ActivityProvider(activityRepository)..load(),
        ),
        ChangeNotifierProvider(create: (_) => InsightsProvider()),
        ChangeNotifierProvider(
          create: (context) => GoalsProvider(
            goalsRepository,
            activity: context.read<ActivityProvider>(),
          )..load(),
        ),
        ChangeNotifierProvider(
          create: (context) => TasksProvider(
            tasksRepository,
            activity: context.read<ActivityProvider>(),
          )..load(),
        ),
      ],
      child: const _AppView(),
    );
  }
}

class _AppView extends StatelessWidget {
  const _AppView();

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();

    // Setting `locale` makes Flutter pick RTL for Arabic and LTR for English.
    return MaterialApp(
      onGenerateTitle: (context) => context.l10n.appName,
      debugShowCheckedModeBanner: false,
      builder: (context, child) =>
          ReminderSyncHost(child: child ?? const SizedBox.shrink()),
      theme: settings.isBisan ? AppTheme.bisan : AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: settings.themeMode,
      locale: settings.locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      initialRoute: AppRoutes.home,
      onGenerateRoute: AppRouter.onGenerateRoute,
    );
  }
}
