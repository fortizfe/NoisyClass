import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/alert/view_models/alert_view_model.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';
import 'package:noisyclass/ui/core/theme/app_typography.dart';
import 'package:noisyclass/ui/core/widgets/confirm_dialog.dart';
import 'package:noisyclass/ui/core/widgets/control_button.dart';
import 'package:noisyclass/ui/core/widgets/labeled_control_button.dart';
import 'package:provider/provider.dart';

/// How many alerts fired this session, with a button that resets it after a
/// confirmation dialog (HU-05, design.md §4.2–4.3, §4.6).
///
/// Compact (control bar): "Alerts 2" and a round reset button. Expanded
/// (meter strip, [showLabel]): "Alerts this session 2" and a labelled
/// "Reset". Screen readers hear "Alerts this session: N" when they reach it;
/// it is not a live region and never announces itself when it grows (the
/// alert message already speaks).
class AlertCounter extends StatelessWidget {
  const new({this.showLabel = false, super.key});

  /// Expanded layout: long label and labelled reset button.
  final bool showLabel;

  Future<void> _confirmReset(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final alert = context.read<AlertViewModel>();
    final confirmed = await ConfirmDialog.show(
      context,
      title: l10n.alertCounterResetTitle,
      cancelLabel: l10n.alertCounterResetCancel,
      confirmLabel: l10n.alertCounterResetConfirm,
    );
    if (confirmed) alert.resetCount();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    final count = context.select<AlertViewModel, int>((a) => a.count);
    void onReset() => unawaited(_confirmReset(context));

    final reading = Semantics(
      container: true,
      label: l10n.alertCounterSemantics(count),
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Flexible(
            child: Text(
              showLabel ? l10n.alertCounterLabelLong : l10n.alertCounterLabel,
              style: Theme.of(context).textTheme.bodyMedium!
                  .copyWith(color: colors.labelSecondary),
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Text(
            '$count',
            style:
                (showLabel
                        ? AppTypography.counterExpanded
                        : AppTypography.counterCompact)
                    .copyWith(color: colors.labelPrimary),
          ),
        ],
      ),
    );

    if (!showLabel) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(start: AppSpacing.xs),
            child: reading,
          ),
          ControlButton(
            icon: Icons.restart_alt_rounded,
            label: l10n.alertCounterResetLabel,
            onPressed: onReset,
          ),
        ],
      );
    }
    // With large text the button goes under the number instead of pushing
    // the meter out of the strip.
    return Wrap(
      alignment: WrapAlignment.end,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: [
        reading,
        LabeledControlButton(
          icon: Icons.restart_alt_rounded,
          label: l10n.alertCounterReset,
          semanticLabel: l10n.alertCounterResetLabel,
          onPressed: onReset,
        ),
      ],
    );
  }
}
