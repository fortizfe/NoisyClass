import 'package:flutter/foundation.dart';
import 'package:noisyclass/domain/models/app_settings.dart';
import 'package:noisyclass/domain/models/ball_theme_id.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Source of truth for [AppSettings]; listeners hear every change.
///
/// [load] keeps them on the device (NSUserDefaults, Android
/// SharedPreferences, the browser's localStorage, a JSON file on Windows
/// and Linux): each change is written at once, nothing goes over the
/// network. Without [load] they live in memory only (tests).
class SettingsRepository extends ChangeNotifier {
  new({AppSettings initial = const AppSettings()})
    : this._(initial, preferences: null);

  new _(this._settings, {required this._preferences})
    : _saved = _settings.toMap(),
      _savedSettings = ValueNotifier(_settings);

  /// Opens the device storage and reads the saved settings. A value of the
  /// wrong type or out of range gives that field its default; a storage
  /// that cannot be opened gives the defaults, kept in memory.
  ///
  /// The fox became the default theme (plan 002, HU-01): a device that has
  /// not been through it yet gets the fox once, whatever theme it had
  /// saved, and is marked with [foxDefaultAppliedKey] so the theme chosen
  /// afterwards is kept. A mark that cannot be written is tried again on
  /// the next start.
  static Future<SettingsRepository> load() async {
    final SharedPreferencesWithCache preferences;
    try {
      preferences = await SharedPreferencesWithCache.create(
        cacheOptions: SharedPreferencesWithCacheOptions(allowList: _keys),
      );
    } on Object catch (error, stack) {
      // ponytail: on Linux and Windows the settings are a JSON file that
      // the plugin does not write atomically; a truncated one makes this
      // throw on every start, and the app keeps its defaults without saving.
      // It cannot be repaired from here (no file access in lib/): the README
      // says which file to delete. Upgrade path: a shared_preferences
      // version with atomic writes, or a recovery in the plugin.
      _report(error, stack, 'while reading the settings');
      return SettingsRepository();
    }
    final saved = AppSettings.fromMap({
      for (final key in _keys) key: preferences.get(key),
    });
    final repository = SettingsRepository._(saved, preferences: preferences);
    if (preferences.getBool(foxDefaultAppliedKey) != true &&
        await repository._save(saved.copyWith(themeId: BallThemeId.fox))) {
      await repository._markFoxDefaultApplied();
    }
    return repository;
  }

  /// Set once the fox has been made the theme of this device (see [load]).
  static const String foxDefaultAppliedKey = 'nc.foxDefaultApplied';

  /// NoisyClass' keys (`nc.*`): the only ones read, written or cleared.
  static final Set<String> _keys = {
    ...const AppSettings().toMap().keys,
    foxDefaultAppliedKey,
  };

  final SharedPreferencesWithCache? _preferences;
  AppSettings _settings;

  /// What the device holds (as `toMap`): an update writes what differs.
  Map<String, Object?> _saved;
  final ValueNotifier<AppSettings> _savedSettings;

  AppSettings get settings => _settings;

  /// The settings as saved: they change with [update] and [reset], never
  /// with [preview]. For what must wait until a slider is let go (the
  /// stars' interval, plan 005, HU-02).
  ValueListenable<AppSettings> get saved => _savedSettings;

  /// Shows [next] at once without writing it (a slider on the move);
  /// the next [update] writes it.
  void preview(AppSettings next) {
    if (next == _settings) return;
    _settings = next;
    notifyListeners();
  }

  /// Replaces the settings and writes what the device does not hold yet
  /// (including earlier previews). Listeners are told only if something
  /// changed. Completes once the values are written.
  Future<void> update(AppSettings next) async {
    await _save(next);
  }

  /// [update], telling whether every value was written.
  Future<bool> _save(AppSettings next) async {
    if (next != _settings) {
      _settings = next;
      notifyListeners();
    }
    final map = next.toMap();
    final changes = {
      for (final MapEntry(:key, :value) in map.entries)
        if (_saved[key] != value) key: value,
    };
    _saved = map;
    _savedSettings.value = next;
    return await _write(changes);
  }

  /// Back to the defaults; the saved values are removed.
  Future<void> reset() async {
    _saved = const AppSettings().toMap();
    _savedSettings.value = const AppSettings();
    if (_settings != const AppSettings()) {
      _settings = const AppSettings();
      notifyListeners();
    }
    await _guard(() => _preferences?.clear());
    // The defaults already have the fox: the migration must not come back
    // and override the theme chosen after the reset.
    await _markFoxDefaultApplied();
  }

  @override
  void dispose() {
    _savedSettings.dispose();
    super.dispose();
  }

  Future<void> _markFoxDefaultApplied() =>
      _guard(() => _preferences?.setBool(foxDefaultAppliedKey, true));

  /// Writes [changes]; false if any of them could not be written.
  Future<bool> _write(Map<String, Object?> changes) async {
    final preferences = _preferences;
    if (preferences == null) return true;
    var written = true;
    for (final MapEntry(:key, :value) in changes.entries) {
      written &= await _guard(
        () => switch (value) {
          null => preferences.remove(key),
          final bool flag => preferences.setBool(key, flag),
          final int number => preferences.setInt(key, number),
          final double number => preferences.setDouble(key, number),
          final String text => preferences.setString(key, text),
          _ => throw ArgumentError.value(value, key),
        },
      );
    }
    return written;
  }

  /// A storage that refuses to write (a browser in private mode, a full
  /// disk) keeps the change for this session instead of breaking the app.
  /// Tells whether the write went through.
  static Future<bool> _guard(Future<void>? Function() write) async {
    try {
      await write();
      return true;
    } on Object catch (error, stack) {
      _report(error, stack, 'while saving the settings');
      return false;
    }
  }

  static void _report(Object error, StackTrace stack, String context) =>
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'settings',
          context: ErrorDescription(context),
        ),
      );
}
