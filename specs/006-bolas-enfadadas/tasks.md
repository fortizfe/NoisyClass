# Bolas enfadadas mientras dura el ruido — Tareas

Diseño: `plan.md` (decisiones 1–4) y `design.md`. Un PR (HU-01, NOISY-32),
revisión de `reviewer-agent`. Cada «Tests» va antes de su «Impl.» y debe
verse en rojo primero.

## HU-01 — Las bolas siguen enfadadas mientras dura el ruido
- [x] **T01.1 Refactor** (`flutter-agent`, sin cambio de comportamiento):
  `git mv lib/domain/pet/pet_sadness.dart lib/domain/alert/alert_upset.dart`
  → `AlertUpset` / `isUpset`; `git mv test/domain/pet/pet_sadness_test.dart
  test/domain/alert/alert_upset_test.dart` con el nombre nuevo;
  `PetViewModel` (import, tipo, `isUpset`). Verde: `alert_upset_test`,
  `test/ui/fox|bunny|elephant`, `test/ui/pet/pets_test.dart`.
- [x] **T01.2 Tests** (`flutter-agent`) `test/ui/playground/playground_view_model_test.dart`:
  grupo «angry while the noise goes on (plan 006)» con `react()` +
  `updateMood(0.1, …)`: enfado > 2 s con ruido; calma tras 1 s bajo el
  umbral; rebote (< 1 s bajo y sube); calma 1 s después aunque el aviso sea
  de hace < 2 s; `alertEnabled: false` y `listening: false` → calma al
  momento; nunca enfadadas sin `react()`; segundo aviso → nuevo salto, sigue
  enfadada; movimiento reducido → enfado sin salto, sin temblor, sin
  despertar; `show()` → calma y temblor 0; quietas y enfadadas → `isAwake`
  false. Sustituir los tests «for the life of the message», «the angry look
  alone keeps frames coming» y «another alert while angry starts the 2 s
  again».
- [x] **T01.3 Impl.** (`flutter-agent`) `PlaygroundViewModel`: `AlertUpset`,
  `updateMood()`, `show()`; `react()` sin `_angryLeft` (despierta solo con
  salto); dormir sin condición de enfado; comentarios de la clase y de
  `BallMood` (`ball_mood.dart`).
- [x] **T01.4 Tests** (`flutter-agent`) `test/ui/alert/alert_view_model_test.dart`,
  grupo «the balls' mood (plan 006)» con reloj falso y PCM: sigue enfadada
  con ruido > 2 s tras el aviso; calma ~1 s tras bajar del umbral (no
  antes); aviso apagado con las bolas enfadadas → calma al momento; micro
  apagado → calma al momento. Los tests actuales de `mood` siguen en verde.
- [x] **T01.5 Impl.** (`flutter-agent`) `AlertViewModel`: `_lastSampleAt`,
  `_updateBalls()` en `_onSample` (antes del detector, mismo `now`),
  `_onListening` y `_onSettings` (cambio de `alertEnabled`); comentario de
  la clase.
- [x] **T01.6 Tests** (`flutter-agent`) `test/ui/playground/playground_view_test.dart`:
  dormida y enfadada (`hasScheduledFrame` false) → `updateMood` a calma
  programa un frame, el ticker sigue parado y el painter pinta `calm`; un VM
  enfadado aparece tranquilo al montar la vista (`show()`); adaptar «Back to
  calm … once the message is gone» y «Calm again once the message (2 s) is
  gone» (todos los temas) para calmar con `updateMood`.
- [x] **T01.7 Impl.** (`flutter-agent`) `PlaygroundView`: `show()` en
  `initState`; `repaint: Listenable.merge([viewModel.frame, viewModel.mood])`.
- [x] **T01.8 Tests** (`flutter-agent`) `test/ui/main/main_screen_alert_test.dart`:
  ruido sostenido → mensaje fuera y bolas enfadadas; zorro con aviso y ruido
  alto → tema Colores → tranquilas, y enfadadas con el siguiente aviso;
  Colores enfadadas → Caras → siguen enfadadas. Compacto y expandido. Deben
  pasar ya con T01.3–T01.7 (si alguno no está en rojo antes de T01.7,
  comprobarlo revirtiendo `show()`).
