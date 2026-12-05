import 'package:flutter/material.dart';

import '../../../app/localization/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../goals/domain/goal.dart';
import '../../goals/presentation/goal_presentation.dart';
import '../../tasks/domain/task.dart';
import '../../tasks/presentation/task_presentation.dart';
import '../domain/activity_event.dart';

extension ActivityTypeX on ActivityType {
  String label(AppLocalizations l10n) => switch (this) {
        ActivityType.goalCreated => l10n.activityGoalCreated,
        ActivityType.goalCompleted => l10n.activityGoalCompleted,
        ActivityType.goalStatusChanged => l10n.activityGoalStatusChanged,
        ActivityType.goalDeleted => l10n.activityGoalDeleted,
        ActivityType.taskCreated => l10n.activityTaskCreated,
        ActivityType.taskCompleted => l10n.activityTaskCompleted,
        ActivityType.taskStatusChanged => l10n.activityTaskStatusChanged,
        ActivityType.taskDeleted => l10n.activityTaskDeleted,
      };

  IconData get icon => switch (this) {
        ActivityType.goalCreated => Icons.flag_outlined,
        ActivityType.goalCompleted => Icons.emoji_events_outlined,
        ActivityType.goalStatusChanged => Icons.sync_alt,
        ActivityType.goalDeleted => Icons.delete_outline,
        ActivityType.taskCreated => Icons.add_task,
        ActivityType.taskCompleted => Icons.task_alt,
        ActivityType.taskStatusChanged => Icons.sync_alt,
        ActivityType.taskDeleted => Icons.delete_outline,
      };

  Color color(ColorScheme scheme, AppPalette palette) => switch (this) {
        ActivityType.goalCreated || ActivityType.taskCreated => scheme.primary,
        ActivityType.goalCompleted ||
        ActivityType.taskCompleted =>
          palette.success,
        ActivityType.goalStatusChanged ||
        ActivityType.taskStatusChanged =>
          palette.info,
        ActivityType.goalDeleted || ActivityType.taskDeleted => palette.danger,
      };
}

/// "From In Progress to Paused" for status changes, otherwise null.
String? activityDetail(AppLocalizations l10n, ActivityEvent event) {
  final from = event.oldValue;
  final to = event.newValue;
  if (from == null || to == null) return null;
  return l10n.activityStatusFromTo(
    _statusLabel(l10n, event.type, from),
    _statusLabel(l10n, event.type, to),
  );
}

String _statusLabel(AppLocalizations l10n, ActivityType type, String name) {
  if (type.isGoal) {
    for (final status in GoalStatus.values) {
      if (status.name == name) return status.label(l10n);
    }
  } else {
    for (final status in TaskStatus.values) {
      if (status.name == name) return status.label(l10n);
    }
  }
  return name;
}
