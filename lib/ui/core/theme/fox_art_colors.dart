import 'package:material_ui/material_ui.dart';

/// Colours of the fox of the "Little fox" theme (HU-13), as in the sketch
/// the user approved on 2026-12-08. Decorative: the fox carries no
/// information (the meter does), so its colours need no contrast ratio.
abstract final class FoxArtColors {
  static const Color fur = Color(0xFFFF8A3D);
  static const Color cream = Color(0xFFFFF3E3);
  static const Color earInner = Color(0xFFFFB89A);
  static const Color socks = Color(0xFF5B3A2E);

  /// Eyes, nose and every line of the face.
  static const Color ink = Color(0xFF3B2A25);
  static const Color eyeShine = Color(0xFFFFFFFF);
  static const Color blush = Color(0xBFFF9AA8);
  static const Color tongue = Color(0xFFFF7A93);
  static const Color tear = Color(0xFF8FD3FF);
  static const Color heart = Color(0xFFFF5A7A);

  /// The "z" of the sleeping fox: a grey that reads on light and dark.
  static const Color snore = Color(0xFF8E8E93);
}
