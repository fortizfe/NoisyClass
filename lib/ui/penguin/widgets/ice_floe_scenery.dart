import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/ice_floe_palette.dart';
import 'package:noisyclass/ui/core/theme/landscape_palette.dart';
import 'package:noisyclass/ui/core/theme/penguin_landscape_colors.dart';
import 'package:noisyclass/ui/pet/widgets/landscape_scenery.dart';
import 'package:noisyclass/ui/pet/widgets/pet_landscape.dart';

/// The polar ice floe of the "Little penguin" theme (plan 010, HU-04), as
/// in the sketch the user approved on 2026-12-12: pale far peaks and
/// bigger, darker near ones, all with pointed snow caps, a still sea with a
/// few glints and three faceted icebergs (two in the tall scene), and the
/// ice floe across the bottom, with its far edge and a few cracks, where
/// the penguin walks (the pet stands on the bottom of the area, like the
/// other pets on their ground). Nothing here moves: no waves, no moving
/// glints, no reflections.
class IceFloeScenery extends LandscapeScenery {
  const new();

  /// The penguin's landscape: this ice floe in [PenguinLandscapeColors].
  static const PetLandscape landscape = PetLandscape(
    scenery: IceFloeScenery(),
    day: PenguinLandscapeColors.day,
    night: PenguinLandscapeColors.night,
  );

  @override
  void paint(
    Canvas canvas,
    LandscapePalette palette, {
    required bool wide,
    required double bottom,
    required List<double> starts,
  }) {
    final scene = wide ? _wide : _tall;
    final details = palette.details! as IceFloePalette;
    final width = wide ? _wideWidth : _tallWidth;

    // Layer by layer, every copy at once: a copy never covers its
    // neighbour where they join.
    _range(
      canvas,
      scene.far,
      _farCap,
      scene.horizon,
      starts,
      palette.far,
      palette.snow,
    );
    _range(
      canvas,
      scene.near,
      _nearCap,
      scene.horizon,
      starts,
      palette.mid,
      palette.snow,
    );

    final sea = Path();
    final glints = Path();
    for (final start in starts) {
      sea.addRect(
        Rect.fromLTRB(start - 1, scene.horizon, start + width + 1, bottom),
      );
      for (final (x, y, length) in scene.glints) {
        glints
          ..moveTo(start + x, y)
          ..lineTo(start + x + length, y);
      }
    }
    canvas
      ..drawPath(sea, Paint()..color = details.sea)
      ..drawPath(
        glints,
        Paint()
          ..color = details.glint
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 3,
      );

    final lit = Path();
    final shade = Path();
    for (final start in starts) {
      for (final iceberg in scene.icebergs) {
        _iceberg(lit, shade, start, iceberg);
      }
    }
    canvas
      ..drawPath(lit, Paint()..color = palette.snow)
      ..drawPath(shade, Paint()..color = details.icebergShade);

    final edgeOnce = _floe(scene.floe, width, bottom);
    final iceOnce = _floe(scene.floe + _edge, width, bottom);
    final edge = Path();
    final ice = Path();
    final cracks = Path();
    for (final start in starts) {
      edge.addPath(edgeOnce, Offset(start, 0));
      ice.addPath(iceOnce, Offset(start, 0));
      for (final (x, y, length) in scene.cracks) {
        cracks
          ..moveTo(start + x, y)
          ..lineTo(start + x + length * 0.4, y + 4)
          ..lineTo(start + x + length * 0.6, y - 2)
          ..lineTo(start + x + length, y + 3);
      }
    }
    canvas
      ..drawPath(edge, Paint()..color = details.iceEdge)
      ..drawPath(ice, Paint()..color = palette.meadow)
      ..drawPath(
        cracks,
        Paint()
          ..color = details.iceEdge
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = 2.5,
      );
  }

  /// A range of straight-sided [peaks] (copies at [starts]) down to [base]
  /// in [rock], with a snow cap [cap] deep on each peak in [snow], clipped
  /// to the range so it never sticks out of the slope.
  static void _range(
    Canvas canvas,
    List<(double, double)> peaks,
    double cap,
    double base,
    List<double> starts,
    Color rock,
    Color snow,
  ) {
    final range = Path();
    final caps = Path();
    for (final start in starts) {
      range.addPath(_ridge(peaks, base), Offset(start, 0));
      for (var i = 1; i < peaks.length - 1; i++) {
        final (x, y) = peaks[i];
        if (y > peaks[i - 1].$2 || y > peaks[i + 1].$2) continue;
        _cap(caps, start + x, y, cap);
      }
    }
    canvas
      ..drawPath(range, Paint()..color = rock)
      ..save()
      ..clipPath(range)
      ..drawPath(caps, Paint()..color = snow)
      ..restore();
  }

