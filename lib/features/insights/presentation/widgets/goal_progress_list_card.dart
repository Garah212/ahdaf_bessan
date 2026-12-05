import 'package:flutter/material.dart';

import '../../../../app/localization/l10n.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_progress_bar.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../../goals/presentation/goal_presentation.dart';
import '../../../tasks/presentation/widgets/goal_progress_widgets.dart';
import '../../domain/insights_calculator.dart';

/// Task-based completion of each goal (completed tasks ÷ its tasks).
class GoalProgressListCard extends StatelessWidget {
  const GoalProgressListCard({super.key, required this.entries, this.limit = 8});

  final List<GoalProgressEntry> entries;
  final int limit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = context.colors;
    final shown = entries.take(limit).toList();
    final hidden = entries.length - shown.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: l10n.goalProgressTitle),
        AppCard(
          child: shown.isEmpty
              ? Text(
                  l10n.emptyAllGoalsTitle,
                  style: context.textStyles.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var i = 0; i < shown.length; i++) ...[
                      if (i > 0) const SizedBox(height: AppSpacing.md),
                      _Row(entry: shown[i]),
                    ],
                    if (hidden > 0) ...[
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        l10n.goalProgressMore(hidden),
                        style: context.textStyles.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.entry});

  final GoalProgressEntry entry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = context.colors;
    final progress = entry.progress;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                entry.goal.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.textStyles.titleSmall,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              l10n.percentValue(progress.fraction),
              style: context.textStyles.labelLarge,
            ),
          ],
        ),
        const SizedBox(height: 6),
        AppProgressBar(
          value: progress.fraction,
          color: entry.goal.status.color(scheme, context.palette),
        ),
        const SizedBox(height: 4),
        Text(
          progressSummary(l10n, progress),
          style: context.textStyles.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
