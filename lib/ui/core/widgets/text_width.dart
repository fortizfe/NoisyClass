import 'package:material_ui/material_ui.dart';

/// Width of [text] on one line in [style], as a [Text] in [context] lays
/// it out: over the context's default text style, scaled by [textScaler]
/// (by default, the context's). For rows that pick a layout by measuring
/// (`LabeledControlButton.widthFor`, the counters' pill, the meter strip).
double textWidth(
  BuildContext context,
  String text,
  TextStyle? style, {
  TextScaler? textScaler,
}) {
  final painter = TextPainter(
    text: TextSpan(
      text: text,
      style: DefaultTextStyle.of(context).style.merge(style),
    ),
    textDirection: Directionality.of(context),
    textScaler: textScaler ?? MediaQuery.textScalerOf(context),
    maxLines: 1,
  )..layout();
  final width = painter.width;
  painter.dispose();
  return width;
}
