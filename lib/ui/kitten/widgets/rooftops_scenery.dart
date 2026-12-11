import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/kitten_landscape_colors.dart';
import 'package:noisyclass/ui/core/theme/landscape_palette.dart';
import 'package:noisyclass/ui/core/theme/rooftops_palette.dart';
import 'package:noisyclass/ui/pet/widgets/landscape_scenery.dart';
import 'package:noisyclass/ui/pet/widgets/pet_landscape.dart';

/// The city rooftops of the "Kitten" theme (plan 009, HU-02), as in the
/// sketch the user approved on 2026-12-11: a pale far city with little
/// windows, a row of houses with facades, windows and chimneys, big tiled
/// roofs just behind the wall, and the top of the wall across the bottom,
/// where the kitten walks (the pet stands on the bottom of the area, like
/// the other pets on their ground). All of it is under the kitten (the
/// landscape is painted beneath the pet). Nothing here moves: the windows
/// that glow at night are always the same ones, and they light up with the
/// night's fade, without flickering.
class RooftopsScenery extends LandscapeScenery {
  const new();

  /// The kitten's landscape: these rooftops in [KittenLandscapeColors].
  static const PetLandscape landscape = PetLandscape(
    scenery: RooftopsScenery(),
    day: KittenLandscapeColors.day,
    night: KittenLandscapeColors.night,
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
    final details = palette.details! as RooftopsPalette;
    final width = wide ? _wideWidth : _tallWidth;

    // Layer by layer, every copy at once: a copy never covers its
    // neighbour where they join.
    final far = Path();
    final farWindows = Path();
    for (final start in starts) {
      far.addRect(
        Rect.fromLTRB(start - 1, scene.farBase, start + width + 1, bottom),
      );
      for (final building in scene.far) {
        _building(far, farWindows, start, scene.farBase, building);
      }
    }
    canvas
      ..drawPath(far, Paint()..color = palette.far)
      ..drawPath(farWindows, Paint()..color = details.farWindow);

    for (final start in starts) {
      for (final house in scene.houses) {
        _house(canvas, palette, details, start, scene.houseBottom, house);
      }
    }

    final chimney = Paint()..color = details.chimney;
    final cap = Paint()..color = details.chimneyCap;
    final roofs = Path();
    final tiles = Path();
    for (final start in starts) {
      for (final (x, top, w) in scene.chimneys) {
        canvas
          ..drawRect(
            Rect.fromLTWH(start + x, top, w, scene.wall - top),
            chimney,
          )
          ..drawRRect(
            RRect.fromLTRBR(
              start + x - 3,
              top - 6,
              start + x + w + 3,
              top + 1,
              const Radius.circular(2),
            ),
            cap,
          );
      }
      for (final roof in scene.roofs) {
        _nearRoof(roofs, tiles, start, scene.wall, roof);
      }
    }
    canvas
      ..drawPath(roofs, Paint()..color = details.nearRoof)
      ..drawPath(
        tiles,
        Paint()
          ..color = details.tile
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );

    final edge = Paint()..color = details.wallEdge;
    final joint = Paint()
      ..color = details.wallEdge
      ..strokeWidth = 2.5;
    for (final start in starts) {
      canvas
        ..drawRect(
          Rect.fromLTRB(start - 1, scene.wall, start + width + 1, bottom),
          Paint()..color = palette.meadow,
        )
        ..drawRect(
          Rect.fromLTRB(
            start - 1,
            scene.wall,
            start + width + 1,
            scene.wall + _edge,
          ),
          edge,
        );
      for (var x = _jointStart; x < width; x += _jointGap) {
        canvas.drawLine(
          Offset(start + x, scene.wall + _edge),
          Offset(start + x - _jointLean, bottom),
          joint,
        );
      }
    }
  }

