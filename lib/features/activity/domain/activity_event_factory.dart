import '../../goals/domain/goal.dart';
import '../../tasks/domain/task.dart';
import 'activity_event.dart';

/// Decides which events a change produces. Pure functions, no storage.
abstract final class ActivityEventFactory {
  static List<ActivityEventInput> goalCreated(Goal goal) => [
        ActivityEventInput(
          type: ActivityType.goalCreated,
          itemId: goal.id,
          itemTitle: goal.title,
        ),
        if (goal.status == GoalStatus.completed)
          ActivityEventInput(
            type: ActivityType.goalCompleted,
            itemId: goal.id,
            itemTitle: goal.title,
          ),
      ];

  /// Only status changes are logged; other edits produce no event.
  static List<ActivityEventInput> goalUpdated(Goal before, Goal after) {
    if (before.status == after.status) return const [];
    return [
      ActivityEventInput(
        type: after.status == GoalStatus.completed
            ? ActivityType.goalCompleted
            : ActivityType.goalStatusChanged,
        itemId: after.id,
        itemTitle: after.title,
        oldValue: before.status.name,
        newValue: after.status.name,
      ),
    ];
  }

  static ActivityEventInput goalDeleted(Goal goal) => ActivityEventInput(
        type: ActivityType.goalDeleted,
        itemId: goal.id,
        itemTitle: goal.title,
      );

  static List<ActivityEventInput> taskCreated(Task task) => [
        ActivityEventInput(
          type: ActivityType.taskCreated,
          itemId: task.id,
          itemTitle: task.title,
        ),
        if (task.status == TaskStatus.completed)
          ActivityEventInput(
            type: ActivityType.taskCompleted,
            itemId: task.id,
            itemTitle: task.title,
          ),
      ];

  static List<ActivityEventInput> taskUpdated(Task before, Task after) {
    if (before.status == after.status) return const [];
    return [
      ActivityEventInput(
        type: after.status == TaskStatus.completed
            ? ActivityType.taskCompleted
            : ActivityType.taskStatusChanged,
        itemId: after.id,
        itemTitle: after.title,
        oldValue: before.status.name,
        newValue: after.status.name,
      ),
    ];
  }

  static ActivityEventInput taskDeleted(Task task) => ActivityEventInput(
        type: ActivityType.taskDeleted,
        itemId: task.id,
        itemTitle: task.title,
      );
}
