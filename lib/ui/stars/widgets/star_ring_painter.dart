import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// The ring around the star (plan 005): a [track] circle and, from the top
/// clockwise, an arc of [color] for the [progress] towards the next star.
/// Repaints with [progress] by itself, without rebuilding. With [steps]
/// (reduced motion) the arc moves only by whole steps, not with every
/// sample.
class StarRingPainter extends CustomPainter {
  new({
    required this.progress,
    required this.track,
    required this.color,
    required this.strokeWidth,
    this.steps,
  }) : super(repaint: progress);

  /// Reduced motion: the arc moves 12 times per star (every 25 s at the
  /// 5-minute default).
  static const int reducedMotionSteps = 12;

  final ValueListenable<double> progress;
  final Color track;
  final Color color;
  final double strokeWidth;
  final int? steps;

  /// The share of the ring drawn, 0–1.
  double get shownFraction {
    final value = progress.value.clamp(0, 1).toDouble();
    final steps = this.steps;
    return steps == null ? value : (value * steps).floor() / steps;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(strokeWidth / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawOval(rect, paint..color = track);
    final sweep = 2 * math.pi * shownFraction;
    if (sweep > 0) {
      canvas.drawArc(rect, -math.pi / 2, sweep, false, paint..color = color);
    }
  }

  @override
  bool shouldRepaint(StarRingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.track != track ||
      oldDelegate.color != color ||
      oldDelegate.strokeWidth != strokeWidth ||
      oldDelegate.steps != steps;
}
