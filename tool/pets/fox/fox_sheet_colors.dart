import 'dart:ui';

/// The colours of the Little fox's sheet, kept in its profile redesign
/// (sketch approved on 2026-12-13) from the sketch the user approved on
/// 2026-12-12 (plan 011, HU-03): the fox's colours of plan 001
/// (HU-13), with the orange a little lighter and the outline darker, so
/// that [outline] or [body] stands out ≥ 3:1 on every colour of its
/// mountains, by day, at the sleeping night and by night.
///
/// They live here and not in `lib/ui/core/theme/`: the app never draws the
/// fox, it only reads its sheet.
abstract final class FoxSheetColors {
  /// Very dark warm brown: the outline of the whole figure, and the eyes,
  /// nose and lines of the face.
  static const Color outline = Color(0xFF1E1410);

  /// The orange fur.
  static const Color body = Color(0xFFFF9D47);

  /// The fur of the far legs, a shade darker.
  static const Color bodyShade = Color(0xFFEB9041);

  /// The cream chest, lower face, snout and tail tip.
  static const Color cream = Color(0xFFFFF3E3);
  static const Color earInner = Color(0xFFFFB89A);
  static const Color socks = Color(0xFF5B3A2E);

  /// The socks of the far legs, a shade darker, like [bodyShade].
  static const Color socksShade = Color(0xFF4A2F25);
  static const Color shine = Color(0xFFFFFFFF);

  /// The near cheek, a little see-through.
  static const Color blush = Color(0xBFFF9AA8);
  static const Color tongue = Color(0xFFFF7A93);
  static const Color tear = Color(0xFF8FD3FF);
}
