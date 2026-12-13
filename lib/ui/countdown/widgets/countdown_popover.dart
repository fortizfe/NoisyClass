import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/app_radii.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';
import 'package:noisyclass/ui/core/theme/motion_tokens.dart';
import 'package:noisyclass/ui/core/widgets/glass_surface.dart';
import 'package:noisyclass/ui/core/widgets/reduced_motion.dart';
import 'package:noisyclass/ui/countdown/widgets/countdown_control.dart';

/// Expanded: the countdown's control on floating glass (plan 012, HU-01,
/// design.md §4), just below the meter strip, so it never covers the noise
/// bar, with its right edge on the time's. It fades in growing from its top
/// right corner; only fades with reduced motion.
class CountdownPopover extends StatelessWidget {
  const new({
    required this.animation,
    required this.time,
    required this.stripBottom,
    super.key,
  });

  /// The glass, for tests.
  static const Key surfaceKey = ValueKey('countdown-popover');

  final Animation<double> animation;

  /// The time's rectangle in global logical px, as last laid out.
  final Rect? Function() time;

  /// The bottom of the meter strip (global logical px); null without one.
  final double? Function() stripBottom;

  @override
  Widget build(BuildContext context) {
    // Rebuilt when the window changes size.
    final size = MediaQuery.sizeOf(context);
    final time = this.time() ?? Rect.fromLTWH(size.width, 0, 0, 0);
    final top = (stripBottom() ?? time.bottom) + AppSpacing.xs;
    final left = math.max(
      AppSpacing.screenExpanded,
      time.right - AppSpacing.countdownControlWidth,
    );
    final opacity = animation.drive(CurveTween(curve: MotionTokens.pressCurve));

    Widget popover = const GlassSurface(
      key: surfaceKey,
      borderRadius: AppRadii.panel,
      floating: true,
      padding: EdgeInsets.all(AppSpacing.md),
      child: CountdownControl(),
    );
    if (!isReducedMotion(context)) {
      popover = ScaleTransition(
        alignment: Alignment.topRight,
        scale: opacity.drive(
          Tween<double>(begin: MotionTokens.popoverScale, end: 1),
        ),
        child: popover,
      );
    }

    return Stack(
      children: [
        Positioned(
          top: top,
          left: left,
          width: AppSpacing.countdownControlWidth,
          child: FadeTransition(opacity: opacity, child: popover),
        ),
      ],
    );
  }
}
