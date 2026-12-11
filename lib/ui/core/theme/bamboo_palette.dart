import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/landscape_details.dart';

/// The colours only the panda's bamboo forest has (plan 008, HU-02), by day
/// or by night, or a blend of both ([lerpTo]): its canes in three layers,
/// their nodes and leaves, its rocks and its bushes. The rest (sky, hills,
/// ground) is in the `LandscapePalette` that holds it.
class BambooPalette extends LandscapeDetails {
  const new({
    required this.caneFar,
    required this.caneMid,
    required this.caneNear,
    required this.node,
    required this.leaf,
    required this.rock,
    required this.rockShade,
    required this.bush,
  });

  /// This at 0, [other] (of the same landscape) at 1, every colour in
  /// between.
  @override
  BambooPalette lerpTo(LandscapeDetails other, double t) {
    final b = other as BambooPalette;
    if (t <= 0) return this;
    if (t >= 1) return b;
    Color mix(Color x, Color y) => Color.lerp(x, y, t)!;
    return BambooPalette(
      caneFar: mix(caneFar, b.caneFar),
      caneMid: mix(caneMid, b.caneMid),
      caneNear: mix(caneNear, b.caneNear),
      node: mix(node, b.node),
      leaf: mix(leaf, b.leaf),
      rock: mix(rock, b.rock),
      rockShade: mix(rockShade, b.rockShade),
      bush: mix(bush, b.bush),
    );
  }

  /// The canes: pale and thin on the far hills (their leaves too, no
  /// detail), in clumps on the middle hills, big at the front edges.
  final Color caneFar;
  final Color caneMid;
  final Color caneNear;

  /// The nodes and the leaves of the middle and front canes.
  final Color node;
  final Color leaf;

  /// The rocks on the ground, lit and their shaded foot.
  final Color rock;
  final Color rockShade;

  /// The bushes on the hills and the ground.
  final Color bush;
}
