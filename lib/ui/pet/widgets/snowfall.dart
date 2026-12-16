import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Snow falling over a pet's landscape (plan 019, HU-02: the fawn's snowy
/// forest), as in the sketch the user approved on 2026-12-16: a few big
/// round flakes that fall slowly, swaying a little, over the hills and
/// behind the pet and the sun.
///
/// Drawn in the area's coordinates, like the clouds: never scaled or cut
/// with the scene, sized in sky units (400 across the area's shorter
/// side). Where each flake is depends only on `snowShift` (a share of one
/// fall, `PetSky`): the same instant always looks the same, the snow stays
/// still while the sky does, and one fall later every flake is back where
/// it was.
@immutable
class Snowfall {
  const new();

  /// Each flake's centre and radius in an area of [size], [shift] of the
  /// way through one fall.
  List<(Offset, double)> flakes(Size size, double shift) {
    final unit = size.shortestSide / 400;
    return [
      for (final (x0, y0, r, speed, phase) in _flakes)
        _place(size, unit * r, unit, x0, y0, speed, phase, shift),
    ];
  }

  /// The flakes of [flakes] in [color].
  void paint(Canvas canvas, Size size, Color color, double shift) {
    final paint = Paint()..color = color;
    for (final (centre, radius) in flakes(size, shift)) {
      canvas.drawCircle(centre, radius, paint);
    }
  }

  /// A flake falls from just above the area to just below it (whole on
  /// both sides of the jump back up), [speed] times per fall; with a whole
  /// [speed] the loop has no jump.
  static (Offset, double) _place(
    Size size,
    double radius,
    double unit,
    double x0,
    double y0,
    int speed,
    double phase,
    double shift,
  ) {
    final fall = (y0 + speed * shift) % 1;
    final y = -radius + fall * (size.height + 2 * radius);
    final x =
        x0 * size.width +
        _sway * unit * math.sin(2 * math.pi * (speed * shift + phase));
    return (Offset(x, y), radius);
  }

  /// How far a flake sways to each side, in sky units.
  static const double _sway = 12;
}

/// The flakes: where each starts (shares of the area's width and height),
/// its radius in sky units, how many times it falls in one fall of the
/// slowest ones, and where its sway starts (a share of one sway).
const _flakes = [
  (0.06, 0.1, 9.0, 1, 0.0),
  (0.17, 0.55, 7.0, 2, 0.3),
  (0.28, 0.3, 10.0, 1, 0.6),
  (0.37, 0.8, 8.0, 2, 0.1),
  (0.47, 0.05, 11.0, 1, 0.8),
  (0.56, 0.45, 7.0, 2, 0.45),
  (0.66, 0.7, 9.0, 1, 0.25),
  (0.74, 0.2, 8.0, 2, 0.7),
  (0.84, 0.6, 10.0, 1, 0.5),
  (0.93, 0.35, 7.0, 2, 0.9),
];
