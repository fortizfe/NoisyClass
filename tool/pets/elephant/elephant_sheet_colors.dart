import 'dart:ui';

/// The colours of the Little elephant's sheet (plan 011, HU-05, kept when
/// plan 016 redrew it in profile): the elephant's colours of plan 004,
/// with a darker skin for the far legs and ear. [outline] or [body]
/// stands out ≥ 3:1 on every colour of its savanna, by day, at the
/// sleeping night and by night.
///
/// They live here and not in `lib/ui/core/theme/`: the app never draws the
/// elephant, it only reads its sheet.
abstract final class ElephantSheetColors {
  /// Dark navy: the outline of the whole figure, the trunk's rings and the
  /// tail.
  static const Color outline = Color(0xFF2F3A52);

  /// The blue-grey skin.
  static const Color body = Color(0xFFCCD8EA);

  /// The far legs and far ear, a shade darker.
  static const Color bodyShade = Color(0xFFB6C4DA);

  /// The pale belly.
  static const Color belly = Color(0xFFDDE6F3);
  static const Color earInner = Color(0xFFFFC2D1);

  /// The eyes and the lines of the mouth.
  static const Color ink = Color(0xFF2E2A3A);
  static const Color shine = Color(0xFFFFFFFF);
  static const Color toenail = Color(0xFFFFFFFF);

  /// The near cheek, a little see-through.
  static const Color blush = Color(0xBFFF9AA8);
  static const Color tongue = Color(0xFFFF7A93);
  static const Color tear = Color(0xFF8FD3FF);
}
