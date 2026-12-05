import 'package:ahdafi/features/activity/data/activity_mapper.dart';
import 'package:ahdafi/features/activity/domain/activity_event.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final at = DateTime(2026, 6, 10, 9, 30, 15, 250);

  test('an event round-trips through database columns', () {
    final map = ActivityMapper.toMap(
      const ActivityEventInput(
        type: ActivityType.taskStatusChanged,
        itemId: 12,
        itemTitle: 'Run 5 km',
        oldValue: 'notStarted',
        newValue: 'inProgress',
      ),
      createdAt: at,
    );

    expect(map['type'], 'taskStatusChanged');
    expect(map['createdAt'], at.millisecondsSinceEpoch);

    final event = ActivityMapper.fromMap({'id': 5, ...map});
    expect(event.id, 5);
    expect(event.type, ActivityType.taskStatusChanged);
    expect(event.itemId, 12);
    expect(event.itemTitle, 'Run 5 km');
    expect(event.oldValue, 'notStarted');
    expect(event.newValue, 'inProgress');
    expect(event.createdAt, at);
  });

  test('events without status values keep them null', () {
    final event = ActivityMapper.fromMap({
      'id': 1,
      ...ActivityMapper.toMap(
        const ActivityEventInput(
          type: ActivityType.goalCreated,
          itemId: 1,
          itemTitle: 'Goal',
        ),
        createdAt: at,
      ),
    });
    expect(event.oldValue, isNull);
    expect(event.newValue, isNull);
  });

  test('an unknown type does not crash', () {
    final event = ActivityMapper.fromMap({
      'id': 1,
      'type': 'somethingNew',
      'itemId': 1,
      'itemTitle': 'x',
      'oldValue': null,
      'newValue': null,
      'createdAt': at.millisecondsSinceEpoch,
    });
    expect(event.type, ActivityType.goalStatusChanged);
  });
}
