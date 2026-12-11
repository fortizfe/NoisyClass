# Pandita y bosque de bambú — Tareas

## HU-01 — Tema Pandita
- [x] **T01.0 Boceto** aprobado por el usuario (2026-12-11), tablero «Plan 008 HU-01: Pandita» de https://claude.ai/artifact/MGbhP8C5fgx6b8Sj5gohHr
- [x] **T01.1 Tests** `pet_stride_test.dart` (flutter-agent).
- [x] **T01.2 Impl.** `PetStride` en `lib/domain/pet/`; `ElephantViewModel` lo usa sin cambiar su comportamiento (`elephant_view_model_test.dart` en verde sin tocarlo) (flutter-agent).
- [x] **T01.3 Tests** `panda_view_model_test.dart`, `panda_drawing_test.dart`, `panda_art_colors_test.dart` (flutter-agent).
- [x] **T01.4 Impl.** `BallThemeId.panda`, `PandaTrick`, tokens `panda*`, `PandaArtColors`, `PandaPose`, `PandaViewModel`, `PandaDrawing`, `PandaPainter`, `PandaPreviewPainter`, `PandaView` (montañas del zorro); ARB `themePanda` / `pandaSemantics` (ES/EN); entrada en `Pets` tras el elefante (flutter-agent).
- [x] **T01.5 Tests** `panda_view_test.dart`, `theme_picker_test.dart`, `settings_panel_test.dart`, `app_settings_test.dart`; `pets_test.dart` en verde sin cambios; `panda_theme_test.dart` (integración) (flutter-agent).
- [ ] **T01.6** Revisión Test-First, cobertura ≥ 80 % y tests de zorro, conejo y elefante en verde (qa-agent).
  - Estado (flutter-agent, 2026-12-11): `flutter test` 1574 en verde (zorro, conejo, elefante y `pets_test.dart` sin tocar), cobertura 99,01 % como en la CI, `dart format` y `flutter analyze` limpios, `panda_theme_test.dart` en verde en macOS. Falta la revisión de qa-agent.
- [x] **T01.7** Capturas (claro y oscuro; feliz, cada gracia, triste y dormido) y fps en profile (`NOISYCLASS_PET=panda`) en el PR; README (temas), `ASSETS_LICENSES.md` y este plan (flutter-agent).
  - Hecho: README (temas y «Añadir una mascota»), `ASSETS_LICENSES.md`, este plan y capturas con `pet_screenshots_test.dart` en macOS (`NOISYCLASS_PET=panda`), en https://claude.ai/artifact/RipRFH2YwhFpNWXyfniKKM (sección «Plan 008, HU-01»). Rendimiento (`pet_performance_test`, profile, macOS, `NOISYCLASS_PET=panda`, 2026-12-11): 1537 fotogramas, p99 5,3 ms, 3 por encima de 16,7 ms. Sin Android de gama media ni Chrome en profile aquí, como en planes anteriores.

## HU-02 — Bosque de bambú
- [x] **T02.0 Boceto** aprobado por el usuario (2026-12-11), tablero «Plan 008 HU-02: bosque de bambú» de https://claude.ai/artifact/MGbhP8C5fgx6b8Sj5gohHr
- [x] **T02.1 Tests** `bamboo_scenery_test.dart` (píxeles ancho y alto, día y noche, sin costuras, noche al dormir, fundido) y `panda_landscape_colors_test.dart` (colores del boceto, mismo cielo, la luna lo más claro, silueta 3:1, cristal AA) (flutter-agent).
- [x] **T02.2 Impl.** `BambooPalette`, `PandaLandscapeColors`, `BambooScenery`; `PandaView.landscape` (flutter-agent).
- [x] **T02.3 Tests** `panda_view_test.dart` y `theme_picker_test.dart` con el bosque (flutter-agent).
- [x] **T02.4** Capturas y fps en profile en el PR; README, `ASSETS_LICENSES.md` y este plan (flutter-agent).
  - Hecho: README (sección del bosque), `ASSETS_LICENSES.md`, este plan (ajustes en `plan.md`) y capturas con `pet_screenshots_test.dart` en macOS (`NOISYCLASS_PET=panda`) y del selector claro/oscuro (`screenshots_test.dart`, `NOISYCLASS_SCREENSHOTS_THEME=panda`), para subirlas al PR. Rendimiento (`pet_performance_test`, profile, macOS, 1440 × 900 @2x, `NOISYCLASS_PET=panda`, 2026-12-11): 1537 fotogramas, p99 9,4 ms (total; build 2,4 ms), 2 por encima de 16,7 ms. Sin Android de gama media ni Chrome en profile aquí, como en planes anteriores.
- [ ] **T02.5** Revisión Test-First, cobertura ≥ 80 % y tests de zorro, conejo y elefante en verde (qa-agent).
  - Estado (flutter-agent, 2026-12-11): `flutter test` 1611 en verde (zorro, conejo, elefante y `pets_test.dart` sin tocar), cobertura 99,02 % como en la CI, `dart format` y `flutter analyze --fatal-infos` limpios, greps de red y disco limpios, `panda_theme_test.dart` en verde en macOS. Falta la revisión de qa-agent.
