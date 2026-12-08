@TestOn('browser')
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:noisyclass/data/services/fullscreen_service.dart';
import 'package:noisyclass/data/services/web_fullscreen.dart';
import 'package:web/web.dart' as web;

/// The page's Fullscreen API through package:web, in a real browser:
/// `flutter test --platform chrome test/data/services/web_fullscreen_web_test.dart`.
/// (Entering needs a user gesture, which a test cannot give: that part is
/// checked by hand.)
void main() {
  test('reads the browser state: supported, not in full screen', () {
    expect(isWebFullscreenSupported(), web.document.fullscreenEnabled);
    expect(isWebFullscreen(), isFalse);
  });

  test('leaving when not in full screen does nothing', () async {
    await expectLater(exitWebFullscreen(), completes);
  });

  test('follows fullscreenchange and stops listening when cancelled', () async {
    final changes = <bool>[];
    final subscription = webFullscreenChanges().listen(changes.add);
    web.document.dispatchEvent(web.Event('fullscreenchange'));
    await pumpEventQueue();
    expect(changes, [false]);

    await subscription.cancel();
    web.document.dispatchEvent(web.Event('fullscreenchange'));
    await pumpEventQueue();
    expect(changes, [false]);
  });

  test('FullscreenService takes the browser branch', () {
    final service = FullscreenService();
    expect(service.isSupported, web.document.fullscreenEnabled);
    expect(service.isFullscreen, isFalse);
  });

  test('entering without a user gesture is refused (throws)', () async {
    await expectLater(enterWebFullscreen(), throwsA(anything));
  });
}
