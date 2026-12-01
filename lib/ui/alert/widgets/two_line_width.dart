import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Width to lay out [message] so it takes at most two lines and never
/// splits a word: [maxWidth] when that is enough, otherwise the narrowest
/// break into two lines (the caller then scales the text down to fit).
double twoLineWidth(
  String message,
  TextStyle style, {
  required double maxWidth,
  required TextScaler textScaler,
  required TextDirection textDirection,
}) {
  double measure(String text, {double? wrapAt}) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textScaler: textScaler,
      textDirection: textDirection,
    )..layout(maxWidth: wrapAt ?? double.infinity);
    final width = wrapAt == null
        ? painter.width
        : painter.computeLineMetrics().length.toDouble();
    painter.dispose();
    return width;
  }

  final words = message.split(' ');
  final longestWord = words.map(measure).reduce(math.max).ceilToDouble();
  final width = math.max(maxWidth, longestWord);
  if (measure(message, wrapAt: width) <= 2) return width;

  var best = double.infinity;
  for (var i = 1; i < words.length; i++) {
    best = math.min(
      best,
      math.max(
        measure(words.take(i).join(' ')),
        measure(words.skip(i).join(' ')),
      ),
    );
  }
  return best.isFinite ? best.ceilToDouble() : width;
}
