# Plan 006 — Bolas enfadadas mientras dura el ruido: diseño técnico

HUs: `.hu/006-bolas-enfadadas/` · Jira: épica NOISY-31.
Comportamiento visible, estados y accesibilidad: `design.md`. Tareas:
`tasks.md`.

## HU-01 — Las bolas siguen enfadadas mientras dura el ruido (NOISY-32)

### Resumen
Hoy `PlaygroundViewModel.react()` pone `BallMood.angry` durante
`MotionTokens.alertMessage` (2 s) y lo cuenta con frames (`_angryLeft`), lo
que obliga a mantener el playground despierto. Pasa a la regla de las
mascotas: enfadadas desde `react()` hasta 1 s seguido bajo el umbral, nunca
con el aviso apagado o sin escuchar. La regla es la misma clase de dominio
que usan las mascotas; el tiempo lo marcan las **muestras de nivel**, no los
frames, así que el playground puede dormir enfadado.

### Decisión 1 — Una sola regla: `PetSadness` → `AlertUpset`
- `git mv lib/domain/pet/pet_sadness.dart lib/domain/alert/alert_upset.dart`;
  la clase pasa a `AlertUpset` y `isSad` a `isUpset`. Misma API y misma
  lógica (`recoverySeconds` = 1, `alertFired()`, `reset()`,
  `update(dt, over:, alertEnabled:, listening:)`); solo cambian el nombre y
  el comentario (trata de «molesto tras un aviso»: triste en las mascotas,
  enfadado en las bolas).
- `lib/domain/alert/` porque es una regla del aviso (junto a
  `over_threshold.dart` y `sustained_threshold_detector.dart`), no de las
  mascotas: así `lib/ui/playground/` no importa `lib/domain/pet/`.
- `PetViewModel` solo cambia el import y el tipo del campo (`_sadness` se
  queda con su nombre; `sad: _sadness.isUpset`). Ningún cambio de
  comportamiento de las mascotas.
- `git mv test/domain/pet/pet_sadness_test.dart
  test/domain/alert/alert_upset_test.dart`: los mismos casos, con el nombre
  nuevo, en verde sin tocar su lógica.
- Rechazado: usar `PetSadness` tal cual desde el playground (una dependencia
  `ui/playground → domain/pet` con nombre de zorro, engañosa); duplicar la
  regla en el playground (prohibido por la HU).

### Decisión 2 — Quién alimenta la regla: `AlertViewModel`, que ya lo sabe todo
`AlertViewModel` ya recibe cada muestra con su reloj inyectado (`_clock`),
conoce el estado de escucha (`_onListening`), el umbral y `alertEnabled`
(`_settings`), y ya tiene la referencia al playground para `react()`. Le
dice a las bolas, en cada muestra, cómo va el ruido:

- Nuevo en `PlaygroundViewModel`:
  ```dart
  /// [dt] seconds of noise went by after the last call (plan 006).
  void updateMood(double dt, {required bool over, required bool alertEnabled, required bool listening})
  ```
  Llama a `_upset.update(...)` y deja `_mood.value = _upset.isUpset ?
  BallMood.angry : BallMood.calm` (un `ValueNotifier`: solo avisa si cambia).
- En `AlertViewModel` (un `double? _lastSampleAt` y un helper privado
  `_updateBalls(double dt, {required bool listening})` que lee
  `isOverThreshold(_listening.level.value, threshold)` y `alertEnabled`):
  - `_onSample`: `now = _clock()` una sola vez (se reutiliza para el
    detector). **Antes** del detector: `_updateBalls(now - (_lastSampleAt ??
    now), listening: …)`; `_lastSampleAt = listening ? now : null`. Así, si
    el aviso salta en esta muestra, `react()` llega después y el enfado
    empieza con la cuenta a 0 (igual que `alertFired()` en las mascotas).
  - `_onListening`: sin escuchar → además de `_detector.reset()`,
    `_lastSampleAt = null` y `_updateBalls(0, listening: false)` → calma al
    momento (micro parado, perdido, permiso retirado, app oculta).
  - `_onSettings`: si cambia `alertEnabled` → `_updateBalls(0, …)` → con el
    aviso apagado, calma al momento.
- El umbral se lee de `SettingsRepository` como hoy (`AlertViewModel.threshold`).
  No aparece ninguna dependencia nueva ni circular: el grafo
  `Listening → Playground → Alert` de `AppDependencies` no cambia y el
  constructor de `PlaygroundViewModel` tampoco (ni `pump_app.dart` ni los
  cuatro tests que lo construyen).
