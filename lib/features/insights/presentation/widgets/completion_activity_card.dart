import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../app/localization/l10n.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../../../core/utils/date_formatters.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/charts/bar_chart.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../domain/completion_series.dart';
import '../../domain/insights_period.dart';
import '../providers/insights_provider.dart';

/// Completed tasks per day, week or month, with the selected period and the
/// trend compared with the period before it.
class CompletionActivityCard extends StatelessWidget {
  const CompletionActivityCard({
    super.key,
    required this.series,
    required this.now,
  });

  final CompletionSeries series;
  final DateTime now;

  String _windowLabel(AppLocalizations l10n) => switch (series.period) {
        InsightsPeriod.daily => l10n.periodWindowDaily,
        InsightsPeriod.weekly => l10n.periodWindowWeekly,
        InsightsPeriod.monthly => l10n.periodWindowMonthly,
      };

  String _barLabel(BuildContext context, DateTime start) =>
      switch (series.period) {
        InsightsPeriod.daily => AppDateFormat.weekdayAndDay(context, start),
        InsightsPeriod.weekly => AppDateFormat.monthAndDay(context, start),
        InsightsPeriod.monthly => AppDateFormat.shortMonth(context, start),
      };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    final muted = context.colors.onSurfaceVariant;
    final provider = context.read<InsightsProvider>();
    final trend = series.trend;

    final (IconData trendIcon, Color trendColor, String trendText) =
        trend > 0
            ? (Icons.trending_up, palette.success, l10n.periodTrendUp(trend))
            : trend < 0
                ? (
                    Icons.trending_down,
                    palette.danger,
                    l10n.periodTrendDown(-trend),
                  )
                : (Icons.trending_flat, muted, l10n.periodTrendSame);

    final today = DateTime(now.year, now.month, now.day);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: l10n.insightsPeriodTitle),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<InsightsPeriod>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(
                      value: InsightsPeriod.daily,
                      label: Text(l10n.periodDaily),
                    ),
                    ButtonSegment(
                      value: InsightsPeriod.weekly,
                      label: Text(l10n.periodWeekly),
                    ),
                    ButtonSegment(
                      value: InsightsPeriod.monthly,
                      label: Text(l10n.periodMonthly),
                    ),
                  ],
                  selected: {series.period},
                  onSelectionChanged: (selection) =>
                      provider.setPeriod(selection.first),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(_windowLabel(l10n), style: context.textStyles.titleSmall),
              Text(
                l10n.insightsDateRange(series.rangeStart, today),
                style: context.textStyles.bodySmall?.copyWith(color: muted),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                l10n.periodTotalCompleted(series.total),
                style: context.textStyles.titleLarge,
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(trendIcon, size: 18, color: trendColor),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      trendText,
                      style: context.textStyles.bodySmall?.copyWith(
                        color: trendColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              BarChart(
                entries: [
                  for (final bucket in series.buckets)
                    BarChartEntry(
                      label: _barLabel(context, bucket.start),
                      value: bucket.count,
                    ),
                ],
              ),
              if (!series.hasActivity) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  l10n.periodNoActivity,
                  style: context.textStyles.bodySmall?.copyWith(color: muted),
                ),
              ],
              if (series.undatedCompleted > 0) ...[
                const SizedBox(height: AppSpacing.sm),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline, size: 16, color: muted),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        l10n.undatedCompletedNote(series.undatedCompleted),
                        style: context.textStyles.bodySmall?.copyWith(
                          color: muted,
                        ),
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
