import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';
import 'package:noisyclass/ui/main/widgets/threshold_geometry.dart';
import 'package:noisyclass/ui/main/widgets/threshold_pill.dart';
import 'package:noisyclass/ui/main/widgets/threshold_track_shape.dart';

/// The threshold control on the meter (HU-03, plan 007 HU-01): the SDK
/// slider (keyboard arrows, focus, screen-reader adjust actions), with no
/// thumb, under a [ThresholdPill] placed at the value. Only the pill can be
/// dragged, relative to where it is grabbed: a tap or a drag on the bar
/// never moves the threshold. The pill jumps to its place, never animated
/// (plan.md Decision 5). With the alert off it stays movable, dimmed (D7).
class ThresholdSlider extends StatefulWidget {
  const new({
    required this.threshold,
    required this.alertEnabled,
    required this.barThickness,
    required this.onChanged,
    super.key,
  });

  final int threshold;
  final bool alertEnabled;

  /// Height of the meter bar under it.
  final double barThickness;
  final ValueChanged<int> onChanged;

  /// Distance from the pill's edge on the mark side to the mark's centre:
  /// its padding plus half the mark.
  static const double anchor =
      AppSpacing.xs + AppSpacing.thresholdMarkWidth / 2;

  /// The bar sits this far inside the control on each side: at 0 and 100
  /// the pill and its focus ring still fit in the control.
  static const double inset =
      anchor + AppSpacing.focusRingGap + AppSpacing.focusRingWidth;

  @override
  State<ThresholdSlider> createState() => _ThresholdSliderState();
}

class _ThresholdSliderState extends State<ThresholdSlider> {
  final FocusNode _focusNode = FocusNode(debugLabel: 'Threshold');

  /// The side of the text, kept within the flip band (no flicker).
  bool? _textOnRight;

  /// Threshold when the drag started, and how far it has gone.
  int? _dragStart;
  double _dragDx = 0;

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  void _onDragStart(DragStartDetails _) => setState(() {
    _dragStart = widget.threshold;
    _dragDx = 0;
  });

  void _onDragUpdate(DragUpdateDetails details, double barWidth) {
    final start = _dragStart;
    if (start == null) return;
    _dragDx += details.delta.dx;
    final value = ThresholdGeometry.valueAfterDrag(
      start: start,
      dx: _dragDx,
      barWidth: barWidth,
    );
    if (value != widget.threshold) widget.onChanged(value);
  }

  void _onDragEnd() => setState(() => _dragStart = null);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textOnRight = _textOnRight = ThresholdGeometry.textOnRight(
      threshold: widget.threshold,
      previous: _textOnRight,
    );

    return SliderTheme(
      data: SliderThemeData(
        trackShape: ThresholdTrackShape(
          thickness: widget.barThickness,
          inset: ThresholdSlider.inset,
        ),
        // No thumb and no grab area: the pill over it is what is dragged.
        thumbShape: SliderComponentShape.noThumb,
        overlayShape: SliderComponentShape.noOverlay,
        tickMarkShape: SliderTickMarkShape.noTickMark,
        showValueIndicator: ShowValueIndicator.never,
        allowedInteraction: SliderInteraction.slideThumb,
        mouseCursor: const WidgetStatePropertyAll(SystemMouseCursors.basic),
        padding: EdgeInsets.zero,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          const inset = ThresholdSlider.inset;
          const anchor = ThresholdSlider.anchor;
          final barWidth = math
              .max(0, constraints.maxWidth - 2 * inset)
              .toDouble();
          final mark = ThresholdGeometry.markX(
            threshold: widget.threshold,
            barWidth: barWidth,
          );
          return Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                height: AppSpacing.minTarget,
                child: Slider(
                  value: widget.threshold.toDouble(),
                  max: 100,
                  divisions: 100,
                  focusNode: _focusNode,
                  onChanged: (value) => widget.onChanged(value.round()),
                  semanticFormatterCallback: (value) => widget.alertEnabled
                      ? l10n.thresholdSemantics(value.round())
                      : l10n.thresholdOffSemantics(value.round()),
                ),
              ),
              // The pill from its mark to the end of the bar on the text
              // side (+ anchor): it fades past that. It grows with large
              // text; only the pill catches pointers.
              Padding(
                padding: EdgeInsets.only(
                  left: textOnRight ? inset + mark - anchor : inset,
                  right: textOnRight ? inset : inset + barWidth - mark - anchor,
                ),
                child: Align(
                  alignment: textOnRight
                      ? Alignment.centerLeft
                      : Alignment.centerRight,
                  heightFactor: 1,
                  child: MouseRegion(
                    cursor: _dragStart == null
                        ? SystemMouseCursors.grab
                        : SystemMouseCursors.grabbing,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      excludeFromSemantics: true,
                      // Count from the touch, not from where the drag won the
                      // arena: the pill never trails the finger by the slop.
                      dragStartBehavior: DragStartBehavior.down,
                      onHorizontalDragStart: _onDragStart,
                      onHorizontalDragUpdate: (details) =>
                          _onDragUpdate(details, barWidth),
                      onHorizontalDragEnd: (_) => _onDragEnd(),
                      onHorizontalDragCancel: _onDragEnd,
                      child: ListenableBuilder(
                        listenable: _focusNode,
                        builder: (context, _) => ThresholdPill(
                          threshold: widget.threshold,
                          alertEnabled: widget.alertEnabled,
                          textOnRight: textOnRight,
                          // No ring while dragging (design.md §4).
                          focused: _focusNode.hasFocus && _dragStart == null,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