- [x] **T01.9 integration_test** (`qa-agent`) `integration_test/threshold_alert_test.dart`:
  tras el aviso, 2,5 s más de ruido → mensaje fuera y `mood` angry; después
  silencio → calm (ya existe). Actualizar el comentario de cabecera.
- [x] **T01.10 Gates** (`qa-agent`): `dart format`, `flutter analyze`,
  cobertura ≥ 80 %, CI (test, integration, build × 6); 60 fps en profile con
  `integration_test/playground_performance_test.dart` sin regresión.
  Local (macOS): 1.361 tests, cobertura 98,94 %; profile 1440 × 900 @2x,
  250 bolas, aviso siempre en pantalla: p99 9,3 ms (antes 11,0 ms), 1 de
  1.205 frames > 16,7 ms. `integration` (Linux) y build × 6: en la CI del PR.
- [x] **T01.11 Docs** (`docs-agent`): README — en la sección de los temas
  de bolas/aviso, una línea: «las bolas se enfadan con el aviso y siguen
  enfadadas hasta 1 s de calma, como las mascotas»; `specs/001-noisyclass-v1/plan.md`
  (§ reacción de las bolas, «durante la vida del mensaje») y `design.md` §5
  («vuelven a su aspecto al desaparecer el mensaje») con una nota «cambiado
  en el plan 006»; marcar estas tareas. La guía de docentes aún no existe
  (HU-12 del plan 001): nada que actualizar.

## HU-02 — La mascota sigue triste al cambiar de layout
Diseño: `plan.md` (Decisión 5) y `design.md` §6. Un PR (NOISY-33),
revisión de `reviewer-agent`. Cada «Tests» va antes de su «Impl.» y debe
verse en rojo primero.

- [x] **T02.1 Tests** (`flutter-agent`) `test/ui/main/main_screen_alert_test.dart`,
  para cada mascota de `Pets.all` (VM desde `PetModels` del árbol): triste
  con ruido, de 600 a 1000 px y de 1000 a 600 → sigue `PetActivity.sad` y el
  sol triste (`SkyMood.sad` = 1); 1,5 s de silencio → `walking`. Mismo
  cruce con movimiento reducido (`pumpApp(disableAnimations: true)`) →
  sigue triste. **Rojo.** Además (verdes
  antes y después): bolas con aviso y ruido → mascota → contenta, triste con
  el siguiente aviso; zorro triste → conejo → conejo contento.
- [x] **T02.2 Tests** (`flutter-agent`) `test/ui/pet/pets_test.dart`, grupo
  «its view model» (todas las mascotas): triste → segundo `show()` → sigue
  triste, cielo sin reasentar; `hide()` de la primera → sigue triste;
  `hide()` de todas y `show()` → contenta, cielo asentado. **Rojo.**
  `test/ui/fox/fox_view_model_test.dart`: aviso → segundo `show()` dentro
  del temblor → `pose.shake` ≠ 0 y `pose.sit` sin volver a 0. **Rojo.**
- [x] **T02.3 Impl.** (`flutter-agent`) `PetViewModel`: `_views`, `show()`
  solo con la primera vista, `hide()` con `assert`; comentarios de la clase
  y de `show()`. `PetView.dispose()` → `viewModel.hide()`; comentario en
  `didChangeDependencies` (orden `reducedMotion` → `show()` intacto). Verde:
  T02.1, T02.2, `test/ui/fox|bunny|elephant/`, `test/ui/pet/` y
  «asleep, back on screen with reduced motion» (`fox_view_test.dart`) sin
  tocarlos.
- [ ] **T02.4 Gates** (`qa-agent`): `dart format`, `flutter analyze`,
  cobertura ≥ 80 %, CI (test, integration, build × 6); `integration_test/fox_theme_test.dart`
  y `pet_performance_test.dart` sin regresión (no se añade integración:
  ver plan, Estrategia de tests de la HU-02).
- [ ] **T02.5 Docs** (`docs-agent`): marcar estas tareas y anotar en la
  Decisión 5 cualquier desvío de la implementación. Ningún otro spec
  describe el `show()` de las mascotas; README sin cambios (arreglo sin
  funcionalidad nueva; la guía de docentes aún no existe).