- `react()` sigue siendo la única entrada del aviso: `_upset.alertFired()` +
  `angry`; salto y temblor solo sin movimiento reducido (un salto y un
  temblor por aviso, como ahora).
- Rechazados:
  - `PlaygroundViewModel(listening: ListeningViewModel)` como las mascotas:
    rompe el `level: ValueListenable<double>` que usan los tests de física
    (`level.value = 80`) y obliga a pasar por PCM falso y async en ~40
    tests; además seguiría necesitando un reloj propio para dormir.
  - Que el playground escuche a `AlertViewModel` (como las mascotas): hoy es
    el aviso quien tiene al playground → dependencia circular o reordenar
    `AppDependencies` y mover `react()`.
  - Un `ValueListenable<bool> isListening` nuevo en `ListeningViewModel`:
    estructura nueva para un solo consumidor.

### Decisión 3 — «Aparecer» tras una mascota: en `PlaygroundViewModel._onSettings`
- Al pasar `themeId` de un tema de mascota (`isPet`) a uno de bolas, el VM
  se calma (`_calmDown()`, privado): `_upset.reset()`,
  `_mood.value = calm`, `_shakeLeft = 0`, `_shake.value = 0`. Las bolas
  olvidan los avisos que no se vieron (la regla sigue corriendo con las
  muestras aunque haya una mascota en pantalla, porque `AlertViewModel`
  llama a `react()` y a `updateMood()` con cualquier tema). El VM guarda el
  `themeId` anterior (`_themeId`) para saberlo.
- Entre dos temas de bolas (o dos mascotas) no hay calma: el enfado se
  mantiene con el dibujo de enfado del tema nuevo (el atlas ya tiene las dos
  celdas por variante).
- `PlaygroundView` ya no toca el humor al montarse: cruzar el breakpoint de
  840 cambia `MainCompactLayout` ↔ `MainExpandedLayout` (tipos distintos) y
  vuelve a montar la vista; con ruido las bolas siguen enfadadas (modo aula
  y layouts se comportan igual, HU-01).