  /// [peaks] joined by straight lines, closed down to [base] (a little
  /// under it: the sea covers the foot).
  static Path _ridge(List<(double, double)> peaks, double base) {
    final path = Path()..moveTo(peaks.first.$1, base + 2);
    for (final (x, y) in peaks) {
      path.lineTo(x, y);
    }
    return path
      ..lineTo(peaks.last.$1, base + 2)
      ..close();
  }

  /// A snow cap on the peak at ([x], [y]), [depth] deep, with a zig-zag
  /// lower edge.
  static void _cap(Path caps, double x, double y, double depth) {
    caps
      ..moveTo(x - depth * 1.4, y + depth)
      ..lineTo(x, y - 2)
      ..lineTo(x + depth * 1.4, y + depth)
      ..lineTo(x + depth * 0.7, y + depth * 0.7)
      ..lineTo(x + depth * 0.2, y + depth * 1.05)
      ..lineTo(x - depth * 0.4, y + depth * 0.75)
      ..lineTo(x - depth * 0.9, y + depth * 1.1)
      ..close();
  }

  /// A faceted iceberg (copy at [start]): its lit face added to [lit] and
  /// its right-hand facet to [shade], its base on the water line.
  static void _iceberg(Path lit, Path shade, double start, _Iceberg iceberg) {
    final (x0, waterLine, w, h) = iceberg;
    final x = start + x0;
    lit
      ..moveTo(x - w / 2, waterLine)
      ..lineTo(x - w * 0.3, waterLine - h * 0.6)
      ..lineTo(x - w * 0.05, waterLine - h)
      ..lineTo(x + w * 0.15, waterLine - h * 0.75)
      ..lineTo(x + w / 2, waterLine)
      ..close();
    shade
      ..moveTo(x - w * 0.05, waterLine - h)
      ..lineTo(x + w * 0.15, waterLine - h * 0.75)
      ..lineTo(x + w / 2, waterLine)
      ..lineTo(x + w * 0.08, waterLine)
      ..close();
  }

  /// The ice floe from a gentle wave at [top] (the same height at both
  /// sides, 1 unit past them) down to [bottom].
  static Path _floe(double top, double width, double bottom) => Path()
    ..moveTo(-1, top)
    ..cubicTo(width * 0.3, top - 8, width * 0.7, top + 8, width + 1, top)
    ..lineTo(width + 1, bottom)
    ..lineTo(-1, bottom)
    ..close();

  static const double _wideWidth = 800;
  static const double _tallWidth = 360;

  /// How deep the snow caps are on the far and the near peaks.
  static const double _farCap = 14;
  static const double _nearCap = 20;

  /// How far below the floe's far edge its top begins.
  static const double _edge = 7;
}

/// An iceberg: its middle, its water line, its width and its height.
typedef _Iceberg = (double x, double waterLine, double width, double height);

/// A glint or a crack: where it starts and how long it is.
typedef _Stroke = (double x, double y, double length);

/// The ice floe in one shape of scene. Each range starts and ends at the
/// same height, 1 unit past the scene's sides; nothing else crosses them.
typedef _Floe = ({
  List<(double, double)> far,
  List<(double, double)> near,
  double horizon,
  List<_Stroke> glints,
  List<_Iceberg> icebergs,
  double floe,
  List<_Stroke> cracks,
});

const _Floe _wide = (
  far: [
    (-1, 215),
    (70, 182),
    (150, 226),
    (230, 176),
    (320, 222),
    (400, 190),
    (490, 230),
    (570, 178),
    (660, 220),
    (730, 188),
    (801, 215),
  ],
  near: [
    (-1, 262),
    (110, 224),
    (220, 270),
    (330, 216),
    (460, 268),
    (560, 228),
    (690, 266),
    (801, 262),
  ],
  horizon: 300,
  glints: [
    (260, 330, 22),
    (430, 315, 16),
    (680, 322, 18),
    (80, 352, 14),
    (470, 356, 20),
  ],
  icebergs: [(560, 345, 120, 70), (150, 330, 60, 34), (330, 318, 30, 16)],
  floe: 378,
  cracks: [(120, 410, 60), (420, 425, 80), (650, 404, 50)],
);

const _Floe _tall = (
  far: [(-1, 410), (60, 370), (140, 418), (220, 362), (300, 412), (361, 410)],
  near: [(-1, 448), (90, 414), (200, 452), (290, 410), (361, 448)],
  horizon: 480,
  glints: [(150, 512, 18), (60, 545, 14), (300, 560, 16)],
  icebergs: [(250, 530, 90, 54), (80, 505, 34, 20)],
  floe: 578,
  cracks: [(70, 605, 50), (230, 620, 60)],
);
