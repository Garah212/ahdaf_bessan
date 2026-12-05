import 'package:flutter/material.dart';

import '../../../../app/localization/l10n.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../../../shared/widgets/app_badge.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../goals/domain/goal.dart';
import '../../domain/task.dart';
import '../task_actions.dart';
import '../task_presentation.dart';

enum _TaskMenuAction { edit, notStarted, inProgress, completed, delete }

/// One task row: checkbox, title, priority, status and due date.
class TaskTile extends StatelessWidget {
  const TaskTile({super.key, required this.task, required this.goal});

  final Task task;

  /// The goal the task belongs to (needed by the edit form).
  final Goal goal;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = context.colors;
    final palette = context.palette;
    final now = DateTime.now();
    final overdue = task.isOverdue(now);
    final completed = task.isCompleted;
    final muted = scheme.onSurfaceVariant;

    return AppCard(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.sm,
        AppSpacing.sm,
        AppSpacing.xs,
        AppSpacing.sm,
      ),
      onTap: () => TaskActions.openDetails(context, task.id),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Checkbox(
            value: completed,
            onChanged: (checked) => TaskActions.setStatus(
              context,
              task,
              checked == true ? TaskStatus.completed : TaskStatus.notStarted,
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.textStyles.titleSmall?.copyWith(
                      decoration:
                          completed ? TextDecoration.lineThrough : null,
                      color: completed ? muted : null,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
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
                      if (task.dueDate != null)
                        _DueDate(
                          date: task.dueDate!,
                          overdue: overdue,
                          now: now,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          _TaskMenu(task: task, goal: goal),
        ],
      ),
    );
  }
}

class _DueDate extends StatelessWidget {
  const _DueDate({
    required this.date,
    required this.overdue,
    required this.now,
  });

  final DateTime date;
  final bool overdue;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final color =
        overdue ? context.palette.danger : context.colors.onSurfaceVariant;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.event_outlined, size: 14, color: color),
        const SizedBox(width: 4),
        Text(
          context.l10n.goalDue(date),
          style: context.textStyles.labelMedium?.copyWith(color: color),
        ),
      ],
    );
  }
}

class _TaskMenu extends StatelessWidget {
  const _TaskMenu({required this.task, required this.goal});

  final Task task;
  final Goal goal;

  static TaskStatus _statusOf(_TaskMenuAction action) => switch (action) {
        _TaskMenuAction.notStarted => TaskStatus.notStarted,
        _TaskMenuAction.inProgress => TaskStatus.inProgress,
        _ => TaskStatus.completed,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    PopupMenuItem<_TaskMenuAction> statusItem(
      _TaskMenuAction action,
      TaskStatus status,
    ) {
      return PopupMenuItem(
        value: action,
        child: Row(
          children: [
            Icon(status.icon, size: 20),
            const SizedBox(width: AppSpacing.md - 4),
            Flexible(child: Text(l10n.markAs(status.label(l10n)))),
          ],
        ),
      );
    }

    return PopupMenuButton<_TaskMenuAction>(
      padding: EdgeInsets.zero,
      iconSize: 20,
      icon: const Icon(Icons.more_vert),
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
      onSelected: (action) {
        switch (action) {
          case _TaskMenuAction.edit:
            TaskActions.openForm(context, goal: goal, task: task);
          case _TaskMenuAction.delete:
            TaskActions.confirmAndDelete(context, task);
          case _TaskMenuAction.notStarted:
          case _TaskMenuAction.inProgress:
          case _TaskMenuAction.completed:
            TaskActions.setStatus(context, task, _statusOf(action));
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          value: _TaskMenuAction.edit,
          child: Row(
            children: [
              const Icon(Icons.edit_outlined, size: 20),
              const SizedBox(width: AppSpacing.md - 4),
              Text(l10n.edit),
            ],
          ),
        ),
        if (task.status != TaskStatus.notStarted)
          statusItem(_TaskMenuAction.notStarted, TaskStatus.notStarted),
        if (task.status != TaskStatus.inProgress)
          statusItem(_TaskMenuAction.inProgress, TaskStatus.inProgress),
        if (task.status != TaskStatus.completed)
          statusItem(_TaskMenuAction.completed, TaskStatus.completed),
        PopupMenuItem(
          value: _TaskMenuAction.delete,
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
