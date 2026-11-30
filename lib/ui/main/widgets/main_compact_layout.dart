import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/models/listening_status.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';
import 'package:noisyclass/ui/core/theme/app_radii.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';
import 'package:noisyclass/ui/core/theme/app_typography.dart';
import 'package:noisyclass/ui/core/widgets/glass_surface.dart';
import 'package:noisyclass/ui/main/widgets/main_controls.dart';
import 'package:noisyclass/ui/main/widgets/meter_bar.dart';
import 'package:noisyclass/ui/main/widgets/meter_status_line.dart';
import 'package:noisyclass/ui/main/widgets/meter_value_text.dart';
import 'package:noisyclass/ui/main/widgets/mic_lost_banner.dart';
import 'package:noisyclass/ui/main/widgets/noise_meter.dart';

/// Phone: meter strip on top, play area in the middle (HU-02), control bar
/// at the bottom. Everything fits without scrolling.
class MainCompactLayout extends StatelessWidget {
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

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.screenCompact),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GlassSurface(
            borderRadius: AppRadii.panel,
            padding: const EdgeInsets.all(AppSpacing.md),
            child: NoiseMeter(
              status: status,
              level: level,
              builder: (context, value) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: value == null
                            ? MeterStatusLine(status: status)
                            : Text(
                                l10n.meterLabel,
                                style: textTheme.bodyMedium!.copyWith(
                                  color: colors.labelSecondary,
                                ),
                              ),
                      ),
                      MeterValueText(
                        value: value,
                        style: AppTypography.meterValueCompact,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  MeterBar(value: value, thickness: AppSpacing.meterBarCompact),
                ],
              ),
            ),
          ),
          Expanded(
            child: status == ListeningStatus.disconnected
                ? SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.md,
                    ),
                    child: MicLostBanner(attempt: attempt, onRetry: onRetry),
                  )
                : const SizedBox.shrink(),
          ),
          Center(
            child: MainControls(
              status: status,
              onToggleMicrophone: onToggleMicrophone,
            ),
          ),
        ],
      ),
    );
  }
}
