import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/elephant_art_colors.dart';

/// The colours of the elephant (plan 004, HU-02), as in the approved
/// sketch. Its silhouette over its savanna (3:1, HU-03) is tested in
/// `elephant_landscape_colors_test.dart`.
void main() {
  test('the colours of the approved sketch (2026-12-09)', () {
    expect(ElephantArtColors.skin, const Color(0xFFCCD8EA));
    expect(ElephantArtColors.earInner, const Color(0xFFFFC2D1));
    expect(ElephantArtColors.belly, const Color(0xFFDDE6F3));
    // Darker than the sketch's 5B6A84: 3:1 on the clouds at dusk.
    expect(ElephantArtColors.outline, const Color(0xFF2F3A52));
  });
}
