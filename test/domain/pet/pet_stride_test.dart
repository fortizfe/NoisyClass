import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:noisyclass/domain/pet/pet_stride.dart';

/// The clock of a pet's own steps and how much of them shows (plan 008,
/// HU-01): taken out of the elephant, shared with the panda.
void main() {
  late PetStride stride;

  setUp(() => stride = PetStride());

  test('starts still: no time, no weight', () {
    expect(stride.time, 0);
    expect(stride.weight, 0);
    expect(stride.phase(1.6), 0);
  });

  test('the clock only runs while it steps', () {
    stride
      ..advance(0.5, stepping: true)
      ..advance(0.3, stepping: false);
    expect(stride.time, closeTo(0.5, 1e-9));
  });

  test('phase: where the clock is in a stride of [period] s, in radians', () {
    stride.advance(0.4, stepping: true);
    expect(stride.phase(1.6), closeTo(math.pi / 2, 1e-9));
  });

  test('the weight fades in while it steps and out when it stops, a share '
      'of the way each time', () {
    stride.blend(0.5, stepping: true, reducedMotion: false);
    expect(stride.weight, closeTo(0.5, 1e-9));
    stride.blend(0.5, stepping: true, reducedMotion: false);
    expect(stride.weight, closeTo(0.75, 1e-9));
    stride.blend(0.5, stepping: false, reducedMotion: false);
    expect(stride.weight, closeTo(0.375, 1e-9));
  });

  test('stopped and faded out, the clock starts again from a still '
      'stance', () {
    stride
      ..advance(0.7, stepping: true)
      ..blend(1, stepping: true, reducedMotion: false);
    for (var i = 0; i < 3; i++) {
      stride.blend(0.9, stepping: false, reducedMotion: false);
    }
    expect(stride.weight, lessThan(0.01));
    expect(stride.time, 0);
  });

  test('still fading out, the clock keeps its place', () {
    stride
      ..advance(0.7, stepping: true)
      ..blend(1, stepping: true, reducedMotion: false)
      ..blend(0.5, stepping: false, reducedMotion: false);
    expect(stride.time, closeTo(0.7, 1e-9));
  });

  test('with reduced motion the weight is 0 at once', () {
    stride
      ..blend(1, stepping: true, reducedMotion: false)
      ..blend(0.1, stepping: false, reducedMotion: true);
    expect(stride.weight, 0);
  });

  test('reset: back to still', () {
    stride
      ..advance(0.7, stepping: true)
      ..blend(0.6, stepping: true, reducedMotion: false)
      ..reset();
    expect(stride.time, 0);
    expect(stride.weight, 0);
  });
}
