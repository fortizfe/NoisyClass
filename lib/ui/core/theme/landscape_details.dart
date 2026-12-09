import 'package:material_ui/material_ui.dart';

/// The colours only one pet's landscape has, beyond the sky and the hills
/// every landscape shares (`LandscapePalette`): the bunny's carrots and
/// burrow (plan 003, HU-02), the elephant's acacias and waterhole (plan
/// 004, HU-03). Each landscape reads back its own kind.
@immutable
abstract class LandscapeDetails {
  const new();

  /// This at 0, [other] at 1, every colour in between when [other] is of
  /// the same kind; otherwise one or the other, never a blend.
  LandscapeDetails lerpTo(LandscapeDetails other, double t);
}
