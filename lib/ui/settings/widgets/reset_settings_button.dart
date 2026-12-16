import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';
import 'package:noisyclass/ui/core/widgets/confirm_dialog.dart';
import 'package:noisyclass/ui/core/widgets/text_action_button.dart';

/// "Reset settings", in the destructive colour, confirmed in the shared
/// [ConfirmDialog] (destructive; Cupertino on iOS and macOS). Focus returns
/// to it on close.
class ResetSettingsButton extends StatelessWidget {
  const new({required this.onReset, super.key});

  final Future<void> Function() onReset;

  Future<void> _confirm(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await ConfirmDialog.show(
      context,
      title: l10n.settingsResetTitle,
      message: l10n.settingsResetBody,
      cancelLabel: l10n.settingsResetCancel,
      confirmLabel: l10n.settingsResetConfirm,
      destructive: true,
    );
    if (confirmed) await onReset();
  }

  @override
  Widget build(BuildContext context) => TextActionButton(
    label: AppLocalizations.of(context).settingsReset,
    color: context.appColors.destructiveOnGlass,
    onPressed: () => unawaited(_confirm(context)),
  );
}
