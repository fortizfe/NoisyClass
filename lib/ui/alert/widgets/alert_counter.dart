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
/// "Reset". One row, as tall as a control: in a crowded bar or strip (put
/// it in a [Flexible]) the label fades out first and the number never
/// shrinks.
///
/// Reset is disabled while the count is 0.
///
/// Screen readers hear "Alerts this session: N" when they reach it; it is
/// not a live region and never announces itself when it grows (the alert
/// message already speaks).
class AlertCounter extends StatefulWidget {
  const new({this.showLabel = false, super.key});

  /// Expanded layout: long label and labelled reset button.
  final bool showLabel;

  @override
  State<AlertCounter> createState() => _AlertCounterState();
}

class _AlertCounterState extends State<AlertCounter> {
  /// The reading takes the focus after a confirmed reset: Reset is then
  /// disabled and cannot keep it (design.md §4.6). Not a Tab stop of its
  /// own; Tab goes on from it to the next control.
  final _readingFocus = FocusNode(
    debugLabel: 'AlertCounter reading',
    skipTraversal: true,
  );

  @override
  void dispose() {
    _readingFocus.dispose();
    super.dispose();
  }

  Future<void> _confirmReset(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final alert = context.read<AlertViewModel>();
    final confirmed = await ConfirmDialog.show(
      context,
      title: l10n.alertCounterResetTitle,
      cancelLabel: l10n.alertCounterResetCancel,
      confirmLabel: l10n.alertCounterResetConfirm,
    );
    if (!confirmed || !mounted) return;
    alert.resetCount();
    _readingFocus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final showLabel = widget.showLabel;
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    final count = context.select<AlertViewModel, int>((a) => a.count);
    // Nothing to reset at 0: the button is off until the first alert.
    final onReset = count == 0 ? null : () => unawaited(_confirmReset(context));
    final numberStyle =
        (showLabel
                ? AppTypography.counterExpanded
                : AppTypography.counterCompact)
            .copyWith(color: colors.labelPrimary);
    // Already large text in the strip: up to 130 %, like the meter's
    // number (design.md §2.3).
    final numberScaler = showLabel
        ? MediaQuery.textScalerOf(context)
              .clamp(maxScaleFactor: AppTypography.numberMaxTextScale)
        : MediaQuery.textScalerOf(context);

    final reading = Focus(
      focusNode: _readingFocus,
      child: _reading(context, count, numberStyle, numberScaler),
    );

    if (!showLabel) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(child: _padded(reading)),
          ControlButton(
            icon: Icons.restart_alt_rounded,
            label: l10n.alertCounterResetLabel,
            onPressed: onReset,
          ),
        ],
      );
    }
    // Room goes to the number first, then the labelled button, then the
    // label, which fades. With no room for "Reset" (narrow strip, large
    // text) the button keeps only its icon: the counter stays one row.
    final numberWidth = _widthOf(context, '$count', numberStyle, numberScaler);
    final resetStyle = Theme.of(context).textTheme.titleMedium!;
    final labelledResetWidth =
        _widthOf(
          context,
          l10n.alertCounterReset,
          resetStyle,
          MediaQuery.textScalerOf(context),
        ) +
        AppSpacing.controlIcon +
        AppSpacing.xs +
        2 * AppSpacing.md;
    return LayoutBuilder(
      builder: (context, constraints) {
        final room = constraints.maxWidth - numberWidth - 3 * AppSpacing.xs;
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(child: _padded(reading)),
            const SizedBox(width: AppSpacing.xs),
            if (labelledResetWidth <= room)
              LabeledControlButton(
                icon: Icons.restart_alt_rounded,
                label: l10n.alertCounterReset,
                semanticLabel: l10n.alertCounterResetLabel,
                onPressed: onReset,
              )
            else
              ControlButton(
                icon: Icons.restart_alt_rounded,
                label: l10n.alertCounterResetLabel,
                onPressed: onReset,
              ),
          ],
        );
      },
    );
  }

  Widget _reading(
    BuildContext context,
    int count,
    TextStyle numberStyle,
    TextScaler numberScaler,
  ) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    final showLabel = widget.showLabel;
    return Semantics(
      container: true,
      label: l10n.alertCounterSemantics(count),
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          // One line that fades when short of room (narrow window, large
          // text): the number never shrinks and the strip keeps its height.
          Flexible(
            child: Text(
              showLabel ? l10n.alertCounterLabelLong : l10n.alertCounterLabel,
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.fade,
              style: Theme.of(context).textTheme.bodyMedium!
                  .copyWith(color: colors.labelSecondary),
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Text('$count', textScaler: numberScaler, style: numberStyle),
        ],
      ),
    );
  }

  static Widget _padded(Widget reading) => Padding(
    padding: const EdgeInsetsDirectional.only(start: AppSpacing.xs),
    child: reading,
  );

  /// Width of [text] as the number shows it.
  static double _widthOf(
    BuildContext context,
    String text,
    TextStyle style,
    TextScaler scaler,
  ) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: DefaultTextStyle.of(context).style.merge(style),
      ),
      textDirection: Directionality.of(context),
      textScaler: scaler,
      maxLines: 1,
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width;
  }
}
