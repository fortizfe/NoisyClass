import 'dart:ui';

/// The colours of the Little bunny's sheet (plan 011, HU-04, kept when it
/// was redrawn in profile in plan 015, HU-01), from the sketch the user
/// approved on 2026-12-12: the bunny's cream and pinks of plan 003, with
/// the outline darker (it was `#735A50`), so that [outline] or [body]
/// stands out ≥ 3:1 on every colour of its carrot meadow, by
/// day, at the sleeping night and by night.
///
/// They live here and not in `lib/ui/core/theme/`: the app never draws the
/// bunny, it only reads its sheet.
abstract final class BunnySheetColors {
  /// Dark warm brown: the outline of the whole figure.
  static const Color outline = Color(0xFF4E3A33);

  /// The cream fur.
  static const Color body = Color(0xFFFFF6EA);

  /// The legs on the side turned away from the viewer, a shade darker.
  static const Color bodyShade = Color(0xFFEFE3D3);

  /// The white belly, throat, muzzle and cotton tail.
  static const Color belly = Color(0xFFFFFFFF);
  static const Color earInner = Color(0xFFFFB6C4);

  /// The eyes and the lines of the mouth.
  static const Color ink = Color(0xFF2E201B);
  static const Color shine = Color(0xFFFFFFFF);
  static const Color nose = Color(0xFFFF8FA3);

  /// The near cheek, a little see-through.
  static const Color blush = Color(0xBFFF9AA8);

  /// The whiskers, a little see-through.
  static const Color whisker = Color(0xB34E3A33);
  static const Color tongue = Color(0xFFFF7A93);
  static const Color tear = Color(0xFF8FD3FF);
}
