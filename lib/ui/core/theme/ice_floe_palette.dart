import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/landscape_details.dart';

/// The colours only the penguin's polar ice floe has (plan 010, HU-04), by
/// day or by night, or a blend of both ([lerpTo]): the sea and its glints,
/// the shaded side of the icebergs and the far edge and cracks of the ice.
/// The rest (sky, mountains, their snow, the lit side of the icebergs, the
/// ice) is in the `LandscapePalette` that holds it.
class IceFloePalette extends LandscapeDetails {
  const new({
    required this.sea,
    required this.glint,
    required this.icebergShade,
    required this.iceEdge,
  });

  /// This at 0, [other] (of the same landscape) at 1, every colour in
  /// between.
  @override
  IceFloePalette lerpTo(LandscapeDetails other, double t) {
    final b = other as IceFloePalette;
    if (t <= 0) return this;
    if (t >= 1) return b;
    Color mix(Color x, Color y) => Color.lerp(x, y, t)!;
    return IceFloePalette(
      sea: mix(sea, b.sea),
      glint: mix(glint, b.glint),
      icebergShade: mix(icebergShade, b.icebergShade),
      iceEdge: mix(iceEdge, b.iceEdge),
    );
  }

  /// The still sea between the mountains and the ice.
  final Color sea;

  /// The short glints on the sea, always in the same places.
  final Color glint;

  /// The right-hand side of the icebergs, in shade.
  final Color icebergShade;

  /// The far edge of the ice floe and its cracks.
  final Color iceEdge;
}
