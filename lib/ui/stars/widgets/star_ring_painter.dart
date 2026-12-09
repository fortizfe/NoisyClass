import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// The ring around the star (plan 005): a [track] circle and, from the top
/// clockwise, an arc of [color] for the [progress] towards the next star.
/// Repaints with [progress] by itself, without rebuilding.
class StarRingPainter extends CustomPainter {
  new({
    required this.progress,
    required this.track,
    required this.color,
    required this.strokeWidth,
  }) : super(repaint: progress);

  final ValueListenable<double> progress;
  final Color track;
  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(strokeWidth / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawOval(rect, paint..color = track);
    final sweep = 2 * math.pi * progress.value.clamp(0, 1);
    if (sweep > 0) {
      canvas.drawArc(rect, -math.pi / 2, sweep, false, paint..color = color);
    }
  }

  @override
  bool shouldRepaint(StarRingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.track != track ||
      oldDelegate.color != color ||
      oldDelegate.strokeWidth != strokeWidth;
}
