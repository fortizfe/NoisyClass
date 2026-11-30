import 'package:flutter_test/flutter_test.dart';
import 'package:noisyclass/domain/models/input_device_option.dart';

void main() {
  test('two options with the same id and label are equal', () {
    const a = InputDeviceOption(id: 'usb', label: 'USB microphone');
    const b = InputDeviceOption(id: 'usb', label: 'USB microphone');
    expect(a, b);
    expect(a.hashCode, b.hashCode);
    expect(a == const InputDeviceOption(id: 'usb', label: 'Other'), isFalse);
    expect(a.toString(), contains('usb'));
  });
}
