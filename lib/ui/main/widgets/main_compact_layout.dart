import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/models/listening_status.dart';
import 'package:noisyclass/ui/core/theme/app_radii.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';
import 'package:noisyclass/ui/core/theme/app_typography.dart';
import 'package:noisyclass/ui/core/widgets/glass_surface.dart';
import 'package:noisyclass/ui/countdown/widgets/countdown_ribbon.dart';
import 'package:noisyclass/ui/main/widgets/main_controls.dart';
import 'package:noisyclass/ui/main/widgets/main_counters.dart';
import 'package:noisyclass/ui/main/widgets/meter_caption.dart';
import 'package:noisyclass/ui/main/widgets/meter_status_line.dart';
import 'package:noisyclass/ui/main/widgets/meter_track.dart';
import 'package:noisyclass/ui/main/widgets/meter_value_text.dart';
import 'package:noisyclass/ui/main/widgets/mic_lost_banner.dart';
import 'package:noisyclass/ui/main/widgets/noise_meter.dart';
import 'package:noisyclass/ui/main/widgets/play_area_scroll_view.dart';

/// Phone: meter strip on top, the play area with the balls in the middle
/// (edge to edge, never under the strip or the bar), the counters (alerts
/// and stars) and the control bar at the bottom. Everything fits without
/// scrolling; only with large text in a short window do the strip and the
/// balls scroll (the controls stay).
class MainCompactLayout extends StatelessWidget {
  const new({
    required this.status,
    required this.level,
    required this.onToggleMicrophone,
    required this.attempt,
    required this.onRetry,
    required this.playArea,
    required this.threshold,
    required this.alertEnabled,
    required this.onThresholdChanged,
    super.key,
  });

  final ListeningStatus status;
  final ValueListenable<double> level;
  final VoidCallback onToggleMicrophone;
  final int attempt;

  /// Null while a retry is running.
  final VoidCallback? onRetry;

  /// The bouncing balls (and the alert over them).
  final Widget playArea;

  /// The threshold marker on the meter (HU-03).
  final int threshold;
  final bool alertEnabled;
  final ValueChanged<int> onThresholdChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // With large text in a short window the strip and the balls
        // scroll; the controls stay in the thumb zone.
        Expanded(
          child: PlayAreaScrollView(
            header: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenCompact,
                AppSpacing.screenCompact,
                AppSpacing.screenCompact,
                0,
              ),
              child: GlassSurface(
                borderRadius: AppRadii.panel,
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    NoiseMeter(
                      status: status,
                      level: level,
                      threshold: threshold,
                      alertEnabled: alertEnabled,
                      builder: (context, value) => Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: value == null
                                ? MeterStatusLine(status: status)
                                : MeterCaption(
                                    over: NoiseMeter.isOver(
                                      value,
                                      threshold: threshold,
                                      alertEnabled: alertEnabled,
                                    ),
                                  ),
                          ),
                          MeterValueText(
                            value: value,
                            style: AppTypography.meterValueCompact,
                          ),
                        ],
                      ),
                    ),
                    MeterTrack(
                      status: status,
                      level: level,
                      thickness: AppSpacing.meterBarCompact,
                      threshold: threshold,
                      alertEnabled: alertEnabled,
                      onThresholdChanged: onThresholdChanged,
                    ),
                    // Plan 012: the countdown's row, when on.
                    const CountdownRibbon(expanded: false),
                  ],
                ),
              ),
            ),
            playArea: Stack(
              fit: StackFit.expand,
              children: [
                playArea,
                if (status == ListeningStatus.disconnected)
                  SingleChildScrollView(
                    padding: const EdgeInsets.all(AppSpacing.screenCompact),
                    child: MicLostBanner(attempt: attempt, onRetry: onRetry),
                  ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenCompact,
            AppSpacing.xs,
            AppSpacing.screenCompact,
            AppSpacing.screenCompact,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Plan 005: the alerts and the stars, above the bar.
              const MainCounters(),
              const SizedBox(height: AppSpacing.xs),
              MainControls(
                status: status,
                onToggleMicrophone: onToggleMicrophone,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
