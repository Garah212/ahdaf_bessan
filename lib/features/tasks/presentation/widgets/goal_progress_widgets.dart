import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../app/localization/l10n.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_progress_bar.dart';
import '../../domain/goal_progress.dart';
import '../providers/tasks_provider.dart';

String progressSummary(AppLocalizations l10n, GoalProgress progress) =>
    progress.hasTasks
        ? l10n.tasksProgressSummary(progress.completed, progress.total)
        : l10n.noTasksYet;

/// Compact progress (bar, percentage and task count) for goal cards.
class GoalProgressInline extends StatelessWidget {
  const GoalProgressInline({super.key, required this.goalId, this.color});

  final int goalId;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final progress = context.watch<TasksProvider>().progressFor(goalId);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: AppProgressBar(value: progress.fraction, color: color),
            ),
            const SizedBox(width: AppSpacing.md - 4),
            Text(
              l10n.percentValue(progress.fraction),
              style: context.textStyles.labelLarge,
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          progressSummary(l10n, progress),
          style: context.textStyles.bodySmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

/// Larger progress card for the goal details screen.
class GoalProgressCard extends StatelessWidget {
  const GoalProgressCard({super.key, required this.goalId});

  final int goalId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final progress = context.watch<TasksProvider>().progressFor(goalId);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.progressTitle,
                  style: context.textStyles.titleSmall,
                ),
              ),
              Text(
                l10n.percentValue(progress.fraction),
                style: context.textStyles.titleMedium?.copyWith(
                  color: context.colors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          AppProgressBar(value: progress.fraction, height: 10),
          const SizedBox(height: AppSpacing.sm),
          Text(
            progressSummary(l10n, progress),
            style: context.textStyles.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
