import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';
import 'package:noisyclass/ui/core/theme/app_radii.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';
import 'package:noisyclass/ui/core/widgets/announce_on_change.dart';
import 'package:noisyclass/ui/core/widgets/control_button.dart';
import 'package:noisyclass/ui/core/widgets/glass_surface.dart';

/// The saved microphone is not connected and the system default is in use
/// (HU-06): a small notice over the play area, announced once, that the
/// user can dismiss.
class MissingMicrophoneNotice extends StatelessWidget {
  const new({required this.onDismiss, super.key});

  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final message = l10n.settingsMicrophoneMissing;
    return GlassSurface(
      borderRadius: AppRadii.card,
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.md,
        AppSpacing.xxs,
        AppSpacing.xxs,
        AppSpacing.xxs,
      ),
      child: Row(
        children: [
          Icon(
            Icons.mic_external_off_rounded,
            size: AppSpacing.controlIcon,
            color: context.appColors.labelSecondary,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: AnnounceOnChange(
              message: message,
              trigger: message,
              child: Semantics(
                liveRegion: true,
                child: Text(
                  message,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ),
          ),
          ControlButton(
            icon: Icons.close_rounded,
            label: l10n.settingsMicrophoneMissingDismiss,
            onPressed: onDismiss,
          ),
        ],
      ),
    );
  }
}
