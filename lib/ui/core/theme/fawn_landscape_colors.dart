import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/fox_landscape_colors.dart';
import 'package:noisyclass/ui/core/theme/landscape_palette.dart';
import 'package:noisyclass/ui/core/theme/snowy_forest_palette.dart';

/// Colours of the snowy Christmas forest of the "Little fawn" theme (plan
/// 019, HU-02), as in the sketch the user approved on 2026-12-16: the
/// fox's sky over two rows of snowy firs, the snowy ground the fawn walks
/// on, a log cabin, a Christmas tree and gifts, and the falling snow (the
/// palette's `snow`); day in the light theme, night in the dark one, when
/// the tree's lights and the window glow warm and still. Decorative: it
/// carries no information, and whatever is read over it sits on glass
/// (tested). The light theme's night while the fawn sleeps goes as far as
/// the fox's ([FoxLandscapeColors.sleepNight]). The fawn's dark outline and
/// light body together read 3:1 on every colour here all through the fade
/// (see fawn_landscape_colors_test.dart).
abstract final class FawnLandscapeColors {
  static const LandscapePalette day = LandscapePalette(
    skyTop: Color(0xFFBFE6FF),
    skyBottom: Color(0xFFFFF1DC),
    orb: Color(0xFFFFD36B),
    glow: Color(0x59FFE7A3),
    cloud: Color(0xFFFFFFFF),
    far: Color(0xFF9CC3B4),
    snow: Color(0xFFFFFFFF),
    mid: Color(0xFF5E9C80),
    meadow: Color(0xFFF4F8FC),
    // No flowers in the snow: the ground's own colour.
    flower: Color(0xFFF4F8FC),
    flowerCentre: Color(0xFFF4F8FC),
    stars: 0,
    details: SnowyForestPalette(
      snowShade: Color(0xFFD6E3F0),
      trunk: Color(0xFF8A5A3B),
      christmasTree: Color(0xFF2F8A57),
      ornament: Color(0xFFD9473F),
      star: Color(0xFFF2C14E),
      lights: Color(0xFFE8D9B0),
      glow: Color(0x00FFD680),
      giftA: Color(0xFFD9473F),
      giftB: Color(0xFF4F86C6),
      ribbon: Color(0xFFF2C14E),
      wood: Color(0xFFB5774A),
      woodDark: Color(0xFF7A4A2E),
      window: Color(0xFFCFE6F5),
    ),
  );

  static const LandscapePalette night = LandscapePalette(
    skyTop: Color(0xFF18214A),
    skyBottom: Color(0xFF38457E),
    orb: Color(0xFFFFF1C2),
    glow: Color(0x26FFF1C2),
    cloud: Color(0xFF5A6499),
    far: Color(0xFF3E4C78),
    snow: Color(0xFFB4BEDF),
    mid: Color(0xFF2C4A5A),
    meadow: Color(0xFF6B7AA3),
    flower: Color(0xFF6B7AA3),
    flowerCentre: Color(0xFF6B7AA3),
    stars: 1,
    details: SnowyForestPalette(
      snowShade: Color(0xFF4A5880),
      trunk: Color(0xFF4A3448),
      christmasTree: Color(0xFF1F4F4A),
      ornament: Color(0xFF8E3A4A),
      star: Color(0xFFFFD66B),
      lights: Color(0xFFFFD27A),
      glow: Color(0x59FFD680),
      giftA: Color(0xFF7E3A52),
      giftB: Color(0xFF354E7E),
      ribbon: Color(0xFFB89A5A),
      wood: Color(0xFF5C4057),
      // Lighter than the sketch's first #3A2A3E: the glass's secondary text
      // reads 4.5:1 over it at the sleeping night.
      woodDark: Color(0xFF4A3850),
      window: Color(0xFFFFD27A),
    ),
  );
}
