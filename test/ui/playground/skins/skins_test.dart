import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/models/ball_theme_id.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';
import 'package:noisyclass/ui/playground/skins/ball_mood.dart';
import 'package:noisyclass/ui/playground/skins/ball_skin.dart';
import 'package:noisyclass/ui/playground/skins/ball_skins.dart';
import 'package:noisyclass/ui/playground/skins/color_ball_skin.dart';
import 'package:noisyclass/ui/playground/skins/eye_ball_skin.dart';
import 'package:noisyclass/ui/playground/skins/face_ball_skin.dart';
import 'package:noisyclass/ui/playground/skins/number_ball_skin.dart';
import 'package:noisyclass/ui/playground/skins/sprite_atlas.dart';

/// The themes of HU-08 (design.md §5, plan.md theme table).
void main() {
  group('Faces', () {
    const skin = FaceBallSkin();

    test('6 expressions × 6 colours, bigger, falls and rolls', () {
      expect(skin.id, BallThemeId.faces);
      expect(skin.variantCount, 36);
      expect(skin.profile.sizeFactor, 1.15);
      expect(skin.profile.gravityDirection, 1);
      expect(skin.profile.rolls, isTrue);
      expect(skin.profile.popsOnTouch, isFalse);
      expect(BallSkins.of(BallThemeId.faces), same(skin));
    });

    paintsEverything(skin);

    testWidgets('every calm face is different: each colour has 6 faces', (
      tester,
    ) async {
      final cells = await rasterise(tester, skin);
      for (var a = 0; a < 36; a++) {
        for (var b = a + 1; b < 36; b++) {
          expect(
            cells.difference(a, b, BallMood.calm),
            greaterThan(0.01),
            reason: '$a and $b look the same',
          );
        }
      }
    });

    testWidgets('flat discs in the six tones of design.md', (tester) async {
      final cells = await rasterise(tester, skin);
      // Bottom left of the face: only the body there.
      final tones = {
        for (var v = 0; v < 36; v++) cells.rgb(v, BallMood.calm, -0.6, 0.45),
      };
      expect(tones, {
        0xFFCC00, // yellow
        0xFF9500, // orange
        0xFF2D55, // pink
        0x34C759, // green
        0x32ADE6, // cyan
        0xAF52DE, // system purple (user decision 2026-12-01)
      });
    });

    testWidgets('angry: every face frowns, with red cheeks', (tester) async {
      final cells = await rasterise(tester, skin);
      final ink = rgbOf(AppColors.ballInk);
      for (var v = 0; v < 36; v++) {
        // Middle of the left frowning brow.
        expect(cells.rgb(v, BallMood.angry, -0.32, -0.31), ink, reason: '$v');
        expect(
          cells.rgb(v, BallMood.calm, -0.32, -0.31),
          isNot(ink),
          reason: 'calm face $v has no brow',
        );
        // Red cheek (α 0.25) over the tone of the face.
        final tone = Color(
          0xFF000000 | cells.rgb(v, BallMood.calm, -0.6, 0.45),
        );
        final cheek = Color.alphaBlend(const Color(0x40FF3B30), tone);
        expect(
          cells.rgb(v, BallMood.angry, -0.55, 0.22),
          closeToRgb(rgbOf(cheek)),
          reason: 'cheek of $v',
        );
      }
      // All the expressions of a colour become the same angry face.
      for (var a = 0; a < 36; a++) {
        for (var b = a + 1; b < 36; b++) {
          final sameTone =
              cells.rgb(a, BallMood.calm, -0.6, 0.45) ==
              cells.rgb(b, BallMood.calm, -0.6, 0.45);
          expect(
            cells.difference(a, b, BallMood.angry),
            sameTone ? lessThan(0.002) : greaterThan(0.1),
            reason: 'angry $a and $b',
          );
        }
      }
    });

    test('named in both languages', () {
      expectNames(skin, es: 'Caras', en: 'Faces');
    });
  });

  group('Numbers', () {
    const skin = NumberBallSkin();
    const ink = Color(0xFF1C1C1E);
    const white = Color(0xFFFFFFFF);

    test('1 to 10, bigger, falls and never turns (always upright)', () {
      expect(skin.id, BallThemeId.numbers);
      expect(skin.variantCount, 10);
      expect(
        [for (var v = 0; v < 10; v++) skin.numeralOf(v)],
        [for (var n = 1; n <= 10; n++) '$n'],
      );
      expect(skin.numeralOf(13), '4', reason: 'variant % 10');
      expect(skin.profile.sizeFactor, 1.15);
      expect(skin.profile.gravityDirection, 1);
      expect(skin.profile.rolls, isFalse);
      expect(skin.profile.popsOnTouch, isFalse);
      expect(BallSkins.of(BallThemeId.numbers), same(skin));
    });

    test('the numeral is legible on its ball: contrast ≥ 4.5:1 (AA)', () {
      for (var v = 0; v < 10; v++) {
        final ball = AppColors.ballPalette[v];
        expect(
          contrast(skin.inkOf(v), ball),
          greaterThanOrEqualTo(4.5),
          reason: 'number ${v + 1}',
        );
        // The table of design.md §2.2: white on blue, indigo and purple.
        expect(skin.inkOf(v), [6, 7, 8].contains(v) ? white : ink);
      }
    });

    paintsEverything(skin);

    testWidgets('discs of the palette with the numeral in its ink', (
      tester,
    ) async {
      final cells = await rasterise(tester, skin);
      for (var v = 0; v < 10; v++) {
        // Left of the numeral, inside the ring: the ball's colour.
        expect(
          cells.rgb(v, BallMood.calm, -0.75, 0),
          rgbOf(AppColors.ballPalette[v]),
          reason: 'number ${v + 1}',
        );
        final cell = atlasCellArea(cells);
        expect(
          cells.count(v, BallMood.calm, skin.inkOf(v)),
          greaterThan(0.03 * cell),
          reason: 'numeral ${v + 1} in its ink',
        );
      }
      for (var a = 0; a < 10; a++) {
        for (var b = a + 1; b < 10; b++) {
          expect(cells.difference(a, b, BallMood.calm), greaterThan(0.01));
        }
      }
    });

    testWidgets('angry: frowning brows over the numeral, in its ink', (
      tester,
    ) async {
      final cells = await rasterise(tester, skin);
      for (var v = 0; v < 10; v++) {
        // Outer half of the left brow, above the numeral.
        expect(
          cells.rgb(v, BallMood.angry, -0.41, -0.505),
          rgbOf(skin.inkOf(v)),
          reason: 'brow of ${v + 1}',
        );
        expect(
          cells.rgb(v, BallMood.calm, -0.41, -0.505),
          rgbOf(AppColors.ballPalette[v]),
          reason: 'calm ${v + 1} has no brow',
        );
        // The numeral is still there.
        expect(
          cells.count(v, BallMood.angry, skin.inkOf(v)),
          greaterThan(0.03 * atlasCellArea(cells)),
        );
      }
    });

    test('named in both languages', () {
      expectNames(skin, es: 'Números', en: 'Numbers');
    });
  });

  group('Eyes', () {
    const skin = EyeBallSkin();
    const white = 0xFFFFFF;
    const black = 0x000000;

    test('6 irises, a little bigger, falls and rolls (the iris turns)', () {
      expect(skin.id, BallThemeId.eyes);
      expect(skin.variantCount, 6);
      expect(skin.profile.sizeFactor, 1.1);
      expect(skin.profile.gravityDirection, 1);
      expect(skin.profile.rolls, isTrue);
      expect(skin.profile.popsOnTouch, isFalse);
      expect(BallSkins.of(BallThemeId.eyes), same(skin));
    });

    paintsEverything(skin);

    testWidgets('white sclera with a grey edge, irises of 6 colours', (
      tester,
    ) async {
      final cells = await rasterise(tester, skin);
      final irises = <int>{};
      for (var v = 0; v < 6; v++) {
        expect(cells.rgb(v, BallMood.calm, -0.75, 0), white, reason: '$v');
        expect(
          cells.rgb(v, BallMood.calm, -0.97, 0),
          closeToRgb(0xD1D1D6, tolerance: 8),
          reason: 'edge of $v',
        );
        // The eye looks to one side (so it shows when it rolls): pupil
        // at 0.22 radii from the centre, iris around it.
        expect(cells.rgb(v, BallMood.calm, 0.22, 0), black, reason: '$v');
        irises.add(cells.rgb(v, BallMood.calm, -0.08, 0));
      }
      expect(irises, hasLength(6));
      expect(irises, contains(0x8E5B3A), reason: 'brown of design.md');
      expect(irises, isNot(contains(white)));
      expect(irises, isNot(contains(black)));
    });

    testWidgets('angry: an oblique upper eyelid and a smaller pupil', (
      tester,
    ) async {
      final cells = await rasterise(tester, skin);
      for (var v = 0; v < 6; v++) {
        expect(
          cells.rgb(v, BallMood.angry, 0, -0.8),
          closeToRgb(0x3A3A3C),
          reason: 'eyelid of $v',
        );
        expect(cells.rgb(v, BallMood.calm, 0, -0.8), white);
        // Oblique: lower on one side than on the other.
        expect(cells.rgb(v, BallMood.angry, 0.75, -0.4), closeToRgb(0x3A3A3C));
        expect(cells.rgb(v, BallMood.angry, -0.75, -0.25), white);
        // A smaller pupil: well under the black of the calm one.
        const pupil = Color(0xFF000000);
        final calmPupil = cells.count(v, BallMood.calm, pupil);
        expect(calmPupil, greaterThan(0));
        expect(
          cells.count(v, BallMood.angry, pupil),
          inExclusiveRange(0, 0.6 * calmPupil),
          reason: 'pupil of $v',
        );
      }
    });

    test('named in both languages', () {
      expectNames(skin, es: 'Ojos', en: 'Eyes');
    });
  });

  test('the picker lists the four themes in order (HU-06 reads it)', () {
    expect(BallSkins.all.map((skin) => skin.id), [
      BallThemeId.colorBalls,
      BallThemeId.faces,
      BallThemeId.numbers,
      BallThemeId.eyes,
    ]);
    // Bubbles come in HU-09: until then, coloured balls.
    expect(BallSkins.of(BallThemeId.bubbles), isA<ColorBallSkin>());
  });
}

