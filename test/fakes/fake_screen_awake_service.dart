import 'dart:async';

import 'package:noisyclass/data/services/screen_awake_service.dart';

/// Wake lock in memory: [canKeepOn] false plays a browser without the API.
class FakeScreenAwakeService implements ScreenAwakeService {
  bool canKeepOn = true;
  bool held = false;
  int keepOnCalls = 0;
  int releaseCalls = 0;

  /// When set, [keepOn] answers only when the test completes it.
  Completer<bool>? pendingAnswer;

  @override
  Future<bool> keepOn() async {
    keepOnCalls++;
    held = await pendingAnswer?.future ?? canKeepOn;
    return held;
  }

  @override
  Future<void> release() async {
    releaseCalls++;
    held = false;
  }
}
