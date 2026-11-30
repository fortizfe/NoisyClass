import 'dart:typed_data';

/// 100 ms of mono PCM16 at 16 kHz: a square wave of [rms] (0–1 of full scale).
Uint8List loudPcm({double rms = 0.1, int samples = 1600}) {
  final amplitude = (rms * 32768).round();
  final data = ByteData(samples * 2);
  for (var i = 0; i < samples; i++) {
    data.setInt16(i * 2, i.isEven ? amplitude : -amplitude, Endian.little);
  }
  return data.buffer.asUint8List();
}

/// 100 ms of silence.
Uint8List silentPcm({int samples = 1600}) => Uint8List(samples * 2);
