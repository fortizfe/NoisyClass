import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/physics/ball_world.dart';
import 'package:noisyclass/ui/playground/skins/ball_mood.dart';
import 'package:noisyclass/ui/playground/skins/sprite_atlas.dart';

/// Draws every ball of [world] with one `drawRawAtlas` call, in the current
/// [mood] and moved sideways by [shake] (HU-03). The transform and rect
/// buffers are allocated once; a frame only writes numbers.
class PlaygroundPainter extends CustomPainter {
  new({
    required this.world,
    required this.atlas,
    required this.rolls,
    required this.mood,
    required this.shake,
    required Listenable repaint,
  }) : super(repaint: repaint);

  final BallWorld world;
  final SpriteAtlas atlas;

  /// Read on every paint: calm or angry.
  final ValueListenable<BallMood> mood;

  /// Read on every paint: sideways offset (px) while the area shakes.
  final ValueListenable<double> shake;

  /// The sprite turns with the ball (themes that roll), while calm.
  final bool rolls;

  final Float32List _transforms = Float32List(BallWorld.capacity * 4);
  final Float32List _rects = Float32List(BallWorld.capacity * 4);
  // Medium: mipmaps, the sprites shrink up to ~4× on a phone.
  final Paint _paint = Paint()..filterQuality = FilterQuality.medium;

  // Views of the first `count` entries, made again only when it changes.
  int _viewCount = -1;
  Float32List _transformsView = Float32List(0);
  Float32List _rectsView = Float32List(0);

  @override
  void paint(Canvas canvas, Size size) {
    final count = world.count;
    if (count == 0) return;
    if (count != _viewCount) {
      _viewCount = count;
      _transformsView = Float32List.sublistView(_transforms, 0, count * 4);
      _rectsView = Float32List.sublistView(_rects, 0, count * 4);
    }
    final anchor = atlas.cellSize / 2;
    final ballMood = mood.value;
    // The angry look is always upright, even on balls that roll (user
    // decision 2026-12-01): a frown reads only the right way up.
    final turns = rolls && ballMood == BallMood.calm;
    for (var i = 0; i < count; i++) {
      final scale = world.radius[i] / atlas.spriteRadius;
      final angle = turns ? world.angle[i] : 0.0;
      final scos = scale * math.cos(angle);
      final ssin = scale * math.sin(angle);
      final o = i * 4;
      _transforms
        ..[o] = scos
        ..[o + 1] = ssin
        ..[o + 2] = world.x[i] - scos * anchor + ssin * anchor
        ..[o + 3] = world.y[i] - ssin * anchor - scos * anchor;
      atlas.writeRect(_rects, i, variant: world.variant[i], mood: ballMood);
    }
    final offset = shake.value;
    if (offset != 0) {
      // Translation only (no brightness change); clipped to the play area.
      canvas
        ..save()
        ..clipRect(Offset.zero & size)
        ..translate(offset, 0);
    }
    canvas.drawRawAtlas(
      atlas.image,
      _transformsView,
      _rectsView,
      null,
      null,
      null,
      _paint,
    );
    if (offset != 0) canvas.restore();
  }

  @override
  bool shouldRepaint(PlaygroundPainter oldDelegate) =>
      !identical(oldDelegate.world, world) ||
      !identical(oldDelegate.atlas, atlas) ||
      oldDelegate.rolls != rolls ||
      !identical(oldDelegate.mood, mood) ||
      !identical(oldDelegate.shake, shake);
}
