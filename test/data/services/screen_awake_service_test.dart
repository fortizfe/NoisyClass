import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noisyclass/data/services/screen_awake_service.dart';

void main() {
  late List<bool> toggles;
  late bool platformHoldsIt;

  ScreenAwakeService service({
    Exception? toggleError,
    Exception? enabledError,
  }) {
    Future<void> toggle({required bool enable}) async {
      if (toggleError != null) throw toggleError;
      toggles.add(enable);
    }

    Future<bool> enabled() async {
      if (enabledError != null) throw enabledError;
      return platformHoldsIt && toggles.isNotEmpty && toggles.last;
    }

    return ScreenAwakeService(toggle: toggle, isEnabled: enabled);
  }

  setUp(() {
    toggles = [];
    platformHoldsIt = true;
  });

  test('keepOn enables the wake lock and says the screen will stay on', () {
    expect(service().keepOn(), completion(isTrue));
    expect(toggles, [true]);
  });

  test('keepOn says no when the platform could not hold it (browser)', () {
    platformHoldsIt = false;
    expect(service().keepOn(), completion(isFalse));
  });

  test('keepOn says no instead of throwing when the plugin fails', () async {
    final failing = service(toggleError: PlatformException(code: 'x'));
    expect(await failing.keepOn(), isFalse);
    final unknown = service(enabledError: MissingPluginException());
    expect(await unknown.keepOn(), isFalse);
  });

  test('release disables the wake lock', () async {
    final awake = service();
    await awake.keepOn();
    await awake.release();
    expect(toggles, [true, false]);
  });

  test('release never throws', () async {
    final failing = service(toggleError: PlatformException(code: 'x'));
    await expectLater(failing.release(), completes);
  });
}
