import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/fox_landscape_colors.dart';
import 'package:noisyclass/ui/core/theme/ice_floe_palette.dart';
import 'package:noisyclass/ui/core/theme/landscape_palette.dart';

/// Colours of the polar ice floe of the "Little penguin" theme (plan 010,
/// HU-04), as in the sketch the user approved on 2026-12-12: the fox's sky
/// over pale far peaks and bigger, darker near ones, all snowy, a still sea
/// with glints and icebergs, and the pale ice the penguin walks on; day in
/// the light theme, night in the dark one. Decorative: it carries no
/// information, and whatever is read over it sits on glass (tested). The
/// light theme's night while the penguin sleeps goes as far as the fox's
/// ([FoxLandscapeColors.sleepNight]). The penguin's dark outline and light
/// body together read 3:1 on every colour here all through the fade, not
/// only where it rests (see penguin_landscape_colors_test.dart).
abstract final class PenguinLandscapeColors {
  static const LandscapePalette day = LandscapePalette(
    skyTop: Color(0xFFBFE6FF),
    skyBottom: Color(0xFFFFF1DC),
    orb: Color(0xFFFFD36B),
    glow: Color(0x59FFE7A3),
    cloud: Color(0xFFFFFFFF),
    far: Color(0xFFD7DEF3),
    snow: Color(0xFFFFFFFF),
    mid: Color(0xFFA9C0E4),
    meadow: Color(0xFFEEF4FB),
    // No flowers on the ice: the ice's own colour.
    flower: Color(0xFFEEF4FB),
    flowerCentre: Color(0xFFEEF4FB),
    stars: 0,
    details: IceFloePalette(
      sea: Color(0xFF8CC0E6),
      glint: Color(0xFFDDF0FC),
      icebergShade: Color(0xFFC4D8EF),
      iceEdge: Color(0xFFCADDF1),
    ),
  );

  static const LandscapePalette night = LandscapePalette(
    skyTop: Color(0xFF18214A),
    skyBottom: Color(0xFF38457E),
    orb: Color(0xFFFFF1C2),
    glow: Color(0x26FFF1C2),
    cloud: Color(0xFF5A6499),
    far: Color(0xFF41427A),
    snow: Color(0xFFA9B3D6),
    mid: Color(0xFF2B3866),
    meadow: Color(0xFF56658F),
    flower: Color(0xFF56658F),
    flowerCentre: Color(0xFF56658F),
    stars: 1,
    details: IceFloePalette(
      sea: Color(0xFF1B2C55),
      glint: Color(0xFF4A6596),
      icebergShade: Color(0xFF6E7BA6),
      iceEdge: Color(0xFF3A4872),
    ),
  );
}
