import 'package:ahdafi/features/reminders/data/reminder_mapper.dart';
import 'package:ahdafi/features/reminders/domain/reminder_settings.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('settings round-trip through database columns', () {
    const settings = ReminderSettings(
      enabled: true,
      dayBefore: false,
      onDate: true,
      minutesOfDay: 7 * 60 + 30,
    );

    final columns = ReminderMapper.toMap(settings);
    expect(columns['reminderEnabled'], 1);
    expect(columns['reminderDayBefore'], 0);
    expect(columns['reminderOnDate'], 1);
    expect(columns['reminderMinutes'], 450);
    expect(ReminderMapper.fromMap(columns), settings);
  });

  test('no own time is stored as null', () {
    final columns = ReminderMapper.toMap(ReminderSettings.standard);
    expect(columns['reminderMinutes'], isNull);
    expect(ReminderMapper.fromMap(columns).minutesOfDay, isNull);
  });

  test('rows without reminder columns mean reminders are off', () {
    expect(ReminderMapper.fromMap(const {}), ReminderSettings.off);
  });

  test('an invalid time falls back to the default time', () {
    final settings = ReminderMapper.fromMap({
      'reminderEnabled': 1,
      'reminderMinutes': 5000,
    });
    expect(settings.minutesOfDay, isNull);
    expect(settings.enabled, isTrue);
  });
}
