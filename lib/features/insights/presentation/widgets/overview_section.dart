import 'package:flutter/material.dart';

import '../../../../app/localization/l10n.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../../dashboard/presentation/widgets/stat_card.dart';
import '../../domain/overview_stats.dart';

/// Goal numbers and task numbers, shown separately.
class OverviewSection extends StatelessWidget {
  const OverviewSection({super.key, required this.stats});

  final OverviewStats stats;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: l10n.insightsGoalOverview),
        _Pair(
          left: StatCard(
            icon: Icons.flag_outlined,
            label: l10n.statTotalGoals,
            value: l10n.countValue(stats.totalGoals),
          ),
          right: StatCard(
            icon: Icons.check_circle_outline,
            label: l10n.statCompletedGoals,
            value: l10n.countValue(stats.completedGoals),
            color: palette.success,
          ),
        ),
        const SizedBox(height: AppSpacing.md - 4),
        _Pair(
          left: StatCard(
            icon: Icons.timelapse_rounded,
            label: l10n.statActiveGoals,
            value: l10n.countValue(stats.activeGoals),
            color: palette.info,
          ),
          right: StatCard(
            icon: Icons.error_outline,
            label: l10n.statOverdue,
            value: l10n.countValue(stats.overdueGoals),
            color: palette.danger,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        SectionHeader(title: l10n.insightsTaskOverview),
        _Pair(
          left: StatCard(
            icon: Icons.checklist_rounded,
            label: l10n.statTotalTasks,
            value: l10n.countValue(stats.totalTasks),
          ),
          right: StatCard(
            icon: Icons.task_alt,
            label: l10n.statCompletedTasks,
            value: l10n.countValue(stats.completedTasks),
            color: palette.success,
          ),
        ),
        const SizedBox(height: AppSpacing.md - 4),
        _Pair(
          left: StatCard(
            icon: Icons.pending_actions_outlined,
            label: l10n.statPendingTasks,
            value: l10n.countValue(stats.pendingTasks),
            color: palette.warning,
          ),
          right: StatCard(
            icon: Icons.percent,
            label: l10n.statTaskCompletionRate,
            value: l10n.percentValue(stats.taskCompletionRate),
          ),
        ),
      ],
    );
  }
}

class _Pair extends StatelessWidget {
  const _Pair({required this.left, required this.right});

  final Widget left;
  final Widget right;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: left),
          const SizedBox(width: AppSpacing.md - 4),
          Expanded(child: right),
        ],
      ),
    );
  }
}
