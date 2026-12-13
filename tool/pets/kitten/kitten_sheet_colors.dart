import 'dart:ui';

/// The colours of the Kitten's sheet (plan 011, HU-07), from the sketch the
/// user approved on 2026-12-13: the kitten's colours of plan 009, with a
/// darker orange for the far legs and ear. [outline] or [body] stands out
/// ≥ 3:1 on every colour of its rooftops, by day, at the sleeping night and
/// by night.
///
/// They live here and not in `lib/ui/core/theme/`: the app never draws the
/// kitten, it only reads its sheet.
abstract final class KittenSheetColors {
  /// Warm dark brown: the outline of the whole figure and its whiskers.
  static const Color outline = Color(0xFF4B2A19);

  /// The orange tabby fur.
  static const Color body = Color(0xFFFDBA74);

  /// The far legs and far ear, a darker orange.
  static const Color bodyFar = Color(0xFFF0A862);

  /// Its stripes.
  static const Color stripe = Color(0xFFE0884A);

  /// Its chest, whisker pads and paws.
  static const Color cream = Color(0xFFFFF3E2);

  static const Color eye = Color(0xFF2A1A12);
  static const Color shine = Color(0xFFFFFFFF);

  /// The near cheek, a little see-through.
  static const Color blush = Color(0xCCFF9AA8);
  static const Color innerEar = Color(0xFFFF9AA8);
  static const Color nose = Color(0xFFF27C8E);

  /// The lines of the mouth and the inside of an open mouth.
  static const Color mouth = Color(0xFFB5485C);
  static const Color tongue = Color(0xFFFF7A93);
  static const Color tear = Color(0xFF8FD3FF);

  /// Its ball of yarn and the yarn's strands.
  static const Color yarn = Color(0xFF7FB2F0);
  static const Color yarnStrand = Color(0xFF3F79C2);
}
