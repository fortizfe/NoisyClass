import 'package:flutter_test/flutter_test.dart';
import 'package:noisyclass/domain/models/alert_clip.dart';
import 'package:noisyclass/domain/models/alert_sound.dart';

void main() {
  test('"Shh" has two recordings, "Beep" one, "No sound" none', () {
    expect(AlertSound.shh.clips, [AlertClip.shh1, AlertClip.shh2]);
    expect(AlertSound.beep.clips, [AlertClip.beep]);
    expect(AlertSound.none.clips, isEmpty);
  });

  test('every recording is short: under a second', () {
    for (final clip in AlertClip.values) {
      expect(clip.seconds, inExclusiveRange(0, 1), reason: clip.name);
    }
  });
}
