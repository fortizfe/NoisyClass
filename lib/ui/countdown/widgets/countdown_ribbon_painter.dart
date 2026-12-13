import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/countdown/countdown.dart';

/// The countdown's ribbon (plan 012, HU-01): [Countdown.segments] equal
/// capsules of [segmentHeight], [gap] apart. Each is drawn whole in [spent]
/// and, over it, the part still left in [color]: time passes from the left,
/// so the segment in course empties from left to right.
///
/// Repaints with [remainingFraction] by itself, without rebuilding, like
/// `StarRingPainter`. With [steps] (reduced motion) the segment in course
/// moves by whole steps, rounded up, not on every tick.
///
/// The red pulse after 00:00 (HU-03): [fillAll] draws the 10 segments whole
/// in [color], with no [spent] under them, and [pulse] scales that colour's
/// opacity, repainting with it too.
class CountdownRibbonPainter extends CustomPainter {
  new({
    required this.remainingFraction,
    required this.color,
    required this.spent,
    required this.segmentHeight,
    required this.gap,
    this.steps,
    this.fillAll = false,
    this.pulse,
  }) : super(
         repaint: pulse == null
             ? remainingFraction
             : Listenable.merge([remainingFraction, pulse]),
       );

  /// Reduced motion: each segment empties in 4 steps (every 15 s at
  /// 10:00).
  static const int reducedMotionSteps = 4;

  final ValueListenable<double> remainingFraction;
  final Color color;
  final Color spent;
  final double segmentHeight;
  final double gap;
  final int? steps;

  /// Every segment whole in [color], none in [spent] (the pulse).
  final bool fillAll;

  /// Scales [color]'s opacity, 0–1 (the pulse); none: 1.
  final Animation<double>? pulse;

  /// The share of the ribbon in [color], 0–1.
  double get shownFraction {
    final value = remainingFraction.value.clamp(0, 1).toDouble();
    final steps = this.steps;
    if (steps == null) return value;
    final total = steps * Countdown.segments;
    // Absorbs rounding: 0.65 × 40 is 26.000000000000004.
    return ((value * total) - 1e-9).ceil().clamp(0, total) / total;
  }

  @override
  void paint(Canvas canvas, Size size) {
    const segments = Countdown.segments;
    final width = (size.width - gap * (segments - 1)) / segments;
    if (width <= 0) return;
    final top = (size.height - segmentHeight) / 2;
    final radius = Radius.circular(segmentHeight / 2);
    final fraction = shownFraction;
    final opacity = pulse?.value ?? 1;
    final shown = opacity == 1
        ? color
        : color.withValues(alpha: color.a * opacity);
    final paint = Paint();
    for (var i = 0; i < segments; i++) {
      final rect = Rect.fromLTWH(i * (width + gap), top, width, segmentHeight);
      final capsule = RRect.fromRectAndRadius(rect, radius);
      if (fillAll) {
        canvas.drawRRect(capsule, paint..color = shown);
        continue;
      }
      canvas.drawRRect(capsule, paint..color = spent);
      final fill = Countdown.segmentFill(i, fraction);
      if (fill <= 0) continue;
      canvas
        ..save()
        ..clipRect(
          Rect.fromLTRB(
            rect.right - fill * width,
            rect.top,
            rect.right,
            rect.bottom,
          ),
        )
        ..drawRRect(capsule, paint..color = shown)
        ..restore();
    }
  }

  @override
  bool shouldRepaint(CountdownRibbonPainter oldDelegate) =>
      oldDelegate.remainingFraction != remainingFraction ||
      oldDelegate.color != color ||
      oldDelegate.spent != spent ||
      oldDelegate.segmentHeight != segmentHeight ||
      oldDelegate.gap != gap ||
      oldDelegate.steps != steps ||
      oldDelegate.fillAll != fillAll ||
      oldDelegate.pulse != pulse;
}
