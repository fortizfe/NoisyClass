import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoDialogAction;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';
import 'package:noisyclass/ui/core/theme/app_theme.dart';
import 'package:noisyclass/ui/core/widgets/confirm_dialog.dart';

/// The shared confirmation dialog (HU-05), in its destructive variant (HU-06
/// "Reset settings?").
void main() {
  bool? answer;

  Future<void> open(WidgetTester tester, {bool destructive = true}) async {
    answer = null;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Builder(
          builder: (context) => Center(
            child: TextButton(
              onPressed: () async => answer = await ConfirmDialog.show(
                context,
                title: 'Reset settings?',
                message: 'Every setting goes back to its default value.',
                cancelLabel: 'Cancel',
                confirmLabel: 'Reset',
                destructive: destructive,
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  bool apple() => switch (defaultTargetPlatform) {
    TargetPlatform.iOS || TargetPlatform.macOS => true,
    _ => false,
  };

  testWidgets(
    'shows the title and the message; Reset confirms, Cancel does not',
    (tester) async {
      await open(tester);
      expect(find.text('Reset settings?'), findsOneWidget);
      expect(
        find.text('Every setting goes back to its default value.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Reset'));
      await tester.pumpAndSettle();
      expect(answer, isTrue);

      await open(tester);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(answer, isFalse);
    },
    variant: TargetPlatformVariant.all(),
  );

  testWidgets(
    'destructive: the confirm action in the destructive colour, and never '
    'the default one',
    (tester) async {
      await open(tester);
      if (apple()) {
        final confirm = tester.widget<CupertinoDialogAction>(
          find.ancestor(
            of: find.text('Reset'),
            matching: find.byType(CupertinoDialogAction),
          ),
        );
        expect(confirm.isDestructiveAction, isTrue);
        expect(confirm.isDefaultAction, isFalse);
      } else {
        final confirm = tester.widget<TextButton>(
          find.ancestor(
            of: find.text('Reset'),
            matching: find.byType(TextButton),
          ),
        );
        expect(
          confirm.style!.foregroundColor!.resolve({}),
          AppColors.light.over,
        );
      }
    },
    variant: TargetPlatformVariant.all(),
  );

  testWidgets(
    'destructive on iOS and macOS: Return does not confirm; Esc cancels',
    (tester) async {
      await open(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.text('Reset settings?'), findsOneWidget);
      expect(answer, isNull);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(answer, isFalse);
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.iOS,
      TargetPlatform.macOS,
    }),
  );

  testWidgets('not destructive: Reset is the default action on iOS and '
      'macOS', (tester) async {
    await open(tester, destructive: false);
    final confirm = tester.widget<CupertinoDialogAction>(
      find.ancestor(
        of: find.text('Reset'),
        matching: find.byType(CupertinoDialogAction),
      ),
    );
    expect(confirm.isDefaultAction, isTrue);
    expect(confirm.isDestructiveAction, isFalse);
  }, variant: const TargetPlatformVariant({TargetPlatform.macOS}));
}
