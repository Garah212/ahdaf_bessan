import 'package:flutter/material.dart';

import '../../../../app/localization/l10n.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../../../core/utils/date_formatters.dart';
import '../../../../shared/widgets/brand_mark.dart';

/// Branding, today's date and the welcome message.
class DashboardHeader extends StatelessWidget {
  const DashboardHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final muted = context.colors.onSurfaceVariant;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const BrandMark(),
            const SizedBox(width: AppSpacing.md - 4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.appName, style: context.textStyles.titleLarge),
                  Text(
                    AppDateFormat.fullDate(context, DateTime.now()),
                    style: context.textStyles.bodySmall?.copyWith(color: muted),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(l10n.welcomeTitle, style: context.textStyles.headlineSmall),
        const SizedBox(height: AppSpacing.xs),
        Text(
          l10n.welcomeSubtitle,
          style: context.textStyles.bodyLarge?.copyWith(color: muted),
        ),
      ],
    );
  }
}
