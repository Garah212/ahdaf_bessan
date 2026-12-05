// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'أهداف بيسان';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navGoals => 'الأهداف';

  @override
  String get navAchievements => 'الإنجازات';

  @override
  String get navSettings => 'الإعدادات';

  @override
  String get welcomeTitle => 'مرحباً بعودتك';

  @override
  String get welcomeSubtitle => 'لنحقق تقدماً في أهدافك اليوم.';

  @override
  String get statTotalGoals => 'إجمالي الأهداف';

  @override
  String get statCompletedGoals => 'الأهداف المكتملة';

  @override
  String get statInProgress => 'قيد التنفيذ';

  @override
  String get statOverdue => 'الأهداف المتأخرة';

  @override
  String get overallProgress => 'التقدم العام';

  @override
  String overallProgressSummary(int completed, int total) {
    final intl.NumberFormat completedNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String completedString = completedNumberFormat.format(completed);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return '$completedString من $totalString أهداف مكتملة';
  }

  @override
  String get dashboardCurrentGoals => 'الأهداف الحالية';

  @override
  String get viewAll => 'عرض الكل';

  @override
  String get upcomingDeadlines => 'المواعيد النهائية القادمة';

  @override
  String get noUpcomingDeadlines => 'لا توجد مواعيد نهائية قادمة';

  @override
  String get addGoal => 'إضافة هدف';

  @override
  String percentValue(double value) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.percentPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '$valueString';
  }

  @override
  String get goalsTitle => 'أهدافي';

  @override
  String get goalsSubtitle => 'تابع أهدافك وصنّفها ورتّبها في مكان واحد.';

  @override
  String get searchGoalsHint => 'ابحث في الأهداف';

  @override
  String get filterAll => 'الكل';

  @override
  String get filterCategory => 'الفئة';

  @override
  String get filterStatus => 'الحالة';

  @override
  String get sortBy => 'ترتيب';

  @override
  String get sortDeadline => 'الأقرب موعداً';

  @override
  String get sortPriority => 'الأولوية';

  @override
  String goalsCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString هدف',
      many: '$countString هدفاً',
      few: '$countString أهداف',
      two: 'هدفان',
      one: 'هدف واحد',
      zero: 'لا توجد أهداف',
    );
    return '$_temp0';
  }

  @override
  String get emptyGoalsTitle => 'لا توجد أهداف';

  @override
  String get emptyGoalsMessage => 'جرّب بحثاً مختلفاً أو أزل عوامل التصفية.';

  @override
  String get clearFilters => 'إزالة التصفية';

  @override
  String get categoryHealth => 'الصحة';

  @override
  String get categoryFinance => 'المال';

  @override
  String get categoryCareer => 'المهنة';

  @override
  String get statusInProgress => 'قيد التنفيذ';

  @override
  String get statusCompleted => 'مكتمل';

  @override
  String get statusOverdue => 'متأخر';

  @override
  String get priorityHigh => 'عالية';

  @override
  String get priorityMedium => 'متوسطة';

  @override
  String get priorityLow => 'منخفضة';

  @override
  String goalDue(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'الموعد $dateString';
  }

  @override
  String goalCompletedOn(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'اكتمل في $dateString';
  }

  @override
  String deadlineDaysLeft(int days) {
    final intl.NumberFormat daysNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String daysString = daysNumberFormat.format(days);

    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'باقي $daysString يوم',
      many: 'باقي $daysString يوماً',
      few: 'باقي $daysString أيام',
      two: 'باقي يومان',
      one: 'باقي يوم واحد',
      zero: 'يستحق اليوم',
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
      other: 'متأخر $daysString يوم',
      many: 'متأخر $daysString يوماً',
      few: 'متأخر $daysString أيام',
      two: 'متأخر بيومين',
      one: 'متأخر بيوم واحد',
    );
    return '$_temp0';
  }

  @override
  String get achievementsTitle => 'الإنجازات';

  @override
  String get achievementsSubtitle => 'كل ما أنجزته في مكان واحد.';

  @override
  String achievementsCompletedCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString هدف مكتمل',
      many: '$countString هدفاً مكتملاً',
      few: '$countString أهداف مكتملة',
      two: 'هدفان مكتملان',
      one: 'هدف واحد مكتمل',
      zero: 'لا توجد أهداف مكتملة',
    );
    return '$_temp0';
  }

  @override
  String get emptyAchievementsTitle => 'لا توجد إنجازات بعد';

  @override
  String get emptyAchievementsMessage => 'ستظهر الأهداف المكتملة هنا.';

  @override
  String get reviewTitle => 'المراجعة';

  @override
  String get reviewPlaceholder => 'ستظهر مراجعات تقدمك هنا.';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get settingsSubtitle => 'خصّص التطبيق بما يناسبك.';

  @override
  String get settingsAppearance => 'المظهر';

  @override
  String get settingsLanguage => 'اللغة';

  @override
  String get settingsOther => 'أخرى';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'داكن';

  @override
  String get themeSystem => 'حسب النظام';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageEnglish => 'English';

  @override
  String get settingsNotifications => 'الإشعارات';

  @override
  String get settingsNotificationsSubtitle => 'تذكيرات بأهدافك';

  @override
  String get settingsAbout => 'عن أهدافي';

  @override
  String get settingsVersion => 'الإصدار';

  @override
  String get aboutDescription =>
      'يساعدك تطبيق أهدافي على وضع أهدافك الشخصية ومتابعة تقدمك. وتبقى بياناتك على جهازك.';

  @override
  String get close => 'إغلاق';

  @override
  String get categoryEducation => 'التعليم';

  @override
  String get categoryPersonalDevelopment => 'التطوير الشخصي';

  @override
  String get categoryRelationships => 'العلاقات';

  @override
  String get categoryTravel => 'السفر';

  @override
  String get categoryOther => 'أخرى';

  @override
  String get statusNotStarted => 'لم يبدأ';

  @override
  String get statusPaused => 'متوقف مؤقتاً';

  @override
  String get statusCancelled => 'ملغي';

  @override
  String priorityTag(String priority) {
    return 'أولوية $priority';
  }

  @override
  String get sortNewest => 'المضافة حديثاً';

  @override
  String countValue(int value) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '$valueString';
  }

  @override
  String get editGoal => 'تعديل الهدف';

  @override
  String get fieldTitle => 'العنوان';

  @override
  String get fieldTitleHint => 'ما الذي تريد تحقيقه؟';

  @override
  String get fieldDescription => 'الوصف (اختياري)';

  @override
  String get fieldCategory => 'الفئة';

  @override
  String get fieldPriority => 'الأولوية';

  @override
  String get fieldStatus => 'الحالة';

  @override
  String get fieldStartDate => 'تاريخ البدء';

  @override
  String get fieldDeadline => 'الموعد النهائي';

  @override
  String get selectDate => 'اختر التاريخ';

  @override
  String get save => 'حفظ';

  @override
  String get cancel => 'إلغاء';

  @override
  String get delete => 'حذف';

  @override
  String get edit => 'تعديل';

  @override
  String dateValue(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String get errorTitleRequired => 'الرجاء إدخال عنوان للهدف';

  @override
  String errorTitleTooLong(int max) {
    final intl.NumberFormat maxNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String maxString = maxNumberFormat.format(max);

    return 'يجب ألا يزيد العنوان عن $maxString حرفاً';
  }

  @override
  String errorDescriptionTooLong(int max) {
    final intl.NumberFormat maxNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String maxString = maxNumberFormat.format(max);

    return 'يجب ألا يزيد الوصف عن $maxString حرفاً';
  }

  @override
  String get errorDeadlineRequired => 'الرجاء اختيار الموعد النهائي';

  @override
  String get errorDeadlineBeforeStart =>
      'لا يمكن أن يسبق الموعد النهائي تاريخ البدء';

  @override
  String get goalSaved => 'تم حفظ الهدف';

  @override
  String get goalDeleted => 'تم حذف الهدف';

  @override
  String get saveFailed => 'تعذّر حفظ الهدف. حاول مرة أخرى.';

  @override
  String get deleteFailed => 'تعذّر حذف الهدف. حاول مرة أخرى.';

  @override
  String get loadFailed => 'تعذّر تحميل أهدافك';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get deleteGoalTitle => 'حذف هذا الهدف؟';

  @override
  String deleteGoalMessage(String title) {
    return 'سيتم حذف \"$title\" وجميع مهامه نهائياً ولا يمكن التراجع عن ذلك.';
  }

  @override
  String get emptyAllGoalsTitle => 'لا توجد أهداف بعد';

  @override
  String get emptyAllGoalsMessage => 'أنشئ هدفك الأول وابدأ بمتابعته.';

  @override
  String get noCurrentGoals =>
      'لا توجد أهداف نشطة بعد. اضغط «إضافة هدف» لإنشاء هدف.';

  @override
  String get detailsTitle => 'تفاصيل الهدف';

  @override
  String get noDescription => 'لا يوجد وصف';

  @override
  String get detailCreated => 'تاريخ الإنشاء';

  @override
  String get detailUpdated => 'آخر تحديث';

  @override
  String get tasksTitle => 'المهام';

  @override
  String get addTask => 'إضافة مهمة';

  @override
  String get editTask => 'تعديل المهمة';

  @override
  String get taskDetailsTitle => 'تفاصيل المهمة';

  @override
  String get progressTitle => 'التقدم';

  @override
  String tasksProgressSummary(int completed, int total) {
    final intl.NumberFormat completedNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String completedString = completedNumberFormat.format(completed);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return '$completedString من $totalString مهام مكتملة';
  }

  @override
  String get noTasksYet => 'لا توجد مهام بعد';

  @override
  String get emptyTasksTitle => 'لا توجد مهام لهذا الهدف بعد';

  @override
  String get emptyTasksMessage => 'قسّم هدفك إلى مهام لتتابع تقدمك.';

  @override
  String get fieldGoal => 'الهدف';

  @override
  String get fieldDueDate => 'تاريخ الاستحقاق';

  @override
  String get fieldDueDateOptional => 'تاريخ الاستحقاق (اختياري)';

  @override
  String get clearDate => 'مسح التاريخ';

  @override
  String markAs(String status) {
    return 'تحديد كـ $status';
  }

  @override
  String get taskSaved => 'تم حفظ المهمة';

  @override
  String get taskDeleted => 'تم حذف المهمة';

  @override
  String get taskSaveFailed => 'تعذّر حفظ المهمة. حاول مرة أخرى.';

  @override
  String get taskUpdateFailed => 'تعذّر تحديث المهمة. حاول مرة أخرى.';

  @override
  String get taskDeleteFailed => 'تعذّر حذف المهمة. حاول مرة أخرى.';

  @override
  String get deleteTaskTitle => 'حذف هذه المهمة؟';

  @override
  String deleteTaskMessage(String title) {
    return 'سيتم حذف \"$title\" نهائياً ولا يمكن التراجع عن ذلك.';
  }

  @override
  String get errorDueDateBeforeGoalStart =>
      'لا يمكن أن يسبق تاريخ الاستحقاق تاريخ بدء الهدف';

  @override
  String get notifChannelName => 'التذكيرات';

  @override
  String get notifChannelDescription => 'تذكيرات بمواعيد المهام والأهداف';

  @override
  String get notifTaskTomorrowTitle => 'مهمة موعدها غداً';

  @override
  String notifTaskTomorrowBody(String title) {
    return 'موعد \"$title\" غداً.';
  }

  @override
  String get notifTaskTodayTitle => 'مهمة موعدها اليوم';

  @override
  String notifTaskTodayBody(String title) {
    return 'موعد \"$title\" اليوم.';
  }

  @override
  String get notifGoalTomorrowTitle => 'الموعد النهائي لهدف غداً';

  @override
  String notifGoalTomorrowBody(String title) {
    return 'الموعد النهائي لـ \"$title\" غداً.';
  }

  @override
  String get notifGoalTodayTitle => 'الموعد النهائي لهدف اليوم';

  @override
  String notifGoalTodayBody(String title) {
    return 'الموعد النهائي لـ \"$title\" اليوم.';
  }

  @override
  String get reminderToggle => 'ذكّرني';

  @override
  String get reminderNeedsDate => 'أضف تاريخ استحقاق لتفعيل التذكيرات';

  @override
  String get reminderDayBefore => 'قبل يوم واحد';

  @override
  String get reminderOnDueDate => 'في يوم الاستحقاق';

  @override
  String get reminderOnDeadline => 'في يوم الموعد النهائي';

  @override
  String get reminderTime => 'وقت التذكير';

  @override
  String get reminderTimeDefault => 'افتراضي';

  @override
  String get reminderUseDefaultTime => 'استخدام الوقت الافتراضي';

  @override
  String get reminderPastNotice => 'لن تتم جدولة تذكير انقضى وقته بالفعل.';

  @override
  String get reminderSkippedPast =>
      'لم تتم جدولة بعض التذكيرات لأن وقتها قد انقضى بالفعل.';

  @override
  String get notificationsOffNotice =>
      'الإشعارات متوقفة، لذلك لن تظهر التذكيرات. يمكنك تغيير ذلك من الإعدادات.';

  @override
  String get settingsReminders => 'التذكيرات';

  @override
  String get notifPermissionGranted => 'الإشعارات مسموح بها';

  @override
  String get notifPermissionDenied => 'الإشعارات محظورة';

  @override
  String get notifPermissionDeniedHelp =>
      'اسمح بإشعارات أهدافي لتصلك التذكيرات. وإذا لم يظهر طلب الإذن فقم بتفعيلها من إعدادات هاتفك.';

  @override
  String get notifPermissionUnknown => 'جارٍ التحقق من إذن الإشعارات…';

  @override
  String get notifPermissionUnsupported =>
      'التذكيرات متاحة على أندرويد فقط حالياً.';

  @override
  String get notifAllow => 'السماح بالإشعارات';

  @override
  String get notifMasterTitle => 'تفعيل الإشعارات';

  @override
  String get notifMasterSubtitle => 'تشغيل أو إيقاف جميع التذكيرات';

  @override
  String get notifTasksTitle => 'تذكيرات المهام';

  @override
  String get notifTasksSubtitle => 'قبل مواعيد المهام وفي يومها';

  @override
  String get notifGoalsTitle => 'تذكيرات الأهداف';

  @override
  String get notifGoalsSubtitle => 'قبل المواعيد النهائية للأهداف وفي يومها';

  @override
  String get notifTimeSubtitle => 'يُستخدم للتذكيرات التي ليس لها وقت خاص';

  @override
  String get notifHowTitle => 'كيف تعمل التذكيرات';

  @override
  String get notifHowBody =>
      'تُجدول التذكيرات على جهازك فقط، وتعمل دون إنترنت ولا يُرسل شيء إلى أي خادم. يطلب أندرويد إذنك قبل أن يعرض التطبيق إشعارات. لا تتم جدولة تذكير انقضى وقته، ولا تصلك تذكيرات عن مهام مكتملة أو أهداف منتهية.';

  @override
  String get notifSummaryOn => 'مفعّلة';

  @override
  String get notifSummaryOff => 'متوقفة';

  @override
  String get reminderNeedsDeadline => 'اختر موعداً نهائياً لتفعيل التذكيرات';

  @override
  String get navInsights => 'الإحصائيات';

  @override
  String get insightsTitle => 'الإحصائيات';

  @override
  String get insightsSubtitle => 'افهم تقدمك بأرقام حقيقية من أهدافك ومهامك.';

  @override
  String get insightsEmptyTitle => 'لا توجد بيانات للتحليل بعد';

  @override
  String get insightsEmptyMessage =>
      'أضف أهدافاً ومهاماً وستظهر إحصائياتك هنا.';

  @override
  String get insightsGoalOverview => 'نظرة على الأهداف';

  @override
  String get insightsTaskOverview => 'نظرة على المهام';

  @override
  String get statActiveGoals => 'الأهداف النشطة';

  @override
  String get statTotalTasks => 'إجمالي المهام';

  @override
  String get statCompletedTasks => 'المهام المكتملة';

  @override
  String get statPendingTasks => 'المهام المعلقة';

  @override
  String get statTaskCompletionRate => 'نسبة الإنجاز';

  @override
  String get insightsPeriodTitle => 'نشاط إنجاز المهام';

  @override
  String get periodDaily => 'يومي';

  @override
  String get periodWeekly => 'أسبوعي';

  @override
  String get periodMonthly => 'شهري';

  @override
  String get periodWindowDaily => 'آخر 7 أيام';

  @override
  String get periodWindowWeekly => 'آخر 8 أسابيع';

  @override
  String get periodWindowMonthly => 'آخر 6 أشهر';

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
      other: 'اكتملت $countString مهمة',
      many: 'اكتملت $countString مهمة',
      few: 'اكتملت $countString مهام',
      two: 'اكتملت مهمتان',
      one: 'اكتملت مهمة واحدة',
      zero: 'لم تكتمل أي مهمة',
    );
    return '$_temp0';
  }

  @override
  String periodTrendUp(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'أكثر بـ $countString من الفترة السابقة';
  }

  @override
  String periodTrendDown(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'أقل بـ $countString من الفترة السابقة';
  }

  @override
  String get periodTrendSame => 'مثل الفترة السابقة';

  @override
  String get periodNoActivity => 'لا توجد مهام مكتملة في هذه الفترة';

  @override
  String undatedCompletedNote(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$countString مهمة مكتملة ليس لها تاريخ إنجاز مسجّل (اكتملت قبل بدء تسجيل التواريخ)، لذلك لا تظهر في هذا الرسم.',
      many:
          '$countString مهمة مكتملة ليس لها تاريخ إنجاز مسجّل (اكتملت قبل بدء تسجيل التواريخ)، لذلك لا تظهر في هذا الرسم.',
      few:
          '$countString مهام مكتملة ليس لها تاريخ إنجاز مسجّل (اكتملت قبل بدء تسجيل التواريخ)، لذلك لا تظهر في هذا الرسم.',
      two:
          'مهمتان مكتملتان ليس لهما تاريخ إنجاز مسجّل (اكتملتا قبل بدء تسجيل التواريخ)، لذلك لا تظهران في هذا الرسم.',
      one:
          'مهمة مكتملة واحدة ليس لها تاريخ إنجاز مسجّل (اكتملت قبل بدء تسجيل التواريخ)، لذلك لا تظهر في هذا الرسم.',
    );
    return '$_temp0';
  }

  @override
  String get statusDistributionTitle => 'حالة المهام';

  @override
  String get insightsTasksUnit => 'مهام';

  @override
  String get goalProgressTitle => 'تقدم الأهداف';

  @override
  String goalProgressMore(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+ $countString هدف آخر',
      many: '+ $countString هدفاً آخر',
      few: '+ $countString أهداف أخرى',
      two: '+ هدفان آخران',
      one: '+ هدف آخر',
    );
    return '$_temp0';
  }

  @override
  String get categoryChartTitle => 'الأهداف حسب الفئة';

  @override
  String get activityTitle => 'النشاط الأخير';

  @override
  String get activityHistoryTitle => 'سجل النشاط';

  @override
  String get activityEmptyTitle => 'لا يوجد نشاط بعد';

  @override
  String get activityEmptyMessage =>
      'ستظهر هنا التغييرات التي تجريها على الأهداف والمهام من الآن فصاعداً.';

  @override
  String get activityGoalCreated => 'تم إنشاء هدف';

  @override
  String get activityGoalCompleted => 'تم إكمال هدف';

  @override
  String get activityGoalStatusChanged => 'تغيّرت حالة هدف';

  @override
  String get activityGoalDeleted => 'تم حذف هدف';

  @override
  String get activityTaskCreated => 'تم إنشاء مهمة';

  @override
  String get activityTaskCompleted => 'تم إكمال مهمة';

  @override
  String get activityTaskStatusChanged => 'تغيّرت حالة مهمة';

  @override
  String get activityTaskDeleted => 'تم حذف مهمة';

  @override
  String activityStatusFromTo(String oldStatus, String newStatus) {
    return 'من $oldStatus إلى $newStatus';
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
  String get themeBisan => 'ثيم بيسان 🌸';
}
