import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../app/localization/l10n.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/section_header.dart';
import '../providers/activity_provider.dart';
import '../screens/activity_history_screen.dart';
import 'activity_tile.dart';

/// The latest few events, with a link to the full history.
class RecentActivityCard extends StatelessWidget {
  const RecentActivityCard({super.key, this.limit = 5});

  final int limit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final activity = context.watch<ActivityProvider>();
    final events = activity.events.take(limit).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: l10n.activityTitle,
          actionLabel: events.isEmpty ? null : l10n.viewAll,
          onAction: events.isEmpty
              ? null
              : () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const ActivityHistoryScreen(),
                    ),
                  ),
        ),
        AppCard(
          child: events.isEmpty
              ? Row(
                  children: [
                    Icon(Icons.history, color: context.colors.onSurfaceVariant),
                    const SizedBox(width: AppSpacing.md - 4),
                    Expanded(
                      child: Text(
                        l10n.activityEmptyMessage,
                        style: context.textStyles.bodyMedium?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                )
              : Column(
                  children: [
                    for (var i = 0; i < events.length; i++) ...[
                      if (i > 0) const Divider(height: AppSpacing.lg),
                      ActivityTile(event: events[i]),
                    ],
                  ],
                ),
        ),
      ],
    );
  }
}
