import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/bamboo_palette.dart';
import 'package:noisyclass/ui/core/theme/fox_landscape_colors.dart';
import 'package:noisyclass/ui/core/theme/landscape_palette.dart';

/// Colours of the bamboo forest of the "Little panda" theme (plan 008,
/// HU-02), as in the sketch the user approved on 2026-12-11: the fox's sky
/// over soft green hills, with canes in three layers, rocks and bushes; day
/// in the light theme, night in the dark one. Decorative: it carries no
/// information, and whatever is read over it sits on glass (tested). The
/// light theme's night while the panda sleeps goes as far as the fox's
/// ([FoxLandscapeColors.sleepNight]).
abstract final class PandaLandscapeColors {
  static const LandscapePalette day = LandscapePalette(
    skyTop: Color(0xFFBFE6FF),
    skyBottom: Color(0xFFFFF1DC),
    orb: Color(0xFFFFD36B),
    glow: Color(0x59FFE7A3),
    cloud: Color(0xFFFFFFFF),
    far: Color(0xFFD3E8C6),
    // No snow and no flowers in the forest: its hills' and ground's own
    // colours.
    snow: Color(0xFFD3E8C6),
    mid: Color(0xFFAFD99A),
    meadow: Color(0xFFC4E3A4),
    flower: Color(0xFFC4E3A4),
    flowerCentre: Color(0xFFC4E3A4),
    stars: 0,
    details: BambooPalette(
      caneFar: Color(0xFFD6EBC4),
      caneMid: Color(0xFF9ECB7F),
      caneNear: Color(0xFF6EAD56),
      node: Color(0xFF4E8C45),
      leaf: Color(0xFF84BF66),
      rock: Color(0xFFCFC9C0),
      rockShade: Color(0xFFADA69C),
      bush: Color(0xFF8DC271),
    ),
  );

  static const LandscapePalette night = LandscapePalette(
    skyTop: Color(0xFF18214A),
    skyBottom: Color(0xFF38457E),
    orb: Color(0xFFFFF1C2),
    glow: Color(0x26FFF1C2),
    cloud: Color(0xFF5A6499),
    far: Color(0xFF32466A),
    snow: Color(0xFF32466A),
    mid: Color(0xFF2F5B5E),
    meadow: Color(0xFF2E4F3F),
    flower: Color(0xFF2E4F3F),
    flowerCentre: Color(0xFF2E4F3F),
    stars: 1,
    details: BambooPalette(
      caneFar: Color(0xFF3C566E),
      caneMid: Color(0xFF345D53),
      caneNear: Color(0xFF2E5945),
      node: Color(0xFF23453A),
      leaf: Color(0xFF3A6A50),
      rock: Color(0xFF565B70),
      rockShade: Color(0xFF45495B),
      bush: Color(0xFF345D48),
    ),
  );
}
