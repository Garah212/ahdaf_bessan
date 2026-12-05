import 'package:flutter/material.dart';

import '../../../../app/localization/l10n.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../../../core/utils/date_formatters.dart';
import '../../../../features/goals/domain/goal.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/section_header.dart';

class UpcomingDeadlinesSection extends StatelessWidget {
  const UpcomingDeadlinesSection({super.key, required this.goals});

  final List<Goal> goals;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final now = DateTime.now();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: l10n.upcomingDeadlines),
        AppCard(
          padding: EdgeInsets.zero,
          child: goals.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Text(l10n.noUpcomingDeadlines),
                )
              : Column(
                  children: [
                    for (var i = 0; i < goals.length; i++) ...[
                      if (i > 0) const Divider(),
                      Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Row(
                          children: [
                            _DateBadge(date: goals[i].deadline),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    goals[i].title,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: context.textStyles.titleSmall,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    l10n.deadlineDaysLeft(
                                      AppDateFormat.daysBetween(
                                        now,
                                        goals[i].deadline,
                                      ),
                                    ),
                                    style:
                                        context.textStyles.bodySmall?.copyWith(
                                      color: context.colors.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
        ),
      ],
    );
  }
}

/// Day number above the short month name.
class _DateBadge extends StatelessWidget {
  const _DateBadge({required this.date});

  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    return Container(
      constraints: const BoxConstraints(minWidth: 52),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: AppRadius.mdAll,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            AppDateFormat.day(context, date),
            style: context.textStyles.titleMedium?.copyWith(
              color: scheme.onPrimaryContainer,
            ),
          ),
          Text(
            AppDateFormat.shortMonth(context, date),
            style: context.textStyles.labelSmall?.copyWith(
              color: scheme.onPrimaryContainer,
            ),
          ),
        ],
      ),
    );
  }
}
