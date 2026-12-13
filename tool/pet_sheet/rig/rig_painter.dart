import 'dart:ui';

import 'rig_view.dart';

/// Paints the parts of a pet's rig seen through [view] on [canvas]: each
/// part is a group of shapes with one [outline] of width [line] round
/// their union, drawn outside the fill, so the parts show no seams.
class RigPainter {
  new(this.canvas, this.view, {required this.outline, required this.line});

  final Canvas canvas;
  final RigView view;
  final Color outline;
  final double line;

  /// [shapes] as one part: an outline round their union, then the fill.
  void group(List<RigShape> shapes, Color fill) =>
      outlined(view.path(shapes), fill);

  /// [path] (already in the cell) as one part: its outline, then the fill.
  void outlined(Path path, Color fill) {
    canvas
      ..drawPath(
        path,
        Paint()
          ..color = outline
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2 * line
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round,
      )
      ..drawPath(path, Paint()..color = fill);
  }

  /// [shapes] filled with [fill], only inside [within].
  void fillInside(List<RigShape> within, List<RigShape> shapes, Color fill) {
    canvas
      ..save()
      ..clipPath(view.path(within))
      ..drawPath(view.path(shapes), Paint()..color = fill)
      ..restore();
  }

  /// Paints [parts] from far to near, each with its depth (larger is
  /// nearer); parts at the same depth keep their order.
  static void farToNear(List<(double, void Function())> parts) {
    final order = [for (var i = 0; i < parts.length; i++) i]
      ..sort((a, b) {
        final byDepth = parts[a].$1.compareTo(parts[b].$1);
        return byDepth != 0 ? byDepth : a.compareTo(b);
      });
    for (final i in order) {
      parts[i].$2();
    }
  }
}
