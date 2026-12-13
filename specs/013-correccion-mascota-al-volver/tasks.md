# Corrección: la mascota se pinta al volver — Tareas

Diseño: `plan.md` (respuestas al Handoff, Decisión 1 y «Estrategia de
tests»). Un PR, con revisión de `reviewer-agent`. Cada «Tests» va antes de
su «Impl.» y se ve en rojo primero (anotar en el PR la salida roja).
Rama: `hu-013-01-la-mascota-se-pinta-al-volver-NOISY-67`; título del PR
terminado en `(plan 013 HU-01, NOISY-67)`. Al abrir el PR, NOISY-67 pasa a
«En revisión» (quien ejecute `gh pr create`).

## HU-01 — La mascota se vuelve a pintar al elegirla de nuevo (NOISY-67)

- [ ] **T01.1 Tests** (`flutter-agent`, unit)
  `test/data/repositories/pet_sheet_repository_memory_test.dart`: tests 1–3
  de `plan.md` (manifest `identical` tras `release()` + `load()` con imagen
  nueva; el de la vista previa es el de la lámina; `load` y `loadPreview` a
  la vez → un solo manifest, `mostLiveSheets <= 2`). Rojo: 1 y 2.
- [ ] **T01.2 Tests** (`flutter-agent`, unit)
  `test/ui/pet/sheet_pet_view_model_test.dart`: test 5 (reforzar «shown
  again»: celda dentro de la imagen, `top >= 0`, misma fila que antes de
  liberar; tras el truco, también dentro), 6 (ocultar y mostrar mientras
  carga) y 7 (dormida / triste tras volver, con sus filas). Rojo: 5 y 7.
- [ ] **T01.3 Tests** (`flutter-agent`, widget)
  Nuevo `test/ui/main/main_screen_pet_return_test.dart`: casos 1–6 de
  `plan.md` sobre `MainScreen` con `pumpApp(pets: {fox: a, bunny: b})` y dos
  repositorios de `SamplePetSheet` (creados en `tester.runAsync`), helpers
  locales `untilLoaded` y `expectDrawn`. Rojo: 1–6.
- [ ] **T01.4 Impl.** (`flutter-agent`)
  `lib/data/repositories/pet_sheet_repository.dart`: Decisión 1
  (`late final Future<PetSheetManifest> _manifest = _readManifest();`,
  `_decodeNow()` empieza con `await _manifest`), comentario de la clase.
  Nada más en `lib/`. T01.1–T01.3 en verde, y el resto de la suite
  (memoria del plan 011, `pet_sheet_repository_test.dart`,
  `sheet_pet_view_test.dart`, `main_screen_alert_test.dart`).
- [ ] **T01.5 Gates** (`flutter-agent`)
  `dart format`, `flutter analyze` sin avisos, cobertura ≥ 80 %.
  Prueba manual A → B → A (y A → B → A → B → A, tocar, micrófono apagado)
  en web (`flutter run -d chrome`) y macOS, con capturas o vídeo para el
  PR; un vistazo en profile (60 fps).
- [ ] **T01.6 PR** (sesión principal) rama y título de arriba; NOISY-67 →
  «En revisión»; `reviewer-agent`; CI en verde (test, integration,
  build × 6). Tras el merge, «cerrar HU»: NOISY-67 → «Listo» y la épica
  NOISY-66 (última HU del plan; pasa por «En revisión» antes de «Listo»).

Sin tareas para `docs-agent` (sin documentación de usuario),
`flutter-platform-agent` (sin cambios de plataforma) ni `qa-agent` (la
disciplina Test-First la cubren T01.1–T01.3 y la revisión).
