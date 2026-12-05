import 'package:flutter/material.dart';

import '../../../../app/localization/l10n.dart';
import '../../../../shared/widgets/placeholder_screen.dart';

/// Not part of the bottom navigation yet; reserved for a later phase.
class ReviewScreen extends StatelessWidget {
  const ReviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PlaceholderScreen(
      title: l10n.reviewTitle,
      message: l10n.reviewPlaceholder,
      icon: Icons.insights_outlined,
    );
  }
}
