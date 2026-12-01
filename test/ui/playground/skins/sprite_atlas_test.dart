import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/models/ball_theme_id.dart';
import 'package:noisyclass/domain/physics/ball_physics_profile.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';
import 'package:noisyclass/ui/playground/skins/ball_mood.dart';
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

  testWidgets('drawn once at the largest ball of the theme, × pixel ratio', (
    tester,
  ) async {
    final atlas = SpriteAtlas.build(
      skin: skin,
      devicePixelRatio: 2,
      brightness: Brightness.light,
    );
    addTearDown(atlas.dispose);

    // Largest mean radius 30 × largest size 1.3 × size factor 1 × ratio 2.
    expect(atlas.spriteRadius, closeTo(78, 1e-9));
    expect(atlas.cellSize, greaterThanOrEqualTo(156));
    // Its key: skin, pixel ratio and brightness only (not the window size).
    expect(atlas.matches(skin, 2, Brightness.light), isTrue);
    expect(atlas.matches(skin, 3, Brightness.light), isFalse);
    expect(atlas.matches(skin, 2, Brightness.dark), isFalse);
  });

  testWidgets('every variant in every mood, in a square grid', (tester) async {
    final atlas = SpriteAtlas.build(
      skin: skin,
      devicePixelRatio: 1,
      brightness: Brightness.light,
    );
    addTearDown(atlas.dispose);

    // 10 variants × 2 moods (calm, then angry) → 5 columns × 4 rows.
    final cell = atlas.cellSize;
    expect(atlas.image.width, (cell * 5).round());
    expect(atlas.image.height, (cell * 4).round());

    final rects = Float32List(12);
    atlas
      // 13 % 10 = 3: column 3, row 0
      ..writeRect(rects, 0, variant: 13, mood: BallMood.calm)
      // cell 6: column 1, row 1
      ..writeRect(rects, 1, variant: 6, mood: BallMood.calm)
      // angry cells follow the calm ones: 10 + 3 = 13 → column 3, row 2
      ..writeRect(rects, 2, variant: 13, mood: BallMood.angry);
    expect(rects.sublist(0, 4), [cell * 3, 0, cell * 4, cell]);
    expect(rects.sublist(4, 8), [cell, cell, cell * 2, cell * 2]);
    expect(rects.sublist(8), [cell * 3, cell * 2, cell * 4, cell * 3]);
  });

  testWidgets('36 variants × 2 moods at ×3 stay a squarish image (HU-08)', (
    tester,
  ) async {
    final atlas = SpriteAtlas.build(
      skin: const _ManyVariantsSkin(),
      devicePixelRatio: 3,
      brightness: Brightness.light,
    );
    addTearDown(atlas.dispose);
    // 72 cells → 9 columns × 8 rows, within the 4096 px every GPU takes.
    expect(atlas.image.width, (atlas.cellSize * 9).round());
    expect(atlas.image.height, (atlas.cellSize * 8).round());
    expect(atlas.image.width, lessThanOrEqualTo(4096));
  });

  testWidgets('each sprite is a coloured disc on a transparent cell', (
    tester,
  ) async {
    final atlas = SpriteAtlas.build(
      skin: skin,
      devicePixelRatio: 1,
      brightness: Brightness.dark,
    );
    addTearDown(atlas.dispose);

    final bytes = (await tester.runAsync(atlas.image.toByteData))!;
    final width = atlas.image.width;
    int alphaAt(int x, int y) => bytes.getUint8((y * width + x) * 4 + 3);
    int rgbAt(int x, int y) => bytes.getUint32((y * width + x) * 4) >> 8;
    final cell = atlas.cellSize.round();
    final centres = <int>{};
    for (var v = 0; v < 10; v++) {
      final left = (v % 5) * cell;
      final top = (v ~/ 5) * cell;
      expect(alphaAt(left + cell ~/ 2, top + cell ~/ 2), 255, reason: '$v');
      expect(alphaAt(left, top), 0, reason: 'corner of $v');
      centres.add(rgbAt(left + cell ~/ 2, top + cell ~/ 2));
    }
    // Every variant has its own colour.
    expect(centres.length, 10);
  });

  testWidgets('angry: frowning brows in ink, on every variant', (tester) async {
    final atlas = SpriteAtlas.build(
      skin: skin,
      devicePixelRatio: 1,
      brightness: Brightness.light,
    );
    addTearDown(atlas.dispose);

    final bytes = (await tester.runAsync(atlas.image.toByteData))!;
    final width = atlas.image.width;
    final cell = atlas.cellSize.round();
    final r = atlas.spriteRadius;
    int rgbAt(int x, int y) => bytes.getUint32((y * width + x) * 4) >> 8;
    final ink = AppColors.ballInk.toARGB32() & 0xFFFFFF;
    // Inner end of the left brow: low and close to the middle (frowning).
    Offset brow(int cellIndex) => Offset(
      (cellIndex % 5) * cell + cell / 2 - 0.2 * r,
      (cellIndex ~/ 5) * cell + cell / 2 - 0.22 * r,
    );
    for (var v = 0; v < 10; v++) {
      final angry = brow(10 + v);
      final calm = brow(v);
      expect(
        rgbAt(angry.dx.round(), angry.dy.round()),
        ink,
        reason: 'angry brow of $v',
      );
      expect(
        rgbAt(calm.dx.round(), calm.dy.round()),
        isNot(ink),
        reason: 'calm ball $v has no brow',
      );
    }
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

/// A theme with as many looks as HU-08 faces (6 expressions × 6 colours).
class _ManyVariantsSkin extends ColorBallSkin {
  const new();

  @override
  int get variantCount => 36;

  @override
  BallPhysicsProfile get profile => const BallPhysicsProfile(sizeFactor: 1.15);

  @override
  void paintSprite(
    Canvas canvas,
    double radius,
    int variant,
    BallMood mood,
    Brightness brightness,
  ) => super.paintSprite(canvas, radius, variant % 10, mood, brightness);
}