  /// A building of the far city (copy at [start]) added to [far], from
  /// [base] up to its top, with a gable or a spire on top, and its little
  /// windows, rows of them, added to [windows].
  static void _building(
    Path far,
    Path windows,
    double start,
    double base,
    _Building building,
  ) {
    final (x0, top, w, roof) = building;
    final x = start + x0;
    far.addRect(Rect.fromLTRB(x, top, x + w, base + 1));
    switch (roof) {
      case _Top.flat:
        break;
      case _Top.gable:
        far.addPolygon([
          Offset(x - 3, top),
          Offset(x + w / 2, top - w * 0.38),
          Offset(x + w + 3, top),
        ], true);
      case _Top.spire:
        far.addPolygon([
          Offset(x, top),
          Offset(x + w / 2, top - w * 0.9),
          Offset(x + w, top),
        ], true);
    }
    for (var wy = top + 10; wy < base - 6; wy += 16) {
      for (var wx = x0 + 7; wx < x0 + w - 8; wx += 12) {
        windows.addRRect(
          RRect.fromLTRBR(
            start + wx,
            wy,
            start + wx + 5,
            wy + 7,
            const Radius.circular(1),
          ),
        );
      }
    }
  }

  /// A house of the middle row (copy at [start]): its chimney, its facade
  /// down to [bottom], its roof, and a row of windows, some of them lit.
  static void _house(
    Canvas canvas,
    LandscapePalette palette,
    RooftopsPalette details,
    double start,
    double bottom,
    _House house,
  ) {
    final (x0, w, eave, rise, facade, chimneyAt, lit) = house;
    final x = start + x0;
    if (chimneyAt != null) {
      final cx = start + chimneyAt;
      canvas
        ..drawRect(
          Rect.fromLTWH(cx, eave - rise - 6, 14, rise),
          Paint()..color = details.chimney,
        )
        ..drawRRect(
          RRect.fromLTRBR(
            cx - 2,
            eave - rise - 10,
            cx + 16,
            eave - rise - 4,
            const Radius.circular(2),
          ),
          Paint()..color = details.chimneyCap,
        );
    }
    canvas
      ..drawRect(
        Rect.fromLTRB(x, eave, x + w, bottom),
        Paint()
          ..color = switch (facade) {
            _Facade.peach => details.peachFacade,
            _Facade.blue => details.blueFacade,
            _Facade.lilac => details.lilacFacade,
          },
      )
      ..drawPath(
        Path()..addPolygon([
          Offset(x - 7, eave + 2),
          Offset(x + w / 2, eave - rise),
          Offset(x + w + 7, eave + 2),
        ], true),
        Paint()..color = palette.mid,
      );
    final frame = Paint()
      ..color = details.frame
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final bars = Paint()
      ..color = details.frame
      ..strokeWidth = 1.6;
    final count = (w / _windowSpacing).floor().clamp(1, 9);
    final gap = w / count;
    for (var k = 0; k < count; k++) {
      final pane = Rect.fromLTWH(
        x + gap * k + gap / 2 - _windowWidth / 2,
        eave + 14,
        _windowWidth,
        _windowHeight,
      );
      final rounded = RRect.fromRectAndRadius(pane, const Radius.circular(3));
      canvas
        ..drawRRect(
          rounded,
          Paint()..color = lit.contains(k) ? details.litWindow : details.glass,
        )
        ..drawRRect(rounded, frame)
        ..drawLine(pane.topCenter, pane.bottomCenter, bars)
        ..drawLine(pane.centerLeft, pane.centerRight, bars);
    }
  }

  /// A big roof just behind the wall (copy at [start]) added to [roofs]: a
  /// trapezoid from its [_Roof] top down behind the [wall], and its rows of
  /// scalloped tiles added to [tiles].
  static void _nearRoof(
    Path roofs,
    Path tiles,
    double start,
    double wall,
    _Roof roof,
  ) {
    final (x0, x1, top) = roof;
    roofs.addPolygon([
      Offset(start + x0, wall + 2),
      Offset(start + x0 + _hip, top),
      Offset(start + x1 - _hip, top),
      Offset(start + x1, wall + 2),
    ], true);
    for (var y = top + 10; y < wall; y += 11) {
      // The rows widen down the slope, a little inside its edges.
      final inset = _hip * (1 - (y - top) / (wall - top)) + 4;
      final from = start + x0 + inset;
      final to = start + x1 - inset;
      tiles.moveTo(from, y);
      for (var x = from; x + _tileWidth <= to; x += _tileWidth) {
        tiles.relativeQuadraticBezierTo(_tileWidth / 2, 6, _tileWidth, 0);
      }
    }
  }

