import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/elephant_landscape_colors.dart';
import 'package:noisyclass/ui/core/theme/landscape_palette.dart';
import 'package:noisyclass/ui/core/theme/savanna_palette.dart';
import 'package:noisyclass/ui/pet/widgets/landscape_scenery.dart';
import 'package:noisyclass/ui/pet/widgets/pet_landscape.dart';

/// The hills of the "Little elephant" theme (plan 004, HU-03), as in the
/// sketch the user approved on 2026-12-09: soft golden hills, flat-topped
/// acacias on the far ones, bushes on the middle ones, and the ground the
/// elephant walks on, with a still waterhole and tufts of dry grass.
class SavannaScenery extends LandscapeScenery {
  const new();

  /// The elephant's landscape: this savanna in [ElephantLandscapeColors].
  static const PetLandscape landscape = PetLandscape(
    scenery: SavannaScenery(),
    day: ElephantLandscapeColors.day,
    night: ElephantLandscapeColors.night,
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
    final details = palette.details! as SavannaPalette;
    Path tiled(List<(double, double)> hill) =>
        LandscapeScenery.tiled(hill, bottom, starts);

    canvas.drawPath(tiled(scene.far), Paint()..color = palette.far);
    for (final start in starts) {
      for (final (x, y, s) in scene.acacias) {
        _acacia(canvas, details, start + x, y, s);
      }
    }
    canvas.drawPath(tiled(scene.mid), Paint()..color = palette.mid);
    for (final start in starts) {
      for (final (x, y, s) in scene.bushes) {
        _bush(canvas, details, start + x, y, s);
      }
    }
    canvas.drawPath(tiled(scene.ground), Paint()..color = palette.meadow);
    final tuft = Paint()..color = details.tuft;
    for (final start in starts) {
      final (x, y, w) = scene.pond;
      _pond(canvas, details, start + x, y, w);
      for (final (x, y) in scene.tufts) {
        canvas.drawPath(_tuft(start + x, y), tuft);
      }
    }
  }

  /// An acacia standing on ([x], [y]), [s] times its size: a trunk that
  /// forks into two branches under a wide, flat crown.
  static void _acacia(
    Canvas canvas,
    SavannaPalette details,
    double x,
    double y,
    double s,
  ) {
    canvas
      ..save()
      ..translate(x, y)
      ..scale(s)
      ..drawPath(
        Path()
          ..moveTo(-4, 0)
          ..lineTo(-3, -46)
          ..quadraticBezierTo(-12, -58, -26, -62)
          ..moveTo(-3, -46)
          ..quadraticBezierTo(4, -60, 22, -64)
          ..moveTo(-3, -40)
          ..lineTo(-2, 0),
        Paint()
          ..color = details.trunk
          ..style = PaintingStyle.stroke
          ..strokeWidth = 7
          ..strokeCap = StrokeCap.round,
      )
      ..drawPath(
        Path()
          ..moveTo(-62, -64)
          ..quadraticBezierTo(-58, -84, -24, -86)
          ..quadraticBezierTo(0, -98, 30, -88)
          ..quadraticBezierTo(62, -86, 64, -66)
          ..quadraticBezierTo(40, -58, 0, -60)
          ..quadraticBezierTo(-40, -58, -62, -64)
          ..close(),
        Paint()..color = details.canopy,
      )
      ..drawPath(
        Path()
          ..moveTo(-62, -64)
          ..quadraticBezierTo(-40, -58, 0, -60)
          ..quadraticBezierTo(40, -58, 64, -66)
          ..quadraticBezierTo(50, -60, 0, -56)
          ..quadraticBezierTo(-46, -56, -62, -64)
          ..close(),
        Paint()..color = details.canopyShade,
      )
      ..restore();
  }

