import 'package:flutter/material.dart';

import '../../../app/localization/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_formatters.dart';
import '../domain/goal.dart';
import '../domain/goal_validator.dart';

/// Labels, icons and colours for goal enums. Keeps widgets free of switches.
extension GoalCategoryX on GoalCategory {
  String label(AppLocalizations l10n) => switch (this) {
        GoalCategory.education => l10n.categoryEducation,
        GoalCategory.career => l10n.categoryCareer,
        GoalCategory.personalDevelopment => l10n.categoryPersonalDevelopment,
        GoalCategory.health => l10n.categoryHealth,
        GoalCategory.finance => l10n.categoryFinance,
        GoalCategory.relationships => l10n.categoryRelationships,
        GoalCategory.travel => l10n.categoryTravel,
        GoalCategory.other => l10n.categoryOther,
      };

  IconData get icon => switch (this) {
        GoalCategory.education => Icons.school_outlined,
        GoalCategory.career => Icons.work_outline,
        GoalCategory.personalDevelopment => Icons.self_improvement,
        GoalCategory.health => Icons.favorite_outline,
        GoalCategory.finance => Icons.savings_outlined,
        GoalCategory.relationships => Icons.people_outline,
        GoalCategory.travel => Icons.flight_outlined,
        GoalCategory.other => Icons.category_outlined,
      };
}

extension GoalPriorityX on GoalPriority {
  /// Short name, e.g. "High".
  String label(AppLocalizations l10n) => switch (this) {
        GoalPriority.high => l10n.priorityHigh,
        GoalPriority.medium => l10n.priorityMedium,
        GoalPriority.low => l10n.priorityLow,
      };

  /// Full phrase, e.g. "High priority".
  String tag(AppLocalizations l10n) => l10n.priorityTag(label(l10n));

  Color color(AppPalette palette) => switch (this) {
        GoalPriority.high => palette.danger,
        GoalPriority.medium => palette.warning,
        GoalPriority.low => palette.info,
      };
}

extension GoalStatusX on GoalStatus {
  String label(AppLocalizations l10n) => switch (this) {
        GoalStatus.notStarted => l10n.statusNotStarted,
        GoalStatus.inProgress => l10n.statusInProgress,
        GoalStatus.completed => l10n.statusCompleted,
        GoalStatus.paused => l10n.statusPaused,
        GoalStatus.cancelled => l10n.statusCancelled,
      };

  IconData get icon => switch (this) {
        GoalStatus.notStarted => Icons.radio_button_unchecked,
        GoalStatus.inProgress => Icons.timelapse_rounded,
        GoalStatus.completed => Icons.check_circle_outline,
        GoalStatus.paused => Icons.pause_circle_outline,
        GoalStatus.cancelled => Icons.cancel_outlined,
      };

  Color color(ColorScheme scheme, AppPalette palette) => switch (this) {
        GoalStatus.notStarted => scheme.onSurfaceVariant,
        GoalStatus.inProgress => scheme.primary,
        GoalStatus.completed => palette.success,
        GoalStatus.paused => palette.warning,
        GoalStatus.cancelled => scheme.outline,
      };
}

extension GoalSortX on GoalSort {
  String label(AppLocalizations l10n) => switch (this) {
        GoalSort.deadline => l10n.sortDeadline,
        GoalSort.priority => l10n.sortPriority,
        GoalSort.newest => l10n.sortNewest,
      };
}

extension GoalFormErrorX on GoalFormError {
  String message(AppLocalizations l10n) => switch (this) {
        GoalFormError.titleRequired => l10n.errorTitleRequired,
        GoalFormError.titleTooLong =>
          l10n.errorTitleTooLong(GoalValidator.titleMaxLength),
        GoalFormError.descriptionTooLong =>
          l10n.errorDescriptionTooLong(GoalValidator.descriptionMaxLength),
        GoalFormError.deadlineRequired => l10n.errorDeadlineRequired,
        GoalFormError.deadlineBeforeStart => l10n.errorDeadlineBeforeStart,
      };
}

/// Text describing a goal's deadline (or completion date).
String goalDeadlineText(AppLocalizations l10n, Goal goal, DateTime now) {
  switch (goal.status) {
    case GoalStatus.completed:
      return l10n.goalCompletedOn(goal.updatedAt);
    case GoalStatus.paused:
    case GoalStatus.cancelled:
      return l10n.goalDue(goal.deadline);
    case GoalStatus.notStarted:
    case GoalStatus.inProgress:
      final days = AppDateFormat.daysBetween(now, goal.deadline);
      if (days < 0) return l10n.deadlineOverdueDays(-days);
      return '${l10n.goalDue(goal.deadline)} · ${l10n.deadlineDaysLeft(days)}';
  }
}
