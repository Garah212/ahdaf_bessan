import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/localization/l10n.dart';
import '../../tasks/presentation/providers/tasks_provider.dart';
import '../domain/goal.dart';
import 'providers/goals_provider.dart';
import 'screens/goal_details_screen.dart';
import 'screens/goal_form_screen.dart';

/// Navigation and shared actions for goals.
abstract final class GoalActions {
  /// Opens the form to add a goal, or to edit [goal] when given.
  static Future<void> openForm(BuildContext context, {Goal? goal}) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => GoalFormScreen(goal: goal)),
    );
  }

  static Future<void> openDetails(BuildContext context, int goalId) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GoalDetailsScreen(goalId: goalId),
      ),
    );
  }

  /// Asks for confirmation, then deletes. Returns true if the goal was deleted.
  static Future<bool> confirmAndDelete(BuildContext context, Goal goal) async {
    final l10n = context.l10n;
    final provider = context.read<GoalsProvider>();
    final tasksProvider = context.read<TasksProvider>();
    final messenger = ScaffoldMessenger.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.deleteGoalTitle),
        content: Text(l10n.deleteGoalMessage(goal.title)),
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

    final deleted = await provider.delete(goal.id);
    // The goal's tasks were deleted with it; refresh the task list.
    if (deleted) await tasksProvider.load();
    messenger.showSnackBar(
      SnackBar(
        content: Text(deleted ? l10n.goalDeleted : l10n.deleteFailed),
      ),
    );
    return deleted;
  }
}
