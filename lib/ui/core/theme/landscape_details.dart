import 'package:material_ui/material_ui.dart';

/// The colours only one pet's landscape has, beyond the sky and the hills
/// every landscape shares (`LandscapePalette`): the bunny's carrots and
/// burrow (plan 003, HU-02), the elephant's acacias and waterhole (plan
/// 004, HU-03), the panda's canes, rocks and bushes (plan 008, HU-02).
/// Each landscape reads back its own kind.
@immutable
abstract class LandscapeDetails {
  const new();

  /// This at 0, [other] at 1, every colour in between. [other] is the
  /// same landscape's other look (day and night), so of the same kind.
  LandscapeDetails lerpTo(LandscapeDetails other, double t);
}
