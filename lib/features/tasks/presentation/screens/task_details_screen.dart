import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../app/localization/l10n.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../../../shared/widgets/app_badge.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../goals/domain/goal.dart';
import '../../../goals/presentation/providers/goals_provider.dart';
import '../../../goals/presentation/widgets/choice_chip_group.dart';
import '../../domain/task.dart';
import '../providers/tasks_provider.dart';
import '../task_actions.dart';
import '../task_presentation.dart';

class TaskDetailsScreen extends StatelessWidget {
  const TaskDetailsScreen({super.key, required this.taskId});

  final int taskId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final task = context.watch<TasksProvider>().byId(taskId);
    final goal = task == null
        ? null
        : context.watch<GoalsProvider>().byId(task.goalId);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.taskDetailsTitle)),
      body: task == null || goal == null
          ? const SizedBox.shrink() // Deleted; the screen is closing.
          : SafeArea(child: _Content(task: task, goal: goal)),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.task, required this.goal});

  final Task task;
  final Goal goal;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = context.colors;
    final palette = context.palette;
    final muted = scheme.onSurfaceVariant;
    final overdue = task.isOverdue(DateTime.now());

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screen,
        AppSpacing.sm,
        AppSpacing.screen,
        AppSpacing.xl,
      ),
      children: [
        Text(
          task.title,
          style: context.textStyles.headlineSmall?.copyWith(
            decoration:
                task.isCompleted ? TextDecoration.lineThrough : null,
          ),
        ),
        const SizedBox(height: AppSpacing.md - 4),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: 6,
          children: [
            AppBadge(
              label: task.status.label(l10n),
              color: task.status.color(scheme, palette),
              icon: task.status.icon,
            ),
            AppBadge(
              label: task.priority.tag(l10n),
              color: task.priority.color(palette),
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
        Text(
          l10n.fieldStatus,
          style: context.textStyles.labelLarge?.copyWith(color: muted),
        ),
        const SizedBox(height: AppSpacing.sm),
        ChoiceChipGroup<TaskStatus>(
          values: TaskStatus.values,
          selected: task.status,
          labelOf: (value) => value.label(l10n),
          iconOf: (value) => value.icon,
          onSelected: (value) => TaskActions.setStatus(context, task, value),
        ),
        const SizedBox(height: AppSpacing.lg),
        AppCard(
          child: Text(
            task.description.isEmpty ? l10n.noDescription : task.description,
            style: context.textStyles.bodyLarge?.copyWith(
              color: task.description.isEmpty ? muted : null,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        AppCard(
          child: Column(
            children: [
              _InfoRow(
                icon: Icons.flag_outlined,
                label: l10n.fieldGoal,
                value: goal.title,
              ),
              const Divider(height: AppSpacing.lg),
              _InfoRow(
                icon: Icons.event_outlined,
                label: l10n.fieldDueDate,
                value: task.dueDate == null
                    ? '—'
                    : l10n.dateValue(task.dueDate!),
                valueColor: overdue ? palette.danger : null,
              ),
              const Divider(height: AppSpacing.lg),
              _InfoRow(
                icon: Icons.add_circle_outline,
                label: l10n.detailCreated,
                value: l10n.dateValue(task.createdAt),
              ),
              const Divider(height: AppSpacing.lg),
              _InfoRow(
                icon: Icons.update,
                label: l10n.detailUpdated,
                value: l10n.dateValue(task.updatedAt),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        FilledButton.icon(
          onPressed: () => TaskActions.openForm(context, goal: goal, task: task),
          icon: const Icon(Icons.edit_outlined),
          label: Text(l10n.edit),
        ),
        const SizedBox(height: AppSpacing.md - 4),
        OutlinedButton.icon(
          onPressed: () async {
            final navigator = Navigator.of(context);
            final deleted = await TaskActions.confirmAndDelete(context, task);
            if (deleted) navigator.pop();
          },
          icon: Icon(Icons.delete_outline, color: palette.danger),
          label: Text(l10n.delete, style: TextStyle(color: palette.danger)),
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
    this.valueColor,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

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
              Text(
                value,
                style: context.textStyles.bodyLarge?.copyWith(
                  color: valueColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
