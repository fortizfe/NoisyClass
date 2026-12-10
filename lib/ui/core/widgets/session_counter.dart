import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';
import 'package:noisyclass/ui/core/theme/app_typography.dart';
import 'package:noisyclass/ui/core/widgets/confirm_dialog.dart';
import 'package:noisyclass/ui/core/widgets/control_button.dart';
import 'package:noisyclass/ui/core/widgets/session_counter_texts.dart';
import 'package:noisyclass/ui/core/widgets/text_width.dart';

/// A count of this session with a button that resets it after a
/// confirmation dialog: the alerts (HU-05) and the stars (plan 005)
/// (design.md §4.2–4.3, §4.6).
///
/// Compact (control bar): "Alerts 2" and a round reset button. [pill]
/// (expanded meter strip, plan 007 HU-02): the same row on a grouped
/// capsule, "Alerts 2 ↺" with a 24-pt number, the ↺ closing it on the
/// right. Either way the reset button shows only its icon, with a tooltip
/// and an accessible name, and the counter is one row as tall as a
/// control: in a crowded bar or strip (put it in a [Flexible]) the label
/// fades out first and the number never shrinks.
///
/// Reset is disabled while [canReset] is false.
///
/// Screen readers hear [SessionCounterTexts.semantics] when they reach it;
/// it is not a live region and never announces itself when it changes.
class SessionCounter extends StatefulWidget {
  const new({
    required this.count,
    required this.canReset,
    required this.onReset,
    required this.texts,
    this.leading,
    this.pill = false,
    super.key,
  });

  final int count;
  final bool canReset;

  /// Called after the user confirms.
  final VoidCallback onReset;
  final SessionCounterTexts texts;

  /// Before the label and the number: the stars' badge, as wide as
  /// [AppSpacing.starBadge].
  final Widget? leading;

  /// Expanded meter strip: the grouped capsule and a 24-pt number.
  final bool pill;

  /// Width of the pill showing [count] without its label, with a [leading]
  /// badge or not: what it needs before its label starts to fade.
  static double pillMinWidth(
    BuildContext context, {
    required int count,
    required bool leading,
  }) =>
      AppSpacing.sm +
      (leading ? AppSpacing.starBadge + AppSpacing.xs : 0) +
      textWidth(
        context,
        '$count',
        AppTypography.counterExpanded,
        textScaler: _pillNumberScaler(context),
      ) +
      AppSpacing.minTarget;

  /// The pill's number is already large text: up to 130 %, like the
  /// meter's number (design.md §2.3).
  static TextScaler _pillNumberScaler(BuildContext context) =>
      MediaQuery.textScalerOf(context)
          .clamp(maxScaleFactor: AppTypography.numberMaxTextScale);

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
    final pill = widget.pill;
    final colors = context.appColors;
    final numberStyle =
        (pill ? AppTypography.counterExpanded : AppTypography.counterCompact)
            .copyWith(color: colors.labelPrimary);
    final numberScaler = pill
        ? SessionCounter._pillNumberScaler(context)
        : MediaQuery.textScalerOf(context);

    final row = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Padding(
            padding: EdgeInsetsDirectional.only(
              start: pill ? AppSpacing.sm : AppSpacing.xs,
            ),
            child: Focus(
              focusNode: _readingFocus,
              child: _reading(context, numberStyle, numberScaler),
            ),
          ),
        ),
        ControlButton(
          icon: Icons.restart_alt_rounded,
          label: widget.texts.resetLabel,
          onPressed: widget.canReset
              ? () => unawaited(_confirmReset(context))
              : null,
        ),
      ],
    );
    if (!pill) return row;
    return DecoratedBox(
      decoration: ShapeDecoration(
        shape: const StadiumBorder(),
        color: colors.groupFill,
      ),
      child: row,
    );
  }

  Widget _reading(
    BuildContext context,
    TextStyle numberStyle,
    TextScaler numberScaler,
  ) {
    final colors = context.appColors;
    final texts = widget.texts;
    final label = texts.label;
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
        Text('${widget.count}', textScaler: numberScaler, style: numberStyle),
      ],
    );
    return Semantics(
      container: true,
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
}