double atlasCellArea(AtlasCells cells) =>
    cells.atlas.cellSize * cells.atlas.cellSize;

/// Paints every variant in every mood at a tiny, a normal and a huge
/// radius, in light and dark, and builds its atlas at ×1 and ×3.
void paintsEverything(BallSkin skin) {
  testWidgets('paints every variant and mood at 3 radii, light and dark', (
    tester,
  ) async {
    for (final brightness in Brightness.values) {
      for (final radius in const [6.0, 30.0, 120.0]) {
        for (final mood in BallMood.values) {
          for (var v = 0; v < skin.variantCount; v++) {
            final recorder = ui.PictureRecorder();
            skin.paintSprite(Canvas(recorder), radius, v, mood, brightness);
            recorder.endRecording().dispose();
          }
        }
      }
      for (final ratio in const [1.0, 3.0]) {
        SpriteAtlas.build(
          skin: skin,
          devicePixelRatio: ratio,
          brightness: brightness,
        ).dispose();
      }
    }
    expect(tester.takeException(), isNull);
  });
}

void expectNames(BallSkin skin, {required String es, required String en}) {
  expect(skin.label(lookupAppLocalizations(const Locale('es'))), es);
  expect(skin.label(lookupAppLocalizations(const Locale('en'))), en);
}

