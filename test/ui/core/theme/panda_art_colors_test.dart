import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/panda_art_colors.dart';

import '../../../helpers/contrast.dart';

/// The colours of the panda (plan 008, HU-01), as in the approved sketch.
/// Its silhouette over its bamboo forest (3:1, HU-02) is tested in
/// `panda_landscape_colors_test.dart`.
void main() {
  test('the colours of the approved sketch (2026-12-11)', () {
    expect(PandaArtColors.fur, const Color(0xFFF8F3EC));
    expect(PandaArtColors.patch, const Color(0xFF4A4145));
    expect(PandaArtColors.outline, const Color(0xFF2B2427));
    expect(PandaArtColors.eye, const Color(0xFF1A1517));
    expect(PandaArtColors.eyeShine, const Color(0xFFFFFFFF));
    expect(PandaArtColors.blush, const Color(0xBFFF9AA8));
    expect(PandaArtColors.bamboo, const Color(0xFF8CC46A));
    expect(PandaArtColors.bambooNode, const Color(0xFF5E9A4A));
    expect(PandaArtColors.bambooLeaf, const Color(0xFFA6D98A));
    expect(PandaArtColors.tear, const Color(0xFF8FD3FF));
    expect(PandaArtColors.snore, const Color(0xFF8E8E93));
  });

  test('a warm charcoal, not pure black', () {
    expect(PandaArtColors.patch, isNot(const Color(0xFF000000)));
    expect(PandaArtColors.outline, isNot(const Color(0xFF000000)));
  });

  test('the shine of the eyes stands out on the dark patches (3:1)', () {
    expect(
      contrast(PandaArtColors.eyeShine, PandaArtColors.patch),
      greaterThanOrEqualTo(3),
    );
    expect(
      contrast(PandaArtColors.eyeShine, PandaArtColors.eye),
      greaterThanOrEqualTo(3),
    );
  });
}
