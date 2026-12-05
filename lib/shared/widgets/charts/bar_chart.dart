import 'package:flutter/material.dart';

import '../../../app/localization/l10n.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/context_extensions.dart';

class BarChartEntry {
  const BarChartEntry({required this.label, required this.value});

  final String label;
  final int value;
}

/// Simple vertical bar chart. Bars follow the reading direction, so the
/// oldest bar is on the right in Arabic and on the left in English.
/// A zero is shown as a thin baseline, never as a missing bar.
class BarChart extends StatelessWidget {
  const BarChart({super.key, required this.entries, this.height = 180});

  final List<BarChartEntry> entries;
  final double height;

  static const double _valueLabelHeight = 20;
  static const double _axisLabelHeight = 22;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = context.colors;
    final maxValue = entries.fold<int>(0, (m, e) => e.value > m ? e.value : m);
    final maxBarHeight = height - _valueLabelHeight - 4;

    return Column(
      children: [
        SizedBox(
          height: height,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final entry in entries)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        SizedBox(
                          height: _valueLabelHeight,
                          child: entry.value > 0
                              ? FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    l10n.countValue(entry.value),
                                    style: context.textStyles.labelSmall,
                                  ),
                                )
                              : null,
                        ),
                        const SizedBox(height: 4),
                        TweenAnimationBuilder<double>(
                          tween: Tween<double>(
                            begin: 0,
                            end: maxValue == 0 ? 0 : entry.value / maxValue,
                          ),
                          duration: AppMotion.slow,
                          curve: Curves.easeOutCubic,
                          builder: (context, ratio, _) {
                            final barHeight = entry.value == 0
                                ? 3.0
                                : 6 + (maxBarHeight - 6) * ratio;
                            return Container(
                              height: barHeight,
                              decoration: BoxDecoration(
                                color: entry.value == 0
                                    ? scheme.surfaceContainerHighest
                                    : scheme.primary,
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(6),
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: _axisLabelHeight,
          child: Row(
            children: [
              for (final entry in entries)
                Expanded(
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        entry.label,
                        style: context.textStyles.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
