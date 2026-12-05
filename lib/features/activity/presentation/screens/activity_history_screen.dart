import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../app/localization/l10n.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../providers/activity_provider.dart';
import '../widgets/activity_tile.dart';

/// The full activity history, newest first.
class ActivityHistoryScreen extends StatelessWidget {
  const ActivityHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final activity = context.watch<ActivityProvider>();

    Widget body;
    if (activity.isLoading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (activity.hasError) {
      body = EmptyState(
        icon: Icons.error_outline,
        title: l10n.loadFailed,
        message: '',
        actionLabel: l10n.retry,
        onAction: activity.load,
      );
    } else if (activity.events.isEmpty) {
      body = EmptyState(
        icon: Icons.history,
        title: l10n.activityEmptyTitle,
        message: l10n.activityEmptyMessage,
      );
    } else {
      body = ListView.separated(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screen,
          AppSpacing.sm,
          AppSpacing.screen,
          AppSpacing.xl,
        ),
        itemCount: activity.events.length,
        separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
        itemBuilder: (context, index) => AppCard(
          child: ActivityTile(event: activity.events[index]),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.activityHistoryTitle)),
      body: SafeArea(child: body),
    );
  }
}
