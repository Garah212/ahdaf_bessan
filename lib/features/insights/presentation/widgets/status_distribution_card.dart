import 'package:flutter/material.dart';

import '../../../../app/localization/l10n.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/charts/donut_chart.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../../tasks/presentation/task_presentation.dart';
import '../../domain/insights_calculator.dart';

/// Donut chart of tasks by status. The slices add up to the number of tasks.
class StatusDistributionCard extends StatelessWidget {
  const StatusDistributionCard({super.key, required this.data});

  final InsightsData data;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = context.colors;
    final palette = context.palette;
    final total = data.totalTasks;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: l10n.statusDistributionTitle),
        AppCard(
          child: total == 0
              ? Text(
                  l10n.noTasksYet,
                  style: context.textStyles.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                )
              : Row(
                  children: [
                    DonutChart(
                      size: 130,
                      strokeWidth: 18,
                      segments: [
                        for (final item in data.statusCounts)
                          DonutSegment(
                            value: item.count,
                            color: item.status.color(scheme, palette),
                          ),
                      ],
                      center: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            l10n.countValue(total),
                            style: context.textStyles.titleLarge,
                          ),
                          Text(
                            l10n.insightsTasksUnit,
                            style: context.textStyles.labelSmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.lg - 4),
                    Expanded(
                      child: Column(
                        children: [
                          for (final item in data.statusCounts)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                children: [
                                  Container(
                                    width: 10,
                                    height: 10,
                                    decoration: BoxDecoration(
                                      color: item.status.color(scheme, palette),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                  Expanded(
                                    child: Text(
                                      item.status.label(l10n),
                                      style: context.textStyles.bodyMedium,
                                    ),
                                  ),
                                  Text(
                                    '${l10n.countValue(item.count)} '
                                    '(${l10n.percentValue(item.count / total)})',
                                    style: context.textStyles.labelMedium,
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
        ),
      ],
    );
  }
}
