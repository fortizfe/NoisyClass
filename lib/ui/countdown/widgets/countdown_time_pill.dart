import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/countdown/countdown.dart';
import 'package:noisyclass/domain/countdown/countdown_status.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';
import 'package:noisyclass/ui/core/theme/app_typography.dart';
import 'package:noisyclass/ui/core/widgets/pressable.dart';
import 'package:noisyclass/ui/countdown/widgets/show_countdown_control.dart';

/// The countdown's time (plan 012, HU-01, design.md §1, §3, §5): "mm:ss"
/// in tabular figures on a capsule of the phase [color] (a 2 px contour
/// and an 8 % fill), with a pause icon while paused. Finished, the text is
/// secondary and the capsule grey. In the red pulse after 00:00 (HU-03),
/// [pulse] scales the contour's and the fill's opacity; the text stays
/// solid (any dimming of the red would fall under 4.5:1).
///
/// A button the size of the whole row (48 at least): a tap, Enter or Space
/// opens the control. Screen readers hear the state and the time left in
/// words, never live: it is read when reached, not every second.
class CountdownTimePill extends StatelessWidget {
  const new({
    required this.seconds,
    required this.status,
    required this.color,
    required this.expanded,
    this.pulse,
    super.key,
  });

  /// Whole seconds left, as shown.
  final int seconds;
  final CountdownStatus status;

  /// The phase colour (grey once finished).
  final Color color;

  /// Expanded meter strip: the bigger figures.
  final bool expanded;

  /// Scales the capsule's opacity, 0–1 (the pulse); none: 1.
  final Animation<double>? pulse;

  /// The time in words without the part that is 0 ("6 minutes 30
  /// seconds", "10 minutes", "45 seconds"), and its first number: the one
  /// the verb agrees with ("queda 1 minuto…").
  static (String, int) timeWords(AppLocalizations l10n, int seconds) {
    final minutes = seconds ~/ 60;
    final rest = seconds % 60;
    final words = [
      if (minutes > 0) l10n.countdownMinutes(minutes),
      if (rest > 0 || minutes == 0) l10n.countdownSeconds(rest),
    ];
    return (words.join(' '), minutes > 0 ? minutes : rest);
  }

  /// What a screen reader says of the time.
  static String semanticsLabel(
    AppLocalizations l10n,
    CountdownStatus status,
    int seconds,
  ) {
    final (time, lead) = timeWords(l10n, seconds);
    return switch (status) {
      CountdownStatus.stopped => l10n.countdownStopped(time),
      CountdownStatus.running => l10n.countdownRunning(lead, time),
      CountdownStatus.paused => l10n.countdownPaused(lead, time),
      // The pulse reads as finished: "Time's up!" was announced (HU-03, P5).
      CountdownStatus.ending ||
      CountdownStatus.finished => l10n.countdownFinished,
    };
  }

  static const BorderRadius _radius = BorderRadius.all(
    Radius.circular(AppSpacing.minTarget / 2),
  );

  /// The capsule around [child], its contour and fill at [opacity].
  Widget _decorated(double opacity, Widget child) => DecoratedBox(
    decoration: BoxDecoration(
      color: color.withValues(
        alpha: color.a * AppColors.countdownPillFillOpacity * opacity,
      ),
      border: Border.all(
        color: color.withValues(alpha: color.a * opacity),
        width: AppSpacing.countdownPillBorder,
      ),
      borderRadius: _radius,
    ),
    child: child,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    final textColor = status == CountdownStatus.finished
        ? colors.labelSecondary
        : color;
    final style =
        (expanded
                ? AppTypography.counterExpanded
                : AppTypography.counterCompact)
            .copyWith(color: textColor);

    final capsule = MediaQuery.withClampedTextScaling(
      maxScaleFactor: AppTypography.numberMaxTextScale,
      child: Builder(
        builder: (context) {
          final lineHeight = MediaQuery.textScalerOf(context)
              .scale(style.fontSize! * style.height!);
          final content = ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppSpacing.countdownPillMinHeight,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xxs,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (status == CountdownStatus.paused) ...[
                    Icon(
                      Icons.pause_rounded,
                      size: lineHeight,
                      color: textColor,
                    ),
                    const SizedBox(width: AppSpacing.xxs),
                  ],
                  Text(Countdown.clockText(seconds), style: style),
                ],
              ),
            ),
          );
          final pulse = this.pulse;
          if (pulse == null) return _decorated(1, content);
          return AnimatedBuilder(
            animation: pulse,
            builder: (context, child) => _decorated(pulse.value, child!),
            child: content,
          );
        },
      ),
    );

    return Pressable(
      borderRadius: _radius,
      onPressed: () => unawaited(showCountdownControl(context)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minWidth: AppSpacing.minTarget,
          minHeight: AppSpacing.minTarget,
        ),
        child: Semantics(
          label: semanticsLabel(l10n, status, seconds),
          onTapHint: l10n.countdownOpenHint,
          child: ExcludeSemantics(
            child: Center(widthFactor: 1, heightFactor: 1, child: capsule),
          ),
        ),
      ),
    );
  }
}
