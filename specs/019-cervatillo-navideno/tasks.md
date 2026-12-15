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
Se diseña al terminar HU-01 (`architect` sobre su HU).
