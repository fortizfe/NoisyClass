import 'package:meta/meta.dart';
import 'package:noisyclass/domain/models/input_device_kind.dart';
import 'package:noisyclass/domain/models/microphone_position.dart';

/// A microphone the user can pick (HU-06), without depending on `record`.
/// [kind] and [position] tell apart microphones with the same [label].
@immutable
class InputDeviceOption {
  const new({
    required this.id,
    required this.label,
    this.kind = InputDeviceKind.unknown,
    this.position,
  });

  final String id;
  final String label;
  final InputDeviceKind kind;
  final MicrophonePosition? position;

  @override
  bool operator ==(Object other) =>
      other is InputDeviceOption &&
      other.id == id &&
      other.label == label &&
      other.kind == kind &&
      other.position == position;

  @override
  int get hashCode => Object.hash(id, label, kind, position);

  @override
  String toString() =>
      'InputDeviceOption($id, $label, ${kind.name}, ${position?.name})';
}
