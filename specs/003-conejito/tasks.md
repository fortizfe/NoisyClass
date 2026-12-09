# Tema Conejito — Tareas

## HU-01 — Tema Conejito
- [x] **T01.0 Boceto** aprobado por el usuario (2026-12-09), tablero «Bunny» de https://claude.ai/artifact/MGbhP8C5fgx6b8Sj5gohHr
- [x] **T01.1 Refactor** lo común del zorro pasa a `lib/domain/pet/` y `lib/ui/pet/`; `foxSize` → `petSize` (misma clave); los tests del zorro siguen en verde.
- [x] **T01.2 Tests** `bunny_hops_test.dart`, `pet_brain_test.dart` (otras gracias), `bunny_art_colors_test.dart`.
- [x] **T01.3 Impl.** `BunnyHops`, `BunnyTrick`, `BunnyArtColors`, tokens `bunny*`.
- [x] **T01.4 Tests** `bunny_view_model_test.dart`, `bunny_drawing_test.dart`.
- [x] **T01.5 Impl.** `BunnyPose`, `BunnyDrawing`, `BunnyViewModel`, `BunnyPainter`, `BunnyPreviewPainter`, `BunnyView`; ARB ES/EN.
- [x] **T01.6 Tests** `bunny_view_test.dart`, `theme_picker_test.dart`, `settings_panel_test.dart`, `app_settings_test.dart`.
- [x] **T01.7 Impl.** `BallThemeId.bunny` e `isPet`; selector, Animación, `MainScreen`, `dependencies.dart`.
- [x] **T01.8 Integration** `bunny_theme_test.dart` en verde en macOS; capturas y fps (`pet_screenshots_test.dart`, `pet_performance_test.dart` con `NOISYCLASS_PET=bunny`) en el PR.
- [x] **T01.9** README, `ASSETS_LICENSES.md` y este plan.

## HU-02 — Prado con zanahorias
- [x] **T02.0 Boceto** del prado (día y noche, compacto y expandido) aprobado por el usuario (2026-12-09), tablero «Plan 003 HU-02» de https://claude.ai/artifact/MGbhP8C5fgx6b8Sj5gohHr
- [x] **T02.1 Tests** `bunny_landscape_colors_test.dart` (boceto, cielo compartido, contraste del conejo y del cristal).
- [x] **T02.2 Impl.** `MeadowPalette`, `LandscapePalette.details`, `BunnyLandscapeColors`.
- [x] **T02.3 Tests** `meadow_scenery_test.dart`; `bunny_view_test.dart`, `fox_view_test.dart`, `theme_picker_test.dart`, `bunny_drawing_test.dart`.
- [x] **T02.4 Impl.** `LandscapeScenery`, `PetLandscape`, `MountainScenery` (movida), `MeadowScenery`; `LandscapePainter` y `PetView` con `landscape`; miniaturas.
- [x] **T02.5** Capturas (claro/oscuro; feliz, triste, dormido) y fps en profile en el PR; README, `ASSETS_LICENSES.md` y este plan.
