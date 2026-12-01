import 'package:flutter_test/flutter_test.dart';
import 'package:noisyclass/domain/models/input_device_kind.dart';
import 'package:noisyclass/domain/models/input_device_option.dart';
import 'package:noisyclass/domain/models/microphone_position.dart';

void main() {
  test('two options with the same id and label are equal', () {
    const a = InputDeviceOption(id: 'usb', label: 'USB microphone');
    const b = InputDeviceOption(id: 'usb', label: 'USB microphone');
    expect(a, b);
    expect(a.hashCode, b.hashCode);
    expect(a == const InputDeviceOption(id: 'usb', label: 'Other'), isFalse);
    expect(a.toString(), contains('usb'));
  });

  test('without data the kind is unknown and there is no position', () {
    const option = InputDeviceOption(id: 'mic', label: 'Mic');
    expect(option.kind, InputDeviceKind.unknown);
    expect(option.position, isNull);
  });

  test('kind and position take part in equality', () {
    const bottom = InputDeviceOption(
      id: '15:bottom',
      label: 'Phone',
      kind: InputDeviceKind.builtIn,
      position: MicrophonePosition.bottom,
    );
    expect(
      bottom ==
          const InputDeviceOption(
            id: '15:bottom',
            label: 'Phone',
            kind: InputDeviceKind.builtIn,
          ),
      isFalse,
    );
    expect(bottom.toString(), contains('bottom'));
  });
}
