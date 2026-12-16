# Plan 019 — Tareas

## HU-01 — Tema «Cervatillo» desde su lámina (NOISY-79)
- [x] **T01.1 Boceto** (aprobado el 2026-12-15) con la skill `crear-mascota` (pasos 1–2):
  `build/pet_sketches/fawn/sketch.html` con cada fila de `plan.md`, de día y
  de noche sobre las montañas del zorro, postura de pie y silueta, y
  contraste WCAG. **Aprobación explícita del usuario**, con su fecha
  anotada en `plan.md`. Sin código de dibujo antes. — `crear-mascota`,
  `flutter-design`, `animate` / usuario
- [x] **T01.2 Test** `test/tool/pets/fawn/fawn_sheet_test.dart` en rojo. —
  `test-first`
- [x] **T01.3 Dibujo** `tool/pets/fawn/` (colores, arte, postura), exportar
  y validar, copiar a `assets/pets/fawn/`, revisar la hoja de contacto;
  T01.2 en verde; entrada en `ASSETS_LICENSES.md`. — `crear-mascota`,
  `test-first`
- [x] **T01.4 Tests de registro** `test/ui/pet/fawn_entry_test.dart` y
  listas de `app_settings_test`, `theme_picker_test`,
  `settings_panel_test`, en rojo. — `test-first`, `flutter-architecture`
- [x] **T01.5 Registro** `BallThemeId.fawn`, entrada en `Pets`,
  `pubspec.yaml`, ARB ES/EN y l10n regenerado; T01.4 y todo `test/` en
  verde. — `flutter-architecture`
- [x] **T01.6 Docs y gates** README (tema Cervatillo); `dart format`,
  `flutter analyze --fatal-infos --fatal-warnings`, `flutter test
  --coverage` ≥ 80 %, greps de red y disco; capturas con
  `NOISYCLASS_PET=fawn`. — `test-first`, `user-docs`

## HU-02 — Bosque nevado navideño (NOISY-80)
- [x] **T02.1 Boceto** (aprobado el 2026-12-16) `build/landscape_sketches/snowy_forest/sketch.html`:
  el bosque ancho y alto, de día, de noche y en la noche al dormir, con el
  cervatillo encima y la nieve cayendo (y quieta), compacto y expandido, y
  el contraste WCAG (silueta y cristal). **Aprobación explícita del
  usuario**, con su fecha en `plan.md`. — `flutter-design`, `animate` /
  usuario
- [x] **T02.2 Nieve en el cielo** `pet_sky_test` en rojo → `PetSky.snowShift`
  y `snowRate`, `MotionTokens.snowFallSeconds`, `PetViewModel`. —
  `test-first`, `flutter-architecture`
- [x] **T02.3 Copos** `snowfall_test` en rojo → `Snowfall`. — `test-first`,
  `flutter-design`
- [x] **T02.4 Capa de nieve** tests de `landscape_painter` (y el pingüino
  sigue con tres capas) en rojo → `LandscapeLayer.snow`,
  `PetLandscape.snowfall`, `LandscapePainter`. La capa en `PetView` va
  en T02.6, con la primera mascota que nieva (su test la necesita). —
  `test-first`, `flutter-architecture`
- [x] **T02.5 Paleta** `fawn_landscape_colors_test` y `fawn_sheet_test`
  (contraste) en rojo → `SnowyForestPalette`, `FawnLandscapeColors`. —
  `test-first`, `flutter-design`
- [ ] **T02.6 Escena** `snowy_forest_scenery_test` y `fawn_view_test` en
  rojo → `SnowyForestScenery`, su registro en `Pets` y la capa `snow` en
  `PetView` solo si el paisaje nieva. — `test-first`,
  `flutter-design`
- [ ] **T02.7 Docs y gates** README, `ASSETS_LICENSES.md`, comentario de
  `fawn_sheet_colors.dart`; `dart format`, `flutter analyze
  --fatal-infos --fatal-warnings`, `flutter test --coverage` ≥ 80 %, greps;
  capturas y fps (`NOISYCLASS_PET=fawn`). — `test-first`, `user-docs`
