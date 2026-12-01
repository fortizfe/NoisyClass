import 'package:noisyclass/domain/models/ball_theme_id.dart';
import 'package:noisyclass/ui/playground/skins/ball_skin.dart';
import 'package:noisyclass/ui/playground/skins/color_ball_skin.dart';
import 'package:noisyclass/ui/playground/skins/eye_ball_skin.dart';
import 'package:noisyclass/ui/playground/skins/face_ball_skin.dart';
import 'package:noisyclass/ui/playground/skins/number_ball_skin.dart';

/// Every theme of balls, in picker order. (HU-08 and HU-09 add theirs.)
abstract final class BallSkins {
  static const List<BallSkin> all = [
    ColorBallSkin(),
    FaceBallSkin(),
    NumberBallSkin(),
    EyeBallSkin(),
  ];

  /// The skin of [id]; a theme without its skin yet is drawn as coloured
  /// balls (the saved setting is kept).
  static BallSkin of(BallThemeId id) =>
      all.firstWhere((skin) => skin.id == id, orElse: () => all.first);
}
