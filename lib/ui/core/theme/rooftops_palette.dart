import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/landscape_details.dart';

/// The colours only the kitten's city rooftops have (plan 009, HU-02), by
/// day or by night, or a blend of both ([lerpTo]): the windows of the far
/// city, the facades and windows of the houses, the near roofs and their
/// tiles, the chimneys and the far edge of the wall. The rest (sky, far
/// city, the houses' roofs, the top of the wall) is in the
/// `LandscapePalette` that holds it.
class RooftopsPalette extends LandscapeDetails {
  const new({
    required this.farWindow,
    required this.peachFacade,
    required this.blueFacade,
    required this.lilacFacade,
    required this.glass,
    required this.litWindow,
    required this.frame,
    required this.nearRoof,
    required this.tile,
    required this.chimney,
    required this.chimneyCap,
    required this.wallEdge,
  });

  /// This at 0, [other] (of the same landscape) at 1, every colour in
  /// between.
  @override
  RooftopsPalette lerpTo(LandscapeDetails other, double t) {
    final b = other as RooftopsPalette;
    if (t <= 0) return this;
    if (t >= 1) return b;
    Color mix(Color x, Color y) => Color.lerp(x, y, t)!;
    return RooftopsPalette(
      farWindow: mix(farWindow, b.farWindow),
      peachFacade: mix(peachFacade, b.peachFacade),
      blueFacade: mix(blueFacade, b.blueFacade),
      lilacFacade: mix(lilacFacade, b.lilacFacade),
      glass: mix(glass, b.glass),
      litWindow: mix(litWindow, b.litWindow),
      frame: mix(frame, b.frame),
      nearRoof: mix(nearRoof, b.nearRoof),
      tile: mix(tile, b.tile),
      chimney: mix(chimney, b.chimney),
      chimneyCap: mix(chimneyCap, b.chimneyCap),
      wallEdge: mix(wallEdge, b.wallEdge),
    );
  }

  /// The little windows of the far city, a shade off its buildings.
  final Color farWindow;

  /// The facades of the houses, in turn.
  final Color peachFacade;
  final Color blueFacade;
  final Color lilacFacade;

  /// The houses' windows: their glass, and the glass of the ones that glow
  /// at night ([glass] by day, a warm light by night: they light up with
  /// the night's fade, never flicker), and their frames.
  final Color glass;
  final Color litWindow;
  final Color frame;

  /// The big roofs just behind the wall, and their rows of tiles.
  final Color nearRoof;
  final Color tile;

  /// The chimneys and their caps.
  final Color chimney;
  final Color chimneyCap;

  /// The far edge of the top of the wall and the joints of its stones.
  final Color wallEdge;
}
