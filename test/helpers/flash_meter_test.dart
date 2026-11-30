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

  test('small changes (under 10 %) are no flash', () {
    final meter = FlashMeter(width, height);
    for (var f = 0; f < 60; f++) {
      meter.add(frame(f.isEven ? 120 : 128));
    }
    expect(meter.maxFlashesPerSecond(), 0);
  });
}
