import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'core/database/app_database.dart';
import 'features/activity/data/sqlite_activity_repository.dart';
import 'features/goals/data/sqlite_goals_repository.dart';
import 'features/reminders/data/local_notification_scheduler.dart';
import 'features/reminders/data/notification_settings_repository.dart';
import 'features/settings/data/settings_repository.dart';
import 'features/tasks/data/sqlite_tasks_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final database = AppDatabase();

  // Local notifications (Android). Never throws; unsupported platforms just
  // get a scheduler that does nothing.
  final scheduler = LocalNotificationScheduler();
  await scheduler.initialize();

  runApp(
    AhdafiApp(
      settingsRepository: SettingsRepository(prefs),
      goalsRepository: SqliteGoalsRepository(database),
      tasksRepository: SqliteTasksRepository(database),
      notificationSettingsRepository: NotificationSettingsRepository(prefs),
      activityRepository: SqliteActivityRepository(database),
      notificationScheduler: scheduler,
    ),
  );
}
