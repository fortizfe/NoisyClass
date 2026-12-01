import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noisyclass/ui/core/widgets/announce_on_change.dart';

void main() {
  bool sends(
    TargetPlatform platform,
    Assertiveness assertiveness, {
    bool web = false,
  }) => sendsAnnouncement(
    isWeb: web,
    platform: platform,
    assertiveness: assertiveness,
  );

  test('iOS, macOS, Windows and Linux: always (their live regions fail)', () {
    for (final platform in [
      TargetPlatform.iOS,
      TargetPlatform.macOS,
      TargetPlatform.windows,
      TargetPlatform.linux,
    ]) {
      expect(sends(platform, Assertiveness.polite), isTrue);
      expect(sends(platform, Assertiveness.assertive), isTrue);
    }
  });

  test('Android: never, its live region speaks', () {
    expect(sends(TargetPlatform.android, Assertiveness.polite), isFalse);
    expect(sends(TargetPlatform.android, Assertiveness.assertive), isFalse);
  });

  test('web: only assertive messages (the live region is polite)', () {
    for (final platform in TargetPlatform.values) {
      expect(sends(platform, Assertiveness.polite, web: true), isFalse);
      expect(sends(platform, Assertiveness.assertive, web: true), isTrue);
    }
  });
}
