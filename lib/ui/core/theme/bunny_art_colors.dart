import 'package:material_ui/material_ui.dart';

/// Colours of the bunny of the "Little bunny" theme (plan 003, HU-01), as
/// in the sketch the user approved on 2026-12-09: cream white with pink
/// ears and cheeks. Decorative: the bunny carries no information (the meter
/// does); its [outline] lets its silhouette read 3:1 on the day landscape,
/// and its [fur] on the night one.
abstract final class BunnyArtColors {
  static const Color fur = Color(0xFFFFF6EA);
  static const Color belly = Color(0xFFFFFFFF);
  static const Color earInner = Color(0xFFFFB6C4);

  /// The soft brown contour of every furry shape.
  static const Color outline = Color(0xFF735A50);

  /// Eyes, mouth and every line of the face.
  static const Color ink = Color(0xFF3B2A25);
  static const Color eyeShine = Color(0xFFFFFFFF);
  static const Color nose = Color(0xFFFF8FA3);
  static const Color blush = Color(0xBFFF9AA8);
  static const Color teeth = Color(0xFFFFFFFF);

  /// The whiskers: the outline, faded.
  static const Color whisker = Color(0xB3735A50);
  static const Color tear = Color(0xFF8FD3FF);
  static const Color heart = Color(0xFFFF5A7A);

  /// The "z" of the sleeping bunny: a grey that reads on light and dark.
  static const Color snore = Color(0xFF8E8E93);
}
