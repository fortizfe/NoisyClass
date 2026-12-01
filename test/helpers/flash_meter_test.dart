import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'flash_meter.dart';

void main() {
  const width = 400;
  const height = 300;

  ByteData frame(int grey) {
    final bytes = Uint8List(width * height * 4);
    for (var p = 0; p < width * height; p++) {
      bytes
        ..[p * 4] = grey
        ..[p * 4 + 1] = grey
        ..[p * 4 + 2] = grey
        ..[p * 4 + 3] = 255;
    }
    return ByteData.sublistView(bytes);
  }

  test('black and white at 10 Hz is 10 flashes per second', () {
    final meter = FlashMeter(width, height);
    for (var f = 0; f < 60; f++) {
      meter.add(frame((f ~/ 3).isEven ? 0 : 255));
    }
    expect(meter.maxFlashesPerSecond(), greaterThanOrEqualTo(9));
  });

  test('one fade from black to white and back is one flash', () {
    final meter = FlashMeter(width, height);
    for (var f = 0; f <= 60; f++) {
      meter.add(frame((f <= 30 ? f : 60 - f) * 255 ~/ 30));
    }
    expect(meter.maxFlashesPerSecond(), 1);
  });

  /// A frame painted pixel by pixel: [grey] gives each pixel's 0–255 grey.
  ByteData paint(int Function(int x, int y) grey) {
    final bytes = Uint8List(width * height * 4);
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        final p = (y * width + x) * 4;
        final g = grey(x, y);
        bytes
          ..[p] = g
          ..[p + 1] = g
          ..[p + 2] = g
          ..[p + 3] = 255;
      }
    }
    return ByteData.sublistView(bytes);
  }

  test('a patch of 25 % of the view, black ↔ grey 150 at 5 Hz, flashes', () {
    // 172 × 128 px ≥ 25 % of 341 × 256; ΔL ≈ 0.30. The mean of the view
    // only changes 0.075: only counting pixels sees it.
    final meter = FlashMeter(width, height);
    for (var f = 0; f < 60; f++) {
      final on = (f ~/ 6).isOdd;
      meter.add(paint((x, y) => on && x < 172 && y < 128 ? 150 : 0));
    }
    expect(meter.maxFlashesPerSecond(), greaterThan(3));
  });

  test('black and white stripes shifted 6 px at 12 Hz flash', () {
    // Every pixel alternates while the mean stays the same.
    final meter = FlashMeter(width, height);
    for (var f = 0; f < 60; f++) {
      final shift = (f * 24 ~/ 60).isOdd ? 6 : 0;
      meter.add(paint((x, y) => ((x + shift) ~/ 6).isEven ? 255 : 0));
    }
    expect(meter.maxFlashesPerSecond(), greaterThan(3));
  });

  test('small changes (under 10 %) are no flash', () {
    final meter = FlashMeter(width, height);
    for (var f = 0; f < 60; f++) {
      meter.add(frame(f.isEven ? 120 : 128));
    }
    expect(meter.maxFlashesPerSecond(), 0);
  });
}
