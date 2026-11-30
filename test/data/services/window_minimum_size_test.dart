import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nativeapi/nativeapi.dart' as native;
import 'package:noisyclass/data/services/window_minimum_size.dart';
import 'package:window_manager/window_manager.dart';

class _FakeWindow extends Fake implements Window {
  final List<Size> minimumSizes = [];

  @override
  set minimumSize(native.Size value) => minimumSizes.add(value.toSize());
}

void main() {
  const minimum = Size(420, 600);

  testWidgets('desktop: sets the minimum size of the app window', (
    tester,
  ) async {
    for (final platform in [
      TargetPlatform.macOS,
      TargetPlatform.windows,
      TargetPlatform.linux,
    ]) {
      final window = _FakeWindow();
      keepMinimumWindowSize(
        minimum,
        isWeb: false,
        platform: platform,
        currentWindow: () => window,
      );
      expect(window.minimumSizes, [minimum], reason: platform.name);
    }
  });

  testWidgets('Windows: no window until it is shown, then set once', (
    tester,
  ) async {
    _FakeWindow? window;
    keepMinimumWindowSize(
      minimum,
      isWeb: false,
      platform: TargetPlatform.windows,
      currentWindow: () => window,
    );

    window = _FakeWindow();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    expect(window.minimumSizes, [minimum]);
  });

  testWidgets('web and mobile: nothing to do', (tester) async {
    var lookedUp = false;
    Window? lookUp() {
      lookedUp = true;
      return null;
    }

    keepMinimumWindowSize(
      minimum,
      isWeb: true,
      platform: TargetPlatform.macOS,
      currentWindow: lookUp,
    );
    keepMinimumWindowSize(
      minimum,
      isWeb: false,
      platform: TargetPlatform.android,
      currentWindow: lookUp,
    );
    expect(lookedUp, isFalse);
  });
}
