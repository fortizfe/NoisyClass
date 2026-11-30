import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/l10n/app_localizations.dart';

/// Where to turn the microphone permission back on, for this platform.
String permissionInstructions(
  AppLocalizations l10n, {
  required TargetPlatform platform,
  required bool isWeb,
}) {
  if (isWeb) return l10n.deniedWeb;
  return switch (platform) {
    TargetPlatform.iOS => l10n.deniedIos,
    TargetPlatform.android => l10n.deniedAndroid,
    TargetPlatform.macOS => l10n.deniedMacos,
    TargetPlatform.windows => l10n.deniedWindows,
    TargetPlatform.linux || TargetPlatform.fuchsia => l10n.deniedOther,
  };
}
