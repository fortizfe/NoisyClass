// Draws the NoisyClass app icon (design.md section 6) and writes the source
// PNGs used by flutter_launcher_icons and the Linux runner.
//
// Art: system-blue (#0066D6) superellipse, three balls (red, yellow, cyan)
// resting on a white level bar with a small threshold marker. No text.
//
// Pure Dart (no dart:ui, no packages) so the output is reproducible on any
// machine with the Dart SDK:
//
//   dart run tool/generate_app_icon.dart
//   dart run flutter_launcher_icons
//
// Outputs (1024 x 1024):
// - assets/icon/app_icon.png             superellipse on a transparent canvas
//   (macOS, Windows, web, Linux window icon, Android < 8 legacy icon)
// - assets/icon/app_icon_full_bleed.png  opaque square; iOS applies its mask
// - assets/icon/app_icon_foreground.png  Android adaptive-icon foreground
//   (transparent background; flutter_launcher_icons adds a 16 % inset, which
//   keeps the art inside the 66/108 safe zone)
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

const int _size = 1024;

/// Samples per axis per pixel (4 x 4 = 16 samples) for anti-aliasing.
const int _ss = 4;

// Tokens from design.md (2.1 accent light, 2.2 ball palette).
const _accent = _Rgb(0x00, 0x66, 0xD6);
const _white = _Rgb(0xFF, 0xFF, 0xFF);
const _red = _Rgb(0xFF, 0x3B, 0x30);
const _yellow = _Rgb(0xFF, 0xCC, 0x00);
const _cyan = _Rgb(0x32, 0xAD, 0xE6);

/// macOS icon grid: the 824 px body is centred in the 1024 px canvas.
const double _macBody = 824 / 1024;

/// Superellipse exponent close to Apple's continuous-corner squircle.
const double _squircleN = 5;

void main() {
  final outDir = Directory('assets/icon')..createSync(recursive: true);

  _write(
    '${outDir.path}/app_icon.png',
    _render(background: _Background.squircle, scale: 1, tile: _macBody),
    alpha: true,
  );
  _write(
    '${outDir.path}/app_icon_full_bleed.png',
    _render(background: _Background.square, scale: 1, tile: 1),
    alpha: false,
  );
  _write(
    '${outDir.path}/app_icon_foreground.png',
    _render(background: _Background.none, scale: 1, tile: 1),
    alpha: true,
  );
}

enum _Background { squircle, square, none }

/// A shape in tile coordinates (0..1 on both axes) with a fill colour.
typedef _Layer = ({
  bool Function(double x, double y) hit,
  _Rgb color,
  double opacity,
});

/// The art, in tile coordinates. Content is centred vertically.
List<_Layer> _art() {
  const barLeft = 0.18;
  const barRight = 0.82;
  const barCenterY = 0.60;
  const barHeight = 0.07;
  const barTop = barCenterY - barHeight / 2;
  const levelRight = barLeft + (barRight - barLeft) * 0.58;
  const markerX = barLeft + (barRight - barLeft) * 0.96;
  const markerWidth = 0.024;
  const markerHeight = 0.15;

  bool ball(double x, double y, double cx, double r) =>
      _inCircle(x, y, cx, barTop - r, r);
  bool highlight(double x, double y, double cx, double r) =>
      _inCircle(x, y, cx - r * 0.38, barTop - r - r * 0.38, r * 0.22);

  const balls = [
    (0.28, 0.095, _red),
    (0.49, 0.11, _yellow),
    (0.685, 0.09, _cyan),
  ];

  return [
    // Level track (translucent white), level fill and threshold marker.
    (
      hit: (x, y) => _inRoundedRect(
        x,
        y,
        barLeft,
        barTop,
        barRight,
        barTop + barHeight,
        barHeight / 2,
      ),
      color: _white,
      opacity: 0.38,
    ),
    (
      hit: (x, y) => _inRoundedRect(
        x,
        y,
        barLeft,
        barTop,
        levelRight,
        barTop + barHeight,
        barHeight / 2,
      ),
      color: _white,
      opacity: 1,
    ),
    (
      hit: (x, y) => _inRoundedRect(
        x,
        y,
        markerX - markerWidth / 2,
        barCenterY - markerHeight / 2,
        markerX + markerWidth / 2,
        barCenterY + markerHeight / 2,
        markerWidth / 2,
      ),
      color: _white,
      opacity: 1,
    ),
    for (final (cx, r, color) in balls) ...[
      (hit: (x, y) => ball(x, y, cx, r), color: color, opacity: 1),
      (hit: (x, y) => highlight(x, y, cx, r), color: _white, opacity: 0.45),
    ],
  ];
}

