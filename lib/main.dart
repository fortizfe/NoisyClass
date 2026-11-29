import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/l10n/app_localizations.dart';

// Minimal shell so the project builds on every platform. The app itself
// (lib/app/, lib/ui/, ...) arrives with HU-01 T01.5 onwards.
void main() {
  runApp(const NoisyClassShell());
}

class NoisyClassShell extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(child: Text(AppLocalizations.of(context).appTitle)),
        ),
      ),
    );
  }
}
