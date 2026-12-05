import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../app/localization/l10n.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../../../shared/widgets/brand_mark.dart';
import '../../../../shared/widgets/screen_header.dart';
import '../../../reminders/presentation/providers/notification_settings_provider.dart';
import '../../../reminders/presentation/screens/notification_settings_screen.dart';
import '../providers/settings_provider.dart';
import '../widgets/settings_option_tile.dart';
import '../widgets/settings_section.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final settings = context.watch<SettingsProvider>();
    final notifications = context.watch<NotificationSettingsProvider>();

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screen,
            0,
            AppSpacing.screen,
            AppSpacing.xl,
          ),
          children: [
            ScreenHeader(
              title: l10n.settingsTitle,
              subtitle: l10n.settingsSubtitle,
            ),
            SettingsSection(
              title: l10n.settingsAppearance,
              children: [
                SettingsOptionTile(
                  icon: Icons.light_mode_outlined,
                  title: l10n.themeLight,
                  selected: !settings.isBisan && settings.themeMode == ThemeMode.light,
                  onTap: () => settings.setThemeMode(ThemeMode.light),
                ),
                SettingsOptionTile(
                  icon: Icons.dark_mode_outlined,
                  title: l10n.themeDark,
                  selected: !settings.isBisan && settings.themeMode == ThemeMode.dark,
                  onTap: () => settings.setThemeMode(ThemeMode.dark),
                ),
                SettingsOptionTile(
                  icon: Icons.brightness_auto_outlined,
                  title: l10n.themeSystem,
                  selected: !settings.isBisan && settings.themeMode == ThemeMode.system,
                  onTap: () => settings.setThemeMode(ThemeMode.system),
                ),
                SettingsOptionTile(
                  icon: Icons.local_florist_outlined,
                  title: l10n.themeBisan,
                  selected: settings.isBisan,
                  onTap: settings.setBisan,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            SettingsSection(
              title: l10n.settingsLanguage,
              children: [
                SettingsOptionTile(
                  icon: Icons.translate,
                  title: l10n.languageArabic,
                  selected: settings.locale == AppConstants.arabic,
                  onTap: () => settings.setLocale(AppConstants.arabic),
                ),
                SettingsOptionTile(
                  icon: Icons.language,
                  title: l10n.languageEnglish,
                  selected: settings.locale == AppConstants.english,
                  onTap: () => settings.setLocale(AppConstants.english),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            SettingsSection(
              title: l10n.settingsOther,
              children: [
                ListTile(
                  leading: const Icon(Icons.notifications_outlined),
                  title: Text(l10n.settingsNotifications),
                  subtitle: Text(l10n.settingsNotificationsSubtitle),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        notifications.settings.masterEnabled
                            ? l10n.notifSummaryOn
                            : l10n.notifSummaryOff,
                        style: context.textStyles.bodyMedium?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Icon(
                        Directionality.of(context) == TextDirection.rtl
                            ? Icons.chevron_left
                            : Icons.chevron_right,
                      ),
                    ],
                  ),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const NotificationSettingsScreen(),
                    ),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: Text(l10n.settingsAbout),
                  // Arrow points in the reading direction (left in Arabic).
                  trailing: Icon(
                    Directionality.of(context) == TextDirection.rtl
                        ? Icons.chevron_left
                        : Icons.chevron_right,
                  ),
                  onTap: () => _showAbout(context),
                ),
                ListTile(
                  leading: const Icon(Icons.numbers),
                  title: Text(l10n.settingsVersion),
                  trailing: Text(
                    AppConstants.appVersion,
                    style: context.textStyles.bodyMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showAbout(BuildContext context) {
    final l10n = context.l10n;
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const BrandMark(size: 56),
        title: Text(l10n.appName),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.aboutDescription, textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.md),
            Text(
              '${l10n.settingsVersion} ${AppConstants.appVersion}',
              style: dialogContext.textStyles.labelMedium?.copyWith(
                color: dialogContext.colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.close),
          ),
        ],
      ),
    );
  }
}
