import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/landscape_details.dart';

/// The colours only the elephant's savanna has (plan 004, HU-03), by day or
/// by night, or a blend of both ([lerpTo]): its acacias, its bushes and dry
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

  /// This at 0, [other] (of the same landscape) at 1, every colour in
  /// between.
  @override
  SavannaPalette lerpTo(LandscapeDetails other, double t) {
    final b = other as SavannaPalette;
    if (t <= 0) return this;
    if (t >= 1) return b;
    Color mix(Color x, Color y) => Color.lerp(x, y, t)!;
    return SavannaPalette(
      trunk: mix(trunk, b.trunk),
      canopy: mix(canopy, b.canopy),
      canopyShade: mix(canopyShade, b.canopyShade),
      bush: mix(bush, b.bush),
      bushShade: mix(bushShade, b.bushShade),
      tuft: mix(tuft, b.tuft),
      shore: mix(shore, b.shore),
      water: mix(water, b.water),
      ripple: mix(ripple, b.ripple),
    );
  }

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
