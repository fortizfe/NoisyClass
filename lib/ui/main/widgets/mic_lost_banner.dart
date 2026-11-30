import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';
import 'package:noisyclass/ui/core/theme/app_radii.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';
import 'package:noisyclass/ui/core/widgets/announce_on_change.dart';
import 'package:noisyclass/ui/core/widgets/capsule_button.dart';
import 'package:noisyclass/ui/core/widgets/glass_surface.dart';

/// The microphone went away mid-session: announced to screen readers (again
/// after every failed retry), with "Try again".
class MicLostBanner extends StatelessWidget {
  const new({required this.attempt, required this.onRetry, super.key});

  /// Failed attempts so far: a new failure announces the notice again.
  final int attempt;

  /// Null while a retry is running.
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    return GlassSurface(
      borderRadius: AppRadii.card,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Icon(
            Icons.mic_off_rounded,
            size: AppSpacing.xxl,
            color: context.appColors.over,
          ),
          const SizedBox(height: AppSpacing.sm),
          AnnounceOnChange(
            message: '${l10n.micLostTitle}\n${l10n.micLostBody}',
            trigger: attempt,
            child: MergeSemantics(
              child: Semantics(
                liveRegion: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(l10n.micLostTitle, style: textTheme.titleLarge),
                    const SizedBox(height: AppSpacing.xs),
                    Text(l10n.micLostBody, style: textTheme.bodyLarge),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          CapsuleButton(label: l10n.retryButton, onPressed: onRetry),
        ],
      ),
    );
  }
}
