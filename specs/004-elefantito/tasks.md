# Elefantito y N mascotas — Tareas

## HU-01 — Selector de temas en dos grupos
- [x] **T01.1 Tests** `theme_picker_test.dart` (grupos, encabezados, orden, Tab, 200 %), `settings_panel_test.dart` (orden de Tab).
- [x] **T01.2 Impl.** `ThemeGroup`; `ThemePicker` en dos grupos; ARB `settingsThemePets` / `settingsThemeBalls` (ES/EN).
- [x] **T01.3** Capturas del selector (compacto y expandido, claro y oscuro) en el PR; README y este plan.

## HU-02 — Tema Elefantito (con el registro de mascotas)
- [x] **T02.0 Boceto** aprobado por el usuario (2026-12-09), tablero «Plan 004 HU-02: Elefantito» de https://claude.ai/artifact/MGbhP8C5fgx6b8Sj5gohHr
- [x] **T02.1 Tests** `pets_test.dart` (registro y reglas comunes por mascota).
- [x] **T02.2 Impl.** `BallThemeId.isPet` por valor, `PetEntry`, `Pets`, `PetModels`; pantalla, selector, dependencias, `pumpApp` e integración leen el registro; zorro y conejo sin cambios.
- [x] **T02.3 Tests** `elephant_view_model_test.dart`, `elephant_drawing_test.dart`, `elephant_art_colors_test.dart`.
- [x] **T02.4 Impl.** `ElephantTrick`, tokens `elephant*`, `ElephantArtColors`, `ElephantPose`, `ElephantViewModel`, `ElephantDrawing`, `ElephantPainter`, `ElephantPreviewPainter`, `ElephantView`; ARB ES/EN; entrada en `Pets`.
- [x] **T02.5 Tests** `elephant_view_test.dart`, `theme_picker_test.dart`, `settings_panel_test.dart`, `app_settings_test.dart`; `elephant_theme_test.dart` (integración).
- [x] **T02.6** Capturas y fps en profile (`NOISYCLASS_PET=elephant`) en el PR; README, `ASSETS_LICENSES.md` y este plan.

## HU-03 — Sabana con charca
- [ ] Pendiente de diseño.
