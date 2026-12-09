import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/landscape_details.dart';

/// The colours only the elephant's savanna has (plan 004, HU-03), by day or
/// by night, or a blend of both ([lerp]): its acacias, its bushes and dry
/// tufts, and its waterhole. The rest (sky, hills, ground) is in the
/// `LandscapePalette` that holds it.
class SavannaPalette extends LandscapeDetails {
  const new({
    required this.trunk,
    required this.canopy,
    required this.canopyShade,
    required this.bush,
    required this.bushShade,
    required this.tuft,
    required this.shore,
    required this.water,
    required this.ripple,
  });

  /// [a] at 0, [b] at 1, every colour in between.
  // A static `lerp`, like Color.lerp and the rest of Flutter's.
  // ignore: prefer_constructors_over_static_methods
  static SavannaPalette lerp(SavannaPalette a, SavannaPalette b, double t) {
    if (t <= 0) return a;
    if (t >= 1) return b;
    Color mix(Color x, Color y) => Color.lerp(x, y, t)!;
    return SavannaPalette(
      trunk: mix(a.trunk, b.trunk),
      canopy: mix(a.canopy, b.canopy),
      canopyShade: mix(a.canopyShade, b.canopyShade),
      bush: mix(a.bush, b.bush),
      bushShade: mix(a.bushShade, b.bushShade),
      tuft: mix(a.tuft, b.tuft),
      shore: mix(a.shore, b.shore),
      water: mix(a.water, b.water),
      ripple: mix(a.ripple, b.ripple),
    );
  }

  @override
  LandscapeDetails lerpTo(LandscapeDetails other, double t) =>
      other is SavannaPalette ? lerp(this, other, t) : (t < 0.5 ? this : other);

  /// An acacia: its trunk and branches, its flat crown and the crown's
  /// shaded underside.
  final Color trunk;
  final Color canopy;
  final Color canopyShade;

  /// The bushes on the golden hills, lit and in shade.
  final Color bush;
  final Color bushShade;

  /// The tufts of dry grass on the ground.
  final Color tuft;

  /// The waterhole: its sandy shore, the still water and its ripples.
  final Color shore;
  final Color water;
  final Color ripple;
}
