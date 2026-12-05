import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/localization/l10n.dart';
import '../../goals/domain/goal.dart';
import '../domain/task.dart';
import 'providers/tasks_provider.dart';
import 'screens/task_details_screen.dart';
import 'screens/task_form_screen.dart';

/// Navigation and shared actions for tasks.
abstract final class TaskActions {
  /// Opens the form to add a task to [goal], or to edit [task] when given.
  static Future<void> openForm(
    BuildContext context, {
    required Goal goal,
    Task? task,
  }) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TaskFormScreen(goal: goal, task: task),
      ),
    );
  }

  static Future<void> openDetails(BuildContext context, int taskId) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TaskDetailsScreen(taskId: taskId),
      ),
    );
  }

  /// Changes a task's status, telling the user if it fails.
  static Future<bool> setStatus(
    BuildContext context,
    Task task,
    TaskStatus status,
  ) async {
    final l10n = context.l10n;
    final provider = context.read<TasksProvider>();
    final messenger = ScaffoldMessenger.of(context);

    final changed = await provider.setStatus(task.id, status);
    if (!changed) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.taskUpdateFailed)));
    }
    return changed;
  }

  /// Asks for confirmation, then deletes. Returns true if the task was deleted.
  static Future<bool> confirmAndDelete(BuildContext context, Task task) async {
    final l10n = context.l10n;
    final provider = context.read<TasksProvider>();
    final messenger = ScaffoldMessenger.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.deleteTaskTitle),
        content: Text(l10n.deleteTaskMessage(task.title)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
              foregroundColor: Theme.of(dialogContext).colorScheme.onError,
              minimumSize: const Size(0, 44),
            ),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed != true) return false;

    final deleted = await provider.delete(task.id);
    messenger.showSnackBar(
      SnackBar(
        content: Text(deleted ? l10n.taskDeleted : l10n.taskDeleteFailed),
      ),
    );
    return deleted;
  }
}
