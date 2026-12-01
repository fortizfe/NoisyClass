import 'package:flutter_test/flutter_test.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/domain/models/app_settings.dart';

void main() {
  test('starts with the defaults', () {
    expect(SettingsRepository().settings, const AppSettings());
  });

  test('starts with the given settings', () {
    const initial = AppSettings(threshold: 30);
    expect(SettingsRepository(initial: initial).settings, initial);
  });

  test('update keeps the new settings and notifies once', () async {
    final repository = SettingsRepository();
    var notified = 0;
    repository.addListener(() => notified++);

    final next = repository.settings.copyWith(sensitivity: 1.5);
    await repository.update(next);

    expect(repository.settings, next);
    expect(notified, 1);
  });

  test('the same settings again do not notify', () async {
    final repository = SettingsRepository();
    var notified = 0;
    repository.addListener(() => notified++);
    await repository.update(const AppSettings());
    expect(notified, 0);
  });
}
