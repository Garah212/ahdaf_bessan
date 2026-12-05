import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../app/localization/l10n.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../goals/domain/goal.dart';
import '../providers/tasks_provider.dart';
import '../task_actions.dart';
import 'task_tile.dart';

/// The "Tasks" part of the goal details screen.
class TasksSection extends StatelessWidget {
  const TasksSection({super.key, required this.goal});

  final Goal goal;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final store = context.watch<TasksProvider>();
    final tasks = store.tasksFor(goal.id);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.tasksTitle,
                style: context.textStyles.titleMedium,
              ),
            ),
            FilledButton.tonalIcon(
              onPressed: () => TaskActions.openForm(context, goal: goal),
              style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
              icon: const Icon(Icons.add, size: 20),
              label: Text(l10n.addTask),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md - 4),
        if (store.isLoading)
          const Center(child: CircularProgressIndicator())
        else if (tasks.isEmpty)
          const _EmptyTasks()
        else
          for (final task in tasks) ...[
            TaskTile(task: task, goal: goal),
            const SizedBox(height: AppSpacing.sm),
          ],
      ],
    );
  }
}

class _EmptyTasks extends StatelessWidget {
  const _EmptyTasks();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = context.colors;
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        children: [
          Icon(Icons.checklist_rounded, size: 40, color: scheme.primary),
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.emptyTasksTitle,
            textAlign: TextAlign.center,
            style: context.textStyles.titleSmall,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.emptyTasksMessage,
            textAlign: TextAlign.center,
            style: context.textStyles.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
