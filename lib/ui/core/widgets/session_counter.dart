import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';
import 'package:noisyclass/ui/core/theme/app_typography.dart';
import 'package:noisyclass/ui/core/widgets/confirm_dialog.dart';
import 'package:noisyclass/ui/core/widgets/control_button.dart';
import 'package:noisyclass/ui/core/widgets/labeled_control_button.dart';
import 'package:noisyclass/ui/core/widgets/session_counter_texts.dart';

/// A count of this session with a button that resets it after a
/// confirmation dialog: the alerts (HU-05) and the stars (plan 005)
/// (design.md §4.2–4.3, §4.6).
///
/// Compact (control bar): "Alerts 2" and a round reset button. Expanded
/// (meter strip, [showLabel]): "Alerts this session 2" and a labelled
/// "Reset". One row, as tall as a control: in a crowded bar or strip (put
/// it in a [Flexible]) the label fades out first and the number never
/// shrinks.
///
/// Reset is disabled while [canReset] is false.
///
/// Screen readers hear [SessionCounterTexts.semantics] when they reach it;
/// unless [liveRegion], it never announces itself when it changes.
class SessionCounter extends StatefulWidget {
  const new({
    required this.count,
    required this.canReset,
    required this.onReset,
    required this.texts,
    this.leading,
    this.leadingWidth = 0,
    this.liveRegion = false,
    this.showLabel = false,
    super.key,
  });

  final int count;
  final bool canReset;

  /// Called after the user confirms.
  final VoidCallback onReset;
  final SessionCounterTexts texts;

  /// Before the number (the stars' badge), [leadingWidth] wide.
  final Widget? leading;
  final double leadingWidth;

  /// The reading is a live region: Android and web speak it when it
  /// changes (the stars, plan 005).
  final bool liveRegion;

  /// Expanded layout: long label and labelled reset button.
  final bool showLabel;

  @override
  State<SessionCounter> createState() => _SessionCounterState();
}

class _SessionCounterState extends State<SessionCounter> {
  /// The reading takes the focus after a confirmed reset: Reset is then
  /// disabled and cannot keep it (design.md §4.6). Not a Tab stop of its
  /// own; Tab goes on from it to the next control.
  final _readingFocus = FocusNode(
    debugLabel: 'SessionCounter reading',
    skipTraversal: true,
  );

  @override
  void dispose() {
    _readingFocus.dispose();
    super.dispose();
  }

  Future<void> _confirmReset(BuildContext context) async {
    final texts = widget.texts;
    final confirmed = await ConfirmDialog.show(
      context,
      title: texts.resetTitle,
      cancelLabel: texts.resetCancel,
      confirmLabel: texts.resetConfirm,
    );
    if (!confirmed || !mounted) return;
    widget.onReset();
    _readingFocus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final showLabel = widget.showLabel;
    final texts = widget.texts;
    final colors = context.appColors;
    final count = widget.count;
    final onReset = widget.canReset
        ? () => unawaited(_confirmReset(context))
        : null;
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
            label: texts.resetLabel,
            onPressed: onReset,
          ),
        ],
      );
    }
    // Room goes to the number first, then the labelled button, then the
    // label, which fades. With no room for "Reset" (narrow strip, large
    // text) the button keeps only its icon: the counter stays one row.
    final numberWidth = _widthOf(context, '$count', numberStyle, numberScaler);
    final labelledResetWidth = LabeledControlButton.widthFor(
      context,
      texts.reset,
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final leadingRoom = widget.leading == null
            ? 0
            : widget.leadingWidth + AppSpacing.xs;
        final room =
            constraints.maxWidth -
            numberWidth -
            leadingRoom -
            3 * AppSpacing.xs;
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(child: _padded(reading)),
            const SizedBox(width: AppSpacing.xs),
            if (labelledResetWidth <= room)
              LabeledControlButton(
                icon: Icons.restart_alt_rounded,
                label: texts.reset,
                semanticLabel: texts.resetLabel,
                onPressed: onReset,
              )
            else
              ControlButton(
                icon: Icons.restart_alt_rounded,
                label: texts.resetLabel,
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
    final colors = context.appColors;
    final texts = widget.texts;
    final label = widget.showLabel ? texts.labelLong : texts.label;
    final leading = widget.leading;
    final text = Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        // One line that fades when short of room (narrow window, large
        // text): the number never shrinks and the strip keeps its height.
        if (label != null) ...[
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.fade,
              style: Theme.of(context).textTheme.bodyMedium!
                  .copyWith(color: colors.labelSecondary),
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
        Text('$count', textScaler: numberScaler, style: numberStyle),
      ],
    );
    return Semantics(
      container: true,
      liveRegion: widget.liveRegion,
      label: texts.semantics,
      excludeSemantics: true,
      child: leading == null
          ? text
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                leading,
                const SizedBox(width: AppSpacing.xs),
                Flexible(child: text),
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
