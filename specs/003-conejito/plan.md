# Tema Conejito — Diseño técnico

HUs: [.hu/003-conejito/](../../.hu/003-conejito/README.md). Parte del diseño de
[specs/001-noisyclass-v1/](../001-noisyclass-v1/plan.md) (§HU-13, el Zorrito) y de
[specs/002-zorrito-mejoras/](../002-zorrito-mejoras/plan.md) (tamaño, paisaje y cielo).

## HU-01 · Tema Conejito

### Lo común de las mascotas (refactor sin cambio de comportamiento)
El zorro ya tenía todo lo que una mascota necesita. Se separa lo común de lo propio sin
cambiar nada de lo que se ve:

- **Dominio** (`lib/domain/pet/`, Dart puro): `PetActivity`, `PetBrain<T>` (reglas de
  triste/dormido/gracia, genérico en el tipo de gracia, con la gracia suave para el
  movimiento reducido), `PetSadness`, `petHeight()`, `PetSky`, `SkyMood` y
  `LandscapeLayout`. Antes eran `Fox*` en `lib/domain/fox/`; allí queda solo `FoxTrick`.
- **UI** (`lib/ui/pet/`):
  - `PetViewModel<T>` es abstracto: ticker, tamaño, recorrido, toques, cielo, lágrimas,
    ronquido y respiración. Cada animal pone sus ganchos: `aspectRatio`, `maxLift`,
    `trickSeconds`, `gait`, `blendPosture` y `resetPosture`.
  - `PetView` es la ventana con el paisaje en tres capas, los toques y el `Semantics`.
  - `LandscapePainter` y `LandscapeLayer` también pasan a `lib/ui/pet/`.
- `FoxViewModel extends PetViewModel<FoxTrick>`. `FoxView` es un envoltorio fino de
  `PetView`.
- **Ajuste compartido:** `foxSize` pasa a `petSize` (`AppSettings.minPetSize`, `maxPetSize`,
  `petSizeStep`, `setPetSize`). La clave guardada sigue siendo `nc.foxSize`, para no perder
  el valor de nadie. La etiqueta es «Tamaño de la mascota» / «Pet size».
- **Tokens:** `foxWalkSpeed` → `petWalkSpeed`, `foxBlink` → `petBlink`, etc.
  `AppSpacing.foxMinHeight` → `petMinHeight`.

### El conejito
- **Tema:** `BallThemeId.bunny`, después de `fox`. `BallThemeId.isPet` (zorro o conejo)
  sustituye a los `== fox`:
  - las filas de mascota en Animación;
  - `shown` del selector;
  - el `pumpAndSettle` de los tests.
- **Saltos:** `lib/domain/bunny/bunny_hops.dart`. Cada ciclo es un salto de 450 ms seguido
  de 300 ms en el suelo:
  - `phase(t)`: dónde va del salto; null mientras descansa.
  - `restPhase(t)`: dónde va del descanso.
  - `height(t)`: `sin(π·fase)`.
  - `travelled(t)`: lo recorrido, en segundos de paseo constante. En el aire avanza
    ciclo/salto veces más rápido; en el suelo, nada.
- `PetViewModel` avanza `petWalkSpeed × alto × gait(dt)`. Para el zorro `gait` vale 1.
  - El conejo lleva su propio reloj de salto, que solo corre mientras salta. `gait` es la
    media de `travelled` en el paso, de modo que un frame largo (p. ej. al volver a la
    pestaña) no pierde ni gana camino. De media va tan rápido como el zorro.
  - Un peso del salto (0–1) se funde en `petPoseBlend` al dejar de saltar (gracia,
    triste, dormido) y al volver a andar. Así la altura, el balanceo de las orejas y el
    aplastamiento nunca saltan de un frame a otro (revisión del PR #20).
  - Con el peso fundido, el reloj vuelve a 0 y el siguiente salto empieza en el suelo.
  - `maxLift` deja sitio para un binky sobre un salto que aún se funde.
  - Con movimiento reducido no salta: avanza despacio, como el zorro.
- **Gracias:** `enum BunnyTrick { binky, faceWash, earsNose, wave }`. `wave` es la suave.
  - binky: 1,3 s, salto de 0,4 alto con giro y corazón;
  - faceWash: 2 s, patas a la cara frotando 4 veces;
  - earsNose: 1,8 s, 3 meneos de orejas y 5 de nariz.
  - Todo en `MotionTokens` (`bunny*`).
- **Postura** (`BunnyViewModel`, se mezcla con `PetViewModel.blendPosture`):
  - `_sit`: agachado;
  - `_droop`: orejas caídas a los lados (triste);
  - `_lay`: orejas tumbadas hacia atrás (dormido).
  - Se combinan en los ángulos de cada oreja, con el balanceo del salto.
- **Dibujo:** `BunnyDrawing` (caja 200×236, `BunnyPose` → óvalos con contorno), según el
  boceto aprobado el 2026-12-09 (tablero «Bunny» de
  https://claude.ai/artifact/MGbhP8C5fgx6b8Sj5gohHr).
  - Colores en `BunnyArtColors`. El contorno 0xFF735A50 es más oscuro que el del boceto:
    así el conejo (contorno o pelo) llega a 3:1 sobre cada capa del paisaje de día y de
    noche (`bunny_art_colors_test.dart`).
  - `BunnyPainter` y `BunnyPreviewPainter(palette:)` para la tarjeta del selector.
  - `BunnyView` envuelve `PetView` con `bunnySemantics`.
- **Cableado:**
  - `Provider<BunnyViewModel>` en `dependencies.dart`;
  - `MainScreen` cambia entre `FoxView`, `BunnyView` y las bolas con el mismo fundido;
  - el selector añade la tarjeta después de la del zorro.
  - El zorro sigue siendo el tema por defecto (la migración de `nc.foxDefaultApplied` no
    cambia).
- **Paisaje:** de momento usa las montañas del zorro (`FoxLandscapeColors`); el prado
  propio es la HU-02.

### Tests
- **Dominio:**
  - `test/domain/bunny/bunny_hops_test.dart`;
  - `test/domain/pet/*` (movidos del zorro);
  - `pet_brain_test.dart` con un grupo para las gracias de otra mascota.
- **UI:**
  - `test/ui/bunny/bunny_view_model_test.dart`: saltos con descanso, misma velocidad
    media, movimiento reducido, triste, dormido, gracias, sacudida, vuelta a pantalla,
    tamaño y binky dentro del área.
  - `bunny_drawing_test.dart`: píxeles de pelo y oreja, orejas caídas, todas las poses,
    límites y miniatura.
  - `bunny_view_test.dart`: pantalla, toques, cambio zorro ↔ conejo, lectores ES/EN,
    dentro del área, a11y y movimiento reducido.
  - `theme_picker_test.dart`: seis tarjetas, miniatura día/noche, elegirlo, filas
    compartidas.
  - `settings_panel_test.dart`: orden de Tab.
  - `app_settings_test.dart`: enum, `isPet` y lectura.
  - `bunny_art_colors_test.dart`.
- **Integración:**
  - `integration_test/bunny_theme_test.dart`: aviso → triste → feliz, toque, micro apagado
    y noche.
  - `pet_performance_test.dart` y `pet_screenshots_test.dart` (antes `fox_*`) eligen la
    mascota con `--dart-define=NOISYCLASS_PET=bunny`.
