import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:noisyclass/domain/audio/noise_level_meter.dart';

const _sampleRate = 16000;

/// 100 ms of mono PCM16 little-endian.
const _chunkSamples = 1600;

Uint8List _pcm(int samples, int Function(int i) sample) {
  final data = ByteData(samples * 2);
  for (var i = 0; i < samples; i++) {
    data.setInt16(i * 2, sample(i), Endian.little);
  }
  return data.buffer.asUint8List();
}

Uint8List _silence([int samples = _chunkSamples]) => _pcm(samples, (_) => 0);

/// Square wave whose RMS is [rms] (0–1 of full scale).
Uint8List _square(double rms, [int samples = _chunkSamples]) {
  final amplitude = (rms * 32768).round();
  return _pcm(samples, (i) => i.isEven ? amplitude : -amplitude);
}

/// 1 kHz sine at [dbfs] RMS.
Uint8List _sine(double dbfs, [int samples = _chunkSamples]) {
  final rms = math.pow(10, dbfs / 20);
  final peak = rms * math.sqrt2 * 32768;
  return _pcm(
    samples,
    (i) => (peak * math.sin(2 * math.pi * 1000 * i / _sampleRate)).round(),
  );
}

double _feed(NoiseLevelMeter meter, Uint8List chunk, int times) {
  var level = meter.level;
  for (var i = 0; i < times; i++) {
    level = meter.add(chunk);
  }
  return level;
}

void main() {
  late NoiseLevelMeter meter;

  setUp(() => meter = NoiseLevelMeter(sampleRate: _sampleRate));

  test('starts at 0', () {
    expect(meter.level, 0);
  });

  test('silence stays at 0', () {
    expect(_feed(meter, _silence(), 20), closeTo(0, 0.001));
  });

  test('a steady -20 dBFS tone settles at 80', () {
    expect(_feed(meter, _sine(-20), 30), closeTo(80, 0.2));
  });

  test('-60 dBFS is the floor (0) and -10 dBFS the ceiling (100)', () {
    expect(_feed(meter, _sine(-60), 30), closeTo(0, 0.2));
    meter.reset();
    expect(_feed(meter, _sine(-10), 30), closeTo(100, 0.2));
  });

  test('saturation clamps to 100', () {
    expect(_feed(meter, _square(1), 30), closeTo(100, 0.001));
    expect(meter.level, lessThanOrEqualTo(100));
  });

  test('rises fast: one 100 ms chunk covers 1 - e^(-0.1/0.08) of the step', () {
    final level = meter.add(_sine(-20));
    expect(level, closeTo(80 * (1 - math.exp(-0.1 / 0.08)), 0.3));
  });

  test('falls slowly: one 100 ms chunk of silence covers 1 - e^(-0.1/0.4)', () {
    _feed(meter, _sine(-20), 30);
    final level = meter.add(_silence());
    expect(level, closeTo(80 * math.exp(-0.1 / 0.4), 0.3));
    expect(level, greaterThan(60));
  });

  test('smoothing uses the chunk duration (two 50 ms = one 100 ms)', () {
    final halves = NoiseLevelMeter(sampleRate: _sampleRate);
    final chunk = _square(0.1);
    final half = _square(0.1, _chunkSamples ~/ 2);

    final once = meter.add(chunk);
    halves
      ..add(half)
      ..add(half);

    expect(halves.level, closeTo(once, 1e-9));
  });

  test('an odd-length chunk keeps the dangling byte for the next one', () {
    final whole = _square(0.1, 3200);
    final split = NoiseLevelMeter(sampleRate: _sampleRate);

    meter.add(whole);
    split
      ..add(Uint8List.sublistView(whole, 0, 3))
      ..add(Uint8List.sublistView(whole, 3));

    expect(split.level, closeTo(meter.level, 1e-9));
  });

  test('reads a chunk that starts at an odd byte offset', () {
    final aligned = _square(0.1);
    final backing = Uint8List(aligned.length + 1)..setAll(1, aligned);
    final odd = Uint8List.sublistView(backing, 1);
    expect(odd.offsetInBytes.isOdd, isTrue);

    final reference = NoiseLevelMeter(sampleRate: _sampleRate)..add(aligned);
    expect(meter.add(odd), closeTo(reference.level, 1e-9));
  });

  test('an empty chunk leaves the level unchanged', () {
    _feed(meter, _sine(-20), 30);
    final before = meter.level;
    expect(meter.add(Uint8List(0)), before);
  });

  test('reset goes back to 0 and drops a dangling byte', () {
    _feed(meter, _sine(-20), 30);
    meter
      ..add(Uint8List(1))
      ..reset();
    expect(meter.level, 0);
    expect(meter.add(_silence()), closeTo(0, 0.001));
  });
}
