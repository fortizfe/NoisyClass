import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/models/input_device_kind.dart';
import 'package:noisyclass/domain/models/input_device_option.dart';
import 'package:noisyclass/domain/models/microphone_position.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/settings/widgets/microphone_names.dart';

void main() {
  final es = lookupAppLocalizations(const Locale('es'));
  final en = lookupAppLocalizations(const Locale('en'));

  InputDeviceOption mic(
    String id,
    String label, {
    InputDeviceKind kind = InputDeviceKind.unknown,
    MicrophonePosition? position,
  }) => InputDeviceOption(id: id, label: label, kind: kind, position: position);

  test('different names stay as the platform gives them', () {
    expect(
      microphoneNames([mic('a', 'MacBook Air'), mic('b', 'USB Mic')], es),
      ['MacBook Air', 'USB Mic'],
    );
  });

  test('the same name: told apart by kind', () {
    final devices = [
      mic('a', 'Buds', kind: InputDeviceKind.bluetooth),
      mic('b', 'Buds', kind: InputDeviceKind.usb),
      mic('c', 'Other'),
    ];
    expect(microphoneNames(devices, es), ['Bluetooth', 'USB', 'Other']);
    expect(microphoneNames(devices, en), ['Bluetooth', 'USB', 'Other']);
  });

  test('the same name and kind: told apart by position', () {
    final devices = [
      mic(
        '15:bottom',
        'Pixel',
        kind: InputDeviceKind.builtIn,
        position: MicrophonePosition.bottom,
      ),
      mic(
        '15:back',
        'Pixel',
        kind: InputDeviceKind.builtIn,
        position: MicrophonePosition.back,
      ),
    ];
    expect(microphoneNames(devices, es), [
      'Integrado (inferior)',
      'Integrado (trasero)',
    ]);
    expect(microphoneNames(devices, en), [
      'Built-in (bottom)',
      'Built-in (back)',
    ]);
  });

  test('nothing to tell them apart: numbered in list order', () {
    final devices = [
      mic(
        '15:bottom',
        'sdk_gphone64_arm64',
        kind: InputDeviceKind.builtIn,
        position: MicrophonePosition.bottom,
      ),
      mic('12', 'sdk_gphone64_arm64'),
    ];
    expect(microphoneNames(devices, es), ['Micrófono 1', 'Micrófono 2']);
    expect(microphoneNames(devices, en), ['Microphone 1', 'Microphone 2']);
  });

  test('every kind and position has a name in both languages', () {
    for (final l10n in [es, en]) {
      for (final kind in InputDeviceKind.values) {
        for (final position in [null, ...MicrophonePosition.values]) {
          final names = microphoneNames([
            mic('x', 'Same', kind: kind, position: position),
            mic('y', 'Same'),
          ], l10n);
          expect(names.toSet(), hasLength(2), reason: '$kind $position');
        }
      }
    }
  });
}
