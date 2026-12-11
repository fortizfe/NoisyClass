# Gatito y tejados de ciudad — Tareas

## HU-01 — Tema Gatito
- [x] **T01.0 Boceto** aprobado por el usuario (2026-12-11), tablero «Plan 009 HU-01: Gatito» de https://claude.ai/artifact/MGbhP8C5fgx6b8Sj5gohHr
- [x] **T01.1 Tests** `kitten_view_model_test.dart`, `kitten_drawing_test.dart`, `kitten_art_colors_test.dart`.
- [x] **T01.2 Impl.** `BallThemeId.kitten`, `KittenTrick`, tokens `kitten*`, `KittenArtColors`, `KittenPose`, `KittenViewModel`, `KittenDrawing`, `KittenPainter`, `KittenPreviewPainter`, `KittenView` (montañas del zorro); ARB `themeKitten` / `kittenSemantics`; entrada en `Pets` tras el panda.
- [x] **T01.3 Tests** `kitten_view_test.dart`, listas de temas en `theme_picker_test.dart`, `settings_panel_test.dart`, `app_settings_test.dart`, `main_screen_alert_test.dart`; `pets_test.dart` en verde sin cambios; `kitten_theme_test.dart` (integración).
- [x] **T01.4** Cobertura ≥ 80 %, format, analyze; tests de las otras mascotas en verde.
- [x] **T01.5** Capturas y fps (`NOISYCLASS_PET=kitten`); README, `ASSETS_LICENSES.md` y este plan.
  - Hecho (2026-12-11): `flutter test` 1756 en verde (las otras mascotas y `pets_test.dart` sin tocar); cobertura de `lib/ui/kitten/` 99,4 %; `dart format` y `flutter analyze` limpios; greps de red y disco limpios; `kitten_theme_test.dart` en verde en macOS. Capturas con `pet_screenshots_test.dart` en macOS (compacto y expandido, claro y oscuro: paseo, cada gracia, triste y dormido). Rendimiento (`pet_performance_test`, profile, macOS, 1440 × 900 @2x, `NOISYCLASS_PET=kitten`): 1538 fotogramas, p99 7,7 ms, 1 por encima de 16,7 ms. Sin Android de gama media ni Chrome en profile aquí, como en planes anteriores.

## HU-02 — Tejados de ciudad
- [x] **T02.0 Boceto** aprobado por el usuario (2026-12-11), tablero «Plan 009 HU-02: tejados de ciudad» del lienzo de bocetos.
- [x] **T02.1 Tests** `kitten_landscape_colors_test.dart` (colores del boceto, ventanas encendidas solo de noche, fundido, luna la más brillante, silueta del gato ≥ 3:1 de día, al dormir y de noche, cristal del aviso AA) y `rooftops_scenery_test.dart` (píxeles de cada capa en la escena ancha y la alta, de día y de noche; siempre las mismas ventanas encendidas; repetición sin costuras; noche al dormir con las ventanas; repintado).
- [x] **T02.2 Impl.** `RooftopsPalette` (`LandscapeDetails`), `KittenLandscapeColors`, `RooftopsScenery` (`LandscapeScenery`); `KittenView.landscape` = `RooftopsScenery.landscape`.
- [x] **T02.3 Tests** de la vista y del selector con los tejados; el test de silueta sobre las montañas del zorro sale de `kitten_art_colors_test.dart` (ya no anda por ahí).
- [x] **T02.4** Capturas, fps, README, `ASSETS_LICENSES.md` y este plan.
  - Hecho (2026-12-11): `flutter test` 1795 en verde; cobertura de los ficheros nuevos 100 %; format y analyze limpios; `kitten_theme_test` en verde en macOS. Rendimiento (profile, macOS, 1440 × 900 @2x, `NOISYCLASS_PET=kitten`): 1540 fotogramas, p99 8,3 ms, 1 por encima de 16,7 ms.
