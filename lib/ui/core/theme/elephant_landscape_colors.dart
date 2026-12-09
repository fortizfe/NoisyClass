import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/fox_landscape_colors.dart';
import 'package:noisyclass/ui/core/theme/landscape_palette.dart';
import 'package:noisyclass/ui/core/theme/savanna_palette.dart';

/// Colours of the savanna of the "Little elephant" theme (plan 004, HU-03),
/// as in the sketch the user approved on 2026-12-09: the fox's sky over
/// soft golden hills, with acacias, bushes, dry tufts and a waterhole; day
/// in the light theme, night in the dark one. Decorative: it carries no
/// information, and whatever is read over it sits on glass (tested). The
/// light theme's night while the elephant sleeps goes as far as the fox's
/// ([FoxLandscapeColors.sleepNight]).
abstract final class ElephantLandscapeColors {
  static const LandscapePalette day = LandscapePalette(
    skyTop: Color(0xFFBFE6FF),
    skyBottom: Color(0xFFFFF1DC),
    orb: Color(0xFFFFD36B),
    glow: Color(0x59FFE7A3),
    cloud: Color(0xFFFFFFFF),
    far: Color(0xFFEFD3B4),
    // No snow and no flowers on the savanna: its hills' and ground's own
    // colours.
    snow: Color(0xFFEFD3B4),
    mid: Color(0xFFF2D98F),
    meadow: Color(0xFFE8C77A),
    flower: Color(0xFFE8C77A),
    flowerCentre: Color(0xFFE8C77A),
    stars: 0,
    details: SavannaPalette(
      trunk: Color(0xFF8A6346),
      canopy: Color(0xFF9CC47A),
      canopyShade: Color(0xFF84B265),
      bush: Color(0xFFA9C97A),
      bushShade: Color(0xFF8FB466),
      tuft: Color(0xFFC9A55A),
      shore: Color(0xFFD9B26A),
      water: Color(0xFF8FD3FF),
      ripple: Color(0xFFD6F1FF),
    ),
  );

  static const LandscapePalette night = LandscapePalette(
    skyTop: Color(0xFF18214A),
    skyBottom: Color(0xFF38457E),
    orb: Color(0xFFFFF1C2),
    glow: Color(0x26FFF1C2),
    cloud: Color(0xFF5A6499),
    far: Color(0xFF463F78),
    snow: Color(0xFF463F78),
    mid: Color(0xFF5B5272),
    meadow: Color(0xFF5C5246),
    flower: Color(0xFF5C5246),
    flowerCentre: Color(0xFF5C5246),
    stars: 1,
    details: SavannaPalette(
      trunk: Color(0xFF3E3036),
      canopy: Color(0xFF3E5A4A),
      canopyShade: Color(0xFF334B3E),
      bush: Color(0xFF3E5848),
      bushShade: Color(0xFF33493C),
      tuft: Color(0xFF4A4238),
      shore: Color(0xFF4C4440),
      water: Color(0xFF3F5F8F),
      ripple: Color(0xFF8FA6D6),
    ),
  );
}
