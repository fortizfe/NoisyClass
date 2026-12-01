import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/models/ball_theme_id.dart';
import 'package:noisyclass/domain/physics/ball_physics_profile.dart';
import 'package:noisyclass/l10n/app_localizations.dart';

/// The look and behaviour of one theme of balls. Adding a theme is one
/// skin plus a line in `BallSkins` (the physics does not change).
abstract class BallSkin {
  const new();

  BallThemeId get id;

  BallPhysicsProfile get profile;

  /// Different looks; ball `i` uses `variant % variantCount`.
  int get variantCount;

  /// Paints [variant] centred on the origin with [radius] (physical px).
  void paintSprite(
    Canvas canvas,
    double radius,
    int variant,
    Brightness brightness,
  );

  /// Name of the theme for the theme picker.
  String label(AppLocalizations l10n);
}
