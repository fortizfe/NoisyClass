import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/physics/ball_world.dart';
import 'package:noisyclass/ui/playground/skins/ball_mood.dart';
import 'package:noisyclass/ui/playground/skins/face_ball_skin.dart';
import 'package:noisyclass/ui/playground/skins/sprite_atlas.dart';
import 'package:noisyclass/ui/playground/widgets/playground_painter.dart';

void main() {
  /// Balls that have rolled: noise for a while, so their angles vary.
  BallWorld rolledWorld() {
    final world = BallWorld(random: math.Random(7))
      ..resize(390, 600, count: 60, meanRadius: 16);
    for (var i = 0; i < 240; i++) {
      world.advance(1 / 60, level: 70);
    }
    return world;
  }

  /// The sin × scale of each ball's sprite transform (0 = upright).
  Future<List<double>> sines(
    WidgetTester tester,
    BallMood mood, {
    bool rolls = true,
  }) async {
    final world = rolledWorld();
    final atlas = SpriteAtlas.build(
      skin: const FaceBallSkin(),
      devicePixelRatio: 1,
      brightness: Brightness.light,
    );
    addTearDown(atlas.dispose);
    final canvas = _AtlasCanvas();
    PlaygroundPainter(
      world: world,
      atlas: atlas,
      rolls: rolls,
      mood: ValueNotifier(mood),
      shake: ValueNotifier(0),
      repaint: ValueNotifier(0),
    ).paint(canvas, const Size(390, 600));
    final transforms = canvas.transforms!;
    expect(transforms.length, world.count * 4);
    // The world really rolled.
    expect(
      [for (var i = 0; i < world.count; i++) world.angle[i]]
          .any((a) => math.sin(a).abs() > 0.1),
      isTrue,
    );
    return [for (var i = 0; i < world.count; i++) transforms[i * 4 + 1]];
  }

  testWidgets('calm: the sprites of a rolling theme turn with the ball', (
    tester,
  ) async {
    final calm = await sines(tester, BallMood.calm);
    expect(calm.any((s) => s.abs() > 0.01), isTrue);
  });

  testWidgets('angry: the face is always upright, even while rolling '
      '(user decision 2026-12-01)', (tester) async {
    final angry = await sines(tester, BallMood.angry);
    expect(angry, everyElement(0));
  });

  testWidgets('a theme that does not roll is always upright', (tester) async {
    final calm = await sines(tester, BallMood.calm, rolls: false);
    expect(calm, everyElement(0));
  });
}

/// Keeps what `drawRawAtlas` received.
class _AtlasCanvas extends Fake implements Canvas {
  Float32List? transforms;

  @override
  void drawRawAtlas(
    ui.Image atlas,
    Float32List rstTransforms,
    Float32List rects,
    Int32List? colors,
    BlendMode? blendMode,
    Rect? cullRect,
    Paint paint,
  ) => transforms = Float32List.fromList(rstTransforms);
}
