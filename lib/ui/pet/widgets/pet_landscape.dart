import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/landscape_palette.dart';
import 'package:noisyclass/ui/pet/widgets/landscape_scenery.dart';
import 'package:noisyclass/ui/pet/widgets/snowfall.dart';

/// A pet's own landscape: its [scenery] of hills, and its palettes by
/// [day] (light theme) and by [night] (dark theme, and where the light
/// theme goes while the pet sleeps), and, if it snows there, its
/// [snowfall] (plan 019, HU-02). The sky, the sun and the moon, and how
/// they live, are the same for every pet.
@immutable
class PetLandscape {
  const new({
    required this.scenery,
    required this.day,
    required this.night,
    this.snowfall,
  });

  final LandscapeScenery scenery;
  final LandscapePalette day;
  final LandscapePalette night;

  /// The falling snow, in the palette's `snow`; none where it does not
  /// snow.
  final Snowfall? snowfall;

  /// [day] at 0, [night] at 1, in between for the fades.
  LandscapePalette palette(double night) =>
      LandscapePalette.lerp(day, this.night, night);
}
