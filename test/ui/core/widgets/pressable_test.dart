import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/app_theme.dart';
import 'package:noisyclass/ui/core/theme/motion_tokens.dart';
import 'package:noisyclass/ui/core/widgets/pressable.dart';

void main() {
  var presses = 0;

  Future<void> pump(WidgetTester tester, {bool reduceMotion = false}) {
    presses = 0;
    return tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: reduceMotion),
          child: Center(
            child: Pressable(
              onPressed: () => presses++,
              borderRadius: BorderRadius.circular(8),
              child: const SizedBox.square(dimension: 48),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('shrinks on pointer-down and comes back on release', (
    tester,
  ) async {
    await pump(tester);
    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(Pressable)),
    );
    await tester.pumpAndSettle();
    expect(
      tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale,
      MotionTokens.pressScale,
    );

    await gesture.up();
    await tester.pumpAndSettle();
    expect(tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale, 1);
    expect(presses, 1);
  });

  testWidgets('reduced motion dims instead of scaling', (tester) async {
    await pump(tester, reduceMotion: true);
    expect(find.byType(AnimatedScale), findsNothing);

    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(Pressable)),
    );
    await tester.pumpAndSettle();
    expect(
      tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity)).opacity,
      MotionTokens.pressOpacity,
    );
    await gesture.cancel();
    await tester.pumpAndSettle();
    expect(
      tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity)).opacity,
      1,
    );
    expect(presses, 0);
  });

  testWidgets('a selection haptic on iOS when pressed', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    final haptics = <String?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'HapticFeedback.vibrate') {
          haptics.add(call.arguments as String?);
        }
        return null;
      },
    );
    await pump(tester);
    await tester.tap(find.byType(Pressable));
    expect(haptics, ['HapticFeedbackType.selectionClick']);
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('keyboard focus shows a ring', (tester) async {
    await pump(tester);
    final rings = find.descendant(
      of: find.byType(Pressable),
      matching: find.byType(Positioned),
    );
    expect(rings, findsNothing);
    tester.binding.focusManager.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(rings, findsOneWidget);
  });

  testWidgets('passes its constraints through (a stretched button fills)', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Pressable(
              onPressed: () {},
              borderRadius: BorderRadius.circular(8),
              child: const SizedBox(height: 48, width: 10),
            ),
          ],
        ),
      ),
    );
    expect(tester.getSize(find.byType(Pressable)).width, 800);
    expect(tester.getSize(find.byType(SizedBox).last).width, 800);
  });
}
