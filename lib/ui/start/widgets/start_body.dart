import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/models/listening_status.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';
import 'package:noisyclass/ui/core/widgets/capsule_button.dart';
import 'package:noisyclass/ui/core/widgets/text_action_button.dart';
import 'package:noisyclass/ui/manual/widgets/show_manual.dart';
import 'package:noisyclass/ui/start/widgets/brand_mark.dart';
import 'package:noisyclass/ui/start/widgets/permission_message.dart';

/// Mark, name, what the app does, "Start listening" (or why it cannot
/// listen), the link to the teacher guide and the privacy note. Shared
/// by both start layouts.
class StartBody extends StatelessWidget {
  const new({
    required this.status,
    required this.attempt,
    required this.onStart,
    required this.brandWidth,
    super.key,
  });

  final ListeningStatus status;

  /// Failed attempts so far (announces the message again).
  final int attempt;

  /// Null while starting: the button is disabled meanwhile.
  final VoidCallback? onStart;
  final double brandWidth;

  bool get _failed =>
      status == ListeningStatus.denied ||
      status == ListeningStatus.noMicrophone ||
      status == ListeningStatus.unsupported;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(child: BrandMark(width: brandWidth)),
        const SizedBox(height: AppSpacing.xl),
        Semantics(
          header: true,
          child: Text(
            l10n.appTitle,
            textAlign: TextAlign.center,
            style: textTheme.headlineLarge,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        if (_failed)
          PermissionMessage(status: status, attempt: attempt, onRetry: onStart)
        else ...[
          Text(
            l10n.startTagline,
            textAlign: TextAlign.center,
            style: textTheme.bodyLarge,
          ),
          const SizedBox(height: AppSpacing.xxl),
          CapsuleButton(label: l10n.startButton, onPressed: onStart),
        ],
        // Plan 020: under the main action, and under the permission
        // message too, where the guide helps the most.
        const SizedBox(height: AppSpacing.md),
        TextActionButton(
          label: l10n.manualOpen,
          color: colors.accent,
          onPressed: () => unawaited(showManual(context)),
        ),
        const SizedBox(height: AppSpacing.xl),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.lock_rounded,
              size: AppSpacing.md,
              color: colors.labelSecondary,
            ),
            const SizedBox(width: AppSpacing.xxs),
            Flexible(
              child: Text(
                l10n.startPrivacy,
                style: textTheme.bodySmall!.copyWith(
                  color: colors.labelSecondary,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
