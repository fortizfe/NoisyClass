import 'package:material_ui/material_ui.dart';

/// Colours of the panda of the "Little panda" theme (plan 008, HU-01), as
/// in the sketch the user approved on 2026-12-11: a classic kawaii panda,
/// off-white with warm charcoal (not black) patches, ears, legs and
/// shoulder band, and pink cheeks. Decorative: the panda carries no
/// information (the meter does); its [outline] or its [fur] lets its
/// silhouette read 3:1 on its landscape, by day and by night (tested).
abstract final class PandaArtColors {
  static const Color fur = Color(0xFFF8F3EC);

  /// Eye patches, ears, legs and the shoulder band.
  static const Color patch = Color(0xFF4A4145);

  /// The contour of every shape, the nose and the mouth.
  static const Color outline = Color(0xFF2B2427);
  static const Color eye = Color(0xFF1A1517);

  /// The shine of the eyes, and the happy and sleeping eyes drawn on the
  /// patches: it stands out on them.
  static const Color eyeShine = Color(0xFFFFFFFF);
  static const Color blush = Color(0xBFFF9AA8);

  /// Its own bamboo stalk (eating): the cane, its nodes and its leaves.
  static const Color bamboo = Color(0xFF8CC46A);
  static const Color bambooNode = Color(0xFF5E9A4A);
  static const Color bambooLeaf = Color(0xFFA6D98A);
  static const Color tear = Color(0xFF8FD3FF);

  /// The "z" of the sleeping panda: a grey that reads on light and dark.
  static const Color snore = Color(0xFF8E8E93);
}
