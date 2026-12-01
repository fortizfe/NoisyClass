import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/physics/ball_count.dart';
import 'package:noisyclass/domain/physics/ball_world.dart';
import 'package:noisyclass/ui/playground/skins/ball_skin.dart';

/// Every variant of a skin rasterised once, in a square grid in one image
/// (it stays within GPU texture limits with many variants), so all the
/// balls are drawn with a single `drawRawAtlas`. Drawn at the largest ball
/// the theme can have on any screen, so resizing the window never redraws
/// it: only a new skin, pixel ratio or brightness does.
class SpriteAtlas {
  new _({
    required this.image,
    required this.cellSize,
    required this.spriteRadius,
    required this.skin,
    required this._columns,
    required this._devicePixelRatio,
    required this._brightness,
  });

  /// Draws [skin] at [devicePixelRatio] and [brightness].
  factory build({
    required BallSkin skin,
    required double devicePixelRatio,
    required Brightness brightness,
  }) {
    final spriteRadius =
        maxMeanBallRadius *
        BallWorld.maxScale *
        skin.profile.sizeFactor *
        devicePixelRatio;
    final count = skin.variantCount;
    final columns = math.sqrt(count).ceil();
    final rows = (count / columns).ceil();
    // Room around each sprite so smoothing never picks up a neighbour.
    final cell = (2 * spriteRadius + 2 * _padding).ceil();
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    for (var variant = 0; variant < count; variant++) {
      canvas
        ..save()
        ..translate(
          (variant % columns) * cell + cell / 2,
          (variant ~/ columns) * cell + cell / 2,
        );
      skin.paintSprite(canvas, spriteRadius, variant, brightness);
      canvas.restore();
    }
    final picture = recorder.endRecording();
    final image = picture.toImageSync(cell * columns, cell * rows);
    picture.dispose();
    return SpriteAtlas._(
      image: image,
      cellSize: cell.toDouble(),
      spriteRadius: spriteRadius,
      skin: skin,
      columns: columns,
      devicePixelRatio: devicePixelRatio,
      brightness: brightness,
    );
  }

  static const int _padding = 2;

  final ui.Image image;

  /// Side of each square cell (physical px).
  final double cellSize;

  /// Radius of the sprites in the image (physical px).
  final double spriteRadius;

  /// The skin drawn.
  final BallSkin skin;
  final int _columns;
  final double _devicePixelRatio;
  final Brightness _brightness;

  /// Whether this atlas already draws [skin] at these settings.
  bool matches(BallSkin skin, double devicePixelRatio, Brightness brightness) =>
      identical(skin, this.skin) &&
      devicePixelRatio == _devicePixelRatio &&
      brightness == _brightness;

  /// Writes the cell of [variant] (`variant % variantCount`) at entry
  /// [index] of [rects] (left, top, right, bottom).
  void writeRect(Float32List rects, int index, {required int variant}) {
    final cell = variant % skin.variantCount;
    final left = (cell % _columns) * cellSize;
    final top = (cell ~/ _columns) * cellSize;
    rects
      ..[index * 4] = left
      ..[index * 4 + 1] = top
      ..[index * 4 + 2] = left + cellSize
      ..[index * 4 + 3] = top + cellSize;
  }

  void dispose() => image.dispose();
}
