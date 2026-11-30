import 'package:noisyclass/domain/models/microphone_failure.dart';

/// The microphone could not be opened, for [failure].
class MicrophoneException implements Exception {
  const new(this.failure);

  final MicrophoneFailure failure;

  @override
  String toString() => 'MicrophoneException(${failure.name})';
}
