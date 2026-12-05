import 'package:flutter/material.dart';

import '../../../../app/localization/l10n.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_progress_bar.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../../goals/presentation/goal_presentation.dart';
import '../../domain/insights_calculator.dart';

/// Number of goals in each category (each goal is counted once).
class CategoryChartCard extends StatelessWidget {
  const CategoryChartCard({super.key, required this.counts});

  final List<CategoryCount> counts;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = context.colors;
    final maxCount = counts.fold<int>(0, (m, c) => c.count > m ? c.count : m);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: l10n.categoryChartTitle),
        AppCard(
          child: counts.isEmpty
              ? Text(
                  l10n.emptyAllGoalsTitle,
                  style: context.textStyles.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                )
              : Column(
                  children: [
                    for (var i = 0; i < counts.length; i++) ...[
                      if (i > 0) const SizedBox(height: AppSpacing.md - 4),
                      Row(
                        children: [
                          Icon(
                            counts[i].category.icon,
                            size: 18,
                            color: scheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            flex: 4,
                            child: Text(
                              counts[i].category.label(l10n),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.textStyles.bodyMedium,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            flex: 5,
                            child: AppProgressBar(
                              value: maxCount == 0
                                  ? 0
                                  : counts[i].count / maxCount,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          SizedBox(
                            width: 32,
                            child: Text(
                              l10n.countValue(counts[i].count),
                              textAlign: TextAlign.end,
                              style: context.textStyles.labelLarge,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
        ),
      ],
    );
  }
}
