import 'package:material_ui/material_ui.dart';

/// Colours of the elephant of the "Little elephant" theme (plan 004,
/// HU-02), as in the sketch the user approved on 2026-12-09: pastel
/// grey-blue with pink ears and cheeks. Decorative: the elephant carries
/// no information (the meter does); its [outline] lets its silhouette read
/// 3:1 on the day landscape, and its [skin] on the night one.
abstract final class ElephantArtColors {
  static const Color skin = Color(0xFFCCD8EA);
  static const Color belly = Color(0xFFDDE6F3);
  static const Color earInner = Color(0xFFFFC2D1);

  /// The navy slate contour of every shape: darker than the sketch's
  /// (5B6A84) so the silhouette reads 3:1 on the clouds of the light
  /// theme's sleep night too (plan 004, HU-02 contrast test).
  static const Color outline = Color(0xFF2F3A52);

  /// Eyes, mouth, brows and the tuft of hair.
  static const Color ink = Color(0xFF2E2A3A);
  static const Color eyeShine = Color(0xFFFFFFFF);
  static const Color blush = Color(0xBFFF9AA8);
  static const Color toenail = Color(0xFFFFFFFF);

  /// The tears and the water it sprays.
  static const Color water = Color(0xFF8FD3FF);

  /// The "z" of the sleeping elephant: a grey that reads on light and dark.
  static const Color snore = Color(0xFF8E8E93);
}
