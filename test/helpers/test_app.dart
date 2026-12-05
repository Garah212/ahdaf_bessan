import 'package:ahdafi/app/app.dart';
import 'package:ahdafi/features/activity/domain/activity_repository.dart';
import 'package:ahdafi/core/constants/app_constants.dart';
import 'package:ahdafi/features/goals/domain/goals_repository.dart';
import 'package:ahdafi/features/reminders/data/noop_notification_scheduler.dart';
import 'package:ahdafi/features/reminders/data/notification_settings_repository.dart';
import 'package:ahdafi/features/reminders/domain/notification_scheduler.dart';
import 'package:ahdafi/features/settings/data/settings_repository.dart';
import 'package:ahdafi/features/tasks/domain/tasks_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'in_memory_activity_repository.dart';
import 'in_memory_goals_repository.dart';
import 'in_memory_tasks_repository.dart';

/// Starts the whole app with in-memory repositories. By default it uses the
/// English language, five seed goals, three seed tasks and a notification
/// scheduler that does nothing (like an unsupported platform).
Future<SharedPreferences> pumpApp(
  WidgetTester tester, {
  Map<String, Object> prefs = const {AppConstants.localeKey: 'en'},
  GoalsRepository? goals,
  TasksRepository? tasks,
  NotificationScheduler? scheduler,
  ActivityRepository? activity,
}) async {
  // Remove any app that is still on screen, so calling this again behaves
  // like a real restart (new providers, new scheduler, fresh navigation).
  await tester.pumpWidget(const SizedBox.shrink());

  SharedPreferences.setMockInitialValues(prefs);
  final sharedPrefs = await SharedPreferences.getInstance();
  final goalsRepository = goals ?? InMemoryGoalsRepository(seedGoalInputs());
  await tester.pumpWidget(
    AhdafiApp(
      settingsRepository: SettingsRepository(sharedPrefs),
      goalsRepository: goalsRepository,
      tasksRepository: tasks ??
          InMemoryTasksRepository(goalsRepository, seed: seedTasks()),
      notificationSettingsRepository: NotificationSettingsRepository(sharedPrefs),
      activityRepository: activity ?? InMemoryActivityRepository(),
      notificationScheduler: scheduler ?? const NoopNotificationScheduler(),
    ),
  );
  await tester.pumpAndSettle();
  return sharedPrefs;
}

/// Makes the test screen tall enough to show long lists without scrolling.
void useTallScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}
