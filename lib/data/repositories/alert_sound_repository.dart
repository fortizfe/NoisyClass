import 'package:noisyclass/data/services/alert_sound_player.dart';
import 'package:noisyclass/domain/models/alert_clip.dart';

/// The alert sounds (HU-04). The sound only adds to the alert on screen,
/// so a recording that cannot play (muted device, no output, a browser
/// that blocks it) is never an error for the app.
class AlertSoundRepository {
  new({required this._player});

  final AlertSoundPlayer _player;

  Future<void> play(AlertClip clip) async {
    try {
      await _player.play(clip);
    } on Object {
      // Not heard this time: the alert is still seen.
    }
  }

  /// Web: lets later alerts sound. Call it synchronously inside a user
  /// gesture.
  void unlock() => _player.unlock();
}
