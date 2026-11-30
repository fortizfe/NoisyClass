/// Why the platform ended a capture the app did not stop.
enum MicrophoneLoss {
  /// Unplugged, gone or failed: needs "Try again".
  disconnected,

  /// The system took the microphone for a while (a phone call): listening
  /// resumes on its own when the app is shown again.
  interrupted,
}
