import 'package:flutter/material.dart';

import '../../../../app/localization/l10n.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../../../shared/widgets/brand_mark.dart';
import '../../domain/activity_event.dart';
import '../activity_presentation.dart';

/// One line of the activity history.
class ActivityTile extends StatelessWidget {
  const ActivityTile({super.key, required this.event});

  final ActivityEvent event;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final muted = context.colors.onSurfaceVariant;
    final detail = activityDetail(l10n, event);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        IconBadge(
          icon: event.type.icon,
          color: event.type.color(context.colors, context.palette),
          size: 40,
        ),
        const SizedBox(width: AppSpacing.md - 4),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(event.type.label(l10n), style: context.textStyles.titleSmall),
              const SizedBox(height: 2),
              Text(
                event.itemTitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.textStyles.bodyMedium,
              ),
              if (detail != null)
                Text(
                  detail,
                  style: context.textStyles.bodySmall?.copyWith(color: muted),
                ),
              const SizedBox(height: 2),
              Text(
                l10n.activityWhen(event.createdAt, event.createdAt),
                style: context.textStyles.bodySmall?.copyWith(color: muted),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
