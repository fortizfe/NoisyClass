import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/models/listening_status.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';
import 'package:noisyclass/ui/core/theme/app_radii.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';
import 'package:noisyclass/ui/core/theme/app_typography.dart';
import 'package:noisyclass/ui/core/widgets/fill_viewport_scroll.dart';
import 'package:noisyclass/ui/core/widgets/glass_surface.dart';
import 'package:noisyclass/ui/main/widgets/meter_bar.dart';
import 'package:noisyclass/ui/main/widgets/meter_status_line.dart';
import 'package:noisyclass/ui/main/widgets/meter_value_text.dart';
import 'package:noisyclass/ui/main/widgets/mic_lost_banner.dart';
import 'package:noisyclass/ui/main/widgets/mic_toggle_button.dart';
import 'package:noisyclass/ui/main/widgets/noise_meter.dart';

/// Board, desktop or tablet: a full-width glass strip with a huge number,
/// a long bar and labelled controls, readable from the back of the room.
class MainExpandedLayout extends StatelessWidget {
  const new({
    required this.status,
    required this.level,
    required this.onToggleMicrophone,
    required this.attempt,
    required this.onRetry,
    super.key,
  });

  final ListeningStatus status;
  final ValueListenable<double> level;
  final VoidCallback onToggleMicrophone;
  final int attempt;

  /// Null while a retry is running.
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final secondary = textTheme.bodyMedium!.copyWith(
      color: colors.labelSecondary,
    );
    final numberStyle = AppTypography.meterValueExpanded(
      MediaQuery.sizeOf(context).height,
    );

    return FillViewportScroll(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.screenExpanded),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GlassSurface(
              borderRadius: AppRadii.panel,
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Row(
                children: [
                  Expanded(
                    child: NoiseMeter(
                      status: status,
                      level: level,
                      builder: (context, value) => Row(
                        children: [
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              MeterValueText(value: value, style: numberStyle),
                              Text(l10n.meterOutOf, style: secondary),
                            ],
                          ),
                          const SizedBox(width: AppSpacing.xl),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(l10n.meterLabel, style: secondary),
                                const SizedBox(height: AppSpacing.sm),
                                MeterBar(
                                  value: value,
                                  thickness: AppSpacing.meterBarExpanded,
                                ),
                                if (value == null) ...[
                                  const SizedBox(height: AppSpacing.sm),
                                  MeterStatusLine(status: status),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xl),
                  MicToggleButton(
                    status: status,
                    onPressed: onToggleMicrophone,
                    showLabel: true,
                  ),
                ],
              ),
            ),
            if (status == ListeningStatus.disconnected) ...[
              const SizedBox(height: AppSpacing.xl),
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppSpacing.startMaxWidth,
                  ),
                  child: MicLostBanner(attempt: attempt, onRetry: onRetry),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
