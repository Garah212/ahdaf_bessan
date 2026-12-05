import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/utils/context_extensions.dart';

class DonutSegment {
  const DonutSegment({required this.value, required this.color});

  final int value;
  final Color color;
}

/// Donut chart with a widget in the middle. With no data (all values zero) it
/// shows an empty grey ring instead of invented slices.
class DonutChart extends StatelessWidget {
  const DonutChart({
    super.key,
    required this.segments,
    required this.center,
    this.size = 150,
    this.strokeWidth = 20,
  });

  final List<DonutSegment> segments;
  final Widget center;
  final double size;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size.square(size),
            painter: _DonutPainter(
              segments: segments,
              trackColor: context.colors.surfaceContainerHighest,
              strokeWidth: strokeWidth,
            ),
          ),
          Padding(
            padding: EdgeInsets.all(strokeWidth + 6),
            child: FittedBox(fit: BoxFit.scaleDown, child: center),
          ),
        ],
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  _DonutPainter({
    required this.segments,
    required this.trackColor,
    required this.strokeWidth,
  });

  final List<DonutSegment> segments;
  final Color trackColor;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset(strokeWidth / 2, strokeWidth / 2) &
        Size(size.width - strokeWidth, size.height - strokeWidth);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final visible = segments.where((s) => s.value > 0).toList();
    final total = visible.fold<int>(0, (sum, s) => sum + s.value);

    if (total == 0) {
      canvas.drawArc(rect, 0, 2 * math.pi, false, paint..color = trackColor);
      return;
    }

    // A tiny gap between slices, only when there is more than one.
    final gap = visible.length > 1 ? 0.05 : 0.0;
    var start = -math.pi / 2;
    for (final segment in visible) {
      final sweep = 2 * math.pi * segment.value / total;
      canvas.drawArc(
        rect,
        start + gap / 2,
        math.max(sweep - gap, 0.001),
        false,
        paint..color = segment.color,
      );
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(_DonutPainter old) =>
      old.segments != segments ||
      old.trackColor != trackColor ||
      old.strokeWidth != strokeWidth;
}
