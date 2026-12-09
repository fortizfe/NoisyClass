import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/landscape_details.dart';

/// The colours only the bunny's carrot meadow has (plan 003, HU-02), by day
/// or by night, or a blend of both ([lerpTo]): its carrots, its burrow and
/// its tufts of grass. The rest (sky, hills, daisies) is in the
/// `LandscapePalette` that holds it.
class MeadowPalette extends LandscapeDetails {
  const new({
    required this.carrot,
    required this.carrotLine,
    required this.leaf,
    required this.burrow,
    required this.burrowRim,
    required this.tuft,
    required this.blossom,
  });

  /// This at 0, [other] (of the same landscape) at 1, every colour in
  /// between.
  @override
  MeadowPalette lerpTo(LandscapeDetails other, double t) {
    final b = other as MeadowPalette;
    if (t <= 0) return this;
    if (t >= 1) return b;
    Color mix(Color x, Color y) => Color.lerp(x, y, t)!;
    return MeadowPalette(
      carrot: mix(carrot, b.carrot),
      carrotLine: mix(carrotLine, b.carrotLine),
      leaf: mix(leaf, b.leaf),
      burrow: mix(burrow, b.burrow),
      burrowRim: mix(burrowRim, b.burrowRim),
      tuft: mix(tuft, b.tuft),
      blossom: mix(blossom, b.blossom),
    );
  }

  /// A carrot poking out of the ground, its little lines and its leaves.
  final Color carrot;
  final Color carrotLine;
  final Color leaf;

  /// The dark hole of the burrow and the mound of earth around it.
  final Color burrow;
  final Color burrowRim;

  /// The tufts of grass.
  final Color tuft;

  /// The small pink flowers between the daisies.
  final Color blossom;
}
