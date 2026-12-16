import 'dart:ui';

/// The colours of the Little penguin's sheet (plan 021, HU-01), from the
/// sketch the user approved on 2026-12-16: those of plan 010 (the very
/// light slate back, so that [outline] or [body] stands out ≥ 3:1 on every
/// colour of its polar ice floe, by day, at the sleeping night and by
/// night), a shade darker for the far flipper and foot, the inside of its
/// open beak and its little fish.
///
/// They live here and not in `lib/ui/core/theme/`: the app never draws the
/// penguin, it only reads its sheet.
abstract final class PenguinSheetColors {
  /// Very dark night blue: the outline of the whole figure.
  static const Color outline = Color(0xFF1E2640);

  /// Very light slate blue: the back, head, flippers and legs.
  static const Color body = Color(0xFFBCCBE6);

  /// The far flipper and far leg, a shade darker.
  static const Color bodyFar = Color(0xFFA3B4D6);

  /// The white belly and face.
  static const Color belly = Color(0xFFFFFFFF);
  static const Color beak = Color(0xFFFFA94D);
  static const Color feet = Color(0xFFFF9A3C);

  /// The far foot, a shade darker.
  static const Color feetFar = Color(0xFFE07F27);

  /// Pink cheeks, a little see-through.
  static const Color cheeks = Color(0xD9FF9FB3);

  /// Its eye; nothing else is this colour (almost the outline's, so that
  /// the eye can be told apart).
  static const Color eye = Color(0xFF10152A);
  static const Color shine = Color(0xFFFFFFFF);
  static const Color tear = Color(0xFF9ED8FF);

  /// Inside its open beak, and its tongue.
  static const Color mouth = Color(0xFF7A2E3A);
  static const Color tongue = Color(0xFFFF7A93);

  /// The little fish it catches, and its fin.
  static const Color fish = Color(0xFF8FD6EA);
  static const Color fishFin = Color(0xFF5CB4D3);
}
