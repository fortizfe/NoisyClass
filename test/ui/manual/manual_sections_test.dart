import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/l10n/app_localizations_en.dart';
import 'package:noisyclass/l10n/app_localizations_es.dart';
import 'package:noisyclass/ui/manual/manual_sections.dart';

void main() {
  final en = AppLocalizationsEn();
  final es = AppLocalizationsEs();

  group('manualSections', () {
    test('has the 11 sections of the HU, in order, none empty', () {
      final sections = manualSections(
        en,
        platform: TargetPlatform.macOS,
        isWeb: false,
      );

      expect(sections.map((s) => s.title), [
        en.manualStartTitle,
        en.manualLevelTitle,
        en.manualAlertTitle,
        en.manualStarsTitle,
        en.manualCountdownTitle,
        en.manualThemesTitle,
        en.manualClassroomTitle,
        en.manualMicrophoneTitle,
        en.manualLookTitle,
        en.manualPrivacyTitle,
        en.manualTroubleTitle,
      ]);
      for (final section in sections) {
        expect(section.steps, isNotEmpty, reason: section.title);
      }
    });

    test('puts the app icon next to the steps about a control', () {
      final sections = manualSections(
        en,
        platform: TargetPlatform.android,
        isWeb: false,
      );
      IconData? iconOf(String text) => sections
          .expand((s) => s.steps)
          .firstWhere((step) => step.text.startsWith(text))
          .icon;

      expect(iconOf(en.manualStart3), Icons.mic_rounded);
      expect(iconOf(en.manualClassroom1), Icons.fullscreen_rounded);
      expect(iconOf(en.manualStart1), isNull);
    });

    test('gives the permission steps of this platform only, then Try '
        'again', () {
      final steps = manualSections(
        es,
        platform: TargetPlatform.iOS,
        isWeb: false,
      ).last.steps;

      expect(
        steps.first.text,
        '${es.manualTrouble1} ${es.deniedIos} ${es.manualRetry}',
      );
      final all = steps.map((s) => s.text).join('\n');
      expect(all, isNot(contains(es.deniedAndroid)));
      expect(all, isNot(contains(es.deniedWeb)));
    });

    test('does not repeat Try again where the steps already say it', () {
      for (final (platform, isWeb, instructions) in [
        (TargetPlatform.android, true, en.deniedWeb),
        (TargetPlatform.linux, false, en.deniedOther),
      ]) {
        final first = manualSections(
          en,
          platform: platform,
          isWeb: isWeb,
        ).last.steps.first;

        expect(first.text, '${en.manualTrouble1} $instructions');
      }
    });

    test('mentions the unsupported browser on the web only', () {
      String trouble({required bool isWeb}) => manualSections(
        en,
        platform: TargetPlatform.windows,
        isWeb: isWeb,
      ).last.steps.map((s) => s.text).join('\n');

      expect(trouble(isWeb: true), contains(en.manualTrouble5));
      expect(trouble(isWeb: false), isNot(contains(en.manualTrouble5)));
    });
  });
}
