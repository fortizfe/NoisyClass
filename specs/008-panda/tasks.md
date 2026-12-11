# Pandita y bosque de bambú — Tareas

## HU-01 — Tema Pandita
- [x] **T01.0 Boceto** aprobado por el usuario (2026-12-11), tablero «Plan 008 HU-01: Pandita» de https://claude.ai/artifact/MGbhP8C5fgx6b8Sj5gohHr
- [ ] **T01.1 Tests** `pet_stride_test.dart` (flutter-agent).
- [ ] **T01.2 Impl.** `PetStride` en `lib/domain/pet/`; `ElephantViewModel` lo usa sin cambiar su comportamiento (`elephant_view_model_test.dart` en verde sin tocarlo) (flutter-agent).
- [ ] **T01.3 Tests** `panda_view_model_test.dart`, `panda_drawing_test.dart`, `panda_art_colors_test.dart` (flutter-agent).
- [ ] **T01.4 Impl.** `BallThemeId.panda`, `PandaTrick`, tokens `panda*`, `PandaArtColors`, `PandaPose`, `PandaViewModel`, `PandaDrawing`, `PandaPainter`, `PandaPreviewPainter`, `PandaView` (montañas del zorro); ARB `themePanda` / `pandaSemantics` (ES/EN); entrada en `Pets` tras el elefante (flutter-agent).
- [ ] **T01.5 Tests** `panda_view_test.dart`, `theme_picker_test.dart`, `settings_panel_test.dart`, `app_settings_test.dart`; `pets_test.dart` en verde sin cambios; `panda_theme_test.dart` (integración) (flutter-agent).
- [ ] **T01.6** Revisión Test-First, cobertura ≥ 80 % y tests de zorro, conejo y elefante en verde (qa-agent).
- [ ] **T01.7** Capturas (claro y oscuro; feliz, cada gracia, triste y dormido) y fps en profile (`NOISYCLASS_PET=panda`) en el PR; README (temas), `ASSETS_LICENSES.md` y este plan (flutter-agent).

## HU-02 — Bosque de bambú
- [x] **T02.0 Boceto** aprobado por el usuario (2026-12-11), tablero «Plan 008 HU-02: bosque de bambú» de https://claude.ai/artifact/MGbhP8C5fgx6b8Sj5gohHr
- [ ] **T02.1 Tests** `bamboo_scenery_test.dart` (píxeles ancho y alto, día y noche, sin costuras, noche al dormir, fundido) y `panda_landscape_colors_test.dart` (colores del boceto, mismo cielo, la luna lo más claro, silueta 3:1, cristal AA) (flutter-agent).
- [ ] **T02.2 Impl.** `BambooPalette`, `PandaLandscapeColors`, `BambooScenery`; `PandaView.landscape` (flutter-agent).
- [ ] **T02.3 Tests** `panda_view_test.dart` y `theme_picker_test.dart` con el bosque (flutter-agent).
- [ ] **T02.4** Capturas y fps en profile en el PR; README, `ASSETS_LICENSES.md` y este plan (flutter-agent).
