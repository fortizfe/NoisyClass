import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/playground/skins/ball_skin.dart';

/// Every variant of a skin rasterised once, side by side in one image, so
/// all the balls are drawn with a single `drawRawAtlas`. Rebuilt only when
/// the skin, the largest radius, the pixel ratio or the brightness change.
class SpriteAtlas {
  new _({
    required this.image,
    required this.cellSize,
    required this.spriteRadius,
    required this.skin,
    required this._radius,
    required this._devicePixelRatio,
    required this._brightness,
  });

  /// Draws [skin] for balls up to [radius] logical px.
  factory build({
    required BallSkin skin,
    required double radius,
    required double devicePixelRatio,
    required Brightness brightness,
  }) {
    final spriteRadius = radius * devicePixelRatio;
    // Room around each sprite so smoothing never picks up a neighbour.
    final cell = (2 * spriteRadius + 2 * _padding).ceil();
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    for (var variant = 0; variant < skin.variantCount; variant++) {
      canvas
        ..save()
        ..translate(variant * cell + cell / 2, cell / 2);
      skin.paintSprite(canvas, spriteRadius, variant, brightness);
      canvas.restore();
    }
    final picture = recorder.endRecording();
    final image = picture.toImageSync(cell * skin.variantCount, cell);
    picture.dispose();
    return SpriteAtlas._(
      image: image,
      cellSize: cell.toDouble(),
      spriteRadius: spriteRadius,
      skin: skin,
      radius: radius,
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
  final double _radius;
  final double _devicePixelRatio;
  final Brightness _brightness;

  /// Whether this atlas already draws [skin] at these settings.
  bool matches(
    BallSkin skin,
    double radius,
    double devicePixelRatio,
    Brightness brightness,
  ) =>
      identical(skin, this.skin) &&
      radius == _radius &&
      devicePixelRatio == _devicePixelRatio &&
      brightness == _brightness;

  /// Writes the cell of [variant] (`variant % variantCount`) at entry
  /// [index] of [rects] (left, top, right, bottom).
  void writeRect(Float32List rects, int index, {required int variant}) {
    final left = (variant % skin.variantCount) * cellSize;
    rects
      ..[index * 4] = left
      ..[index * 4 + 1] = 0
      ..[index * 4 + 2] = left + cellSize
      ..[index * 4 + 3] = cellSize;
  }

  void dispose() => image.dispose();
}
