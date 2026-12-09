import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/fox_landscape_colors.dart';
import 'package:noisyclass/ui/core/theme/landscape_palette.dart';
import 'package:noisyclass/ui/core/theme/meadow_palette.dart';

/// Colours of the carrot meadow of the "Little bunny" theme (plan 003,
/// HU-02), as in the sketch the user approved on 2026-12-09: the fox's sky
/// over soft green hills, with a burrow, carrots, daisies and tufts of
/// grass; day in the light theme, night in the dark one. Decorative: it
/// carries no information, and whatever is read over it sits on glass
/// (tested). The light theme's night while the bunny sleeps goes as far as
/// the fox's ([FoxLandscapeColors.sleepNight]).
///
/// Two tones are a little off the sketch, for contrast: the burrow (lighter
/// by night, so the light theme's glass keeps its secondary text at 4.5:1
/// over it while the bunny sleeps) and the carrots' lines and leaves (darker
/// by day) and the pink flowers by night (darker), so the bunny reads 3:1
/// over them.
abstract final class BunnyLandscapeColors {
  static const LandscapePalette day = LandscapePalette(
    skyTop: Color(0xFFBFE6FF),
    skyBottom: Color(0xFFFFF1DC),
    orb: Color(0xFFFFD36B),
    glow: Color(0x59FFE7A3),
    cloud: Color(0xFFFFFFFF),
    far: Color(0xFFCBE9D2),
    // No snow on the meadow's hills: the far hills' own colour.
    snow: Color(0xFFCBE9D2),
    mid: Color(0xFFA6DDA0),
    meadow: Color(0xFFC6EDA8),
    // Daisies: white petals, a yellow heart.
    flower: Color(0xFFFFFFFF),
    flowerCentre: Color(0xFFFFD36B),
    stars: 0,
    details: MeadowPalette(
      carrot: Color(0xFFFF9A3C),
      carrotLine: Color(0xFFCF6A1E),
      leaf: Color(0xFF449E4C),
      burrow: Color(0xFF7A5544),
      burrowRim: Color(0xFFD3AE88),
      tuft: Color(0xFF93CF86),
      blossom: Color(0xFFFFB3C7),
    ),
  );

  static const LandscapePalette night = LandscapePalette(
    skyTop: Color(0xFF18214A),
    skyBottom: Color(0xFF38457E),
    orb: Color(0xFFFFF1C2),
    glow: Color(0x26FFF1C2),
    cloud: Color(0xFF5A6499),
    far: Color(0xFF2D4B5E),
    snow: Color(0xFF2D4B5E),
    mid: Color(0xFF2B5448),
    meadow: Color(0xFF2E4F3F),
    flower: Color(0xFFC9C6E0),
    flowerCentre: Color(0xFFD9C27A),
    stars: 1,
    details: MeadowPalette(
      carrot: Color(0xFFB8743C),
      carrotLine: Color(0xFF94592A),
      leaf: Color(0xFF3E7A52),
      burrow: Color(0xFF40363E),
      burrowRim: Color(0xFF66525C),
      tuft: Color(0xFF3D6A50),
      blossom: Color(0xFF6E5F99),
    ),
  );
}
