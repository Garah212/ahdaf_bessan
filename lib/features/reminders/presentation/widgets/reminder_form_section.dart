import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../app/localization/l10n.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../domain/notification_scheduler.dart';
import '../../domain/reminder_planner.dart';
import '../../domain/reminder_settings.dart';
import '../providers/notification_settings_provider.dart';

enum ReminderTarget { task, goal }

/// How many wanted reminders would be skipped because their time has already
/// passed (used to tell the user after saving).
int skippedReminders({
  required DateTime? date,
  required ReminderSettings settings,
  required NotificationSettingsProvider notifications,
}) {
  if (!notifications.settings.masterEnabled) return 0;
  return ReminderPlanner.plan(
    date: date,
    settings: settings,
    defaultMinutes: notifications.settings.defaultMinutes,
    now: DateTime.now(),
  ).skippedPast;
}

String formatMinutes(BuildContext context, int minutes) =>
    TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60).format(context);

/// Reminder options inside the goal and task forms.
class ReminderFormSection extends StatelessWidget {
  const ReminderFormSection({
    super.key,
    required this.settings,
    required this.onChanged,
    required this.date,
    required this.target,
  });

  final ReminderSettings settings;
  final ValueChanged<ReminderSettings> onChanged;

  /// The task's due date or the goal's deadline. Reminders need one.
  final DateTime? date;
  final ReminderTarget target;

  Future<void> _pickTime(BuildContext context, int current) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: current ~/ 60, minute: current % 60),
    );
    if (picked != null) {
      onChanged(settings.copyWith(minutesOfDay: picked.hour * 60 + picked.minute));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final notifications = context.watch<NotificationSettingsProvider>();
    final hasDate = date != null;
    final active = settings.enabled && hasDate;
    final defaultMinutes = notifications.settings.defaultMinutes;
    final ownTime = settings.minutesOfDay;
    final muted = context.colors.onSurfaceVariant;

    final skipped = skippedReminders(
      date: date,
      settings: settings,
      notifications: notifications,
    );

    String? systemNotice;
    if (notifications.permission == NotificationPermission.unsupported) {
      systemNotice = l10n.notifPermissionUnsupported;
    } else if (!notifications.canNotify &&
        notifications.permission != NotificationPermission.unknown) {
      systemNotice = l10n.notificationsOffNotice;
    }

    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Column(
        children: [
          SwitchListTile(
            secondary: const Icon(Icons.notifications_outlined),
            title: Text(l10n.reminderToggle),
            subtitle: hasDate
                ? null
                : Text(
                    target == ReminderTarget.task
                        ? l10n.reminderNeedsDate
                        : l10n.reminderNeedsDeadline,
                  ),
            value: active,
            onChanged: hasDate
                ? (value) {
                    onChanged(settings.copyWith(enabled: value));
                    if (value) notifications.ensurePermission();
                  }
                : null,
          ),
          if (active) ...[
            const Divider(),
            CheckboxListTile(
              controlAffinity: ListTileControlAffinity.leading,
              value: settings.dayBefore,
              onChanged: (value) =>
                  onChanged(settings.copyWith(dayBefore: value ?? false)),
              title: Text(l10n.reminderDayBefore),
            ),
            CheckboxListTile(
              controlAffinity: ListTileControlAffinity.leading,
              value: settings.onDate,
              onChanged: (value) =>
                  onChanged(settings.copyWith(onDate: value ?? false)),
              title: Text(
                target == ReminderTarget.task
                    ? l10n.reminderOnDueDate
                    : l10n.reminderOnDeadline,
              ),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.schedule),
              title: Text(l10n.reminderTime),
              subtitle: Text(
                ownTime == null
                    ? '${formatMinutes(context, defaultMinutes)} '
                        '(${l10n.reminderTimeDefault})'
                    : formatMinutes(context, ownTime),
              ),
              trailing: ownTime == null
                  ? null
                  : IconButton(
                      tooltip: l10n.reminderUseDefaultTime,
                      icon: const Icon(Icons.close, size: 20),
                      onPressed: () =>
                          onChanged(settings.copyWith(useDefaultTime: true)),
                    ),
              onTap: () => _pickTime(context, ownTime ?? defaultMinutes),
            ),
            if (skipped > 0)
              _Notice(
                icon: Icons.history_toggle_off,
                text: l10n.reminderPastNotice,
                color: context.palette.warning,
              ),
            if (systemNotice != null)
              _Notice(
                icon: Icons.info_outline,
                text: systemNotice,
                color: muted,
              ),
          ],
        ],
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.icon, required this.text, required this.color});

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              text,
              style: context.textStyles.bodySmall?.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}
