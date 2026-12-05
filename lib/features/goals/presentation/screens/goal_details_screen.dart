import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../app/localization/l10n.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../../../shared/widgets/app_badge.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../tasks/presentation/widgets/goal_progress_widgets.dart';
import '../../../tasks/presentation/widgets/tasks_section.dart';
import '../../domain/goal.dart';
import '../goal_actions.dart';
import '../goal_presentation.dart';
import '../providers/goals_provider.dart';

class GoalDetailsScreen extends StatelessWidget {
  const GoalDetailsScreen({super.key, required this.goalId});

  final int goalId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final goal = context.watch<GoalsProvider>().byId(goalId);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.detailsTitle)),
      body: goal == null
          ? const SizedBox.shrink() // Deleted; the screen is closing.
          : SafeArea(child: _Content(goal: goal)),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.goal});

  final Goal goal;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = context.colors;
    final palette = context.palette;
    final now = DateTime.now();
    final overdue = goal.isOverdue(now);
    final muted = scheme.onSurfaceVariant;

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screen,
        AppSpacing.sm,
        AppSpacing.screen,
        AppSpacing.xl,
      ),
      children: [
        Text(goal.title, style: context.textStyles.headlineSmall),
        const SizedBox(height: AppSpacing.md - 4),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: 6,
          children: [
            AppBadge(
              label: goal.status.label(l10n),
              color: goal.status.color(scheme, palette),
              icon: goal.status.icon,
            ),
            AppBadge(
              label: goal.category.label(l10n),
              icon: goal.category.icon,
            ),
            AppBadge(
              label: goal.priority.tag(l10n),
              color: goal.priority.color(palette),
            ),
            if (overdue)
              AppBadge(
                label: l10n.statusOverdue,
                color: palette.danger,
                icon: Icons.error_outline,
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        GoalProgressCard(goalId: goal.id),
        const SizedBox(height: AppSpacing.md),
        AppCard(
          child: Text(
            goal.description.isEmpty ? l10n.noDescription : goal.description,
            style: context.textStyles.bodyLarge?.copyWith(
              color: goal.description.isEmpty ? muted : null,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        AppCard(
          child: Column(
            children: [
              _InfoRow(
                icon: Icons.play_arrow_outlined,
                label: l10n.fieldStartDate,
                value: l10n.dateValue(goal.startDate),
              ),
              const Divider(height: AppSpacing.lg),
              _InfoRow(
                icon: Icons.flag_outlined,
                label: l10n.fieldDeadline,
                value: l10n.dateValue(goal.deadline),
                note: goal.isOpen ? goalDeadlineText(l10n, goal, now) : null,
                noteColor: overdue ? palette.danger : muted,
              ),
              const Divider(height: AppSpacing.lg),
              _InfoRow(
                icon: Icons.add_circle_outline,
                label: l10n.detailCreated,
                value: l10n.dateValue(goal.createdAt),
              ),
              const Divider(height: AppSpacing.lg),
              _InfoRow(
                icon: Icons.update,
                label: l10n.detailUpdated,
                value: l10n.dateValue(goal.updatedAt),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        TasksSection(goal: goal),
        const SizedBox(height: AppSpacing.lg),
        FilledButton.icon(
          onPressed: () => GoalActions.openForm(context, goal: goal),
          icon: const Icon(Icons.edit_outlined),
          label: Text(l10n.edit),
        ),
        const SizedBox(height: AppSpacing.md - 4),
        OutlinedButton.icon(
          onPressed: () async {
            final navigator = Navigator.of(context);
            final deleted = await GoalActions.confirmAndDelete(context, goal);
            if (deleted) navigator.pop();
          },
          icon: Icon(Icons.delete_outline, color: palette.danger),
          label: Text(
            l10n.delete,
            style: TextStyle(color: palette.danger),
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.note,
    this.noteColor,
  });

  final IconData icon;
  final String label;
  final String value;
  final String? note;
  final Color? noteColor;

  @override
  Widget build(BuildContext context) {
    final muted = context.colors.onSurfaceVariant;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: muted),
        const SizedBox(width: AppSpacing.md - 4),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: context.textStyles.labelMedium?.copyWith(color: muted),
              ),
              const SizedBox(height: 2),
              Text(value, style: context.textStyles.bodyLarge),
              if (note != null)
                Text(
                  note!,
                  style: context.textStyles.bodySmall?.copyWith(
                    color: noteColor ?? muted,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
