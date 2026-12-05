import 'package:flutter/material.dart';

import '../../../../app/localization/l10n.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../../../shared/widgets/app_badge.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../tasks/presentation/widgets/goal_progress_widgets.dart';
import '../../domain/goal.dart';
import '../goal_actions.dart';
import '../goal_presentation.dart';

enum _GoalMenuAction { edit, delete }

class GoalCard extends StatelessWidget {
  const GoalCard({super.key, required this.goal, this.showActions = true});

  final Goal goal;

  /// Shows the edit/delete menu (hidden on the dashboard preview).
  final bool showActions;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = context.colors;
    final palette = context.palette;
    final now = DateTime.now();
    final overdue = goal.isOverdue(now);

    return AppCard(
      onTap: () => GoalActions.openDetails(context, goal.id),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    goal.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.textStyles.titleMedium,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              AppBadge(
                label: goal.status.label(l10n),
                color: goal.status.color(scheme, palette),
                icon: goal.status.icon,
              ),
              if (showActions) _GoalMenu(goal: goal),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              AppBadge(
                label: goal.category.label(l10n),
                icon: goal.category.icon,
              ),
              _PriorityIndicator(priority: goal.priority),
              if (overdue)
                AppBadge(
                  label: l10n.statusOverdue,
                  color: palette.danger,
                  icon: Icons.error_outline,
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md - 4),
          GoalProgressInline(
            goalId: goal.id,
            color: goal.status.color(scheme, palette),
          ),
          const SizedBox(height: AppSpacing.md - 4),
          Row(
            children: [
              Icon(
                Icons.calendar_today_outlined,
                size: 14,
                color: overdue ? palette.danger : scheme.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  goalDeadlineText(l10n, goal, now),
                  style: context.textStyles.bodySmall?.copyWith(
                    color: overdue ? palette.danger : scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GoalMenu extends StatelessWidget {
  const _GoalMenu({required this.goal});

  final Goal goal;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PopupMenuButton<_GoalMenuAction>(
      padding: EdgeInsets.zero,
      iconSize: 20,
      icon: const Icon(Icons.more_vert),
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
      onSelected: (action) {
        switch (action) {
          case _GoalMenuAction.edit:
            GoalActions.openForm(context, goal: goal);
          case _GoalMenuAction.delete:
            GoalActions.confirmAndDelete(context, goal);
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          value: _GoalMenuAction.edit,
          child: Row(
            children: [
              const Icon(Icons.edit_outlined, size: 20),
              const SizedBox(width: AppSpacing.md - 4),
              Text(l10n.edit),
            ],
          ),
        ),
        PopupMenuItem(
          value: _GoalMenuAction.delete,
          child: Row(
            children: [
              Icon(
                Icons.delete_outline,
                size: 20,
                color: context.palette.danger,
              ),
              const SizedBox(width: AppSpacing.md - 4),
              Text(l10n.delete),
            ],
          ),
        ),
      ],
    );
  }
}

class _PriorityIndicator extends StatelessWidget {
  const _PriorityIndicator({required this.priority});

  final GoalPriority priority;

  @override
  Widget build(BuildContext context) {
    final color = priority.color(context.palette);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          priority.tag(context.l10n),
          style: context.textStyles.labelMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
