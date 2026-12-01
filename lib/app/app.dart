import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/app/dependencies.dart';
import 'package:noisyclass/app/home_switcher.dart';
import 'package:noisyclass/app/localization_delegates.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/data/services/microphone_service.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/core/theme/app_theme.dart';

/// NoisyClass: light and dark themes following the system, Spanish or
/// English from the system language (English otherwise).
class App extends StatelessWidget {
  const new({required this.microphone, required this.settings, super.key});

  final MicrophoneService microphone;
  final SettingsRepository settings;

  @override
  Widget build(BuildContext context) {
    return AppDependencies(
      microphone: microphone,
      settings: settings,
      child: MaterialApp(
        onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        localizationsDelegates: appLocalizationsDelegates,
        // English first: the fallback for any other system language.
        supportedLocales: AppLocalizations.supportedLocales,
        home: const HomeSwitcher(),
      ),
    );
  }
}
