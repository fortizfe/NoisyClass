import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/models/listening_status.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/alert/view_models/alert_view_model.dart';
import 'package:noisyclass/ui/alert/widgets/alert_counter.dart';
import 'package:noisyclass/ui/classroom/view_models/classroom_mode_view_model.dart';
import 'package:noisyclass/ui/classroom/widgets/fullscreen_button.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';
import 'package:noisyclass/ui/core/theme/app_typography.dart';
import 'package:noisyclass/ui/core/widgets/labeled_control_button.dart';
import 'package:noisyclass/ui/core/widgets/session_counter.dart';
import 'package:noisyclass/ui/core/widgets/text_width.dart';
import 'package:noisyclass/ui/countdown/widgets/countdown_ribbon.dart';
import 'package:noisyclass/ui/main/widgets/meter_caption.dart';
import 'package:noisyclass/ui/main/widgets/meter_status_line.dart';
import 'package:noisyclass/ui/main/widgets/meter_track.dart';
import 'package:noisyclass/ui/main/widgets/meter_value_text.dart';
import 'package:noisyclass/ui/main/widgets/mic_toggle_button.dart';
import 'package:noisyclass/ui/main/widgets/noise_meter.dart';
import 'package:noisyclass/ui/main/widgets/strip_divider.dart';
import 'package:noisyclass/ui/main/widgets/strip_fit.dart';
import 'package:noisyclass/ui/settings/widgets/settings_button.dart';
import 'package:noisyclass/ui/stars/view_models/stars_view_model.dart';
import 'package:noisyclass/ui/stars/widgets/star_counter.dart';
import 'package:provider/provider.dart';

/// The expanded meter strip in two floors (plan 007 HU-02, design.md
/// HU-02 §1–2): a row with the number, "out of 100" with the status under
/// it, the counters' pills, a divider and the buttons; below it, the meter
/// bar with the threshold pill across the whole strip.
///
/// Short of room (narrow window, large text) it cuts in order: the pills'
/// labels fade, then the buttons keep only their icon, then the row splits
/// in two ([StripFit]). The cut depends on the window, the language and
/// the text size, never on the state: widths are measured with the widest
/// text each part can show. Only the meter's number and caption and the
/// bar listen to the level. Under the bar, the countdown's row when it is
/// on (plan 012).
class MeterStrip extends StatelessWidget {
  const new({
    required this.status,
    required this.level,
    required this.onToggleMicrophone,
    required this.threshold,
    required this.alertEnabled,
    required this.onThresholdChanged,
    super.key,
  });

  final ListeningStatus status;
  final ValueListenable<double> level;
  final VoidCallback onToggleMicrophone;

  /// The threshold pill on the bar (HU-03, plan 007 HU-01).
  final int threshold;
  final bool alertEnabled;
  final ValueChanged<int> onThresholdChanged;

