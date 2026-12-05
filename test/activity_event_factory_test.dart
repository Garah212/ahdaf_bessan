import 'package:ahdafi/features/activity/domain/activity_event.dart';
import 'package:ahdafi/features/activity/domain/activity_event_factory.dart';
import 'package:ahdafi/features/goals/domain/goal.dart';
import 'package:ahdafi/features/tasks/domain/task.dart';
import 'package:flutter_test/flutter_test.dart';

Goal _goal({GoalStatus status = GoalStatus.notStarted, String title = 'Run'}) {
  final now = DateTime(2026, 6, 10);
  return Goal(
    id: 7,
    title: title,
    description: '',
    category: GoalCategory.health,
    priority: GoalPriority.high,
    startDate: now,
    deadline: now,
    status: status,
    createdAt: now,
    updatedAt: now,
  );
}

Task _task({TaskStatus status = TaskStatus.notStarted, String title = 'Warm up'}) {
  final now = DateTime(2026, 6, 10);
  return Task(
    id: 3,
    goalId: 7,
    title: title,
    description: '',
    priority: TaskPriority.low,
    status: status,
    dueDate: null,
    createdAt: now,
    updatedAt: now,
  );
}

void main() {
  group('goal events', () {
    test('creating a goal logs one event with a title snapshot', () {
      final events = ActivityEventFactory.goalCreated(_goal());

      expect(events.length, 1);
      expect(events.single.type, ActivityType.goalCreated);
      expect(events.single.itemId, 7);
      expect(events.single.itemTitle, 'Run');
    });

    test('a goal created as completed also logs the completion', () {
      final events = ActivityEventFactory.goalCreated(
        _goal(status: GoalStatus.completed),
      );
      expect(events.map((e) => e.type), [
        ActivityType.goalCreated,
        ActivityType.goalCompleted,
      ]);
    });

    test('a status change logs the old and the new status', () {
      final events = ActivityEventFactory.goalUpdated(
        _goal(status: GoalStatus.notStarted),
        _goal(status: GoalStatus.inProgress),
      );

      expect(events.single.type, ActivityType.goalStatusChanged);
      expect(events.single.oldValue, 'notStarted');
      expect(events.single.newValue, 'inProgress');
    });

    test('completing a goal logs a completion, not a generic change', () {
      final events = ActivityEventFactory.goalUpdated(
        _goal(status: GoalStatus.inProgress),
        _goal(status: GoalStatus.completed),
      );

      expect(events.length, 1);
      expect(events.single.type, ActivityType.goalCompleted);
      expect(events.single.oldValue, 'inProgress');
    });

    test('editing without a status change logs nothing', () {
      final events = ActivityEventFactory.goalUpdated(
        _goal(title: 'Run'),
        _goal(title: 'Run a marathon'),
      );
      expect(events, isEmpty);
    });

    test('deleting a goal keeps its title', () {
      final event = ActivityEventFactory.goalDeleted(_goal(title: 'Old goal'));
      expect(event.type, ActivityType.goalDeleted);
      expect(event.itemTitle, 'Old goal');
    });
  });

  group('task events', () {
    test('creating, completing, changing and deleting', () {
      expect(
        ActivityEventFactory.taskCreated(_task()).single.type,
        ActivityType.taskCreated,
      );

      final completed = ActivityEventFactory.taskUpdated(
        _task(status: TaskStatus.inProgress),
        _task(status: TaskStatus.completed),
      );
      expect(completed.single.type, ActivityType.taskCompleted);

      final changed = ActivityEventFactory.taskUpdated(
        _task(status: TaskStatus.completed),
        _task(status: TaskStatus.inProgress),
      );
      expect(changed.single.type, ActivityType.taskStatusChanged);
      expect(changed.single.oldValue, 'completed');
      expect(changed.single.newValue, 'inProgress');

      final deleted = ActivityEventFactory.taskDeleted(_task(title: 'Gone'));
      expect(deleted.type, ActivityType.taskDeleted);
      expect(deleted.itemTitle, 'Gone');
    });

    test('no status change means no event', () {
      expect(
        ActivityEventFactory.taskUpdated(
          _task(title: 'A'),
          _task(title: 'B'),
        ),
        isEmpty,
      );
    });

    test('type helpers tell goals and tasks apart', () {
      expect(ActivityType.goalDeleted.isGoal, isTrue);
      expect(ActivityType.taskCreated.isTask, isTrue);
      expect(ActivityType.taskCreated.isGoal, isFalse);
    });
  });
}
