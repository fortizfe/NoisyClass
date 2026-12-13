import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/countdown/countdown.dart';
import 'package:noisyclass/domain/countdown/countdown_phase.dart';
import 'package:noisyclass/domain/countdown/countdown_status.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';
import 'package:noisyclass/ui/core/theme/motion_tokens.dart';
import 'package:noisyclass/ui/core/widgets/reduced_motion.dart';
import 'package:noisyclass/ui/countdown/view_models/countdown_view_model.dart';
import 'package:noisyclass/ui/countdown/widgets/countdown_ribbon_painter.dart';
import 'package:noisyclass/ui/countdown/widgets/countdown_time_pill.dart';
import 'package:noisyclass/ui/main/widgets/threshold_slider.dart';
import 'package:provider/provider.dart';

/// The countdown's row under the noise bar (plan 012, HU-01, design.md
/// §1): [expanded], a clock, the ribbon and the time; compact, the ribbon
/// and the time. 48 high (the time's touch target), with the bar's margin
/// on each side. Off, nothing: no gap.
///
/// The ribbon repaints with the fraction left on every tick; only this row
/// rebuilds, once a second, for the phase colour and the time.
class CountdownRibbon extends StatelessWidget {
  const new({required this.expanded, super.key});

  /// The expanded meter strip (bigger segments, the clock).
  final bool expanded;

  /// The colour of [phase]: green, amber, the app's red, grey.
  static Color colorOf(AppColors colors, CountdownPhase phase) =>
      switch (phase) {
        CountdownPhase.plenty => colors.countdownGreen,
        CountdownPhase.half => colors.countdownAmber,
        CountdownPhase.last => colors.over,
        CountdownPhase.spent => colors.countdownSpent,
      };

  @override
  Widget build(BuildContext context) {
    final enabled = context.select<CountdownViewModel, bool>((c) => c.enabled);
    final child = enabled
        ? _row(context)
        : const SizedBox(width: double.infinity);
    // Appears and goes with a resize; at once with reduced motion (no
    // AnimatedSize at all: one of zero length re-lays itself out).
    if (isReducedMotion(context)) return child;
    return AnimatedSize(
      duration: MotionTokens.fade,
      curve: MotionTokens.fadeCurve,
      alignment: Alignment.topCenter,
      child: child,
    );
  }

  Widget _row(BuildContext context) {
    final model = context.read<CountdownViewModel>();
    final status = context.select<CountdownViewModel, CountdownStatus>(
      (c) => c.status,
    );
    // The phase needs the duration applied (HU-02), even if neither the
    // status nor the whole seconds change with it.
    final duration = context.select<CountdownViewModel, int>(
      (c) => c.durationSeconds,
    );
    final colors = context.appColors;
    final steps = isReducedMotion(context)
        ? CountdownRibbonPainter.reducedMotionSteps
        : null;

    return ValueListenableBuilder<int>(
      valueListenable: model.remainingSeconds,
      builder: (context, seconds, _) {
        final color = colorOf(
          colors,
          Countdown.phaseOf(seconds, duration, status),
        );
        final gap = expanded ? AppSpacing.sm : AppSpacing.xs;
        final segmentHeight = expanded
            ? AppSpacing.countdownSegmentExpanded
            : AppSpacing.countdownSegmentCompact;
        return Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: ThresholdSlider.inset,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSpacing.minTarget),
            child: Row(
              children: [
                if (expanded) ...[
                  ExcludeSemantics(
                    child: Icon(
                      Icons.timer_outlined,
                      size: AppSpacing.controlIcon,
                      color: color,
                    ),
                  ),
                  SizedBox(width: gap),
                ],
                Expanded(
                  child: ExcludeSemantics(
                    child: RepaintBoundary(
                      child: SizedBox(
                        height: segmentHeight,
                        child: CustomPaint(
                          painter: CountdownRibbonPainter(
                            remainingFraction: model.remainingFraction,
                            color: color,
                            spent: colors.countdownSpent,
                            segmentHeight: segmentHeight,
                            gap: expanded
                                ? AppSpacing.countdownSegmentGapExpanded
                                : AppSpacing.countdownSegmentGapCompact,
                            steps: steps,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: gap),
                CountdownTimePill(
                  seconds: seconds,
                  status: status,
                  color: color,
                  expanded: expanded,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
