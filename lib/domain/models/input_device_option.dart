import 'package:meta/meta.dart';

/// A microphone the user can pick (HU-06), without depending on `record`.
@immutable
class InputDeviceOption {
  const new({required this.id, required this.label});

  final String id;
  final String label;

  @override
  bool operator ==(Object other) =>
      other is InputDeviceOption && other.id == id && other.label == label;

  @override
  int get hashCode => Object.hash(id, label);

  @override
  String toString() => 'InputDeviceOption($id, $label)';
}
