import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';
import 'package:noisyclass/ui/core/theme/motion_tokens.dart';
import 'package:noisyclass/ui/core/widgets/reduced_motion.dart';
import 'package:noisyclass/ui/stars/widgets/star_ring_painter.dart';

/// The star inside its progress ring (plan 005, HU-01). When [serial]
/// grows (a new star) it pops and glows once; with reduced motion it stays
/// still and the ring moves in steps. Decorative: the counter's reading
/// speaks for it.
class StarBadge extends StatefulWidget {
  const new({required this.progress, required this.serial, super.key});

  /// The way to the next star, 0–1.
  final ValueListenable<double> progress;

  /// Grows with each new star.
  final int serial;

  @override
  State<StarBadge> createState() => _StarBadgeState();
}

class _StarBadgeState extends State<StarBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pop = AnimationController(
    vsync: this,
    duration: MotionTokens.starPop,
  );

  late final Animation<double> _scale = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween<double>(
        begin: 1,
        end: MotionTokens.starPopScale,
      ).chain(CurveTween(curve: MotionTokens.starPopUpCurve)),
      weight: 30,
    ),
    TweenSequenceItem(
      tween: Tween<double>(
        begin: MotionTokens.starPopScale,
        end: 1,
      ).chain(CurveTween(curve: MotionTokens.starPopDownCurve)),
      weight: 70,
    ),
  ]).animate(_pop);

  @override
  void didUpdateWidget(StarBadge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.serial > oldWidget.serial && !isReducedMotion(context)) {
      _pop.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _pop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final badge = SizedBox.square(
      dimension: AppSpacing.starBadge,
      child: CustomPaint(
        painter: StarRingPainter(
          progress: widget.progress,
          track: colors.meterTrackHighContrast,
          color: colors.star,
          strokeWidth: AppSpacing.starRing,
          steps: isReducedMotion(context)
              ? StarRingPainter.reducedMotionSteps
              : null,
        ),
        child: Icon(
          Icons.star_rounded,
          size: AppSpacing.starIcon,
          color: colors.star,
        ),
      ),
    );
    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: _pop,
        child: badge,
        builder: (context, badge) {
          if (!_pop.isAnimating) return badge!;
          final glow = MotionTokens.starGlowOpacity * (1 - _pop.value);
          return Transform.scale(
            scale: _scale.value,
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: colors.star.withValues(alpha: glow),
                    blurRadius: MotionTokens.starGlowBlur,
                  ),
                ],
              ),
              child: badge,
            ),
          );
        },
      ),
    );
  }
}
