# Mejoras del tema Zorrito — Tareas

## HU-01 — Zorrito como tema por defecto
- [x] **T01.1 Tests** `settings_repository_test.dart` (migración única) y `app_settings_test.dart` (valor por defecto).
- [x] **T01.2 Impl.** `AppSettings.themeId = fox`; migración y marca en `SettingsRepository.load()`/`reset()`.
- [x] **T01.3** Tests existentes con las bolas explícitas (`test/helpers/ball_settings.dart`).
- [x] **T01.4 Integration** `settings_persistence_test.dart`: primer arranque con el zorro.
- [x] **T01.5** `specs/001-noisyclass-v1/plan.md` (tabla de ajustes) y este plan.
- [x] **T01.6 (manual)** Web y macOS: instalación limpia → zorro; con otro tema guardado → zorro una vez y luego se respeta.

## HU-02 — Tamaño del zorrito configurable
- [x] **T02.1 Tests** `fox_height_test.dart`, `app_settings_test.dart`, `fox_view_model_test.dart`, `settings_view_model_test.dart`.
- [x] **T02.2 Impl.** `AppSettings.foxSize`; `lib/domain/fox/fox_height.dart`; `FoxViewModel` con `SettingsRepository`; `AppSpacing.foxMinHeight = 80`.
- [x] **T02.3 Tests** `theme_picker_test.dart` (fila del slider).
- [x] **T02.4 Impl.** Fila en `animation_settings_section.dart`; `setFoxSize`; ARB ES/EN.
- [x] **T02.5 Integration** `settings_persistence_test.dart` (tamaño que sobrevive al reinicio).
- [x] **T02.6 (manual)** Capturas al 20/30/60 % (compacto y expandido) y fps en profile al 60 % para el PR.

## HU-03 — Fondo kawaii de montañas con sol
- [x] **T03.0 Boceto** aprobado por el usuario (2026-12-09): https://claude.ai/artifact/MGbhP8C5fgx6b8Sj5gohHr
- [x] **T03.1 Tests** `landscape_layout_test.dart` (encaje sin deformar, sol entero), `fox_landscape_colors_test.dart` (paleta, zorro destaca, la luna es lo más claro, contraste sobre el cristal).
- [x] **T03.2 Impl.** `lib/domain/fox/landscape_layout.dart`; `LandscapePalette` y `FoxLandscapeColors` en `lib/ui/core/theme/`; `LandscapePainter`.
- [x] **T03.3 Tests** `fox_view_test.dart` (día/noche, ventana redondeada, suelo común, fundido, sin nodos de lectores, capa propia), `theme_picker_test.dart` y `fox_drawing_test.dart` (miniatura).
- [x] **T03.4 Impl.** `FoxView` con la ventana y el paisaje; `MotionTokens.landscapeFade`; `FoxPreviewPainter(palette:)`.
- [x] **T03.5 (manual)** fps en profile (Android de gama media y Chrome).

## HU-04 — Fondo con vida
- [x] **T04.0 Boceto** de caras y paso a noche aprobado (2026-12-09), tablero «HU-04» de https://claude.ai/artifact/MGbhP8C5fgx6b8Sj5gohHr
- [x] **T04.1 Tests** `fox_sky_test.dart` (caras, noche reversible, nubes, quieto, `settle`).
- [x] **T04.2 Impl.** `lib/domain/fox/sky_mood.dart`, `lib/domain/fox/fox_sky.dart`; tokens `skyFace`, `skyNight`, `cloudDriftShare`.
- [x] **T04.3 Tests** `app_settings_test.dart`, `settings_view_model_test.dart`, `theme_picker_test.dart` (interruptor), `fox_view_model_test.dart` (cielo).
- [x] **T04.4 Impl.** `AppSettings.animatedBackground` (`nc.animatedBackground`); `setAnimatedBackground`; fila en la sección Animación; ARB ES/EN; `FoxViewModel.sky`, `skyFrame`, `nightFrame`.
- [x] **T04.5 Tests** `landscape_painter_test.dart` (píxeles), `fox_view_test.dart` (tres capas).
- [x] **T04.6 Impl.** `LandscapeLayer`; `LandscapePainter(sky:, layers:, repaint:)`; `FoxView` con tres capas.
- [x] **T04.7 Integration** `fox_theme_test.dart` (aviso → sol triste → calma → sonríe; micro apagado → noche).
- [x] **T04.8 Docs** README.
- [x] **T04.9 (manual)** fps en profile (Android de gama media y Chrome).

## HU-05 — Elegir modo claro u oscuro
- [x] **T05.1 Tests** `app_settings_test.dart`, `settings_view_model_test.dart`, `app_test.dart` (`themeMode` con el sistema claro y oscuro, cambio al momento).
- [x] **T05.2 Impl.** `AppThemeMode`; `AppSettings.themeMode` (`nc.themeMode`); `setThemeMode`; `App` con `themeMode`.
- [x] **T05.3 Tests** `settings_panel_test.dart` (sección, Semantics, teclado, español, orden de Tab).
- [x] **T05.4 Impl.** `AppearancePicker`; ARB ES/EN.
- [x] **T05.5 Integration** `settings_persistence_test.dart` (Oscuro → reinicio → abre en oscuro).
- [x] **T05.6 Docs** README, tabla de ajustes de `specs/001`.