int rgbOf(Color color) => color.toARGB32() & 0xFFFFFF;

/// Same colour, give or take [tolerance] per channel (blending rounds).
Matcher closeToRgb(int expected, {int tolerance = 2}) => predicate<int>(
  (actual) => [16, 8, 0].every(
    (shift) =>
        (((actual >> shift) & 0xFF) - ((expected >> shift) & 0xFF)).abs() <=
        tolerance,
  ),
  'within $tolerance of #${expected.toRadixString(16).padLeft(6, '0')}',
);

/// WCAG 2.x contrast ratio, computed here (not with the app's code).
double contrast(Color a, Color b) {
  double channel(double c) =>
      c <= 0.04045 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4).toDouble();
  double luminance(Color c) =>
      0.2126 * channel(c.r) + 0.7152 * channel(c.g) + 0.0722 * channel(c.b);
  final la = luminance(a);
  final lb = luminance(b);
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

/// [skin]'s atlas at ×1, read back as pixels.
Future<AtlasCells> rasterise(
  WidgetTester tester,
  BallSkin skin, {
  Brightness brightness = Brightness.light,
}) async {
  final atlas = SpriteAtlas.build(
    skin: skin,
    devicePixelRatio: 1,
    brightness: brightness,
  );
  addTearDown(atlas.dispose);
  final bytes = (await tester.runAsync(atlas.image.toByteData))!;
  return AtlasCells(atlas, bytes);
}

