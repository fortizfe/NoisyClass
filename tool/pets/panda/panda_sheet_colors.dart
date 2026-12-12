import 'dart:ui';

/// The colours of the Little panda's sheet (plan 011, HU-06), from the
/// sketch the user approved on 2026-12-12: the panda's colours of plan 008,
/// with a lighter grey for the far legs and ear. [outline] or [body] stands
/// out ≥ 3:1 on every colour of its bamboo forest, by day, at the sleeping
/// night and by night.
///
/// They live here and not in `lib/ui/core/theme/`: the app never draws the
/// panda, it only reads its sheet.
abstract final class PandaSheetColors {
  /// Dark warm grey: the outline of the whole figure and its nose.
  static const Color outline = Color(0xFF2B2427);

  /// The cream fur.
  static const Color body = Color(0xFFF8F3EC);

  /// The dark patches: near ear and legs, shoulders and round the eyes.
  static const Color patch = Color(0xFF4A4145);

  /// The far legs and far ear, a lighter grey.
  static const Color patchFar = Color(0xFF5E5559);

  static const Color eye = Color(0xFF1A1517);
  static const Color shine = Color(0xFFFFFFFF);

  /// A soft ring round the eyes, so they read inside the dark patches.
  static const Color eyeRing = Color(0x8CFFFFFF);

  /// The near cheek, a little see-through.
  static const Color blush = Color(0xBFFF9AA8);
  static const Color tongue = Color(0xFFFF7A93);
  static const Color tear = Color(0xFF8FD3FF);

  /// The bamboo stalk it eats: its cane, rings and leaves.
  static const Color bamboo = Color(0xFF8CC46A);
  static const Color bambooNode = Color(0xFF5E9A4A);
  static const Color bambooLeaf = Color(0xFFA6D98A);
}
