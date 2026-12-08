import 'package:noisyclass/data/services/alert_sound_player.dart';
import 'package:noisyclass/domain/models/alert_clip.dart';

/// Plays nothing: remembers what it was asked to play and how often it
/// was unlocked.
class FakeAlertSoundPlayer implements AlertSoundPlayer {
  final List<AlertClip> played = [];
  int unlocks = 0;
  bool disposed = false;

  /// Thrown by [play] when set (a muted device, no output).
  Exception? playError;

  /// Called by [unlock] (to see what had happened by then).
  void Function()? onUnlock;

  @override
  Future<void> play(AlertClip clip) async {
    played.add(clip);
    if (playError case final error?) throw error;
  }

  @override
  void unlock() {
    unlocks++;
    onUnlock?.call();
  }

  @override
  Future<void> dispose() async => disposed = true;
}
