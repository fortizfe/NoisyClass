import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/models/listening_status.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';
import 'package:noisyclass/ui/core/theme/app_radii.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';
import 'package:noisyclass/ui/core/widgets/announce_on_change.dart';
import 'package:noisyclass/ui/core/widgets/capsule_button.dart';
import 'package:noisyclass/ui/core/widgets/glass_surface.dart';
import 'package:noisyclass/ui/start/widgets/permission_instructions.dart';

/// Why the app cannot listen (denied, no microphone, unsupported browser),
/// what to do about it, and "Try again". The message is a live region and
/// is announced when it appears and after every failed attempt.
class PermissionMessage extends StatelessWidget {
  const new({
    required this.status,
    required this.attempt,
    required this.onRetry,
    super.key,
  });

  /// [ListeningStatus.denied], [ListeningStatus.noMicrophone] or
  /// [ListeningStatus.unsupported].
  final ListeningStatus status;

  /// Failed attempts so far: a new failure announces the message again.
  final int attempt;

  /// Null while a retry is running.
  final VoidCallback? onRetry;

  static const String linuxAudioCommand =
      'sudo apt install pulseaudio-utils ffmpeg';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final onLinux = !kIsWeb && defaultTargetPlatform == TargetPlatform.linux;

    final (icon, title, body) = switch (status) {
      ListeningStatus.unsupported => (
        Icons.public_off_rounded,
        l10n.unsupportedTitle,
        l10n.unsupportedBody,
      ),
      ListeningStatus.noMicrophone => (
        Icons.mic_external_off_rounded,
        l10n.noMicrophoneTitle,
        l10n.noMicrophoneBody,
      ),
      _ => (
        Icons.mic_off_rounded,
        l10n.deniedTitle,
        permissionInstructions(
          l10n,
          platform: defaultTargetPlatform,
          isWeb: kIsWeb,
        ),
      ),
    };

    return GlassSurface(
      borderRadius: AppRadii.card,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: AppSpacing.xxl, color: colors.over),
          const SizedBox(height: AppSpacing.sm),
          AnnounceOnChange(
            message: '$title\n$body',
            trigger: (status, attempt),
            child: MergeSemantics(
              child: Semantics(
                liveRegion: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(title, style: textTheme.titleLarge),
                    const SizedBox(height: AppSpacing.xs),
                    Text(body, style: textTheme.bodyLarge),
                    if (status == ListeningStatus.noMicrophone && onLinux) ...[
                      const SizedBox(height: AppSpacing.sm),
                      Text(l10n.noMicrophoneLinux, style: textTheme.bodyLarge),
                    ],
                  ],
                ),
              ),
            ),
          ),
          if (status == ListeningStatus.noMicrophone && onLinux) ...[
            const SizedBox(height: AppSpacing.xs),
            SelectableText(
              linuxAudioCommand,
              style: textTheme.bodyMedium!.copyWith(
                fontFamily: 'monospace',
                fontFamilyFallback: const ['Menlo', 'Consolas'],
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          CapsuleButton(label: l10n.retryButton, onPressed: onRetry),
        ],
      ),
    );
  }
}
