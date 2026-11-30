import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/models/ball_theme_id.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';
import 'package:noisyclass/ui/playground/skins/ball_skins.dart';
import 'package:noisyclass/ui/playground/skins/color_ball_skin.dart';
import 'package:noisyclass/ui/playground/skins/sprite_atlas.dart';

void main() {
  const skin = ColorBallSkin();

  test('the coloured balls theme: 10 colours, falls, does not roll', () {
    expect(skin.id, BallThemeId.colorBalls);
    expect(skin.variantCount, AppColors.ballPalette.length);
    expect(skin.profile.gravityDirection, 1);
    expect(skin.profile.sizeFactor, 1);
    expect(skin.profile.rolls, isFalse);
  });

  test('the registry finds a theme, or falls back to coloured balls', () {
    expect(BallSkins.of(BallThemeId.colorBalls), isA<ColorBallSkin>());
    for (final id in BallThemeId.values) {
      expect(BallSkins.of(id), isNotNull);
    }
  });

  testWidgets('one sprite per variant, sized for the radius and pixel ratio', (
    tester,
  ) async {
    final atlas = SpriteAtlas.build(
      skin: skin,
      radius: 20,
      devicePixelRatio: 2,
      brightness: Brightness.light,
    );
    addTearDown(atlas.dispose);

    expect(atlas.spriteRadius, 40);
    expect(atlas.image.height, atlas.cellSize.round());
    expect(atlas.image.width, (atlas.cellSize * 10).round());
    expect(atlas.cellSize, greaterThanOrEqualTo(80));

    final rects = Float32List(4);
    atlas.writeRect(rects, 0, variant: 13);
    expect(rects, [atlas.cellSize * 3, 0, atlas.cellSize * 4, atlas.cellSize]);
    expect(atlas.matches(skin, 20, 2, Brightness.light), isTrue);
    expect(atlas.matches(skin, 20, 3, Brightness.light), isFalse);
    expect(atlas.matches(skin, 21, 2, Brightness.light), isFalse);
    expect(atlas.matches(skin, 20, 2, Brightness.dark), isFalse);
  });

  testWidgets('each sprite is a coloured disc on a transparent cell', (
    tester,
  ) async {
    final atlas = SpriteAtlas.build(
      skin: skin,
      radius: 20,
      devicePixelRatio: 1,
      brightness: Brightness.dark,
    );
    addTearDown(atlas.dispose);

    final bytes = (await tester.runAsync(
      () => atlas.image.toByteData(format: ui.ImageByteFormat.rawRgba),
    ))!;
    final width = atlas.image.width;
    int alphaAt(int x, int y) => bytes.getUint8((y * width + x) * 4 + 3);
    final cell = atlas.cellSize.round();
    for (var v = 0; v < 10; v++) {
      final centre = v * cell + cell ~/ 2;
      expect(alphaAt(centre, cell ~/ 2), 255, reason: 'centre of $v');
      expect(alphaAt(v * cell, 0), 0, reason: 'corner of $v');
    }
    // Two different variants have different colours at the centre.
    int rgbAt(int x, int y) => bytes.getUint32((y * width + x) * 4) >> 8;
    expect(
      rgbAt(cell ~/ 2, cell ~/ 2),
      isNot(rgbAt(cell + cell ~/ 2, cell ~/ 2)),
    );
  });

  test('the theme has a name in both languages', () {
    expect(
      skin.label(lookupAppLocalizations(const Locale('es'))),
      'Bolas de colores',
    );
    expect(
      skin.label(lookupAppLocalizations(const Locale('en'))),
      'Colored balls',
    );
  });
}
