import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../app/localization/l10n.dart';
import '../../../../app/router/navigation_controller.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../../goals/domain/goal_stats.dart';
import '../../../goals/domain/goals_query.dart';
import '../../../goals/presentation/goal_actions.dart';
import '../../../goals/presentation/providers/goals_provider.dart';
import '../../../goals/presentation/widgets/goal_card.dart';
import '../widgets/dashboard_header.dart';
import '../widgets/overall_progress_card.dart';
import '../widgets/stat_card.dart';
import '../widgets/upcoming_deadlines_section.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    final goals = context.watch<GoalsProvider>().goals;
    final now = DateTime.now();
    final stats = GoalStats.from(goals, now);
    final focusGoals = GoalsQuery.focus(goals);
    final upcoming = GoalsQuery.upcoming(goals, now);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screen,
            AppSpacing.md,
            AppSpacing.screen,
            104, // Keeps the last card clear of the Add Goal button.
          ),
          children: [
            const DashboardHeader(),
            const SizedBox(height: AppSpacing.lg),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: StatCard(
                      icon: Icons.flag_outlined,
                      label: l10n.statTotalGoals,
                      value: l10n.countValue(stats.total),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md - 4),
                  Expanded(
                    child: StatCard(
                      icon: Icons.check_circle_outline,
                      label: l10n.statCompletedGoals,
                      value: l10n.countValue(stats.completed),
                      color: palette.success,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md - 4),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: StatCard(
                      icon: Icons.timelapse_rounded,
                      label: l10n.statInProgress,
                      value: l10n.countValue(stats.inProgress),
                      color: palette.info,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md - 4),
                  Expanded(
                    child: StatCard(
                      icon: Icons.error_outline,
                      label: l10n.statOverdue,
                      value: l10n.countValue(stats.overdue),
                      color: palette.danger,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            OverallProgressCard(
              progress: stats.completionRate,
              completed: stats.completed,
              total: stats.tracked,
            ),
            const SizedBox(height: AppSpacing.lg),
            SectionHeader(
              title: l10n.dashboardCurrentGoals,
              actionLabel: l10n.viewAll,
              onAction: () =>
                  context.read<NavigationController>().select(AppTab.goals),
            ),
            if (focusGoals.isEmpty)
              AppCard(
                child: Text(
                  l10n.noCurrentGoals,
                  style: context.textStyles.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              )
            else
              for (final goal in focusGoals) ...[
                GoalCard(goal: goal, showActions: false),
                const SizedBox(height: AppSpacing.md - 4),
              ],
            const SizedBox(height: AppSpacing.sm),
            UpcomingDeadlinesSection(goals: upcoming),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        onPressed: () => GoalActions.openForm(context),
        icon: const Icon(Icons.add),
        label: Text(l10n.addGoal),
      ),
    );
  }
}
