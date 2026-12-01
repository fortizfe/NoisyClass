import 'package:flutter/foundation.dart';
import 'package:noisyclass/domain/models/app_settings.dart';

/// Source of truth for [AppSettings]; listeners hear every change. In
/// memory for now (HU-02); HU-06 keeps them on the device.
class SettingsRepository extends ChangeNotifier {
  new({AppSettings initial = const AppSettings()}) : _settings = initial;

  AppSettings _settings;

  AppSettings get settings => _settings;

  /// Replaces the settings; listeners are told only if something changed.
  Future<void> update(AppSettings next) async {
    if (next == _settings) return;
    _settings = next;
    notifyListeners();
  }
}
