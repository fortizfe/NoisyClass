/// What the microphone is doing, as the screens show it.
enum ListeningStatus {
  /// Start screen, nothing asked yet.
  idle,

  /// Checking support, asking for the permission and opening the microphone.
  requesting,
  listening,

  /// The user turned the microphone off.
  micOff,

  /// The app is hidden; listening resumes when it is shown again.
  paused,
  denied,
  noMicrophone,

  /// The browser cannot capture audio.
  unsupported,

  /// The microphone went away mid-session.
  disconnected,
}
