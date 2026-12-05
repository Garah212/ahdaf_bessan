import 'package:ahdafi/features/reminders/data/notification_settings_repository.dart';
import 'package:ahdafi/features/reminders/domain/notification_scheduler.dart';
import 'package:ahdafi/features/reminders/domain/notification_settings.dart';
import 'package:ahdafi/features/reminders/presentation/providers/notification_settings_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/fake_notification_scheduler.dart';

Future<NotificationSettingsRepository> _repository([
  Map<String, Object> values = const {},
]) async {
  SharedPreferences.setMockInitialValues(values);
  return NotificationSettingsRepository(await SharedPreferences.getInstance());
}

void main() {
  group('repository', () {
    test('defaults: everything on at 9:00 AM', () async {
      final settings = (await _repository()).load();

      expect(settings.masterEnabled, isTrue);
      expect(settings.taskReminders, isTrue);
      expect(settings.goalReminders, isTrue);
      expect(settings.defaultMinutes, 9 * 60);
    });

    test('saved settings are restored (persistence across restarts)',
        () async {
      final first = await _repository();
      await first.save(
        const NotificationSettings(
          masterEnabled: false,
          taskReminders: false,
          goalReminders: true,
          defaultMinutes: 17 * 60 + 45,
        ),
      );

      // A new repository on the same preferences = the app restarted.
      final prefs = await SharedPreferences.getInstance();
      final restored = NotificationSettingsRepository(prefs).load();

      expect(restored.masterEnabled, isFalse);
      expect(restored.taskReminders, isFalse);
      expect(restored.goalReminders, isTrue);
      expect(restored.defaultMinutes, 17 * 60 + 45);
    });

    test('an invalid saved time falls back to 9:00 AM', () async {
      final repository = await _repository({
        NotificationSettingsRepository.minutesKey: 99999,
      });
      expect(repository.load().defaultMinutes, 9 * 60);
    });
  });

  group('provider', () {
    test('changes are saved immediately', () async {
      final repository = await _repository();
      final provider = NotificationSettingsProvider(
        repository,
        FakeNotificationScheduler(),
      );

      await provider.setTaskReminders(false);
      await provider.setDefaultMinutes(8 * 60);

      final saved = repository.load();
      expect(saved.taskReminders, isFalse);
      expect(saved.defaultMinutes, 8 * 60);
      expect(provider.settings, saved);
    });

    test('turning notifications on asks for permission when it is denied',
        () async {
      final scheduler = FakeNotificationScheduler(
        permission: NotificationPermission.denied,
      );
      final provider = NotificationSettingsProvider(
        await _repository(),
        scheduler,
      );
      await provider.refreshPermission();
      expect(provider.canNotify, isFalse);

      await provider.setMasterEnabled(true);

      expect(scheduler.permissionRequests, 1);
      expect(provider.permission, NotificationPermission.granted);
      expect(provider.canNotify, isTrue);
    });

    test('a refused permission request is handled gracefully', () async {
      final scheduler = FakeNotificationScheduler(
        permission: NotificationPermission.denied,
        grantOnRequest: false,
      );
      final provider = NotificationSettingsProvider(
        await _repository(),
        scheduler,
      );

      await provider.ensurePermission();

      expect(provider.permission, NotificationPermission.denied);
      expect(provider.canNotify, isFalse);
    });

    test('permission is not requested on unsupported platforms', () async {
      final scheduler = FakeNotificationScheduler(
        permission: NotificationPermission.unsupported,
      );
      final provider = NotificationSettingsProvider(
        await _repository(),
        scheduler,
      );

      await provider.ensurePermission();

      expect(scheduler.permissionRequests, 0);
      expect(provider.permission, NotificationPermission.unsupported);
    });

    test('canNotify needs both the master switch and the permission',
        () async {
      final provider = NotificationSettingsProvider(
        await _repository(),
        FakeNotificationScheduler(),
      );
      await provider.refreshPermission();
      expect(provider.canNotify, isTrue);

      await provider.setMasterEnabled(false);
      expect(provider.canNotify, isFalse);
    });
  });
}