  /// A bush standing on ([x], [y]), [s] times its size: three round leafy
  /// clumps, the back one in shade.
  static void _bush(
    Canvas canvas,
    SavannaPalette details,
    double x,
    double y,
    double s,
  ) {
    final lit = Paint()..color = details.bush;
    canvas
      ..save()
      ..translate(x, y)
      ..scale(s)
      ..drawOval(
        Rect.fromCenter(center: const Offset(-12, -8), width: 32, height: 24),
        Paint()..color = details.bushShade,
      )
      ..drawOval(
        Rect.fromCenter(center: const Offset(10, -10), width: 36, height: 28),
        lit,
      )
      ..drawOval(
        Rect.fromCenter(center: const Offset(-2, -16), width: 26, height: 22),
        lit,
      )
      ..restore();
  }

  /// The waterhole, [w] wide, centred on ([x], [y]): a sandy shore round
  /// still water with two ripples. It never shimmers.
  static void _pond(
    Canvas canvas,
    SavannaPalette details,
    double x,
    double y,
    double w,
  ) {
    canvas
      ..drawOval(
        Rect.fromCenter(
          center: Offset(x, y),
          width: w + 20,
          height: 2 * (w * 0.13 + 6),
        ),
        Paint()..color = details.shore,
      )
      ..drawOval(
        Rect.fromCenter(center: Offset(x, y), width: w, height: w * 0.26),
        Paint()..color = details.water,
      )
      ..drawPath(
        Path()
          ..moveTo(x - w * 0.25, y - 2)
          ..relativeQuadraticBezierTo(w * 0.08, -4, w * 0.16, 0)
          ..moveTo(x + w * 0.05, y + 4)
          ..relativeQuadraticBezierTo(w * 0.07, -3, w * 0.14, 0),
        Paint()
          ..color = details.ripple
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round,
      );
  }

  /// A tuft of dry grass standing on ([x], [y]).
  static Path _tuft(double x, double y) => Path()
    ..moveTo(x - 7, y)
    ..quadraticBezierTo(x - 6, y - 11, x - 2, y - 14)
    ..quadraticBezierTo(x - 1, y - 6, x, y)
    ..quadraticBezierTo(x + 1, y - 9, x + 5, y - 13)
    ..quadraticBezierTo(x + 5, y - 5, x + 7, y)
    ..close();
}

/// The shapes of one savanna scene, in its own coordinates: the hills (as
/// in `LandscapeScenery.hill`), acacias and bushes (where they stand,
/// size), the waterhole (centre, width) and the tufts (where they stand).
typedef _Savanna = ({
  List<(double, double)> far,
  List<(double, double, double)> acacias,
  List<(double, double)> mid,
  List<(double, double, double)> bushes,
  List<(double, double)> ground,
  (double, double, double) pond,
  List<(double, double)> tufts,
});

/// 800 × 450, for landscape areas.
const _Savanna _wide = (
  far: [
    (-1, 300), (90, 250), (200, 262), (300, 272), (380, 296), //
    (470, 250), (580, 252), (700, 256), (801, 300),
  ],
  acacias: [(150, 300, 1), (640, 288, 0.75)],
  mid: [
    (-1, 344), (120, 306), (250, 316), (340, 324), (410, 342), //
    (510, 302), (630, 308), (730, 314), (801, 344),
  ],
  bushes: [(330, 338, 1), (740, 336, 0.8)],
  ground: [
    (-1, 372), (130, 346), (270, 358), (410, 372), (540, 354), //
    (670, 338), (801, 372),
  ],
  pond: (250, 404, 190),
  tufts: [
    (60, 400),
    (120, 430),
    (420, 392),
    (470, 436),
    (700, 404),
    (770, 430),
  ],
);

/// 360 × 640, for portrait areas.
const _Savanna _tall = (
  far: [(-1, 420), (80, 380), (170, 392), (250, 402), (361, 420)],
  acacias: [(270, 420, 0.9)],
  mid: [(-1, 470), (90, 440), (200, 450), (290, 458), (361, 470)],
  bushes: [(70, 464, 0.9)],
  ground: [(-1, 510), (120, 490), (240, 500), (310, 506), (361, 510)],
  pond: (250, 560, 150),
  tufts: [(40, 560), (150, 610), (330, 600)],
);
