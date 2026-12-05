import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../app/localization/l10n.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/screen_header.dart';
import '../../domain/goal.dart';
import '../goal_actions.dart';
import '../goal_presentation.dart';
import '../providers/goals_list_provider.dart';
import '../providers/goals_provider.dart';
import '../widgets/filter_chip_bar.dart';
import '../widgets/goal_card.dart';
import '../widgets/goals_search_field.dart';

class GoalsScreen extends StatefulWidget {
  const GoalsScreen({super.key});

  @override
  State<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends State<GoalsScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearFilters() {
    _searchController.clear();
    context.read<GoalsListProvider>().clearFilters();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final store = context.watch<GoalsProvider>();
    final filters = context.watch<GoalsListProvider>();
    final hasGoals = store.goals.isNotEmpty;
    final visible = filters.apply(store.goals);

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
                      title: l10n.goalsTitle,
                      subtitle: l10n.goalsSubtitle,
                    ),
                    if (hasGoals) ...[
                      GoalsSearchField(
                        controller: _searchController,
                        onChanged: filters.setQuery,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      FilterChipBar<GoalCategory>(
                        title: l10n.filterCategory,
                        values: GoalCategory.values,
                        selected: filters.category,
                        labelOf: (value) => value.label(l10n),
                        onSelected: filters.setCategory,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      FilterChipBar<GoalStatus>(
                        title: l10n.filterStatus,
                        values: GoalStatus.values,
                        selected: filters.status,
                        labelOf: (value) => value.label(l10n),
                        onSelected: filters.setStatus,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      _ResultsBar(count: visible.length),
                      const SizedBox(height: AppSpacing.sm),
                    ],
                  ],
                ),
              ),
            ),
            if (store.isLoading)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: CircularProgressIndicator()),
              )
            else if (store.hasError)
              SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(
                  icon: Icons.error_outline,
                  title: l10n.loadFailed,
                  message: '',
                  actionLabel: l10n.retry,
                  onAction: store.load,
                ),
              )
            else if (!hasGoals)
              SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(
                  icon: Icons.flag_outlined,
                  title: l10n.emptyAllGoalsTitle,
                  message: l10n.emptyAllGoalsMessage,
                  actionLabel: l10n.addGoal,
                  onAction: () => GoalActions.openForm(context),
                ),
              )
            else if (visible.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(
                  icon: Icons.search_off_rounded,
                  title: l10n.emptyGoalsTitle,
                  message: l10n.emptyGoalsMessage,
                  actionLabel: l10n.clearFilters,
                  onAction: _clearFilters,
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screen,
                  0,
                  AppSpacing.screen,
                  104, // Keeps the last card clear of the Add Goal button.
                ),
                sliver: SliverList.separated(
                  itemCount: visible.length,
                  separatorBuilder: (_, __) =>
                      const SizedBox(height: AppSpacing.md),
                  itemBuilder: (context, index) =>
                      GoalCard(goal: visible[index]),
                ),
              ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        onPressed: () => GoalActions.openForm(context),
        icon: const Icon(Icons.add),
        label: Text(l10n.addGoal),
      ),
    );
  }
}

class _ResultsBar extends StatelessWidget {
  const _ResultsBar({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final filters = context.watch<GoalsListProvider>();

    return Row(
      children: [
        Expanded(
          child: Text(
            l10n.goalsCount(count),
            style: context.textStyles.titleSmall,
          ),
        ),
        PopupMenuButton<GoalSort>(
          tooltip: l10n.sortBy,
          initialValue: filters.sort,
          onSelected: filters.setSort,
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
          itemBuilder: (context) => [
            for (final sort in GoalSort.values)
              PopupMenuItem<GoalSort>(
                value: sort,
                child: Text(sort.label(l10n)),
              ),
          ],
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.sort, size: 20, color: context.colors.primary),
                const SizedBox(width: 6),
                Text(
                  filters.sort.label(l10n),
                  style: context.textStyles.labelLarge?.copyWith(
                    color: context.colors.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
