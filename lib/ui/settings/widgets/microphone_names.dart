import 'package:noisyclass/domain/models/input_device_kind.dart';
import 'package:noisyclass/domain/models/input_device_option.dart';
import 'package:noisyclass/domain/models/microphone_position.dart';
import 'package:noisyclass/l10n/app_localizations.dart';

/// The name to show for each of [devices], in order. A name the platform
/// gives to one microphone only stays as it is. Microphones sharing a name
/// are told apart by kind and position ("Built-in (bottom)", "USB"); when
/// that is not enough, they are numbered ("Microphone 1", "Microphone 2").
List<String> microphoneNames(
  List<InputDeviceOption> devices,
  AppLocalizations l10n,
) {
  final names = [for (final device in devices) device.label];
  final groups = <String, List<int>>{};
  for (final (index, device) in devices.indexed) {
    (groups[device.label] ??= []).add(index);
  }
  for (final group in groups.values.where((group) => group.length > 1)) {
    final described = [for (final i in group) _describe(devices[i], l10n)];
    final distinct =
        !described.contains(null) &&
        described.toSet().length == described.length;
    for (final (n, i) in group.indexed) {
      names[i] = distinct
          ? described[n]!
          : l10n.settingsMicrophoneNumbered(n + 1);
    }
  }
  return names;
}

String? _describe(InputDeviceOption device, AppLocalizations l10n) {
  final kind = switch (device.kind) {
    InputDeviceKind.builtIn => l10n.settingsMicrophoneBuiltIn,
    InputDeviceKind.wiredHeadset => l10n.settingsMicrophoneWiredHeadset,
    InputDeviceKind.lineIn => l10n.settingsMicrophoneLineIn,
    InputDeviceKind.bluetooth => l10n.settingsMicrophoneBluetooth,
    InputDeviceKind.usb => l10n.settingsMicrophoneUsb,
    InputDeviceKind.hdmi => l10n.settingsMicrophoneHdmi,
    InputDeviceKind.airPlay => l10n.settingsMicrophoneAirPlay,
    InputDeviceKind.thunderbolt => l10n.settingsMicrophoneThunderbolt,
    InputDeviceKind.displayPort => l10n.settingsMicrophoneDisplayPort,
    InputDeviceKind.unknown => null,
  };
  final position = switch (device.position) {
    MicrophonePosition.bottom => l10n.settingsMicrophoneBottom,
    MicrophonePosition.back => l10n.settingsMicrophoneBack,
    MicrophonePosition.front => l10n.settingsMicrophoneFront,
    MicrophonePosition.top => l10n.settingsMicrophoneTop,
    null => null,
  };
  if (kind == null) return null;
  return position == null ? kind : l10n.settingsMicrophoneAt(kind, position);
}
