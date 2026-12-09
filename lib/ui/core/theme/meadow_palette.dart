import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/landscape_details.dart';

/// The colours only the bunny's carrot meadow has (plan 003, HU-02), by day
/// or by night, or a blend of both ([lerp]): its carrots, its burrow and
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

  /// [a] at 0, [b] at 1, every colour in between.
  // A static `lerp`, like Color.lerp and the rest of Flutter's.
  // ignore: prefer_constructors_over_static_methods
  static MeadowPalette lerp(MeadowPalette a, MeadowPalette b, double t) {
    if (t <= 0) return a;
    if (t >= 1) return b;
    Color mix(Color x, Color y) => Color.lerp(x, y, t)!;
    return MeadowPalette(
      carrot: mix(a.carrot, b.carrot),
      carrotLine: mix(a.carrotLine, b.carrotLine),
      leaf: mix(a.leaf, b.leaf),
      burrow: mix(a.burrow, b.burrow),
      burrowRim: mix(a.burrowRim, b.burrowRim),
      tuft: mix(a.tuft, b.tuft),
      blossom: mix(a.blossom, b.blossom),
    );
  }

  @override
  LandscapeDetails lerpTo(LandscapeDetails other, double t) =>
      other is MeadowPalette ? lerp(this, other, t) : (t < 0.5 ? this : other);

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
