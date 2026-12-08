import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoDialogAction;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';

/// "Are you sure?" in the platform's dialog (design.md §4.6): Cupertino on
/// iOS and macOS, Material elsewhere, with a title, an optional [message],
/// Cancel and a confirm action.
///
/// A [destructive] confirm action ("Reset settings?") shows in the
/// destructive colour and is never the default one.
///
/// Keyboard: Esc cancels everywhere; on Android, Windows and Linux Tab
/// reaches both buttons; on iOS and macOS, whose dialog buttons take no
/// keyboard focus, Return confirms a non-destructive dialog (the default
/// action, in bold), as in a native alert. Focus goes back to whatever
/// opened it.
class ConfirmDialog extends StatelessWidget {
  const new({
    required this.title,
    required this.cancelLabel,
    required this.confirmLabel,
    this.message,
    this.destructive = false,
    super.key,
  });

  final String title;
  final String? message;
  final String cancelLabel;
  final String confirmLabel;
  final bool destructive;

  /// Shows it; true only when the user confirms (Cancel, Esc or a tap
  /// outside give false).
  static Future<bool> show(
    BuildContext context, {
    required String title,
    required String cancelLabel,
    required String confirmLabel,
    String? message,
    bool destructive = false,
  }) async {
    final confirmed = await showAdaptiveDialog<bool>(
      context: context,
      // Esc (and a tap outside) cancels on every platform.
      barrierDismissible: true,
      builder: (_) => ConfirmDialog(
        title: title,
        message: message,
        cancelLabel: cancelLabel,
        confirmLabel: confirmLabel,
        destructive: destructive,
      ),
    );
    return confirmed ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final apple = switch (Theme.of(context).platform) {
      TargetPlatform.iOS || TargetPlatform.macOS => true,
      _ => false,
    };
    final over = context.appColors.over;
    void answer(bool confirmed) => Navigator.of(context).pop(confirmed);

    Widget action(String label, {required bool confirms}) {
      final warns = confirms && destructive;
      return apple
          ? CupertinoDialogAction(
              isDefaultAction: confirms && !destructive,
              isDestructiveAction: warns,
              onPressed: () => answer(confirms),
              child: Text(label),
            )
          : TextButton(
              style: warns ? TextButton.styleFrom(foregroundColor: over) : null,
              onPressed: () => answer(confirms),
              child: Text(label),
            );
    }

    final dialog = AlertDialog.adaptive(
      title: Text(title),
      content: message == null ? null : Text(message!),
      actions: [
        action(cancelLabel, confirms: false),
        action(confirmLabel, confirms: true),
      ],
    );
    if (!apple || destructive) return dialog;
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.enter): () => answer(true),
        const SingleActivator(LogicalKeyboardKey.numpadEnter): () =>
            answer(true),
      },
      child: Focus(autofocus: true, child: dialog),
    );
  }
}
