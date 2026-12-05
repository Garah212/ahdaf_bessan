import 'package:flutter/material.dart';

import '../../../app/localization/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../domain/task.dart';
import '../domain/task_validator.dart';

extension TaskPriorityX on TaskPriority {
  /// Short name, e.g. "High".
  String label(AppLocalizations l10n) => switch (this) {
        TaskPriority.high => l10n.priorityHigh,
        TaskPriority.medium => l10n.priorityMedium,
        TaskPriority.low => l10n.priorityLow,
      };

  /// Full phrase, e.g. "High priority".
  String tag(AppLocalizations l10n) => l10n.priorityTag(label(l10n));

  Color color(AppPalette palette) => switch (this) {
        TaskPriority.high => palette.danger,
        TaskPriority.medium => palette.warning,
        TaskPriority.low => palette.info,
      };
}

extension TaskStatusX on TaskStatus {
  String label(AppLocalizations l10n) => switch (this) {
        TaskStatus.notStarted => l10n.statusNotStarted,
        TaskStatus.inProgress => l10n.statusInProgress,
        TaskStatus.completed => l10n.statusCompleted,
      };

  IconData get icon => switch (this) {
        TaskStatus.notStarted => Icons.radio_button_unchecked,
        TaskStatus.inProgress => Icons.timelapse_rounded,
        TaskStatus.completed => Icons.check_circle_outline,
      };

  Color color(ColorScheme scheme, AppPalette palette) => switch (this) {
        TaskStatus.notStarted => scheme.onSurfaceVariant,
        TaskStatus.inProgress => scheme.primary,
        TaskStatus.completed => palette.success,
      };
}

extension TaskFormErrorX on TaskFormError {
  String message(AppLocalizations l10n) => switch (this) {
        TaskFormError.titleRequired => l10n.errorTitleRequired,
        TaskFormError.titleTooLong =>
          l10n.errorTitleTooLong(TaskValidator.titleMaxLength),
        TaskFormError.descriptionTooLong =>
          l10n.errorDescriptionTooLong(TaskValidator.descriptionMaxLength),
        TaskFormError.dueDateBeforeGoalStart =>
          l10n.errorDueDateBeforeGoalStart,
      };
}
