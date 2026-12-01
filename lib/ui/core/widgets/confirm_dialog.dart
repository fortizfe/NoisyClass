import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoDialogAction;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// "Are you sure?" in the platform's dialog (design.md §4.6): Cupertino on
/// iOS and macOS, Material elsewhere, with Cancel and a confirm action.
///
/// Keyboard: Esc cancels everywhere; on Android, Windows and Linux Tab
/// reaches both buttons; on iOS and macOS, whose dialog buttons take no
/// keyboard focus, Return confirms (the default action, in bold), as in a
/// native alert. Focus goes back to whatever opened it.
class ConfirmDialog extends StatelessWidget {
  const new({
    required this.title,
    required this.cancelLabel,
    required this.confirmLabel,
    super.key,
  });

  final String title;
  final String cancelLabel;
  final String confirmLabel;

  /// Shows it; true only when the user confirms (Cancel, Esc or a tap
  /// outside give false).
  static Future<bool> show(
    BuildContext context, {
    required String title,
    required String cancelLabel,
    required String confirmLabel,
  }) async {
    final confirmed = await showAdaptiveDialog<bool>(
      context: context,
      // Esc (and a tap outside) cancels on every platform.
      barrierDismissible: true,
      builder: (_) => ConfirmDialog(
        title: title,
        cancelLabel: cancelLabel,
        confirmLabel: confirmLabel,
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
    void answer(bool confirmed) => Navigator.of(context).pop(confirmed);

    Widget action(String label, {required bool confirms}) => apple
        ? CupertinoDialogAction(
            isDefaultAction: confirms,
            onPressed: () => answer(confirms),
            child: Text(label),
          )
        : TextButton(onPressed: () => answer(confirms), child: Text(label));

    final dialog = AlertDialog.adaptive(
      title: Text(title),
      actions: [
        action(cancelLabel, confirms: false),
        action(confirmLabel, confirms: true),
      ],
    );
    if (!apple) return dialog;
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
