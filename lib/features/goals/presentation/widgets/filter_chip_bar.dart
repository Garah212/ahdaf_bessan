import 'package:flutter/material.dart';

import '../../../../app/localization/l10n.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/context_extensions.dart';

/// Horizontally scrollable single-select chips with an "All" option.
class FilterChipBar<T> extends StatelessWidget {
  const FilterChipBar({
    super.key,
    required this.title,
    required this.values,
    required this.selected,
    required this.labelOf,
    required this.onSelected,
  });

  final String title;
  final List<T> values;
  final T? selected;
  final String Function(T value) labelOf;
  final ValueChanged<T?> onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: context.textStyles.labelMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 6),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              ChoiceChip(
                label: Text(context.l10n.filterAll),
                selected: selected == null,
                onSelected: (_) => onSelected(null),
              ),
              for (final value in values) ...[
                const SizedBox(width: AppSpacing.sm),
                ChoiceChip(
                  label: Text(labelOf(value)),
                  selected: selected == value,
                  onSelected: (_) => onSelected(value),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
