import 'dart:math' as math;
import 'dart:typed_data';

/// Turns mono PCM16 little-endian chunks into a smoothed noise level 0–100
/// (plan.md "HU-01 · Nivel 0–100"): RMS → dBFS → linear map of
/// [-60, -10] dBFS onto [0, 100], then an exponential follower that rises
/// fast and falls slowly.
///
/// The PCM bytes are only read, never kept: the audio lives in memory just
/// for the duration of [add].
///
/// ponytail: no per-device calibration. Ceiling: microphones with very
/// different gains give different levels for the same noise. Upgrade: a dB
/// offset in Settings.
///
/// ponytail: runs on the main isolate (~1 600 samples per 100 ms chunk,
/// microseconds). Ceiling: jank if profiling ever shows the calculation in
/// the frame budget. Upgrade: move it to `Isolate.run`.
class NoiseLevelMeter {
  new({required this.sampleRate});

  final int sampleRate;

  /// dBFS mapped to 0 and to 100. Tune both here after the manual test.
  static const double floorDbfs = -60;
  static const double ceilingDbfs = -10;

  /// Time constants of the follower, in seconds.
  static const double riseSeconds = 0.08;
  static const double fallSeconds = 0.40;

  /// −120 dBFS: keeps log10 away from 0.
  static const double _minRms = 1e-6;

  double _level = 0;
  int? _danglingByte;

  double get level => _level;

  /// Adds one chunk and returns the new level.
  double add(Uint8List chunk) {
    final bytes = _alignedBytes(chunk);
    final samples = bytes.lengthInBytes ~/ 2;
    if (samples == 0) return _level;

    final data = ByteData.sublistView(bytes);
    var sumOfSquares = 0.0;
    for (var i = 0; i < samples; i++) {
      final sample = data.getInt16(i * 2, Endian.little);
      sumOfSquares += sample * sample;
    }
    final rms = math.sqrt(sumOfSquares / samples) / 32768;
    final dbfs = 20 * math.log(math.max(rms, _minRms)) / math.ln10;
    final raw = ((dbfs - floorDbfs) / (ceilingDbfs - floorDbfs) * 100).clamp(
      0.0,
      100.0,
    );

    final dt = samples / sampleRate;
    final tau = raw > _level ? riseSeconds : fallSeconds;
    return _level += (raw - _level) * (1 - math.exp(-dt / tau));
  }

  void reset() {
    _level = 0;
    _danglingByte = null;
  }

  /// Prepends the byte left over by the previous chunk and keeps the last
  /// byte of an odd total for the next one, so samples never get misaligned.
  Uint8List _alignedBytes(Uint8List chunk) {
    final pending = _danglingByte;
    final total = chunk.length + (pending == null ? 0 : 1);
    if (pending == null && total.isEven) return chunk;

    final evenLength = total - total % 2;
    final bytes = Uint8List(evenLength);
    var source = 0;
    var target = 0;
    if (pending != null && evenLength > 0) {
      bytes[target++] = pending;
    }
    while (target < evenLength) {
      bytes[target++] = chunk[source++];
    }
    _danglingByte = total.isOdd
        ? (chunk.isEmpty ? pending : chunk[chunk.length - 1])
        : null;
    return bytes;
  }
}
