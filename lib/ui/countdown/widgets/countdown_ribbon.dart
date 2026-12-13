import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/countdown/countdown.dart';
import 'package:noisyclass/domain/countdown/countdown_phase.dart';
import 'package:noisyclass/domain/countdown/countdown_status.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';
import 'package:noisyclass/ui/core/theme/motion_tokens.dart';
import 'package:noisyclass/ui/core/widgets/announce_on_change.dart';
import 'package:noisyclass/ui/core/widgets/reduced_motion.dart';
import 'package:noisyclass/ui/countdown/view_models/countdown_view_model.dart';
import 'package:noisyclass/ui/countdown/widgets/countdown_pulse.dart';
import 'package:noisyclass/ui/countdown/widgets/countdown_ribbon_painter.dart';
import 'package:noisyclass/ui/countdown/widgets/countdown_time_pill.dart';
import 'package:noisyclass/ui/countdown/widgets/times_up_live_region.dart';
import 'package:noisyclass/ui/main/widgets/threshold_slider.dart';
import 'package:provider/provider.dart';

/// The countdown's row under the noise bar (plan 012, HU-01, design.md
/// §1): [expanded], a clock, the ribbon and the time; compact, the ribbon
/// and the time. 48 high (the time's touch target), with the bar's margin
/// on each side. Off, nothing: no gap.
///
/// The ribbon repaints with the fraction left on every tick; only this row
/// rebuilds, once a second, for the phase colour and the time.
///
/// At 00:00 (HU-03, design.md §13–15) the 10 segments go red and, for
/// `Countdown.endingSeconds`, the segments, the clock and the time's
/// capsule pulse together ([CountdownPulse]; solid red with reduced
/// motion); then the ribbon is spent. "Time's up!" is announced once per
/// end, like a new star: by [AnnounceOnChange] on iOS and the desktops, by
/// [TimesUpLiveRegion] on Android and the web; a ribbon mounted again
/// already over (the 840 breakpoint) says nothing on any of them.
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
    final timesUp = context.select<CountdownViewModel, int>((c) => c.timesUp);
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    final steps = isReducedMotion(context)
        ? CountdownRibbonPainter.reducedMotionSteps
        : null;
    final ending = status == CountdownStatus.ending;

    final row = CountdownPulse(
      active: ending,
      builder: (context, pulse) => ValueListenableBuilder<int>(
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
              constraints: const BoxConstraints(
                minHeight: AppSpacing.minTarget,
              ),
              child: Row(
                children: [
                  if (expanded) ...[
                    ExcludeSemantics(
                      child: FadeTransition(
                        opacity: pulse,
                        child: Icon(
                          Icons.timer_outlined,
                          size: AppSpacing.controlIcon,
                          color: color,
                        ),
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
                              fillAll: ending,
                              pulse: pulse,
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
                    pulse: pulse,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );

    return AnnounceOnChange(
      message: l10n.countdownTimesUp,
      trigger: timesUp,
      announceOnAppear: false,
      // Android and the web: "Time's up!" from an end seen by this ribbon
      // until a new time; empty in one mounted already over.
      child: TimesUpLiveRegion(
        message: l10n.countdownTimesUp,
        timesUp: timesUp,
        over: status.isOver,
        child: row,
      ),
    );
  }
}
