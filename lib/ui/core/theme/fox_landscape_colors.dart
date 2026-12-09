import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/landscape_palette.dart';

/// Colours of the mountain landscape of the "Little fox" theme (plan 002,
/// HU-03), as in the sketch the user approved on 2026-12-09: day in the
/// light theme, night in the dark one. Decorative: it carries no
/// information, and whatever is read over it sits on glass (tested).
abstract final class FoxLandscapeColors {
  static const LandscapePalette day = LandscapePalette(
    skyTop: Color(0xFFBFE6FF),
    skyBottom: Color(0xFFFFF1DC),
    orb: Color(0xFFFFD36B),
    glow: Color(0x59FFE7A3),
    cloud: Color(0xFFFFFFFF),
    far: Color(0xFFCDBDF0),
    snow: Color(0xFFFFFFFF),
    mid: Color(0xFFA9DCC6),
    meadow: Color(0xFFBDE7A2),
    flower: Color(0xFFFFB3C7),
    flowerCentre: Color(0xFFFFFFFF),
    stars: 0,
  );

  static const LandscapePalette night = LandscapePalette(
    skyTop: Color(0xFF18214A),
    skyBottom: Color(0xFF38457E),
    orb: Color(0xFFFFF1C2),
    glow: Color(0x26FFF1C2),
    cloud: Color(0xFF5A6499),
    far: Color(0xFF463F78),
    snow: Color(0xFFB8B4D9),
    mid: Color(0xFF2F5B5E),
    meadow: Color(0xFF2E4F3F),
    flower: Color(0xFF8E7FB8),
    flowerCentre: Color(0x80FFFFFF),
    stars: 1,
  );

  /// How far the light theme goes towards [night] while the fox sleeps
  /// (plan 002, HU-04): far enough for the moon, the stars and the muted
  /// hills, not so far that the secondary text of the microphone notices
  /// on the light theme's glass drops under 4.5:1 (tested).
  static const double sleepNight = 0.8;

  /// The stars, by night (they fade in with the palette's `stars`).
  static const Color star = Color(0xFFFFF3C4);

  /// The face of the sun and the moon: eyes and smile, and its cheeks.
  static const Color faceInk = Color(0xFF5B3A2E);
  static const Color cheeks = Color(0xCCFF9AA8);
}
