import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../app/localization/l10n.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/brand_mark.dart';
import '../../../settings/presentation/widgets/settings_section.dart';
import '../../domain/notification_scheduler.dart';
import '../providers/notification_settings_provider.dart';
import '../widgets/reminder_form_section.dart';

/// Master switch, task and goal reminders, default time and permission info.
class NotificationSettingsScreen extends StatelessWidget {
  const NotificationSettingsScreen({super.key});

  Future<void> _pickTime(
    BuildContext context,
    NotificationSettingsProvider provider,
  ) async {
    final current = provider.settings.defaultMinutes;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: current ~/ 60, minute: current % 60),
    );
    if (picked != null) {
      await provider.setDefaultMinutes(picked.hour * 60 + picked.minute);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final provider = context.watch<NotificationSettingsProvider>();
    final settings = provider.settings;
    final remindersOn = settings.masterEnabled;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsNotifications)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screen,
            AppSpacing.sm,
            AppSpacing.screen,
            AppSpacing.xl,
          ),
          children: [
            _PermissionCard(provider: provider),
            const SizedBox(height: AppSpacing.lg),
            SettingsSection(
              title: l10n.settingsReminders,
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.notifications_outlined),
                  title: Text(l10n.notifMasterTitle),
                  subtitle: Text(l10n.notifMasterSubtitle),
                  value: settings.masterEnabled,
                  onChanged: provider.setMasterEnabled,
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.checklist_rounded),
                  title: Text(l10n.notifTasksTitle),
                  subtitle: Text(l10n.notifTasksSubtitle),
                  value: settings.taskReminders,
                  onChanged: remindersOn ? provider.setTaskReminders : null,
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.flag_outlined),
                  title: Text(l10n.notifGoalsTitle),
                  subtitle: Text(l10n.notifGoalsSubtitle),
                  value: settings.goalReminders,
                  onChanged: remindersOn ? provider.setGoalReminders : null,
                ),
                ListTile(
                  enabled: remindersOn,
                  leading: const Icon(Icons.schedule),
                  title: Text(l10n.reminderTime),
                  subtitle: Text(l10n.notifTimeSubtitle),
                  trailing: Text(
                    formatMinutes(context, settings.defaultMinutes),
                    style: context.textStyles.titleSmall,
                  ),
                  onTap: remindersOn ? () => _pickTime(context, provider) : null,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        size: 20,
                        color: context.colors.primary,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          l10n.notifHowTitle,
                          style: context.textStyles.titleSmall,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    l10n.notifHowBody,
                    style: context.textStyles.bodyMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PermissionCard extends StatelessWidget {
  const _PermissionCard({required this.provider});

  final NotificationSettingsProvider provider;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;

    final (IconData icon, Color color, String title, String? help) =
        switch (provider.permission) {
      NotificationPermission.granted => (
          Icons.check_circle_outline,
          palette.success,
          l10n.notifPermissionGranted,
          null,
        ),
      NotificationPermission.denied => (
          Icons.notifications_off_outlined,
          palette.danger,
          l10n.notifPermissionDenied,
          l10n.notifPermissionDeniedHelp,
        ),
      NotificationPermission.unsupported => (
          Icons.info_outline,
          context.colors.onSurfaceVariant,
          l10n.notifPermissionUnsupported,
          null,
        ),
      NotificationPermission.unknown => (
          Icons.hourglass_empty,
          context.colors.onSurfaceVariant,
          l10n.notifPermissionUnknown,
          null,
        ),
    };

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconBadge(icon: icon, color: color),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(title, style: context.textStyles.titleSmall),
              ),
            ],
          ),
          if (help != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              help,
              style: context.textStyles.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ],
          if (provider.permission == NotificationPermission.denied) ...[
            const SizedBox(height: AppSpacing.md),
            FilledButton.icon(
              onPressed: provider.requestPermission,
              icon: const Icon(Icons.notifications_active_outlined),
              label: Text(l10n.notifAllow),
            ),
          ],
        ],
      ),
    );
  }
}
