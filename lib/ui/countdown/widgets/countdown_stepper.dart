import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';
import 'package:noisyclass/ui/core/theme/app_radii.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';
import 'package:noisyclass/ui/core/theme/app_typography.dart';
import 'package:noisyclass/ui/core/widgets/announce_on_change.dart';
import 'package:noisyclass/ui/core/widgets/control_button.dart';
import 'package:noisyclass/ui/core/widgets/live_region_overlay.dart';
import 'package:noisyclass/ui/core/widgets/text_width.dart';

/// One stepper of the countdown's duration (plan 012, HU-02, design.md §9,
/// §11), the same for minutes and seconds: [label] above, and − · the
/// value in two digits · +.
///
/// The value is the Tab stop (↑ / ↓ move it) and an adjustable node that
/// says only [valueLabel] («12 minutes»); − and + are not Tab stops but
/// stay labelled buttons for screen readers. The button at a limit is
/// disabled; without [onChanged], all of it is.
class CountdownStepper extends StatefulWidget {
  const new({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.valueLabel,
    required this.decreaseLabel,
    required this.increaseLabel,
    required this.onChanged,
    super.key,
  });

  /// Shown above, not read (the value's unit says which stepper it is).
  final String label;
  final int value;
  final int min;
  final int max;

  /// What a screen reader says of a value: «12 minutes».
  final String Function(int value) valueLabel;
  final String decreaseLabel;
  final String increaseLabel;

  /// Null disables it (the countdown is running).
  final ValueChanged<int>? onChanged;

  /// The figures' style, at most [AppTypography.numberMaxTextScale].
  static TextStyle get _style => AppTypography.counterExpanded;

  /// The text scaler of the figures in [context]: the reader's, at most
  /// [AppTypography.numberMaxTextScale].
  static TextScaler figureScaler(BuildContext context) =>
      MediaQuery.textScalerOf(context)
          .clamp(maxScaleFactor: AppTypography.numberMaxTextScale);

  /// The width of «00» as drawn: the value never changes width.
  static double valueWidth(BuildContext context) =>
      textWidth(context, '00', _style, textScaler: figureScaler(context));

  /// The width of − · value · + in [context]: what the control measures to
  /// put two steppers in a row or stack them.
  static double rowWidth(BuildContext context) =>
      2 * AppSpacing.minTarget + valueWidth(context);

  @override
  State<CountdownStepper> createState() => _CountdownStepperState();
}

class _CountdownStepperState extends State<CountdownStepper> {
  bool _focused = false;

  /// Changes from − / + and the arrows: each announces the new value. The
  /// reader's own adjust actions (VoiceOver swipe, TalkBack adjust) do not:
  /// the reader speaks the adjustable's new value itself, and announcing it
  /// too would say it twice.
  int _announced = 0;

  /// Whether the last change announces: otherwise (none yet, or an adjust
  /// action) the live region is empty and says nothing.
  bool _announcing = false;

  bool get _canDecrease =>
      widget.onChanged != null && widget.value > widget.min;
  bool get _canIncrease =>
      widget.onChanged != null && widget.value < widget.max;

  void _step(int delta, {required bool announce}) {
    setState(() {
      _announcing = announce;
      if (announce) _announced++;
    });
    widget.onChanged!(widget.value + delta);
  }

  void _decrease() => _step(-1, announce: true);
  void _increase() => _step(1, announce: true);
  void _adjustDown() => _step(-1, announce: false);
  void _adjustUp() => _step(1, announce: false);

  KeyEventResult _onKey(FocusNode _, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
      if (_canIncrease) _increase();
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
      if (_canDecrease) _decrease();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final enabled = widget.onChanged != null;
    final rowWidth = CountdownStepper.rowWidth(context);
    final text = widget.value.toString().padLeft(2, '0');
    final valueText = widget.valueLabel(widget.value);
    const ringInset = -(AppSpacing.focusRingGap + AppSpacing.focusRingWidth);

    final figures = MediaQuery.withClampedTextScaling(
      maxScaleFactor: AppTypography.numberMaxTextScale,
      child: SizedBox(
        width: CountdownStepper.valueWidth(context),
        height: AppSpacing.minTarget,
        child: Center(
          child: Text(
            text,
            maxLines: 1,
            softWrap: false,
            style: CountdownStepper._style.copyWith(
              color: enabled
                  ? colors.labelPrimary
                  : colors.labelPrimary.withValues(
                      alpha: colors.labelPrimary.a * AppColors.disabledOpacity,
                    ),
            ),
          ),
        ),
      ),
    );

    final value = Semantics(
      container: true,
      enabled: enabled,
      value: valueText,
      increasedValue: _canIncrease ? widget.valueLabel(widget.value + 1) : null,
      decreasedValue: _canDecrease ? widget.valueLabel(widget.value - 1) : null,
      onIncrease: _canIncrease ? _adjustUp : null,
      onDecrease: _canDecrease ? _adjustDown : null,
      child: AnnounceOnChange(
        message: valueText,
        trigger: _announced,
        announceOnAppear: false,
        child: Focus(
          canRequestFocus: enabled,
          skipTraversal: !enabled,
          onKeyEvent: _onKey,
          onFocusChange: (focused) => setState(() => _focused = focused),
          child: ExcludeSemantics(
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                figures,
                if (_focused && enabled)
                  Positioned.fill(
                    left: ringInset,
                    top: ringInset,
                    right: ringInset,
                    bottom: ringInset,
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(
                            AppRadii.control - ringInset,
                          ),
                          border: Border.all(
                            color: colors.focusRing,
                            width: AppSpacing.focusRingWidth,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );

    // Android and the web speak only a live region's label, and the value
    // has none (it says only «12 minutes»): the new value after − / + or
    // the arrows goes to a live region of its own.
    return LiveRegionOverlay(
      label: _announcing ? valueText : '',
      child: SizedBox(
        width: rowWidth,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Large text: the label goes on two lines, never wider.
            ExcludeSemantics(
              child: Text(
                widget.label,
                textAlign: TextAlign.center,
                style: AppTypography.footnote.copyWith(
                  color: colors.labelSecondary,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xxs),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Not Tab stops: the keyboard uses the arrows on the value.
                ExcludeFocus(
                  child: ControlButton(
                    icon: Icons.remove_rounded,
                    label: widget.decreaseLabel,
                    onPressed: _canDecrease ? _decrease : null,
                  ),
                ),
                value,
                ExcludeFocus(
                  child: ControlButton(
                    icon: Icons.add_rounded,
                    label: widget.increaseLabel,
                    onPressed: _canIncrease ? _increase : null,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
