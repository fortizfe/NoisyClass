import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

/// Flash analysis of WCAG 2.3.1 the way PEAT / Harding do it: the mean
/// relative luminance of every 341 × 256 px window (≈ 10° of view at a
/// normal distance) frame by frame. A transition is a change of the mean of
/// at least 0.10 whose darker side is under 0.80; a flash is a pair of
/// opposing transitions.
class FlashMeter {
  new(this._width, this._height)
    : _xs = [for (var x = 0; x + window.width <= _width; x += _step) x],
      _ys = [for (var y = 0; y + window.height <= _height; y += _step) y];

  static const ui.Size window = ui.Size(341, 256);
  static const int _step = 16;
  static const double _change = 0.1;
  static const double _darkerBelow = 0.8;

  final int _width;
  final int _height;
  final List<int> _xs;
  final List<int> _ys;
  final List<List<double>> _means = [];

  /// Adds one frame (RGBA bytes of [_width] × [_height]).
  void add(ByteData rgba) {
    final w = _width;
    final sums = List.generate(_height + 1, (_) => Float64List(w + 1));
    for (var y = 0; y < _height; y++) {
      var row = 0.0;
      for (var x = 0; x < w; x++) {
        final p = (y * w + x) * 4;
        row +=
            0.2126 * _linear(rgba.getUint8(p)) +
            0.7152 * _linear(rgba.getUint8(p + 1)) +
            0.0722 * _linear(rgba.getUint8(p + 2));
        sums[y + 1][x + 1] = sums[y][x + 1] + row;
      }
    }
    final ww = window.width.toInt();
    final wh = window.height.toInt();
    _means.add([
      for (final y in _ys)
        for (final x in _xs)
          (sums[y + wh][x + ww] -
                  sums[y][x + ww] -
                  sums[y + wh][x] +
                  sums[y][x]) /
              (ww * wh),
    ]);
  }

  /// Most flashes of any window within [framesPerSecond] frames in a row.
  int maxFlashesPerSecond({int framesPerSecond = 60}) {
    var worst = 0;
    for (var k = 0; k < _means.first.length; k++) {
      final times = <int>[];
      // Before the first transition: the lowest and highest so far; after
      // it, the extreme reached in the current direction.
      var low = _means.first[k];
      var high = low;
      var direction = 0;
      for (var f = 1; f < _means.length; f++) {
        final mean = _means[f][k];
        if (direction == 0) {
          low = math.min(low, mean);
          high = math.max(high, mean);
        }
        final rising = direction <= 0 && mean - low >= _change;
        final falling = direction >= 0 && high - mean >= _change;
        if (rising && low < _darkerBelow) {
          times.add(f);
          direction = 1;
          high = mean;
        } else if (falling && mean < _darkerBelow) {
          times.add(f);
          direction = -1;
          low = mean;
        } else if (direction > 0) {
          high = math.max(high, mean);
        } else if (direction < 0) {
          low = math.min(low, mean);
        }
      }
      for (var i = 0; i < times.length; i++) {
        var n = 0;
        while (i + n < times.length &&
            times[i + n] - times[i] < framesPerSecond) {
          n++;
        }
        worst = math.max(worst, n ~/ 2);
      }
    }
    return worst;
  }

  static double _linear(int channel) {
    final s = channel / 255;
    return s <= 0.04045
        ? s / 12.92
        : math.pow((s + 0.055) / 1.055, 2.4).toDouble();
  }
}
