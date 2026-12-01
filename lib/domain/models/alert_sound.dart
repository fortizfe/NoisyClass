import 'package:noisyclass/domain/models/alert_clip.dart';

/// Sound of the alert (HU-04). Saved by [name].
enum AlertSound {
  /// A "shh": one of its two recordings, picked at random for each alert
  /// (the same in Spanish and English).
  shh([AlertClip.shh1, AlertClip.shh2]),

  /// A short beep.
  beep([AlertClip.beep]),

  /// Silent: the alert is only seen.
  none([]);

  const AlertSound(this.clips);

  /// The recordings it can play; empty for [none].
  final List<AlertClip> clips;
}
