import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/app/localization_delegates.dart';
import 'package:noisyclass/data/repositories/noise_level_repository.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/core/theme/app_theme.dart';
import 'package:noisyclass/ui/listening/view_models/listening_view_model.dart';
import 'package:provider/provider.dart';

import '../fakes/fake_microphone_service.dart';

/// Phone in portrait.
const compactSize = Size(390, 844);

/// Laptop, desktop window or classroom board.
const expandedSize = Size(1280, 800);

ListeningViewModel listeningViewModel(FakeMicrophoneService microphone) =>
    ListeningViewModel(
      repository: NoiseLevelRepository(microphone: microphone),
    );

/// Pumps [child] inside the app's theme and localizations, with
/// [listening] provided, at [size] and [textScale].
Future<void> pumpApp(
  WidgetTester tester,
  Widget child, {
  required ListeningViewModel listening,
  Size size = compactSize,
  double textScale = 1,
  Locale locale = const Locale('en'),
  Brightness brightness = Brightness.light,
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ChangeNotifierProvider<ListeningViewModel>.value(
      value: listening,
      child: MaterialApp(
        theme: brightness == Brightness.light
            ? AppTheme.light()
            : AppTheme.dark(),
        locale: locale,
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, app) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: app!,
        ),
        home: child,
      ),
    ),
  );
}

/// The four built-in accessibility guidelines every screen must meet.
Future<void> expectAccessibilityGuidelines(WidgetTester tester) async {
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  await expectLater(tester, meetsGuideline(textContrastGuideline));
}

/// The `material_ui` [Tooltip] with [message]. (`find.byTooltip` looks for
/// the Tooltip of `package:flutter/material.dart`.)
Finder findTooltip(String message) => find.byWidgetPredicate(
  (widget) => widget is Tooltip && widget.message == message,
);
