// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'أهداف بيسان';

  @override
  String get navHome => 'Home';

  @override
  String get navGoals => 'Goals';

  @override
  String get navAchievements => 'Achievements';

  @override
  String get navSettings => 'Settings';

  @override
  String get welcomeTitle => 'Welcome back';

  @override
  String get welcomeSubtitle => 'Let\'s make progress on your goals today.';

  @override
  String get statTotalGoals => 'Total Goals';

  @override
  String get statCompletedGoals => 'Completed Goals';

  @override
  String get statInProgress => 'In Progress';

  @override
  String get statOverdue => 'Overdue Goals';

  @override
  String get overallProgress => 'Overall Progress';

  @override
  String overallProgressSummary(int completed, int total) {
    final intl.NumberFormat completedNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String completedString = completedNumberFormat.format(completed);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return '$completedString of $totalString goals completed';
  }

  @override
  String get dashboardCurrentGoals => 'Current Goals';

  @override
  String get viewAll => 'View all';

  @override
  String get upcomingDeadlines => 'Upcoming Deadlines';

  @override
  String get noUpcomingDeadlines => 'No upcoming deadlines';

  @override
  String get addGoal => 'Add Goal';

  @override
  String percentValue(double value) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.percentPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '$valueString';
  }

  @override
  String get goalsTitle => 'My Goals';

  @override
  String get goalsSubtitle =>
      'Track, filter and organize everything you\'re working towards.';

  @override
  String get searchGoalsHint => 'Search goals';

  @override
  String get filterAll => 'All';

  @override
  String get filterCategory => 'Category';

  @override
  String get filterStatus => 'Status';

  @override
  String get sortBy => 'Sort';

  @override
  String get sortDeadline => 'Nearest deadline';

  @override
  String get sortPriority => 'Priority';

  @override
  String goalsCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString goals',
      one: '1 goal',
      zero: 'No goals',
    );
    return '$_temp0';
  }

  @override
  String get emptyGoalsTitle => 'No goals found';

  @override
  String get emptyGoalsMessage =>
      'Try a different search or clear the filters.';

  @override
  String get clearFilters => 'Clear filters';

  @override
  String get categoryHealth => 'Health';

  @override
  String get categoryFinance => 'Finance';

  @override
  String get categoryCareer => 'Career';

  @override
  String get statusInProgress => 'In Progress';

  @override
  String get statusCompleted => 'Completed';

  @override
  String get statusOverdue => 'Overdue';

  @override
  String get priorityHigh => 'High';

  @override
  String get priorityMedium => 'Medium';

  @override
  String get priorityLow => 'Low';

  @override
  String goalDue(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Due $dateString';
  }

  @override
  String goalCompletedOn(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Completed on $dateString';
  }

  @override
  String deadlineDaysLeft(int days) {
    final intl.NumberFormat daysNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String daysString = daysNumberFormat.format(days);

    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$daysString days left',
      one: '1 day left',
      zero: 'Due today',
    );
    return '$_temp0';
  }

  @override
  String deadlineOverdueDays(int days) {
    final intl.NumberFormat daysNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String daysString = daysNumberFormat.format(days);

    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Overdue by $daysString days',
      one: 'Overdue by 1 day',
    );
    return '$_temp0';
  }

  @override
  String get achievementsTitle => 'Achievements';

  @override
  String get achievementsSubtitle =>
      'Everything you\'ve completed, all in one place.';

  @override
  String achievementsCompletedCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString goals completed',
      one: '1 goal completed',
      zero: 'No goals completed',
    );
    return '$_temp0';
  }

  @override
  String get emptyAchievementsTitle => 'No achievements yet';

  @override
  String get emptyAchievementsMessage => 'Completed goals will appear here.';

  @override
  String get reviewTitle => 'Review';

  @override
  String get reviewPlaceholder => 'Your progress reviews will appear here.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsSubtitle => 'Make Ahdafi feel right for you.';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsOther => 'Other';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeSystem => 'System default';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageEnglish => 'English';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get settingsNotificationsSubtitle => 'Reminders for your goals';

  @override
  String get settingsAbout => 'About Ahdafi';

  @override
  String get settingsVersion => 'Version';

  @override
  String get aboutDescription =>
      'Ahdafi helps you set personal goals and follow your progress. Your data stays on your device.';

  @override
  String get close => 'Close';

  @override
  String get categoryEducation => 'Education';

  @override
  String get categoryPersonalDevelopment => 'Personal Development';

  @override
  String get categoryRelationships => 'Relationships';

  @override
  String get categoryTravel => 'Travel';

  @override
  String get categoryOther => 'Other';

  @override
  String get statusNotStarted => 'Not Started';

  @override
  String get statusPaused => 'Paused';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String priorityTag(String priority) {
    return '$priority priority';
  }

  @override
  String get sortNewest => 'Recently added';

  @override
  String countValue(int value) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '$valueString';
  }

  @override
  String get editGoal => 'Edit Goal';

  @override
  String get fieldTitle => 'Title';

  @override
  String get fieldTitleHint => 'What do you want to achieve?';

  @override
  String get fieldDescription => 'Description (optional)';

  @override
  String get fieldCategory => 'Category';

  @override
  String get fieldPriority => 'Priority';

  @override
  String get fieldStatus => 'Status';

  @override
  String get fieldStartDate => 'Start date';

  @override
  String get fieldDeadline => 'Deadline';

  @override
  String get selectDate => 'Select date';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String dateValue(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String get errorTitleRequired => 'Please enter a title';

  @override
  String errorTitleTooLong(int max) {
    final intl.NumberFormat maxNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String maxString = maxNumberFormat.format(max);

    return 'The title cannot be longer than $maxString characters';
  }

  @override
  String errorDescriptionTooLong(int max) {
    final intl.NumberFormat maxNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String maxString = maxNumberFormat.format(max);

    return 'The description cannot be longer than $maxString characters';
  }

  @override
  String get errorDeadlineRequired => 'Please choose a deadline';

  @override
  String get errorDeadlineBeforeStart =>
      'The deadline cannot be before the start date';

  @override
  String get goalSaved => 'Goal saved';

  @override
  String get goalDeleted => 'Goal deleted';

  @override
  String get saveFailed => 'Could not save the goal. Please try again.';

  @override
  String get deleteFailed => 'Could not delete the goal. Please try again.';

  @override
  String get loadFailed => 'Could not load your goals';

  @override
  String get retry => 'Try again';

  @override
  String get deleteGoalTitle => 'Delete this goal?';

  @override
  String deleteGoalMessage(String title) {
    return '\"$title\" and all of its tasks will be permanently deleted. This action cannot be undone.';
  }

  @override
  String get emptyAllGoalsTitle => 'No goals yet';

  @override
  String get emptyAllGoalsMessage =>
      'Create your first goal and start tracking it.';

  @override
  String get noCurrentGoals =>
      'No active goals yet. Tap Add Goal to create one.';

  @override
  String get detailsTitle => 'Goal Details';

  @override
  String get noDescription => 'No description';

  @override
  String get detailCreated => 'Created';

  @override
  String get detailUpdated => 'Last updated';

  @override
  String get tasksTitle => 'Tasks';

  @override
  String get addTask => 'Add Task';

  @override
  String get editTask => 'Edit Task';

  @override
  String get taskDetailsTitle => 'Task Details';

  @override
  String get progressTitle => 'Progress';

  @override
  String tasksProgressSummary(int completed, int total) {
    final intl.NumberFormat completedNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String completedString = completedNumberFormat.format(completed);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return '$completedString of $totalString tasks completed';
  }

  @override
  String get noTasksYet => 'No tasks yet';

  @override
  String get emptyTasksTitle => 'No tasks for this goal yet';

  @override
  String get emptyTasksMessage =>
      'Break your goal into tasks to track your progress.';

  @override
  String get fieldGoal => 'Goal';

  @override
  String get fieldDueDate => 'Due date';

  @override
  String get fieldDueDateOptional => 'Due date (optional)';

  @override
  String get clearDate => 'Clear date';

  @override
  String markAs(String status) {
    return 'Mark as $status';
  }

  @override
  String get taskSaved => 'Task saved';

  @override
  String get taskDeleted => 'Task deleted';

  @override
  String get taskSaveFailed => 'Could not save the task. Please try again.';

  @override
  String get taskUpdateFailed => 'Could not update the task. Please try again.';

  @override
  String get taskDeleteFailed => 'Could not delete the task. Please try again.';

  @override
  String get deleteTaskTitle => 'Delete this task?';

  @override
  String deleteTaskMessage(String title) {
    return '\"$title\" will be permanently deleted. This action cannot be undone.';
  }

  @override
  String get errorDueDateBeforeGoalStart =>
      'The due date cannot be before the goal\'s start date';

  @override
  String get notifChannelName => 'Reminders';

  @override
  String get notifChannelDescription =>
      'Reminders for task due dates and goal deadlines';

  @override
  String get notifTaskTomorrowTitle => 'Task due tomorrow';

  @override
  String notifTaskTomorrowBody(String title) {
    return '\"$title\" is due tomorrow.';
  }

  @override
  String get notifTaskTodayTitle => 'Task due today';

  @override
  String notifTaskTodayBody(String title) {
    return '\"$title\" is due today.';
  }

  @override
  String get notifGoalTomorrowTitle => 'Goal deadline tomorrow';

  @override
  String notifGoalTomorrowBody(String title) {
    return 'The deadline for \"$title\" is tomorrow.';
  }

  @override
  String get notifGoalTodayTitle => 'Goal deadline today';

  @override
  String notifGoalTodayBody(String title) {
    return 'The deadline for \"$title\" is today.';
  }

  @override
  String get reminderToggle => 'Remind me';

  @override
  String get reminderNeedsDate => 'Add a due date to turn on reminders';

  @override
  String get reminderDayBefore => '1 day before';

  @override
  String get reminderOnDueDate => 'On the due date';

  @override
  String get reminderOnDeadline => 'On the deadline';

  @override
  String get reminderTime => 'Reminder time';

  @override
  String get reminderTimeDefault => 'default';

  @override
  String get reminderUseDefaultTime => 'Use the default time';

  @override
  String get reminderPastNotice =>
      'A reminder whose time has already passed will not be scheduled.';

  @override
  String get reminderSkippedPast =>
      'Some reminders were not scheduled because their time has already passed.';

  @override
  String get notificationsOffNotice =>
      'Notifications are turned off, so reminders will not appear. You can change this in Settings.';

  @override
  String get settingsReminders => 'Reminders';

  @override
  String get notifPermissionGranted => 'Notifications are allowed';

  @override
  String get notifPermissionDenied => 'Notifications are blocked';

  @override
  String get notifPermissionDeniedHelp =>
      'Allow notifications for Ahdafi to receive reminders. If the request does not appear, turn them on in your phone\'s system settings.';

  @override
  String get notifPermissionUnknown => 'Checking notification permission…';

  @override
  String get notifPermissionUnsupported =>
      'Reminders are only available on Android for now.';

  @override
  String get notifAllow => 'Allow notifications';

  @override
  String get notifMasterTitle => 'Enable notifications';

  @override
  String get notifMasterSubtitle => 'Turn all reminders on or off';

  @override
  String get notifTasksTitle => 'Task reminders';

  @override
  String get notifTasksSubtitle => 'Before and on task due dates';

  @override
  String get notifGoalsTitle => 'Goal reminders';

  @override
  String get notifGoalsSubtitle => 'Before and on goal deadlines';

  @override
  String get notifTimeSubtitle =>
      'Used for reminders that do not have their own time';

  @override
  String get notifHowTitle => 'How reminders work';

  @override
  String get notifHowBody =>
      'Reminders are scheduled on your device only. They work offline and nothing is sent to any server. Android asks for your permission before an app can show notifications. A reminder whose time has already passed is not scheduled, and completed tasks or finished goals do not remind you.';

  @override
  String get notifSummaryOn => 'On';

  @override
  String get notifSummaryOff => 'Off';

  @override
  String get reminderNeedsDeadline => 'Choose a deadline to turn on reminders';

  @override
  String get navInsights => 'Insights';

  @override
  String get insightsTitle => 'Insights';

  @override
  String get insightsSubtitle =>
      'Understand your progress with real numbers from your goals and tasks.';

  @override
  String get insightsEmptyTitle => 'Nothing to analyze yet';

  @override
  String get insightsEmptyMessage =>
      'Add goals and tasks, and your insights will appear here.';

  @override
  String get insightsGoalOverview => 'Goal overview';

  @override
  String get insightsTaskOverview => 'Task overview';

  @override
  String get statActiveGoals => 'Active goals';

  @override
  String get statTotalTasks => 'Total tasks';

  @override
  String get statCompletedTasks => 'Completed tasks';

  @override
  String get statPendingTasks => 'Pending tasks';

  @override
  String get statTaskCompletionRate => 'Completion rate';

  @override
  String get insightsPeriodTitle => 'Task completion activity';

  @override
  String get periodDaily => 'Daily';

  @override
  String get periodWeekly => 'Weekly';

  @override
  String get periodMonthly => 'Monthly';

  @override
  String get periodWindowDaily => 'Last 7 days';

  @override
  String get periodWindowWeekly => 'Last 8 weeks';

  @override
  String get periodWindowMonthly => 'Last 6 months';

  @override
  String insightsDateRange(DateTime start, DateTime end) {
    final intl.DateFormat startDateFormat = intl.DateFormat.MMMd(localeName);
    final String startString = startDateFormat.format(start);
    final intl.DateFormat endDateFormat = intl.DateFormat.MMMd(localeName);
    final String endString = endDateFormat.format(end);

    return '$startString – $endString';
  }

  @override
  String periodTotalCompleted(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString tasks completed',
      one: '1 task completed',
      zero: 'No tasks completed',
    );
    return '$_temp0';
  }

  @override
  String periodTrendUp(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString more than the previous period';
  }

  @override
  String periodTrendDown(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString fewer than the previous period';
  }

  @override
  String get periodTrendSame => 'Same as the previous period';

  @override
  String get periodNoActivity => 'No completed tasks in this period';

  @override
  String undatedCompletedNote(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$countString completed tasks have no recorded completion date (they were completed before dates were tracked), so they are not shown in this chart.',
      one:
          '1 completed task has no recorded completion date (it was completed before dates were tracked), so it is not shown in this chart.',
    );
    return '$_temp0';
  }

  @override
  String get statusDistributionTitle => 'Task status';

  @override
  String get insightsTasksUnit => 'tasks';

  @override
  String get goalProgressTitle => 'Goal progress';

  @override
  String goalProgressMore(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$countString more goals',
      one: '+1 more goal',
    );
    return '$_temp0';
  }

  @override
  String get categoryChartTitle => 'Goals by category';

  @override
  String get activityTitle => 'Recent activity';

  @override
  String get activityHistoryTitle => 'Activity history';

  @override
  String get activityEmptyTitle => 'No activity yet';

  @override
  String get activityEmptyMessage =>
      'Changes you make to goals and tasks from now on will appear here.';

  @override
  String get activityGoalCreated => 'Goal created';

  @override
  String get activityGoalCompleted => 'Goal completed';

  @override
  String get activityGoalStatusChanged => 'Goal status changed';

  @override
  String get activityGoalDeleted => 'Goal deleted';

  @override
  String get activityTaskCreated => 'Task created';

  @override
  String get activityTaskCompleted => 'Task completed';

  @override
  String get activityTaskStatusChanged => 'Task status changed';

  @override
  String get activityTaskDeleted => 'Task deleted';

  @override
  String activityStatusFromTo(String oldStatus, String newStatus) {
    return 'From $oldStatus to $newStatus';
  }

  @override
  String activityWhen(DateTime date, DateTime time) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);
    final intl.DateFormat timeDateFormat = intl.DateFormat.jm(localeName);
    final String timeString = timeDateFormat.format(time);

    return '$dateString · $timeString';
  }

  @override
  String get themeBisan => 'Bessan Theme 🌸';
}
