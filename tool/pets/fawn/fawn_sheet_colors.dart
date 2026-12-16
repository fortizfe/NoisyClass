import 'dart:ui';

/// The colours of the Little fawn's sheet (plan 019, HU-01), from the
/// sketch the user approved on 2026-12-15: a light fawn with white spots
/// and a cream belly, little light-wood antlers, a Santa hat with its
/// white fur and tiny bell, and holly on the near antler. [outline] or
/// [body] stands out ≥ 3:1 on every colour of its snowy forest (plan 019,
/// HU-02) all through the fade from day to night, as it did on the fox
/// mountains: the two cover every luminance. A darker fawn left a band of
/// mid tones (the hills fading at the sleeping night) where neither did.
///
/// They live here and not in `lib/ui/core/theme/`: the app never draws the
/// fawn, it only reads its sheet.
abstract final class FawnSheetColors {
  /// Almost black brown: the outline of the whole figure and its mouth.
  static const Color outline = Color(0xFF26140A);

  /// The light fawn fur.
  static const Color body = Color(0xFFF0B57A);

  /// The far legs and far ear, a shade darker.
  static const Color bodyFar = Color(0xFFDDA066);

  /// The white spots on its back.
  static const Color spot = Color(0xFFFFFAF2);

  /// Its belly, muzzle and the underside of its tail.
  static const Color cream = Color(0xFFFFEBD2);

  /// Its hooves.
  static const Color hoof = Color(0xFF6B4426);

  /// The near antler and the far one, a shade darker.
  static const Color antler = Color(0xFFEAD3A6);
  static const Color antlerFar = Color(0xFFCFB386);

  static const Color innerEar = Color(0xFFFFB3BE);
  static const Color nose = Color(0xFF3A2216);

  /// Its eye; nothing else is this colour.
  static const Color eye = Color(0xFF2A1A12);
  static const Color shine = Color(0xFFFFFFFF);

  /// The near cheek, a little see-through.
  static const Color blush = Color(0xCCFF9AA8);
  static const Color tongue = Color(0xFFFF7A93);
  static const Color tear = Color(0xFF8FD3FF);

  /// The Santa hat, its white fur (band and pompom) and its tiny bell.
  static const Color hat = Color(0xFFE0393E);
  static const Color fur = Color(0xFFFFFDF8);
  static const Color bell = Color(0xFFF5C542);

  /// The holly on its near antler: leaves and berries.
  static const Color holly = Color(0xFF2E8B4A);
  static const Color berry = Color(0xFFD62839);

  /// The snow that settles on it (shake trick) and the snowflake it
  /// catches.
  static const Color snow = Color(0xFFFFFFFF);
}
