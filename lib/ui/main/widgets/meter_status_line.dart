import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/models/listening_status.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';

/// Why the meter shows no level: microphone off, paused or gone.
class MeterStatusLine extends StatelessWidget {
  const new({required this.status, super.key});

  final ListeningStatus status;

  static String textFor(AppLocalizations l10n, ListeningStatus status) =>
      switch (status) {
        ListeningStatus.paused => l10n.meterPaused,
        ListeningStatus.disconnected => l10n.meterDisconnected,
        _ => l10n.meterMicOff,
      };

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          status == ListeningStatus.paused
              ? Icons.pause_rounded
              : Icons.mic_off_rounded,
          size: AppSpacing.lg,
          color: colors.labelSecondary,
        ),
        const SizedBox(width: AppSpacing.xxs),
        Flexible(
          child: Text(
            textFor(AppLocalizations.of(context), status),
            style: Theme.of(context).textTheme.bodyMedium!
                .copyWith(color: colors.labelSecondary),
          ),
        ),
      ],
    );
  }
}