- Rechazado (primera versión, revisión del PR #28): `show()` público
  llamado desde `_PlaygroundViewState.initState()`. Cualquier remontaje (no
  solo volver de una mascota) calmaba a las bolas en pleno ruido.
- Rechazado: una `GlobalKey` en el área de juego para que no se remonte al
  cambiar de layout. Arreglaría el síntoma, pero dejaría la regla «calma al
  volver de una mascota» atada a la identidad de un widget; el cambio de
  tema es un hecho de los ajustes y el VM ya los escucha.

### Decisión 4 — Dormir enfadadas y repintar la vuelta a la calma
- El humor ya no depende de frames: lo cambian `react()`/`updateMood()`
  desde las muestras (~10/s, también con el playground dormido; con el micro
  parado no hay muestras, pero `_onListening` calma al momento).
- Se borra `_angryLeft` y su cuenta en `_advanceReaction`; la condición de
  dormir vuelve a ser `world.isResting && _drive <= BallWorld.minLevel`.
  Con umbral bajo (0–5, permitido: `AppSettings.minThreshold` = 0) las bolas
  pueden quedarse quietas y enfadadas: el playground duerme igual.
- `react()` solo despierta si hay salto (`!_reducedMotion`); con movimiento
  reducido ya no despierta para nada.
- Repintado: `PlaygroundView` pasa al painter
  `repaint: Listenable.merge([viewModel.frame, viewModel.mood])`. Un cambio
  de humor marca el `RenderCustomPaint` para pintar sin arrancar el ticker
  (un paint, cero `advance`). `PlaygroundPainter` no cambia (ya lee
  `mood.value` en cada paint).
- Rechazado: incrementar `_frame` al cambiar el humor (`frame` cuenta
  frames simulados, se rompería su significado); mantener el playground
  despierto mientras dure el enfado (frames de más sin límite con umbral
  bajo; incumple el DoD).

### Ficheros
| Fichero | Cambio |
|---|---|
| `lib/domain/pet/pet_sadness.dart` → `lib/domain/alert/alert_upset.dart` | `git mv` + renombrar a `AlertUpset` / `isUpset`; comentario |
| `lib/ui/pet/view_models/pet_view_model.dart` | import y tipo; `isUpset` |
| `lib/ui/playground/view_models/playground_view_model.dart` | `AlertUpset`, `updateMood()`, calma de mascota → bolas en `_onSettings` (`_themeId`, `_calmDown()`), `react()` sin `_angryLeft`; dormir sin enfado; comentarios |
| `lib/ui/alert/view_models/alert_view_model.dart` | `_lastSampleAt`, `_updateBalls()` en `_onSample` / `_onListening` / `_onSettings`; comentario de clase |
| `lib/ui/playground/widgets/playground_view.dart` | `repaint: Listenable.merge([frame, mood])` |
| `lib/ui/playground/skins/ball_mood.dart` | solo el comentario (enfadadas desde el aviso hasta 1 s de calma) |

Ningún fichero nuevo en `lib/` (solo el renombrado). Ni tokens, ni textos
ARB, ni dibujos, ni plataformas. `MotionTokens.alertMessage` se queda (lo
usa `AlertOverlay`).

### Datos y contratos
Sin red, sin disco, sin ajustes nuevos. Contrato interno nuevo:
`PlaygroundViewModel.updateMood(dt, over:, alertEnabled:, listening:)`.

### Estrategia de tests (Test-First, tiempo inyectado)
- **Unit dominio** `test/domain/alert/alert_upset_test.dart` (movido): los
  casos de `pet_sadness_test.dart` con el nombre nuevo.
- **Unit VM** `test/ui/playground/playground_view_model_test.dart`, grupo
  nuevo «angry while the noise goes on (plan 006)», con `react()` +
  `updateMood(dt, …)` a mano (dt de 0,1 s): enfado sostenido > 2 s; calma
  tras 1 s bajo el umbral; rebote (0,5 s bajo, sube, cuenta de nuevo);
  calma 1 s después aunque el aviso sea reciente (< 2 s); aviso apagado y
  sin escuchar → calma al momento; nunca enfadadas sin `react()`; segundo
  aviso → nuevo salto y sigue enfadada; movimiento reducido → enfado sin
  salto ni temblor y sin despertar; de mascota a bolas → calma, sin
  temblor; de bolas a bolas y de mascota a mascota → sigue enfadada; dormir
  enfadadas (bolas quietas + `over: true` → `isAwake` false y `mood`
  angry). Se sustituyen los tres tests de los 2 s («for the life of the
  message», «the angry look alone keeps frames coming», «another alert
  while angry starts the 2 s again»).
- **Unit/integración ligera** `test/ui/alert/alert_view_model_test.dart`
  (reloj falso + PCM, como ya hace): sigue enfadada con ruido > 2 s tras el
  aviso; calma ~1 s después de bajar del umbral; aviso apagado con las
  bolas enfadadas → calma al momento; micro apagado → calma al momento.
- **Widget** `test/ui/playground/playground_view_test.dart`: dormida y
  enfadada (`hasScheduledFrame` false), `updateMood(…)` → calma programa un
  frame de pintura sin arrancar el ticker y el painter pinta `calm`; los
  tests «Back to calm once the message is gone» y «Calm again once the
  message (2 s) is gone» pasan a calmar con `updateMood`. Montar la vista
  no calma a un VM enfadado.
- **Widget pantalla** `test/ui/main/main_screen_alert_test.dart`: con ruido
  sostenido sigue enfadada cuando el mensaje ya se fue; de mascota (zorro) a
  bolas con ruido alto → tranquilas, y enfadadas con el siguiente aviso; de
  Colores a Caras enfadadas → siguen enfadadas; con ruido, de 600 a 1000 px
  de ancho y al revés (otro layout) → siguen enfadadas.
- **integration_test** `integration_test/threshold_alert_test.dart`: tras el
  aviso, 2,5 s más de ruido → mensaje fuera y bolas enfadadas; luego
  silencio → calma (la aserción final ya existe).
- `test/ui/fox|bunny|elephant` y `pets_test.dart` siguen en verde sin
  cambios (red de seguridad del renombrado).

### Ponytail
- Sin ficheros nuevos, sin parámetros de constructor nuevos, sin tokens.
- `ponytail:` el enfado se mide con las muestras de nivel: precisión de una
  muestra (~0,1 s) en el segundo de recuperación. Techo: invisible para el
  grupo. Si algún día hiciera falta más precisión, contar con el reloj en
  `_onListening`/un temporizador; no se prevé.
- `ponytail:` `AlertViewModel` sigue alimentando a las bolas aunque haya una
  mascota en pantalla (y `react()` sigue empujando las bolas ocultas, como
  desde HU-13). Volver de una mascota borra el humor y el temblor; un salto pendiente al
  reaparecer es comportamiento previo, fuera de alcance. Si molestara: que
  `react()` ignore el salto mientras no esté mostrado (un `_shown` en el VM).

### Fuera de alcance (de la HU)
Dibujos nuevos (cejas en Ojos), cambios de mascotas/mensaje/sonido/detector,
enfado antes del aviso o con duración mínima.
