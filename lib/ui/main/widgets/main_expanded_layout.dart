import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/models/listening_status.dart';
import 'package:noisyclass/ui/core/theme/app_radii.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';
import 'package:noisyclass/ui/core/widgets/glass_surface.dart';
import 'package:noisyclass/ui/main/widgets/meter_strip.dart';
import 'package:noisyclass/ui/main/widgets/mic_lost_banner.dart';
import 'package:noisyclass/ui/main/widgets/play_area_scroll_view.dart';
import 'package:noisyclass/ui/settings/widgets/settings_anchor.dart';

/// Board, desktop or tablet: a full-width glass strip in two floors
/// ([MeterStrip], plan 007 HU-02) — a row with the big number, the
/// counters and the controls, and the bar across the strip below it —
/// readable from the back of the room; below it, edge to edge, the play
/// area with the balls.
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
            padding: const EdgeInsetsDirectional.fromSTEB(
              AppSpacing.md,
              AppSpacing.xs,
              AppSpacing.md,
              AppSpacing.xxs,
            ),
            child: MeterStrip(
              status: status,
              level: level,
              onToggleMicrophone: onToggleMicrophone,
              threshold: threshold,
              alertEnabled: alertEnabled,
              onThresholdChanged: onThresholdChanged,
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
