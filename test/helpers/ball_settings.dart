import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/domain/models/app_settings.dart';
import 'package:noisyclass/domain/models/ball_theme_id.dart';

/// The defaults with the balls as the theme.
///
/// Since plan 002 (HU-01) the default theme is the fox, who never stops
/// walking, so `pumpAndSettle` would never settle. Tests about anything but
/// the fox keep the balls they were written for.
const AppSettings ballDefaults = AppSettings(themeId: BallThemeId.colorBalls);

/// A settings repository in memory with [ballDefaults].
SettingsRepository ballSettingsRepository() =>
    SettingsRepository(initial: ballDefaults);
