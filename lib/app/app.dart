import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/app/dependencies.dart';
import 'package:noisyclass/app/home_switcher.dart';
import 'package:noisyclass/app/localization_delegates.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/data/services/alert_sound_player.dart';
import 'package:noisyclass/data/services/fullscreen_service.dart';
import 'package:noisyclass/data/services/microphone_service.dart';
import 'package:noisyclass/data/services/screen_awake_service.dart';
import 'package:noisyclass/data/services/tilt_service.dart';
import 'package:noisyclass/domain/models/app_language.dart';
import 'package:noisyclass/domain/models/app_theme_mode.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/core/theme/app_theme.dart';
import 'package:provider/provider.dart';

/// NoisyClass: light and dark themes following the system; Spanish or
/// English as chosen in the settings, or from the system language (English
/// otherwise). The app's own reduced-motion switch acts as the system's.
class App extends StatelessWidget {
  const new({
    required this.microphone,
    required this.settings,
    required this.tilt,
    required this.sounds,
    this.screenAwake,
    this.fullscreen,
    this.starsClock,
    this.countdownClock,
    super.key,
  });

  final MicrophoneService microphone;
  final SettingsRepository settings;
  final TiltService tilt;

  /// HU-10. Null: the real one (tests pass fakes).
  final ScreenAwakeService? screenAwake;
  final FullscreenService? fullscreen;
  final AlertSoundPlayer sounds;

  /// The stars' clock in seconds (plan 005). Null: a real stopwatch
  /// (integration tests earn stars without waiting minutes).
  final double Function()? starsClock;

  /// The countdown's clock in seconds (plan 012). Null: the wall clock
  /// (integration tests run 10 minutes without waiting).
  final double Function()? countdownClock;

  @override
  Widget build(BuildContext context) {
    return AppDependencies(
      microphone: microphone,
      settings: settings,
      tilt: tilt,
      screenAwake: screenAwake,
      fullscreen: fullscreen,
      sounds: sounds,
      starsClock: starsClock,
      countdownClock: countdownClock,
      child: Selector<SettingsRepository, (AppLanguage, bool, AppThemeMode)>(
        selector: (_, settings) => (
          settings.settings.language,
          settings.settings.reduceMotion,
          settings.settings.themeMode,
        ),
        builder: (context, preferences, _) => MaterialApp(
          onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          // Plan 002, HU-05: the system's look unless one is chosen.
          themeMode: switch (preferences.$3) {
            AppThemeMode.system => ThemeMode.system,
            AppThemeMode.light => ThemeMode.light,
            AppThemeMode.dark => ThemeMode.dark,
          },
          localizationsDelegates: appLocalizationsDelegates,
          // English first: the fallback for any other system language.
          supportedLocales: AppLocalizations.supportedLocales,
          locale: switch (preferences.$1) {
            AppLanguage.system => null,
            AppLanguage.es => const Locale('es'),
            AppLanguage.en => const Locale('en'),
          },
          builder: (context, child) {
            final media = MediaQuery.of(context);
            return MediaQuery(
              data: media.copyWith(
                disableAnimations: media.disableAnimations || preferences.$2,
              ),
              child: child!,
            );
          },
          home: const HomeSwitcher(),
        ),
      ),
    );
  }
}
