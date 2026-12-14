import 'dart:ui';

/// The colours of the Little panda's sheet (plan 017, HU-01), from the
/// sketch the user approved on 2026-12-14: classic white and black, the
/// patches a touch lighter than the outline so that it shows on the black
/// legs, and the far legs and ear a shade darker. [outline] or [body]
/// stands out ≥ 3:1 on every colour of its bamboo forest, by day, at the
/// sleeping night and by night.
///
/// They live here and not in `lib/ui/core/theme/`: the app never draws the
/// panda, it only reads its sheet.
abstract final class PandaSheetColors {
  /// Near black: the outline of the whole figure, its nose and its mouth.
  static const Color outline = Color(0xFF1F1B1D);

  /// The white fur.
  static const Color body = Color(0xFFFBF9F5);

  /// The black patches: shoulder band, legs, ears and eye patch.
  static const Color patch = Color(0xFF363133);

  /// The far legs and far ear, a shade darker.
  static const Color patchFar = Color(0xFF242022);

  /// The pupil, a near black of its own (the panda test finds the eyes by
  /// it).
  static const Color eye = Color(0xFF1A1517);

  /// The white of the eye over its patch, its shine, and the closed eye.
  static const Color eyeWhite = Color(0xFFFFFFFF);

  /// The near cheek, a little see-through.
  static const Color blush = Color(0xCCFF9AA8);
  static const Color tongue = Color(0xFFFF7A93);
  static const Color tear = Color(0xFF8FD3FF);

  /// The bamboo cane it eats.
  static const Color bamboo = Color(0xFF8CC46A);
  static const Color bambooNode = Color(0xFF5E9A4A);
  static const Color bambooLeaf = Color(0xFFA6D98A);
}
