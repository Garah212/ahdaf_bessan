import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../app/localization/l10n.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/brand_mark.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/screen_header.dart';
import '../../../goals/domain/goals_query.dart';
import '../../../goals/presentation/providers/goals_provider.dart';
import '../widgets/achievement_card.dart';

class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final store = context.watch<GoalsProvider>();
    final achievements = GoalsQuery.completed(store.goals);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screen,
              ),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ScreenHeader(
                      title: l10n.achievementsTitle,
                      subtitle: l10n.achievementsSubtitle,
                    ),
                    _SummaryCard(count: achievements.length),
                    const SizedBox(height: AppSpacing.md),
                  ],
                ),
              ),
            ),
            if (store.isLoading)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: CircularProgressIndicator()),
              )
            else if (achievements.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(
                  icon: Icons.emoji_events_outlined,
                  title: l10n.emptyAchievementsTitle,
                  message: l10n.emptyAchievementsMessage,
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screen,
                  0,
                  AppSpacing.screen,
                  AppSpacing.xl,
                ),
                sliver: SliverList.separated(
                  itemCount: achievements.length,
                  separatorBuilder: (_, __) =>
                      const SizedBox(height: AppSpacing.md - 4),
                  itemBuilder: (context, index) =>
                      AchievementCard(goal: achievements[index]),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppCard(
      child: Row(
        children: [
          IconBadge(
            icon: Icons.emoji_events,
            color: context.palette.warning,
            size: 52,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              l10n.achievementsCompletedCount(count),
              style: context.textStyles.titleMedium,
            ),
          ),
        ],
      ),
    );
  }
}
