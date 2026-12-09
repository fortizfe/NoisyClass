import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/models/listening_status.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/alert/widgets/alert_counter.dart';
import 'package:noisyclass/ui/classroom/widgets/fullscreen_button.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';
import 'package:noisyclass/ui/core/theme/app_radii.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';
import 'package:noisyclass/ui/core/theme/app_typography.dart';
import 'package:noisyclass/ui/core/widgets/glass_surface.dart';
import 'package:noisyclass/ui/main/widgets/meter_caption.dart';
import 'package:noisyclass/ui/main/widgets/meter_status_line.dart';
import 'package:noisyclass/ui/main/widgets/meter_track.dart';
import 'package:noisyclass/ui/main/widgets/meter_value_text.dart';
import 'package:noisyclass/ui/main/widgets/mic_lost_banner.dart';
import 'package:noisyclass/ui/main/widgets/mic_toggle_button.dart';
import 'package:noisyclass/ui/main/widgets/noise_meter.dart';
import 'package:noisyclass/ui/main/widgets/play_area_scroll_view.dart';
import 'package:noisyclass/ui/settings/widgets/settings_anchor.dart';
import 'package:noisyclass/ui/settings/widgets/settings_button.dart';
import 'package:noisyclass/ui/stars/view_models/stars_view_model.dart';
import 'package:noisyclass/ui/stars/widgets/star_counter.dart';
import 'package:provider/provider.dart';

/// Board, desktop or tablet: a full-width glass strip with a huge number,
/// a long bar and labelled controls, readable from the back of the room;
/// below it, edge to edge, the play area with the balls.
class MainExpandedLayout extends StatelessWidget {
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
    final stars = context.select<StarsViewModel, bool>((s) => s.enabled);
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final secondary = textTheme.bodyMedium!.copyWith(
      color: colors.labelSecondary,
    );
    final numberStyle = AppTypography.meterValueExpanded(
      MediaQuery.sizeOf(context).height,
    );

    return PlayAreaScrollView(
      // The settings side panel opens below the strip (HU-06).
      header: SettingsAnchor(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenExpanded,
            AppSpacing.screenExpanded,
            AppSpacing.screenExpanded,
            0,
          ),
          child: GlassSurface(
            borderRadius: AppRadii.panel,
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: LayoutBuilder(
              builder: (context, strip) => Row(
                children: [
                  NoiseMeter(
                    status: status,
                    level: level,
                    threshold: threshold,
                    alertEnabled: alertEnabled,
                    builder: (context, value) => Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        MeterValueText(value: value, style: numberStyle),
                        Text(l10n.meterOutOf, style: secondary),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xl),
                  // The meter's label (above) already says all this to
                  // screen readers; the marker is the control they reach.
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ExcludeSemantics(
                          child: ValueListenableBuilder<double>(
                            valueListenable: level,
                            builder: (context, level, _) => Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: MeterCaption(
                                over: NoiseMeter.isOver(
                                  NoiseMeter.valueOf(status, level),
                                  threshold: threshold,
                                  alertEnabled: alertEnabled,
                                ),
                              ),
                            ),
                          ),
                        ),
                        MeterTrack(
                          status: status,
                          level: level,
                          thickness: AppSpacing.meterBarExpanded,
                          threshold: threshold,
                          alertEnabled: alertEnabled,
                          onThresholdChanged: onThresholdChanged,
                        ),
                        if (status != ListeningStatus.listening)
                          ExcludeSemantics(
                            child: MeterStatusLine(status: status),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xl),
                  // With large text the label wraps instead of pushing the
                  // meter out of the strip.
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth:
                          strip.maxWidth * AppSpacing.stripControlsMaxShare,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        // HU-05: "Alerts this session 2" and Reset; plan
                        // 005: "★ Stars 2" and Reset below it, unless the
                        // stars are off (HU-02). Above the controls.
                        const AlertCounter(showLabel: true),
                        if (stars) const StarCounter(showLabel: true),
                        const SizedBox(height: AppSpacing.xs),
                        Wrap(
                          alignment: WrapAlignment.end,
                          spacing: AppSpacing.xs,
                          runSpacing: AppSpacing.xs,
                          children: [
                            MicToggleButton(
                              status: status,
                              onPressed: onToggleMicrophone,
                              showLabel: true,
                            ),
                            // HU-10
                            const FullscreenButton(showLabel: true),
                            const SettingsButton(showLabel: true),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      playArea: Stack(
        fit: StackFit.expand,
        children: [
          playArea,
          if (status == ListeningStatus.disconnected)
            SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.screenExpanded),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppSpacing.startMaxWidth,
                  ),
                  child: MicLostBanner(attempt: attempt, onRetry: onRetry),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
