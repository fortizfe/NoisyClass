import 'dart:math' as math;
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/physics/ball_world.dart';
import 'package:noisyclass/ui/playground/skins/sprite_atlas.dart';

/// Draws every ball of [world] with one `drawRawAtlas` call. The transform
/// and rect buffers are allocated once; a frame only writes numbers.
class PlaygroundPainter extends CustomPainter {
  new({
    required this.world,
    required this.atlas,
    required this.rolls,
    required Listenable repaint,
  }) : super(repaint: repaint);

  final BallWorld world;
  final SpriteAtlas atlas;

  /// The sprite turns with the ball (themes that roll).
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
    for (var i = 0; i < count; i++) {
      final scale = world.radius[i] / atlas.spriteRadius;
      final angle = rolls ? world.angle[i] : 0.0;
      final scos = scale * math.cos(angle);
      final ssin = scale * math.sin(angle);
      final o = i * 4;
      _transforms
        ..[o] = scos
        ..[o + 1] = ssin
        ..[o + 2] = world.x[i] - scos * anchor + ssin * anchor
        ..[o + 3] = world.y[i] - ssin * anchor - scos * anchor;
      atlas.writeRect(_rects, i, variant: world.variant[i]);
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
  }

  @override
  bool shouldRepaint(PlaygroundPainter oldDelegate) =>
      !identical(oldDelegate.world, world) ||
      !identical(oldDelegate.atlas, atlas) ||
      oldDelegate.rolls != rolls;
}
