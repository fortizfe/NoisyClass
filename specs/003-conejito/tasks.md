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
- [ ] **T02.0 Boceto** del prado (día y noche) aprobado por el usuario antes de programar.
