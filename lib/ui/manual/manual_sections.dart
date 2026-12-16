import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/manual/manual_section.dart';
import 'package:noisyclass/ui/manual/manual_step.dart';
import 'package:noisyclass/ui/start/widgets/permission_instructions.dart';

/// The teacher guide (plan 020, design.md §3), in the app's language. The
/// permission steps are those of [platform] only, and the unsupported
/// browser is mentioned on the web only. A new section is one more entry
/// here and its texts in the ARB files.
List<ManualSection> manualSections(
  AppLocalizations l10n, {
  required TargetPlatform platform,
  required bool isWeb,
}) {
  final instructions = permissionInstructions(
    l10n,
    platform: platform,
    isWeb: isWeb,
  );
  // The web and "other" instructions already end with "press Try again".
  final saysRetry =
      isWeb ||
      platform == TargetPlatform.linux ||
      platform == TargetPlatform.fuchsia;
  final denied = [
    l10n.manualTrouble1,
    instructions,
    if (!saysRetry) l10n.manualRetry,
  ].join(' ');

  return [
    ManualSection(
      title: l10n.manualStartTitle,
      steps: [
        ManualStep(l10n.manualStart1),
        ManualStep(l10n.manualStart2),
        ManualStep(l10n.manualStart3, icon: Icons.mic_rounded),
      ],
    ),
    ManualSection(
      title: l10n.manualLevelTitle,
      steps: [
        ManualStep(l10n.manualLevel1),
        ManualStep(l10n.manualLevel2),
        ManualStep(l10n.manualLevel3),
        ManualStep(l10n.manualLevel4),
      ],
    ),
    ManualSection(
      title: l10n.manualAlertTitle,
      steps: [
        ManualStep(l10n.manualAlert1),
        ManualStep(l10n.manualAlert2, icon: Icons.settings_rounded),
        ManualStep(l10n.manualAlert3),
        ManualStep(l10n.manualAlert4, icon: Icons.restart_alt_rounded),
      ],
    ),
    ManualSection(
      title: l10n.manualStarsTitle,
      steps: [
        ManualStep(l10n.manualStars1, icon: Icons.star_rounded),
        ManualStep(l10n.manualStars2),
        ManualStep(l10n.manualStars3),
      ],
    ),
    ManualSection(
      title: l10n.manualCountdownTitle,
      steps: [
        ManualStep(l10n.manualCountdown1, icon: Icons.timer_outlined),
        ManualStep(l10n.manualCountdown2),
        ManualStep(l10n.manualCountdown3),
        ManualStep(l10n.manualCountdown4),
      ],
    ),
    ManualSection(
      title: l10n.manualThemesTitle,
      steps: [
        ManualStep(l10n.manualThemes1),
        ManualStep(l10n.manualThemes2),
        ManualStep(l10n.manualThemes3),
        ManualStep(l10n.manualThemes4),
      ],
    ),
    ManualSection(
      title: l10n.manualClassroomTitle,
      steps: [
        ManualStep(l10n.manualClassroom1, icon: Icons.fullscreen_rounded),
        ManualStep(l10n.manualClassroom2),
      ],
    ),
    ManualSection(
      title: l10n.manualMicrophoneTitle,
      steps: [
        ManualStep(l10n.manualMicrophone1),
        ManualStep(l10n.manualMicrophone2),
        ManualStep(l10n.manualMicrophone3),
      ],
    ),
    ManualSection(
      title: l10n.manualLookTitle,
      steps: [
        ManualStep(l10n.manualLook1),
        ManualStep(l10n.manualLook2),
        ManualStep(l10n.manualLook3),
      ],
    ),
    ManualSection(
      title: l10n.manualPrivacyTitle,
      steps: [
        ManualStep(l10n.manualPrivacy1, icon: Icons.lock_rounded),
        ManualStep(l10n.manualPrivacy2),
      ],
    ),
    ManualSection(
      title: l10n.manualTroubleTitle,
      steps: [
        ManualStep(denied, icon: Icons.mic_off_rounded),
        ManualStep(l10n.manualTrouble2, icon: Icons.mic_external_off_rounded),
        ManualStep(l10n.manualTrouble3),
        ManualStep(l10n.manualTrouble4),
        if (isWeb)
          ManualStep(l10n.manualTrouble5, icon: Icons.public_off_rounded),
      ],
    ),
  ];
}
