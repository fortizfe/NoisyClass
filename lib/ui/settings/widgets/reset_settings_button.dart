import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoDialogAction;
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';
import 'package:noisyclass/ui/core/theme/app_radii.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';
import 'package:noisyclass/ui/core/widgets/pressable.dart';

/// "Reset settings", in the destructive colour, confirmed in the platform's
/// dialog (Cupertino on iOS and macOS). Focus returns to it on close.
class ResetSettingsButton extends StatelessWidget {
  const new({required this.onReset, super.key});

  final Future<void> Function() onReset;

  Future<void> _confirm(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final apple = switch (Theme.of(context).platform) {
      TargetPlatform.iOS || TargetPlatform.macOS => true,
      _ => false,
    };
    final over = context.appColors.over;

    Widget action(String label, {required bool reset}) {
      void onPressed() => Navigator.of(context).pop(reset);
      return apple
          ? CupertinoDialogAction(
              isDestructiveAction: reset,
              onPressed: onPressed,
              child: Text(label),
            )
          : TextButton(
              style: reset ? TextButton.styleFrom(foregroundColor: over) : null,
              onPressed: onPressed,
              child: Text(label),
            );
    }

    final confirmed = await showAdaptiveDialog<bool>(
      context: context,
      builder: (context) => AlertDialog.adaptive(
        title: Text(l10n.settingsResetTitle),
        content: Text(l10n.settingsResetBody),
        actions: [
          action(l10n.settingsResetCancel, reset: false),
          action(l10n.settingsResetConfirm, reset: true),
        ],
      ),
    );
    if (confirmed ?? false) await onReset();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Pressable(
        onPressed: () => unawaited(_confirm(context)),
        borderRadius: const BorderRadius.all(Radius.circular(AppRadii.control)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSpacing.minTarget),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: Text(
                AppLocalizations.of(context).settingsReset,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium!
                    .copyWith(color: context.appColors.over),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
