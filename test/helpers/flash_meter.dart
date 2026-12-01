import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

/// Flash analysis of WCAG 2.3.1 over windows of 341 × 256 px (≈ 10° of
/// view at a normal distance), frame by frame, with two criteria:
///
/// - **Mean** (PEAT / Harding): the mean relative luminance of the window
///   changes by at least 0.10 with its darker side under 0.80.
/// - **Pixels**: at least 25 % of the window's pixels make such a
///   transition in the same direction in the same frame (a patch that
///   flashes, or a pattern that shifts: the mean hides both).
///
/// A flash is a pair of opposing transitions; the result is the most
/// flashes any window has within one second.
class FlashMeter {
  new(this._width, this._height)
    : _xs = [for (var x = 0; x + window.width <= _width; x += _step) x],
      _ys = [for (var y = 0; y + window.height <= _height; y += _step) y],
      _low = Float64List(_width * _height),
      _high = Float64List(_width * _height),
      _direction = Int8List(_width * _height),
      _lum = Float64List(_width * _height),
      _sums = Float64List((_width + 1) * (_height + 1)),
      _ups = Int32List((_width + 1) * (_height + 1)),
      _downs = Int32List((_width + 1) * (_height + 1));

  static const ui.Size window = ui.Size(341, 256);
  static const int _step = 16;
  static const double _change = 0.1;
  static const double _darkerBelow = 0.8;
  static const double _areaShare = 0.25;

  /// sRGB channel (0–255) → linear light.
  static final Float64List _linear = Float64List.fromList([
    for (var c = 0; c < 256; c++) _toLinear(c / 255),
  ]);

  static double _toLinear(double s) =>
      s <= 0.04045 ? s / 12.92 : math.pow((s + 0.055) / 1.055, 2.4).toDouble();

  final int _width;
  final int _height;
  final List<int> _xs;
  final List<int> _ys;

  // Per pixel: lowest/highest since the last transition, and its direction.
  final Float64List _low;
  final Float64List _high;
  final Int8List _direction;
  final Float64List _lum;

  // Integral images, reused every frame.
  final Float64List _sums;
  final Int32List _ups;
  final Int32List _downs;

  /// Per window: its mean luminance, frame by frame…
  final List<List<double>> _means = [];

  /// …and the frames where ≥ 25 % of its pixels went up / down.
  final List<List<bool>> _pixelUps = [];
  final List<List<bool>> _pixelDowns = [];
  int _frames = 0;

  /// Adds one frame (RGBA bytes of width × height).
  void add(ByteData rgba) {
    final w = _width;
    final stride = w + 1;
    for (var y = 0; y < _height; y++) {
      var sum = 0.0;
      var ups = 0;
      var downs = 0;
      for (var x = 0; x < w; x++) {
        final i = y * w + x;
        final p = i * 4;
        final l =
            0.2126 * _linear[rgba.getUint8(p)] +
            0.7152 * _linear[rgba.getUint8(p + 1)] +
            0.0722 * _linear[rgba.getUint8(p + 2)];
        _lum[i] = l;
        sum += l;
        if (_frames == 0) {
          _low[i] = l;
          _high[i] = l;
        } else {
          switch (_transition(i, l)) {
            case 1:
              ups++;
            case -1:
              downs++;
          }
        }
        final o = (y + 1) * stride + x + 1;
        _sums[o] = _sums[o - stride] + sum;
        _ups[o] = _ups[o - stride] + ups;
        _downs[o] = _downs[o - stride] + downs;
      }
    }

    final ww = window.width.toInt();
    final wh = window.height.toInt();
    final area = ww * wh;
    final means = <double>[];
    final pixelUps = <bool>[];
    final pixelDowns = <bool>[];
    double box(List<num> table, int x, int y) =>
        (table[(y + wh) * stride + x + ww] -
                table[y * stride + x + ww] -
                table[(y + wh) * stride + x] +
                table[y * stride + x])
            .toDouble();
    for (final y in _ys) {
      for (final x in _xs) {
        means.add(box(_sums, x, y) / area);
        pixelUps.add(box(_ups, x, y) >= _areaShare * area);
        pixelDowns.add(box(_downs, x, y) >= _areaShare * area);
      }
    }
    _means.add(means);
    _pixelUps.add(pixelUps);
    _pixelDowns.add(pixelDowns);
    _frames++;
  }

  /// Follows pixel [i] to [l]: +1 or −1 when it makes a transition.
  int _transition(int i, double l) {
    final direction = _direction[i];
    if (direction == 0) {
      _low[i] = math.min(_low[i], l);
      _high[i] = math.max(_high[i], l);
    }
    if (direction <= 0 && l - _low[i] >= _change && _low[i] < _darkerBelow) {
      _direction[i] = 1;
      _high[i] = l;
      return 1;
    }
    if (direction >= 0 && _high[i] - l >= _change && l < _darkerBelow) {
      _direction[i] = -1;
      _low[i] = l;
      return -1;
    }
    if (direction > 0) _high[i] = math.max(_high[i], l);
    if (direction < 0) _low[i] = math.min(_low[i], l);
    return 0;
  }

  /// Most flashes of any window within [framesPerSecond] frames in a row,
  /// by either criterion.
  int maxFlashesPerSecond({int framesPerSecond = 60}) {
    var worst = 0;
    for (var k = 0; k < _means.first.length; k++) {
      worst = math.max(
        worst,
        math.max(
          _flashes(_meanTransitions(k), framesPerSecond),
          _flashes(_pixelTransitions(k), framesPerSecond),
        ),
      );
    }
    return worst;
  }

  /// Frames where the mean of window [k] makes an opposing transition.
  List<int> _meanTransitions(int k) {
    final times = <int>[];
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
    return times;
  }

  /// Frames where ≥ 25 % of window [k]'s pixels went the other way than in
  /// its last such frame (up and down in one frame are two transitions).
  List<int> _pixelTransitions(int k) {
    final times = <int>[];
    var direction = 0;
    for (var f = 0; f < _pixelUps.length; f++) {
      if (_pixelUps[f][k] && direction != 1) {
        times.add(f);
        direction = 1;
      }
      if (_pixelDowns[f][k] && direction != -1) {
        times.add(f);
        direction = -1;
      }
    }
    return times;
  }

  static int _flashes(List<int> times, int framesPerSecond) {
    var worst = 0;
    for (var i = 0; i < times.length; i++) {
      var n = 0;
      while (i + n < times.length &&
          times[i + n] - times[i] < framesPerSecond) {
        n++;
      }
      worst = math.max(worst, n ~/ 2);
    }
    return worst;
  }
}
