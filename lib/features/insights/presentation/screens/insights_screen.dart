import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../app/localization/l10n.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/screen_header.dart';
import '../../../activity/presentation/widgets/recent_activity_card.dart';
import '../../../goals/presentation/providers/goals_provider.dart';
import '../../../tasks/presentation/providers/tasks_provider.dart';
import '../../domain/completion_series.dart';
import '../../domain/insights_calculator.dart';
import '../providers/insights_provider.dart';
import '../widgets/category_chart_card.dart';
import '../widgets/completion_activity_card.dart';
import '../widgets/goal_progress_list_card.dart';
import '../widgets/overview_section.dart';
import '../widgets/status_distribution_card.dart';

/// Statistics calculated from the stored goals and tasks. It rebuilds
/// whenever either of them changes.
class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key});

  /// [DateTime.monday] … [DateTime.sunday] for the language's first weekday.
  static int _weekStartDay(BuildContext context) {
    final index = MaterialLocalizations.of(context).firstDayOfWeekIndex;
    return index == 0 ? DateTime.sunday : index;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final goalsStore = context.watch<GoalsProvider>();
    final tasksStore = context.watch<TasksProvider>();
    final insights = context.watch<InsightsProvider>();

    final header = ScreenHeader(
      title: l10n.insightsTitle,
      subtitle: l10n.insightsSubtitle,
    );

    Widget content;
    if (goalsStore.isLoading || tasksStore.isLoading) {
      content = const Padding(
        padding: EdgeInsets.all(AppSpacing.xl),
        child: Center(child: CircularProgressIndicator()),
      );
    } else if (goalsStore.hasError || tasksStore.hasError) {
      content = EmptyState(
        icon: Icons.error_outline,
        title: l10n.loadFailed,
        message: '',
        actionLabel: l10n.retry,
        onAction: () {
          goalsStore.load();
          tasksStore.load();
        },
      );
    } else if (goalsStore.goals.isEmpty && tasksStore.allTasks.isEmpty) {
      content = EmptyState(
        icon: Icons.insights_outlined,
        title: l10n.insightsEmptyTitle,
        message: l10n.insightsEmptyMessage,
      );
    } else {
      final now = DateTime.now();
      final data = InsightsCalculator.compute(
        goals: goalsStore.goals,
        tasks: tasksStore.allTasks,
        now: now,
      );
      final series = CompletionSeriesCalculator.build(
        tasks: tasksStore.allTasks,
        period: insights.period,
        now: now,
        weekStartDay: _weekStartDay(context),
      );

      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          OverviewSection(stats: data.overview),
          const SizedBox(height: AppSpacing.lg),
          CompletionActivityCard(series: series, now: now),
          const SizedBox(height: AppSpacing.lg),
          StatusDistributionCard(data: data),
          const SizedBox(height: AppSpacing.lg),
          GoalProgressListCard(entries: data.goalProgress),
          const SizedBox(height: AppSpacing.lg),
          CategoryChartCard(counts: data.categoryCounts),
          const SizedBox(height: AppSpacing.lg),
          const RecentActivityCard(),
        ],
      );
    }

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
          children: [header, content],
        ),
      ),
    );
  }
}