/// Pixels of the cells of an atlas.
class AtlasCells {
  new(this.atlas, this.bytes);

  final SpriteAtlas atlas;
  final ByteData bytes;

  int get _columns => (atlas.image.width / atlas.cellSize).round();
  int get _cell => atlas.cellSize.round();

  ({int left, int top}) _origin(int variant, BallMood mood) {
    final index = mood.index * atlas.skin.variantCount + variant;
    return (left: (index % _columns) * _cell, top: (index ~/ _columns) * _cell);
  }

  /// RGB (0xRRGGBB) at ([dx], [dy]) radii from the centre of the sprite.
  int rgb(int variant, BallMood mood, double dx, double dy) {
    final o = _origin(variant, mood);
    final r = atlas.spriteRadius;
    final x = (o.left + atlas.cellSize / 2 + dx * r).round();
    final y = (o.top + atlas.cellSize / 2 + dy * r).round();
    return bytes.getUint32((y * atlas.image.width + x) * 4) >> 8;
  }

  /// How many pixels of the cell are exactly [color].
  int count(int variant, BallMood mood, Color color) {
    final o = _origin(variant, mood);
    final target = (color.toARGB32() & 0xFFFFFF) << 8 | 0xFF;
    var n = 0;
    for (var y = o.top; y < o.top + _cell; y++) {
      for (var x = o.left; x < o.left + _cell; x++) {
        if (bytes.getUint32((y * atlas.image.width + x) * 4) == target) n++;
      }
    }
    return n;
  }

  /// Share of the pixels of two cells in [mood] that differ (any channel
  /// by more than 16: antialiasing may vary a little from cell to cell).
  double difference(int a, int b, BallMood mood) {
    final oa = _origin(a, mood);
    final ob = _origin(b, mood);
    var n = 0;
    for (var y = 0; y < _cell; y++) {
      for (var x = 0; x < _cell; x++) {
        final pa = bytes.getUint32(
          ((oa.top + y) * atlas.image.width + oa.left + x) * 4,
        );
        final pb = bytes.getUint32(
          ((ob.top + y) * atlas.image.width + ob.left + x) * 4,
        );
        if (pa == pb) continue;
        for (var shift = 0; shift < 32; shift += 8) {
          if ((((pa >> shift) & 0xFF) - ((pb >> shift) & 0xFF)).abs() > 16) {
            n++;
            break;
          }
        }
      }
    }
    return n / (_cell * _cell);
  }
}
