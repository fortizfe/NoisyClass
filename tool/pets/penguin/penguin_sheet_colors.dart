import 'dart:ui';

/// The colours of the Little penguin's sheet (plan 010, HU-03), from the
/// sketch the user approved on 2026-12-12 with the very light slate back
/// (option B), so that [outline] or [body] stands out ≥ 3:1 on every
/// colour of its polar ice floe (plan 010, HU-04), by day and by night.
///
/// They live here and not in `lib/ui/core/theme/`: the app never draws the
/// penguin, it only reads its sheet.
abstract final class PenguinSheetColors {
  /// Very dark night blue: the outline of the whole figure.
  static const Color outline = Color(0xFF1E2640);

  /// Very light slate blue: the back, head and flippers.
  static const Color body = Color(0xFFBCCBE6);

  /// The white belly and face.
  static const Color belly = Color(0xFFFFFFFF);
  static const Color beak = Color(0xFFFFA94D);
  static const Color feet = Color(0xFFFF9A3C);

  /// Pink cheeks, a little see-through.
  static const Color cheeks = Color(0xD9FF9FB3);
  static const Color eye = outline;
  static const Color shine = Color(0xFFFFFFFF);
  static const Color tear = Color(0xFF9ED8FF);
}