  static const double _wideWidth = 800;
  static const double _tallWidth = 360;

  /// The houses' windows: about one every [_windowSpacing] of facade.
  static const double _windowSpacing = 30;
  static const double _windowWidth = 16;
  static const double _windowHeight = 20;

  /// How far in the near roofs' tops are from their feet, and how wide a
  /// tile is.
  static const double _hip = 28;
  static const double _tileWidth = 14;

  /// The far edge of the top of the wall, and its joints: where the first
  /// is, how far apart, and how much they lean towards the viewer.
  static const double _edge = 6;
  static const double _jointStart = 50;
  static const double _jointGap = 100;
  static const double _jointLean = 6;
}

/// What a building of the far city has on top.
enum _Top { flat, gable, spire }

/// The colour of a house's facade.
enum _Facade { peach, blue, lilac }

/// A building of the far city: where its left side is, its top, its width
/// and what it has on top.
typedef _Building = (double x, double top, double width, _Top roof);

/// A house of the middle row: its left side, its width, the height of its
/// eaves, how high its roof rises, its facade, where its chimney is (if it
/// has one) and which of its windows glow at night (counted from the left).
typedef _House = (
  double x,
  double width,
  double eave,
  double rise,
  _Facade facade,
  double? chimney,
  Set<int> lit,
);

/// A big roof behind the wall: its feet, left and right, and its top.
typedef _Roof = (double left, double right, double top);

/// A chimney of the near roofs: its left side, its top and its width.
typedef _Chimney = (double x, double top, double width);

/// The shapes of one city scene, in its own coordinates.
typedef _City = ({
  double farBase,
  List<_Building> far,
  double houseBottom,
  List<_House> houses,
  List<_Chimney> chimneys,
  List<_Roof> roofs,
  double wall,
});

/// 800 × 450, for landscape areas.
const _City _wide = (
  farBase: 300,
  far: [
    (14, 238, 64, _Top.flat),
    (84, 256, 50, _Top.gable),
    (146, 214, 34, _Top.spire),
    (190, 248, 78, _Top.flat),
    (276, 232, 54, _Top.gable),
    (340, 262, 66, _Top.flat),
    (414, 222, 40, _Top.spire),
    (464, 246, 74, _Top.flat),
    (546, 236, 58, _Top.gable),
    (612, 258, 62, _Top.flat),
    (682, 228, 48, _Top.gable),
    (738, 250, 52, _Top.flat),
  ],
  houseBottom: 420,
  houses: [
    (14, 92, 318, 40, _Facade.peach, 62, {1}),
    (116, 78, 338, 32, _Facade.blue, null, <int>{}),
    (206, 108, 312, 46, _Facade.lilac, 250, {0, 2}),
    (326, 82, 332, 36, _Facade.peach, null, {1}),
    (420, 100, 316, 42, _Facade.blue, 470, {1}),
    (532, 88, 336, 34, _Facade.lilac, null, <int>{}),
    (632, 122, 312, 44, _Facade.peach, 700, {0, 2}),
  ],
  chimneys: [(196, 326, 18), (476, 338, 16), (706, 322, 20)],
  roofs: [(24, 262, 358), (318, 560, 368), (606, 792, 354)],
  wall: 402,
);

/// 360 × 640, for portrait areas.
const _City _tall = (
  farBase: 500,
  far: [
    (8, 430, 52, _Top.flat),
    (66, 452, 40, _Top.gable),
    (112, 412, 28, _Top.spire),
    (146, 444, 62, _Top.flat),
    (214, 428, 44, _Top.gable),
    (264, 456, 50, _Top.flat),
    (318, 424, 36, _Top.spire),
  ],
  houseBottom: 610,
  houses: [
    (10, 92, 520, 38, _Facade.peach, 60, {1}),
    (112, 80, 536, 32, _Facade.blue, null, <int>{}),
    (202, 72, 524, 34, _Facade.lilac, 246, {0}),
    (282, 68, 540, 30, _Facade.peach, null, {1}),
  ],
  chimneys: [(130, 536, 16), (300, 540, 16)],
  roofs: [(14, 170, 566), (196, 346, 572)],
  wall: 600,
);
