import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/l10n/app_localizations.dart';

/// The app's texts plus Material, Cupertino and widgets localizations from
/// `material_ui`. Not `AppLocalizations.localizationsDelegates`: gen-l10n
/// fills it with `flutter_localizations`' delegates, whose types are not the
/// ones `material_ui` widgets look up (Spanish would fall back to nothing).
const List<LocalizationsDelegate<dynamic>> appLocalizationsDelegates = [
  AppLocalizations.delegate,
  ...GlobalMaterialLocalizations.delegates,
];
