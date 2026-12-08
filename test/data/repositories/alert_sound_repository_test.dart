import 'package:flutter_test/flutter_test.dart';
import 'package:noisyclass/data/repositories/alert_sound_repository.dart';
import 'package:noisyclass/domain/models/alert_clip.dart';

import '../../fakes/fake_alert_sound_player.dart';

void main() {
  late FakeAlertSoundPlayer player;
  late AlertSoundRepository sounds;

  setUp(() {
    player = FakeAlertSoundPlayer();
    sounds = AlertSoundRepository(player: player);
  });

  test('plays the recording', () async {
    await sounds.play(AlertClip.shh2);
    expect(player.played, [AlertClip.shh2]);
  });

  test('a recording that cannot play (muted device, no output) is no '
      'error: the alert is still seen', () async {
    player.playError = Exception('no output');
    await expectLater(sounds.play(AlertClip.beep), completes);
  });

  test('unlock reaches the player at once (inside the gesture)', () {
    sounds.unlock();
    expect(player.unlocks, 1);
  });
}
