import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en')
  ];

  /// Application name (shown in Arabic in every language).
  ///
  /// In en, this message translates to:
  /// **'أهداف بيسان'**
  String get appName;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navGoals.
  ///
  /// In en, this message translates to:
  /// **'Goals'**
  String get navGoals;

  /// No description provided for @navAchievements.
  ///
  /// In en, this message translates to:
  /// **'Achievements'**
  String get navAchievements;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get welcomeTitle;

  /// No description provided for @welcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Let\'s make progress on your goals today.'**
  String get welcomeSubtitle;

  /// No description provided for @statTotalGoals.
  ///
  /// In en, this message translates to:
  /// **'Total Goals'**
  String get statTotalGoals;

  /// No description provided for @statCompletedGoals.
  ///
  /// In en, this message translates to:
  /// **'Completed Goals'**
  String get statCompletedGoals;

  /// No description provided for @statInProgress.
  ///
  /// In en, this message translates to:
  /// **'In Progress'**
  String get statInProgress;

  /// No description provided for @statOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue Goals'**
  String get statOverdue;

  /// No description provided for @overallProgress.
  ///
  /// In en, this message translates to:
  /// **'Overall Progress'**
  String get overallProgress;

  /// No description provided for @overallProgressSummary.
  ///
  /// In en, this message translates to:
  /// **'{completed} of {total} goals completed'**
  String overallProgressSummary(int completed, int total);

  /// No description provided for @dashboardCurrentGoals.
  ///
  /// In en, this message translates to:
  /// **'Current Goals'**
  String get dashboardCurrentGoals;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get viewAll;

  /// No description provided for @upcomingDeadlines.
  ///
  /// In en, this message translates to:
  /// **'Upcoming Deadlines'**
  String get upcomingDeadlines;

  /// No description provided for @noUpcomingDeadlines.
  ///
  /// In en, this message translates to:
  /// **'No upcoming deadlines'**
  String get noUpcomingDeadlines;

  /// No description provided for @addGoal.
  ///
  /// In en, this message translates to:
  /// **'Add Goal'**
  String get addGoal;

  /// No description provided for @percentValue.
  ///
  /// In en, this message translates to:
  /// **'{value}'**
  String percentValue(double value);

  /// No description provided for @goalsTitle.
  ///
  /// In en, this message translates to:
  /// **'My Goals'**
  String get goalsTitle;

  /// No description provided for @goalsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Track, filter and organize everything you\'re working towards.'**
  String get goalsSubtitle;

  /// No description provided for @searchGoalsHint.
  ///
  /// In en, this message translates to:
  /// **'Search goals'**
  String get searchGoalsHint;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @filterCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get filterCategory;

  /// No description provided for @filterStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get filterStatus;

  /// No description provided for @sortBy.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get sortBy;

  /// No description provided for @sortDeadline.
  ///
  /// In en, this message translates to:
  /// **'Nearest deadline'**
  String get sortDeadline;

  /// No description provided for @sortPriority.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get sortPriority;

  /// No description provided for @goalsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No goals} =1{1 goal} other{{count} goals}}'**
  String goalsCount(int count);

  /// No description provided for @emptyGoalsTitle.
  ///
  /// In en, this message translates to:
  /// **'No goals found'**
  String get emptyGoalsTitle;

  /// No description provided for @emptyGoalsMessage.
  ///
  /// In en, this message translates to:
  /// **'Try a different search or clear the filters.'**
  String get emptyGoalsMessage;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get clearFilters;

  /// No description provided for @categoryHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get categoryHealth;

  /// No description provided for @categoryFinance.
  ///
  /// In en, this message translates to:
  /// **'Finance'**
  String get categoryFinance;

  /// No description provided for @categoryCareer.
  ///
  /// In en, this message translates to:
  /// **'Career'**
  String get categoryCareer;

  /// No description provided for @statusInProgress.
  ///
  /// In en, this message translates to:
  /// **'In Progress'**
  String get statusInProgress;

  /// No description provided for @statusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get statusCompleted;

  /// No description provided for @statusOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get statusOverdue;

  /// No description provided for @priorityHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get priorityHigh;

  /// No description provided for @priorityMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get priorityMedium;

  /// No description provided for @priorityLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get priorityLow;

  /// No description provided for @goalDue.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String goalDue(DateTime date);

  /// No description provided for @goalCompletedOn.
  ///
  /// In en, this message translates to:
  /// **'Completed on {date}'**
  String goalCompletedOn(DateTime date);

  /// No description provided for @deadlineDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{Due today} =1{1 day left} other{{days} days left}}'**
  String deadlineDaysLeft(int days);

  /// No description provided for @deadlineOverdueDays.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Overdue by 1 day} other{Overdue by {days} days}}'**
  String deadlineOverdueDays(int days);

  /// No description provided for @achievementsTitle.
  ///
  /// In en, this message translates to:
  /// **'Achievements'**
  String get achievementsTitle;

  /// No description provided for @achievementsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Everything you\'ve completed, all in one place.'**
  String get achievementsSubtitle;

  /// No description provided for @achievementsCompletedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No goals completed} =1{1 goal completed} other{{count} goals completed}}'**
  String achievementsCompletedCount(int count);

  /// No description provided for @emptyAchievementsTitle.
  ///
  /// In en, this message translates to:
  /// **'No achievements yet'**
  String get emptyAchievementsTitle;

  /// No description provided for @emptyAchievementsMessage.
  ///
  /// In en, this message translates to:
  /// **'Completed goals will appear here.'**
  String get emptyAchievementsMessage;

  /// No description provided for @reviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get reviewTitle;

  /// No description provided for @reviewPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Your progress reviews will appear here.'**
  String get reviewPlaceholder;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Make Ahdafi feel right for you.'**
  String get settingsSubtitle;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get settingsOther;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get themeSystem;

  /// No description provided for @languageArabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get languageArabic;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @settingsNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get settingsNotifications;

  /// No description provided for @settingsNotificationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Reminders for your goals'**
  String get settingsNotificationsSubtitle;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About Ahdafi'**
  String get settingsAbout;

  /// No description provided for @settingsVersion.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get settingsVersion;

  /// No description provided for @aboutDescription.
  ///
  /// In en, this message translates to:
  /// **'Ahdafi helps you set personal goals and follow your progress. Your data stays on your device.'**
  String get aboutDescription;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @categoryEducation.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get categoryEducation;

  /// No description provided for @categoryPersonalDevelopment.
  ///
  /// In en, this message translates to:
  /// **'Personal Development'**
  String get categoryPersonalDevelopment;

  /// No description provided for @categoryRelationships.
  ///
  /// In en, this message translates to:
  /// **'Relationships'**
  String get categoryRelationships;

  /// No description provided for @categoryTravel.
  ///
  /// In en, this message translates to:
  /// **'Travel'**
  String get categoryTravel;

  /// No description provided for @categoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get categoryOther;

  /// No description provided for @statusNotStarted.
  ///
  /// In en, this message translates to:
  /// **'Not Started'**
  String get statusNotStarted;

  /// No description provided for @statusPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get statusPaused;

  /// No description provided for @statusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get statusCancelled;

  /// No description provided for @priorityTag.
  ///
  /// In en, this message translates to:
  /// **'{priority} priority'**
  String priorityTag(String priority);

  /// No description provided for @sortNewest.
  ///
  /// In en, this message translates to:
  /// **'Recently added'**
  String get sortNewest;

  /// No description provided for @countValue.
  ///
  /// In en, this message translates to:
  /// **'{value}'**
  String countValue(int value);

  /// No description provided for @editGoal.
  ///
  /// In en, this message translates to:
  /// **'Edit Goal'**
  String get editGoal;

  /// No description provided for @fieldTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get fieldTitle;

  /// No description provided for @fieldTitleHint.
  ///
  /// In en, this message translates to:
  /// **'What do you want to achieve?'**
  String get fieldTitleHint;

  /// No description provided for @fieldDescription.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get fieldDescription;

  /// No description provided for @fieldCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get fieldCategory;

  /// No description provided for @fieldPriority.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get fieldPriority;

  /// No description provided for @fieldStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get fieldStatus;

  /// No description provided for @fieldStartDate.
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get fieldStartDate;

  /// No description provided for @fieldDeadline.
  ///
  /// In en, this message translates to:
  /// **'Deadline'**
  String get fieldDeadline;

  /// No description provided for @selectDate.
  ///
  /// In en, this message translates to:
  /// **'Select date'**
  String get selectDate;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @dateValue.
  ///
  /// In en, this message translates to:
  /// **'{date}'**
  String dateValue(DateTime date);

  /// No description provided for @errorTitleRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a title'**
  String get errorTitleRequired;

  /// No description provided for @errorTitleTooLong.
  ///
  /// In en, this message translates to:
  /// **'The title cannot be longer than {max} characters'**
  String errorTitleTooLong(int max);

  /// No description provided for @errorDescriptionTooLong.
  ///
  /// In en, this message translates to:
  /// **'The description cannot be longer than {max} characters'**
  String errorDescriptionTooLong(int max);

  /// No description provided for @errorDeadlineRequired.
  ///
  /// In en, this message translates to:
  /// **'Please choose a deadline'**
  String get errorDeadlineRequired;

  /// No description provided for @errorDeadlineBeforeStart.
  ///
  /// In en, this message translates to:
  /// **'The deadline cannot be before the start date'**
  String get errorDeadlineBeforeStart;

  /// No description provided for @goalSaved.
  ///
  /// In en, this message translates to:
  /// **'Goal saved'**
  String get goalSaved;

  /// No description provided for @goalDeleted.
  ///
  /// In en, this message translates to:
  /// **'Goal deleted'**
  String get goalDeleted;

  /// No description provided for @saveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the goal. Please try again.'**
  String get saveFailed;

  /// No description provided for @deleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not delete the goal. Please try again.'**
  String get deleteFailed;

  /// No description provided for @loadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load your goals'**
  String get loadFailed;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @deleteGoalTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this goal?'**
  String get deleteGoalTitle;

  /// No description provided for @deleteGoalMessage.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" and all of its tasks will be permanently deleted. This action cannot be undone.'**
  String deleteGoalMessage(String title);

  /// No description provided for @emptyAllGoalsTitle.
  ///
  /// In en, this message translates to:
  /// **'No goals yet'**
  String get emptyAllGoalsTitle;

  /// No description provided for @emptyAllGoalsMessage.
  ///
  /// In en, this message translates to:
  /// **'Create your first goal and start tracking it.'**
  String get emptyAllGoalsMessage;

  /// No description provided for @noCurrentGoals.
  ///
  /// In en, this message translates to:
  /// **'No active goals yet. Tap Add Goal to create one.'**
  String get noCurrentGoals;

  /// No description provided for @detailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Goal Details'**
  String get detailsTitle;

  /// No description provided for @noDescription.
  ///
  /// In en, this message translates to:
  /// **'No description'**
  String get noDescription;

  /// No description provided for @detailCreated.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get detailCreated;

  /// No description provided for @detailUpdated.
  ///
  /// In en, this message translates to:
  /// **'Last updated'**
  String get detailUpdated;

  /// No description provided for @tasksTitle.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get tasksTitle;

  /// No description provided for @addTask.
  ///
  /// In en, this message translates to:
  /// **'Add Task'**
  String get addTask;

  /// No description provided for @editTask.
  ///
  /// In en, this message translates to:
  /// **'Edit Task'**
  String get editTask;

  /// No description provided for @taskDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Task Details'**
  String get taskDetailsTitle;

  /// No description provided for @progressTitle.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get progressTitle;

  /// No description provided for @tasksProgressSummary.
  ///
  /// In en, this message translates to:
  /// **'{completed} of {total} tasks completed'**
  String tasksProgressSummary(int completed, int total);

  /// No description provided for @noTasksYet.
  ///
  /// In en, this message translates to:
  /// **'No tasks yet'**
  String get noTasksYet;

  /// No description provided for @emptyTasksTitle.
  ///
  /// In en, this message translates to:
  /// **'No tasks for this goal yet'**
  String get emptyTasksTitle;

  /// No description provided for @emptyTasksMessage.
  ///
  /// In en, this message translates to:
  /// **'Break your goal into tasks to track your progress.'**
  String get emptyTasksMessage;

  /// No description provided for @fieldGoal.
  ///
  /// In en, this message translates to:
  /// **'Goal'**
  String get fieldGoal;

  /// No description provided for @fieldDueDate.
  ///
  /// In en, this message translates to:
  /// **'Due date'**
  String get fieldDueDate;

  /// No description provided for @fieldDueDateOptional.
  ///
  /// In en, this message translates to:
  /// **'Due date (optional)'**
  String get fieldDueDateOptional;

  /// No description provided for @clearDate.
  ///
  /// In en, this message translates to:
  /// **'Clear date'**
  String get clearDate;

  /// No description provided for @markAs.
  ///
  /// In en, this message translates to:
  /// **'Mark as {status}'**
  String markAs(String status);

  /// No description provided for @taskSaved.
  ///
  /// In en, this message translates to:
  /// **'Task saved'**
  String get taskSaved;

  /// No description provided for @taskDeleted.
  ///
  /// In en, this message translates to:
  /// **'Task deleted'**
  String get taskDeleted;

  /// No description provided for @taskSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the task. Please try again.'**
  String get taskSaveFailed;

  /// No description provided for @taskUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not update the task. Please try again.'**
  String get taskUpdateFailed;

  /// No description provided for @taskDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not delete the task. Please try again.'**
  String get taskDeleteFailed;

  /// No description provided for @deleteTaskTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this task?'**
  String get deleteTaskTitle;

  /// No description provided for @deleteTaskMessage.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" will be permanently deleted. This action cannot be undone.'**
  String deleteTaskMessage(String title);

  /// No description provided for @errorDueDateBeforeGoalStart.
  ///
  /// In en, this message translates to:
  /// **'The due date cannot be before the goal\'s start date'**
  String get errorDueDateBeforeGoalStart;

  /// No description provided for @notifChannelName.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get notifChannelName;

  /// No description provided for @notifChannelDescription.
  ///
  /// In en, this message translates to:
  /// **'Reminders for task due dates and goal deadlines'**
  String get notifChannelDescription;

  /// No description provided for @notifTaskTomorrowTitle.
  ///
  /// In en, this message translates to:
  /// **'Task due tomorrow'**
  String get notifTaskTomorrowTitle;

  /// No description provided for @notifTaskTomorrowBody.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" is due tomorrow.'**
  String notifTaskTomorrowBody(String title);

  /// No description provided for @notifTaskTodayTitle.
  ///
  /// In en, this message translates to:
  /// **'Task due today'**
  String get notifTaskTodayTitle;

  /// No description provided for @notifTaskTodayBody.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" is due today.'**
  String notifTaskTodayBody(String title);

  /// No description provided for @notifGoalTomorrowTitle.
  ///
  /// In en, this message translates to:
  /// **'Goal deadline tomorrow'**
  String get notifGoalTomorrowTitle;

  /// No description provided for @notifGoalTomorrowBody.
  ///
  /// In en, this message translates to:
  /// **'The deadline for \"{title}\" is tomorrow.'**
  String notifGoalTomorrowBody(String title);

  /// No description provided for @notifGoalTodayTitle.
  ///
  /// In en, this message translates to:
  /// **'Goal deadline today'**
  String get notifGoalTodayTitle;

  /// No description provided for @notifGoalTodayBody.
  ///
  /// In en, this message translates to:
  /// **'The deadline for \"{title}\" is today.'**
  String notifGoalTodayBody(String title);

  /// No description provided for @reminderToggle.
  ///
  /// In en, this message translates to:
  /// **'Remind me'**
  String get reminderToggle;

  /// No description provided for @reminderNeedsDate.
  ///
  /// In en, this message translates to:
  /// **'Add a due date to turn on reminders'**
  String get reminderNeedsDate;

  /// No description provided for @reminderDayBefore.
  ///
  /// In en, this message translates to:
  /// **'1 day before'**
  String get reminderDayBefore;

  /// No description provided for @reminderOnDueDate.
  ///
  /// In en, this message translates to:
  /// **'On the due date'**
  String get reminderOnDueDate;

  /// No description provided for @reminderOnDeadline.
  ///
  /// In en, this message translates to:
  /// **'On the deadline'**
  String get reminderOnDeadline;

  /// No description provided for @reminderTime.
  ///
  /// In en, this message translates to:
  /// **'Reminder time'**
  String get reminderTime;

  /// No description provided for @reminderTimeDefault.
  ///
  /// In en, this message translates to:
  /// **'default'**
  String get reminderTimeDefault;

  /// No description provided for @reminderUseDefaultTime.
  ///
  /// In en, this message translates to:
  /// **'Use the default time'**
  String get reminderUseDefaultTime;

  /// No description provided for @reminderPastNotice.
  ///
  /// In en, this message translates to:
  /// **'A reminder whose time has already passed will not be scheduled.'**
  String get reminderPastNotice;

  /// No description provided for @reminderSkippedPast.
  ///
  /// In en, this message translates to:
  /// **'Some reminders were not scheduled because their time has already passed.'**
  String get reminderSkippedPast;

  /// No description provided for @notificationsOffNotice.
  ///
  /// In en, this message translates to:
  /// **'Notifications are turned off, so reminders will not appear. You can change this in Settings.'**
  String get notificationsOffNotice;

  /// No description provided for @settingsReminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get settingsReminders;

  /// No description provided for @notifPermissionGranted.
  ///
  /// In en, this message translates to:
  /// **'Notifications are allowed'**
  String get notifPermissionGranted;

  /// No description provided for @notifPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Notifications are blocked'**
  String get notifPermissionDenied;

  /// No description provided for @notifPermissionDeniedHelp.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications for Ahdafi to receive reminders. If the request does not appear, turn them on in your phone\'s system settings.'**
  String get notifPermissionDeniedHelp;

  /// No description provided for @notifPermissionUnknown.
  ///
  /// In en, this message translates to:
  /// **'Checking notification permission…'**
  String get notifPermissionUnknown;

  /// No description provided for @notifPermissionUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Reminders are only available on Android for now.'**
  String get notifPermissionUnsupported;

  /// No description provided for @notifAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications'**
  String get notifAllow;

  /// No description provided for @notifMasterTitle.
  ///
  /// In en, this message translates to:
  /// **'Enable notifications'**
  String get notifMasterTitle;

  /// No description provided for @notifMasterSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Turn all reminders on or off'**
  String get notifMasterSubtitle;

  /// No description provided for @notifTasksTitle.
  ///
  /// In en, this message translates to:
  /// **'Task reminders'**
  String get notifTasksTitle;

  /// No description provided for @notifTasksSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Before and on task due dates'**
  String get notifTasksSubtitle;

  /// No description provided for @notifGoalsTitle.
  ///
  /// In en, this message translates to:
  /// **'Goal reminders'**
  String get notifGoalsTitle;

  /// No description provided for @notifGoalsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Before and on goal deadlines'**
  String get notifGoalsSubtitle;

  /// No description provided for @notifTimeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Used for reminders that do not have their own time'**
  String get notifTimeSubtitle;

  /// No description provided for @notifHowTitle.
  ///
  /// In en, this message translates to:
  /// **'How reminders work'**
  String get notifHowTitle;

  /// No description provided for @notifHowBody.
  ///
  /// In en, this message translates to:
  /// **'Reminders are scheduled on your device only. They work offline and nothing is sent to any server. Android asks for your permission before an app can show notifications. A reminder whose time has already passed is not scheduled, and completed tasks or finished goals do not remind you.'**
  String get notifHowBody;

  /// No description provided for @notifSummaryOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get notifSummaryOn;

  /// No description provided for @notifSummaryOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get notifSummaryOff;

  /// No description provided for @reminderNeedsDeadline.
  ///
  /// In en, this message translates to:
  /// **'Choose a deadline to turn on reminders'**
  String get reminderNeedsDeadline;

  /// No description provided for @navInsights.
  ///
  /// In en, this message translates to:
  /// **'Insights'**
  String get navInsights;

  /// No description provided for @insightsTitle.
  ///
  /// In en, this message translates to:
  /// **'Insights'**
  String get insightsTitle;

  /// No description provided for @insightsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Understand your progress with real numbers from your goals and tasks.'**
  String get insightsSubtitle;

  /// No description provided for @insightsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing to analyze yet'**
  String get insightsEmptyTitle;

  /// No description provided for @insightsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Add goals and tasks, and your insights will appear here.'**
  String get insightsEmptyMessage;

  /// No description provided for @insightsGoalOverview.
  ///
  /// In en, this message translates to:
  /// **'Goal overview'**
  String get insightsGoalOverview;

  /// No description provided for @insightsTaskOverview.
  ///
  /// In en, this message translates to:
  /// **'Task overview'**
  String get insightsTaskOverview;

  /// No description provided for @statActiveGoals.
  ///
  /// In en, this message translates to:
  /// **'Active goals'**
  String get statActiveGoals;

  /// No description provided for @statTotalTasks.
  ///
  /// In en, this message translates to:
  /// **'Total tasks'**
  String get statTotalTasks;

  /// No description provided for @statCompletedTasks.
  ///
  /// In en, this message translates to:
  /// **'Completed tasks'**
  String get statCompletedTasks;

  /// No description provided for @statPendingTasks.
  ///
  /// In en, this message translates to:
  /// **'Pending tasks'**
  String get statPendingTasks;

  /// No description provided for @statTaskCompletionRate.
  ///
  /// In en, this message translates to:
  /// **'Completion rate'**
  String get statTaskCompletionRate;

  /// No description provided for @insightsPeriodTitle.
  ///
  /// In en, this message translates to:
  /// **'Task completion activity'**
  String get insightsPeriodTitle;

  /// No description provided for @periodDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get periodDaily;

  /// No description provided for @periodWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get periodWeekly;

  /// No description provided for @periodMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get periodMonthly;

  /// No description provided for @periodWindowDaily.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get periodWindowDaily;

  /// No description provided for @periodWindowWeekly.
  ///
  /// In en, this message translates to:
  /// **'Last 8 weeks'**
  String get periodWindowWeekly;

  /// No description provided for @periodWindowMonthly.
  ///
  /// In en, this message translates to:
  /// **'Last 6 months'**
  String get periodWindowMonthly;

  /// No description provided for @insightsDateRange.
  ///
  /// In en, this message translates to:
  /// **'{start} – {end}'**
  String insightsDateRange(DateTime start, DateTime end);

  /// No description provided for @periodTotalCompleted.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No tasks completed} =1{1 task completed} other{{count} tasks completed}}'**
  String periodTotalCompleted(int count);

  /// No description provided for @periodTrendUp.
  ///
  /// In en, this message translates to:
  /// **'{count} more than the previous period'**
  String periodTrendUp(int count);

  /// No description provided for @periodTrendDown.
  ///
  /// In en, this message translates to:
  /// **'{count} fewer than the previous period'**
  String periodTrendDown(int count);

  /// No description provided for @periodTrendSame.
  ///
  /// In en, this message translates to:
  /// **'Same as the previous period'**
  String get periodTrendSame;

  /// No description provided for @periodNoActivity.
  ///
  /// In en, this message translates to:
  /// **'No completed tasks in this period'**
  String get periodNoActivity;

  /// No description provided for @undatedCompletedNote.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 completed task has no recorded completion date (it was completed before dates were tracked), so it is not shown in this chart.} other{{count} completed tasks have no recorded completion date (they were completed before dates were tracked), so they are not shown in this chart.}}'**
  String undatedCompletedNote(int count);

  /// No description provided for @statusDistributionTitle.
  ///
  /// In en, this message translates to:
  /// **'Task status'**
  String get statusDistributionTitle;

  /// No description provided for @insightsTasksUnit.
  ///
  /// In en, this message translates to:
  /// **'tasks'**
  String get insightsTasksUnit;

  /// No description provided for @goalProgressTitle.
  ///
  /// In en, this message translates to:
  /// **'Goal progress'**
  String get goalProgressTitle;

  /// No description provided for @goalProgressMore.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{+1 more goal} other{+{count} more goals}}'**
  String goalProgressMore(int count);

  /// No description provided for @categoryChartTitle.
  ///
  /// In en, this message translates to:
  /// **'Goals by category'**
  String get categoryChartTitle;

  /// No description provided for @activityTitle.
  ///
  /// In en, this message translates to:
  /// **'Recent activity'**
  String get activityTitle;

  /// No description provided for @activityHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Activity history'**
  String get activityHistoryTitle;

  /// No description provided for @activityEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No activity yet'**
  String get activityEmptyTitle;

  /// No description provided for @activityEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Changes you make to goals and tasks from now on will appear here.'**
  String get activityEmptyMessage;

  /// No description provided for @activityGoalCreated.
  ///
  /// In en, this message translates to:
  /// **'Goal created'**
  String get activityGoalCreated;

  /// No description provided for @activityGoalCompleted.
  ///
  /// In en, this message translates to:
  /// **'Goal completed'**
  String get activityGoalCompleted;

  /// No description provided for @activityGoalStatusChanged.
  ///
  /// In en, this message translates to:
  /// **'Goal status changed'**
  String get activityGoalStatusChanged;

  /// No description provided for @activityGoalDeleted.
  ///
  /// In en, this message translates to:
  /// **'Goal deleted'**
  String get activityGoalDeleted;

  /// No description provided for @activityTaskCreated.
  ///
  /// In en, this message translates to:
  /// **'Task created'**
  String get activityTaskCreated;

  /// No description provided for @activityTaskCompleted.
  ///
  /// In en, this message translates to:
  /// **'Task completed'**
  String get activityTaskCompleted;

  /// No description provided for @activityTaskStatusChanged.
  ///
  /// In en, this message translates to:
  /// **'Task status changed'**
  String get activityTaskStatusChanged;

  /// No description provided for @activityTaskDeleted.
  ///
  /// In en, this message translates to:
  /// **'Task deleted'**
  String get activityTaskDeleted;

  /// No description provided for @activityStatusFromTo.
  ///
  /// In en, this message translates to:
  /// **'From {oldStatus} to {newStatus}'**
  String activityStatusFromTo(String oldStatus, String newStatus);

  /// No description provided for @activityWhen.
  ///
  /// In en, this message translates to:
  /// **'{date} · {time}'**
  String activityWhen(DateTime date, DateTime time);

  /// No description provided for @themeBisan.
  ///
  /// In en, this message translates to:
  /// **'Bessan Theme 🌸'**
  String get themeBisan;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
