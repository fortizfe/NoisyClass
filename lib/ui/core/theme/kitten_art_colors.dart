import 'package:material_ui/material_ui.dart';

/// Colours of the kitten of the "Kitten" theme (plan 009, HU-01), as in the
/// sketch the user approved on 2026-12-11: a kawaii orange tabby, light
/// orange with darker stripes, a cream belly and muzzle, pink cheeks, nose
/// and inner ears, and whiskers. Decorative: the kitten carries no
/// information (the meter does); its [outline] or its [fur] lets its
/// silhouette read 3:1 on its landscape, by day and by night (tested).
abstract final class KittenArtColors {
  /// Light orange: by night its fur still reads 3:1 on the hills.
  static const Color fur = Color(0xFFFDBA74);
  static const Color stripe = Color(0xFFE0884A);

  /// The belly, the muzzle and the paws.
  static const Color cream = Color(0xFFFFF3E2);

  /// The contour of every shape, the whiskers and the mouth. Darker than
  /// the sketch's 5A3420: 3:1 on the clouds of the sleep night.
  static const Color outline = Color(0xFF4B2A19);
  static const Color eye = Color(0xFF2A1A12);
  static const Color eyeShine = Color(0xFFFFFFFF);
  static const Color blush = Color(0xCCFF9AA8);
  static const Color innerEar = Color(0xFFFF9AA8);
  static const Color nose = Color(0xFFF27C8E);

  /// Inside its mouth when it yawns.
  static const Color mouth = Color(0xFFB5485C);

  /// Its own ball of yarn and its strands.
  static const Color yarn = Color(0xFF7FB2F0);
  static const Color yarnStrand = Color(0xFF3F79C2);
  static const Color tear = Color(0xFF8FD3FF);

  /// The "z" of the sleeping kitten: a grey that reads on light and dark.
  static const Color snore = Color(0xFF8E8E93);
}
