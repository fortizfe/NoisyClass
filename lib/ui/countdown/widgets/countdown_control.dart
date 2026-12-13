import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/countdown/countdown_status.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';
import 'package:noisyclass/ui/core/widgets/capsule_button.dart';
import 'package:noisyclass/ui/core/widgets/confirm_dialog.dart';
import 'package:noisyclass/ui/core/widgets/labeled_control_button.dart';
import 'package:noisyclass/ui/countdown/view_models/countdown_view_model.dart';
import 'package:provider/provider.dart';

/// What the countdown's time opens (plan 012, HU-01, design.md §4), the
/// same in the popover (expanded) and the sheet (compact): the title, the
/// main action — Start (stopped or finished), Pause (running) or Resume
/// (paused) — which acts and closes, and Reset, which asks first. The
/// focus starts on the main action.
class CountdownControl extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final model = context.watch<CountdownViewModel>();
    final (label, action) = switch (model.status) {
      CountdownStatus.stopped ||
      CountdownStatus.finished => (l10n.countdownStart, model.start),
      CountdownStatus.running => (l10n.countdownPause, model.pause),
      CountdownStatus.paused => (l10n.countdownResume, model.start),
    };

    return Material(
      type: MaterialType.transparency,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(
              l10n.countdownTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          // Large text: the buttons go on two lines, never cut.
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              CapsuleButton(
                label: label,
                autofocus: true,
                onPressed: () {
                  action();
                  Navigator.of(context).pop();
                },
              ),
              LabeledControlButton(
                icon: Icons.restart_alt_rounded,
                label: l10n.countdownReset,
                onPressed: () => _reset(context, model),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Confirmed: back to the full duration and closed. Cancelled: nothing
  /// changes and the control stays open.
  Future<void> _reset(BuildContext context, CountdownViewModel model) async {
    final l10n = AppLocalizations.of(context);
    final navigator = Navigator.of(context);
    final confirmed = await ConfirmDialog.show(
      context,
      title: l10n.countdownResetTitle,
      cancelLabel: l10n.countdownResetCancel,
      confirmLabel: l10n.countdownResetConfirm,
    );
    if (!confirmed) return;
    model.reset();
    navigator.pop();
  }
}
