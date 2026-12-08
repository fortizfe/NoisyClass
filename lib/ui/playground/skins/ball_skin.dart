import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/models/ball_theme_id.dart';
import 'package:noisyclass/domain/physics/ball_physics_profile.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/playground/skins/ball_mood.dart';

/// The look and behaviour of one theme of balls. Adding a theme is one
/// skin plus a line in `BallSkins` (the physics does not change).
abstract class BallSkin {
  const new();

  BallThemeId get id;

  BallPhysicsProfile get profile;

  /// Different looks; ball `i` uses `variant % variantCount`.
  int get variantCount;

  /// Paints [variant] in [mood] centred on the origin with [radius]
  /// (physical px). Angry = a change of shape, never only a tint: usually
  /// frowning brows (`paintAngryBrows`); Eyes use an oblique eyelid and a
  /// smaller pupil instead (user decision 2026-12-01).
  void paintSprite(
    Canvas canvas,
    double radius,
    int variant,
    BallMood mood,
    Brightness brightness,
  );

  /// The three looks the theme picker shows (HU-06/HU-08).
  List<int> get previewVariants => const [0, 1, 2];

  /// Name of the theme for the theme picker.
  String label(AppLocalizations l10n);
}
