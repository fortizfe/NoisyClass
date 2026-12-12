import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/fox_landscape_colors.dart';
import 'package:noisyclass/ui/core/theme/landscape_palette.dart';
import 'package:noisyclass/ui/core/theme/rooftops_palette.dart';

/// Colours of the city rooftops of the "Kitten" theme (plan 009, HU-02), as
/// in the sketch the user approved on 2026-12-11: the fox's sky over a pale
/// far city, houses with facades, windows and chimneys, tiled roofs and the
/// top of the wall the kitten walks on; day in the light theme, night in
/// the dark one, with some windows lit warm. Decorative: it carries no
/// information, and whatever is read over it sits on glass (tested). The
/// light theme's night while the kitten sleeps goes as far as the fox's
/// ([FoxLandscapeColors.sleepNight]). The night colours are dark enough for
/// the kitten's fur to read 3:1 on them at that sleep night too (the sketch's
/// were not). During the few seconds of the fade itself, as on every pet's
/// landscape, there is a moment when neither the fur nor the outline reaches
/// 3:1 (see kitten_landscape_colors_test.dart).
abstract final class KittenLandscapeColors {
  static const LandscapePalette day = LandscapePalette(
    skyTop: Color(0xFFBFE6FF),
    skyBottom: Color(0xFFFFF1DC),
    orb: Color(0xFFFFD36B),
    glow: Color(0x59FFE7A3),
    cloud: Color(0xFFFFFFFF),
    far: Color(0xFFDCD6EF),
    // No snow and no flowers in the city: the far city's and the wall's
    // own colours.
    snow: Color(0xFFDCD6EF),
    mid: Color(0xFFA9BDE3),
    meadow: Color(0xFFEEE2D2),
    flower: Color(0xFFEEE2D2),
    flowerCentre: Color(0xFFEEE2D2),
    stars: 0,
    details: RooftopsPalette(
      farWindow: Color(0xFFE8E3F6),
      peachFacade: Color(0xFFFBE6D4),
      blueFacade: Color(0xFFE3EEF7),
      lilacFacade: Color(0xFFF2E4F4),
      glass: Color(0xFFC9DFF2),
      litWindow: Color(0xFFC9DFF2),
      frame: Color(0xFFB9A9C9),
      nearRoof: Color(0xFFE9ABA4),
      tile: Color(0xFFD48F89),
      chimney: Color(0xFFD9B4A6),
      chimneyCap: Color(0xFFB98F82),
      wallEdge: Color(0xFFD5C3AE),
    ),
  );

  static const LandscapePalette night = LandscapePalette(
    skyTop: Color(0xFF18214A),
    skyBottom: Color(0xFF38457E),
    orb: Color(0xFFFFF1C2),
    glow: Color(0x26FFF1C2),
    cloud: Color(0xFF5A6499),
    far: Color(0xFF2C3767),
    snow: Color(0xFF2C3767),
    mid: Color(0xFF3C4D7E),
    meadow: Color(0xFF4C476D),
    flower: Color(0xFF4C476D),
    flowerCentre: Color(0xFF4C476D),
    stars: 1,
    details: RooftopsPalette(
      farWindow: Color(0xFF3A4578),
      peachFacade: Color(0xFF3F4573),
      blueFacade: Color(0xFF384672),
      lilacFacade: Color(0xFF454172),
      glass: Color(0xFF353F6E),
      litWindow: Color(0xFFFFD98A),
      frame: Color(0xFF3A3766),
      nearRoof: Color(0xFF5B4C7C),
      tile: Color(0xFF4C3F6C),
      chimney: Color(0xFF4C456F),
      chimneyCap: Color(0xFF4A4468),
      wallEdge: Color(0xFF3F3B5E),
    ),
  );
}