/// Renders straight-alpha RGBA. [tile] is the side of the blue shape as a
/// fraction of the canvas; [scale] shrinks the art inside the tile.
Uint8List _render({
  required _Background background,
  required double scale,
  required double tile,
}) {
  final art = _art();
  final pixels = Uint8List(_size * _size * 4);
  final offset = (1 - tile) / 2;

  for (var py = 0; py < _size; py++) {
    for (var px = 0; px < _size; px++) {
      // Coverage per layer: background first, then the art in order.
      var bgCoverage = 0;
      final artCoverage = List<int>.filled(art.length, 0);
      for (var sy = 0; sy < _ss; sy++) {
        for (var sx = 0; sx < _ss; sx++) {
          final cx = (px + (sx + 0.5) / _ss) / _size;
          final cy = (py + (sy + 0.5) / _ss) / _size;
          // Canvas → tile coordinates.
          final tx = (cx - offset) / tile;
          final ty = (cy - offset) / tile;
          if (_inBackground(background, tx, ty)) bgCoverage++;
          // Tile → art coordinates (scaled around the centre).
          final ax = (tx - 0.5) / scale + 0.5;
          final ay = (ty - 0.5) / scale + 0.5;
          for (var i = 0; i < art.length; i++) {
            if (art[i].hit(ax, ay)) artCoverage[i]++;
          }
        }
      }

      var r = 0.0;
      var g = 0.0;
      var b = 0.0;
      var a = 0.0;
      void over(_Rgb c, double alpha) {
        if (alpha <= 0) return;
        final outA = alpha + a * (1 - alpha);
        r = (c.r * alpha + r * a * (1 - alpha)) / outA;
        g = (c.g * alpha + g * a * (1 - alpha)) / outA;
        b = (c.b * alpha + b * a * (1 - alpha)) / outA;
        a = outA;
      }

      const samples = _ss * _ss;
      over(_accent, bgCoverage / samples);
      for (var i = 0; i < art.length; i++) {
        over(art[i].color, art[i].opacity * artCoverage[i] / samples);
      }

      final o = (py * _size + px) * 4;
      pixels[o] = r.round().clamp(0, 255);
      pixels[o + 1] = g.round().clamp(0, 255);
      pixels[o + 2] = b.round().clamp(0, 255);
      pixels[o + 3] = (a * 255).round().clamp(0, 255);
    }
  }
  return pixels;
}

bool _inBackground(_Background background, double x, double y) {
  switch (background) {
    case _Background.none:
      return false;
    case _Background.square:
      return true;
    case _Background.squircle:
      final dx = (x - 0.5).abs() * 2;
      final dy = (y - 0.5).abs() * 2;
      return math.pow(dx, _squircleN) + math.pow(dy, _squircleN) <= 1;
  }
}

bool _inCircle(double x, double y, double cx, double cy, double r) {
  final dx = x - cx;
  final dy = y - cy;
  return dx * dx + dy * dy <= r * r;
}

bool _inRoundedRect(
  double x,
  double y,
  double left,
  double top,
  double right,
  double bottom,
  double radius,
) {
  if (x < left || x > right || y < top || y > bottom) return false;
  final nx = x.clamp(left + radius, right - radius);
  final ny = y.clamp(top + radius, bottom - radius);
  return _inCircle(x, y, nx, ny, radius);
}

/// Minimal PNG encoder (8-bit RGBA or RGB, filter 0, zlib from dart:io).
void _write(String path, Uint8List rgba, {required bool alpha}) {
  final channels = alpha ? 4 : 3;
  final raw = BytesBuilder(copy: false);
  for (var y = 0; y < _size; y++) {
    raw.addByte(0);
    for (var x = 0; x < _size; x++) {
      final o = (y * _size + x) * 4;
      raw.add(rgba.sublist(o, o + channels));
    }
  }

  final ihdr = ByteData(13)
    ..setUint32(0, _size)
    ..setUint32(4, _size)
    ..setUint8(8, 8)
    ..setUint8(9, alpha ? 6 : 2);

  final png = BytesBuilder(copy: false)
    ..add(const [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A])
    ..add(_chunk('IHDR', ihdr.buffer.asUint8List()))
    ..add(_chunk('IDAT', ZLibEncoder(level: 9).convert(raw.takeBytes())))
    ..add(_chunk('IEND', const []));
  File(path).writeAsBytesSync(png.takeBytes());
  stdout.writeln('Wrote $path');
}

Uint8List _chunk(String type, List<int> data) {
  final typeBytes = type.codeUnits;
  final out = ByteData(12 + data.length)..setUint32(0, data.length);
  final bytes = out.buffer.asUint8List()
    ..setRange(4, 8, typeBytes)
    ..setRange(8, 8 + data.length, data);
  out.setUint32(8 + data.length, _crc32(bytes.sublist(4, 8 + data.length)));
  return bytes;
}

final List<int> _crcTable = List<int>.generate(256, (n) {
  var c = n;
  for (var k = 0; k < 8; k++) {
    c = (c & 1) != 0 ? 0xEDB88320 ^ (c >>> 1) : c >>> 1;
  }
  return c;
});

int _crc32(List<int> bytes) {
  var c = 0xFFFFFFFF;
  for (final b in bytes) {
    c = _crcTable[(c ^ b) & 0xFF] ^ (c >>> 8);
  }
  return c ^ 0xFFFFFFFF;
}

class _Rgb {
  const new(this.r, this.g, this.b);

  final int r;
  final int g;
  final int b;
}