  @override
  Widget build(BuildContext context) {
    final (stars, starCount) = context.select<StarsViewModel, (bool, int)>(
      (s) => (s.enabled, s.stars),
    );
    final alerts = context.select<AlertViewModel, int>((a) => a.count);
    final canFullscreen = context.select<ClassroomModeViewModel, bool>(
      (c) => c.canFullscreen,
    );
    final numberStyle = AppTypography.meterValueExpanded(
      MediaQuery.sizeOf(context).height,
    );
    final leadWidth = _leadWidth(context, numberStyle);
    // The pills without labels: what they need before a label fades. Two
    // digits at least (tabular figures: any two are as wide), so a count
    // going from 9 to 10, or reset from 10, never changes the cut (PR #32
    // review); only a 100th alert would.
    final pillWidths = [
      SessionCounter.pillMinWidth(
        context,
        count: math.max(alerts, _twoDigits),
        leading: false,
      ),
      if (stars)
        SessionCounter.pillMinWidth(
          context,
          count: math.max(starCount, _twoDigits),
          leading: true,
        ),
    ];
    final counters =
        pillWidths.reduce((a, b) => a + b) +
        (pillWidths.length - 1) * AppSpacing.xs;
    final buttonCount = canFullscreen ? 3 : 2;
    final micWidth = _widestLabelled(context, [
      AppLocalizations.of(context).micTurnOff,
      AppLocalizations.of(context).micTurnOn,
    ]);

    return LayoutBuilder(
      builder: (context, constraints) {
        final fit = StripFit.choose(
          available: constraints.maxWidth,
          lead: leadWidth,
          counters: counters,
          labelledButtons: _labelledButtonsWidth(
            context,
            micWidth: micWidth,
            canFullscreen: canFullscreen,
          ),
          iconButtons:
              buttonCount * AppSpacing.minTarget +
              (buttonCount - 1) * AppSpacing.xs,
        );
        final labelled = fit == StripFit.labelled;
        final pills = [
          AlertCounter(pill: true, showLabel: labelled),
          if (stars) StarCounter(pill: true, showLabel: labelled),
        ];
        final buttons = [
          // As wide as its longer label: turning the microphone off or on
          // moves neither the divider nor the pills (PR #32 review).
          ConstrainedBox(
            constraints: BoxConstraints(minWidth: labelled ? micWidth : 0),
            child: MicToggleButton(
              status: status,
              onPressed: onToggleMicrophone,
              showLabel: labelled,
            ),
          ),
          if (canFullscreen) FullscreenButton(showLabel: labelled),
          SettingsButton(showLabel: labelled),
        ];
        final lead = _lead(numberStyle);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (fit == StripFit.twoRows) ...[
              lead,
              const SizedBox(height: AppSpacing.xs),
              // Never cut: what does not fit goes on to another line.
              Wrap(
                alignment: WrapAlignment.end,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  ...pills,
                  // The Wrap's spacing makes up the rest of the gap.
                  const StripDivider(gap: AppSpacing.sm - AppSpacing.xs),
                  ...buttons,
                ],
              ),
            ] else
              Row(
                children: [
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: leadWidth),
                    child: lead,
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(
                        start: AppSpacing.md,
                      ),
                      // Each pill gets its width without a label and an
                      // equal share of the room left: a label fades within
                      // it, and no pill ever squeezes the other's number.
                      child: LayoutBuilder(
                        builder: (context, room) {
                          final share =
                              math.max(0, room.maxWidth - counters) /
                              pills.length;
                          return Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                for (final (i, pill) in pills.indexed) ...[
                                  if (i > 0)
                                    const SizedBox(width: AppSpacing.xs),
                                  ConstrainedBox(
                                    constraints: BoxConstraints(
                                      maxWidth: pillWidths[i] + share,
                                    ),
                                    child: pill,
                                  ),
                                ],
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  const StripDivider(gap: AppSpacing.sm),
                  for (final (i, button) in buttons.indexed) ...[
                    if (i > 0) const SizedBox(width: AppSpacing.xs),
                    button,
                  ],
                ],
              ),
            MeterTrack(
              status: status,
              level: level,
              thickness: AppSpacing.meterBarExpanded,
              threshold: threshold,
              alertEnabled: alertEnabled,
              onThresholdChanged: onThresholdChanged,
            ),
            // Plan 012: the countdown's row, when on.
            const CountdownRibbon(expanded: true),
          ],
        );
      },
    );
  }

  /// The number and, beside it, "out of 100" with the status under it:
  /// the caption while listening, the reason without a level (like the
  /// compact strip). Only this listens to the level.
  Widget _lead(TextStyle numberStyle) => NoiseMeter(
    status: status,
    level: level,
    threshold: threshold,
    alertEnabled: alertEnabled,
    builder: (context, value) {
      final secondary = Theme.of(context).textTheme.bodyMedium!
          .copyWith(color: context.appColors.labelSecondary);
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          MeterValueText(value: value, style: numberStyle),
          const SizedBox(width: AppSpacing.sm),
          Flexible(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(AppLocalizations.of(context).meterOutOf, style: secondary),
                if (value == null)
                  MeterStatusLine(status: status)
                else
                  MeterCaption(
                    over: NoiseMeter.isOver(
                      value,
                      threshold: threshold,
                      alertEnabled: alertEnabled,
                    ),
                  ),
              ],
            ),
          ),
        ],
      );
    },
  );

  /// The number as wide as "100", its gap and the widest text that can
  /// show beside it, with its icon: the lead never changes width with the
  /// state.
  static double _leadWidth(BuildContext context, TextStyle numberStyle) {
    final l10n = AppLocalizations.of(context);
    final style = Theme.of(context).textTheme.bodyMedium;
    double width(String text) => textWidth(context, text, style);
    final number = textWidth(
      context,
      '100',
      numberStyle,
      textScaler: MediaQuery.textScalerOf(context)
          .clamp(maxScaleFactor: AppTypography.numberMaxTextScale),
    );
    final status = [
      width(l10n.meterOutOf),
      width(l10n.meterLabel),
      AppSpacing.xl + width(l10n.thresholdAbove),
      for (final reason in [
        ListeningStatus.micOff,
        ListeningStatus.paused,
        ListeningStatus.disconnected,
      ])
        AppSpacing.lg +
            AppSpacing.xxs +
            width(MeterStatusLine.textFor(l10n, reason)),
    ].reduce(math.max);
    return number + AppSpacing.sm + status;
  }

  /// The labelled buttons with their gaps, each with the longer of the two
  /// labels it can show: pressing one never moves the others.
  static double _labelledButtonsWidth(
    BuildContext context, {
    required double micWidth,
    required bool canFullscreen,
  }) {
    final l10n = AppLocalizations.of(context);
    return micWidth +
        (canFullscreen
            ? AppSpacing.xs +
                  _widestLabelled(context, [
                    l10n.classroomFullscreen,
                    l10n.classroomExitFullscreen,
                  ])
            : 0) +
        AppSpacing.xs +
        _widestLabelled(context, [l10n.settingsTitle]);
  }

  /// The widest of a labelled button showing each of [labels].
  static double _widestLabelled(BuildContext context, List<String> labels) =>
      labels
          .map((label) => LabeledControlButton.widthFor(context, label))
          .reduce(math.max);

  /// The fewest digits a pill is measured with.
  static const int _twoDigits = 99;
}
