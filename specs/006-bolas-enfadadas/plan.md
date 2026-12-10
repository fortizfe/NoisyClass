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

## HU-02 — La mascota sigue triste al cambiar de layout (NOISY-33)

### Resumen
`PetView` llama a `PetViewModel.show()` la primera vez que se monta. Cruzar
el breakpoint de 840 cambia `MainCompactLayout` ↔ `MainExpandedLayout`
(tipos distintos) y vuelve a montar el área de juego entera, así que
`show()` se repite: `_sadness.reset()`, `_shakeElapsed = null`,
`resetPosture()` y `_sky.settle(...)`. Las cuatro cosas son de **aparecer**;
ninguna debe ocurrir al **cambiar de layout**. No hay nada que separar dentro
de `show()`: lo que hay que distinguir es si la mascota ya estaba en
pantalla cuando se monta otra vista suya.

### Decisión 5 — El VM cuenta sus vistas: solo la primera lo hace aparecer
- `PetViewModel` guarda `int _views = 0`:
  ```dart
  /// A view of the pet was mounted. Only the first one brings it on screen
  /// (forgets the alerts it never showed, no shake, happy posture, the sky
  /// where it leads); another one mounted while it is still shown (the
  /// layout crossed the breakpoint, plan 006 HU-02) leaves it as it is.
  void show() {
    if (_views++ > 0) return;
    // …the four resets of today, unchanged
  }

  /// A view of the pet went away (it calls this from its dispose).
  void hide() {
    assert(_views > 0, 'hide() without show()');
    _views--;
  }
  ```
- `PetView`: `dispose()` llama a `widget.viewModel.hide()` antes de
  `super.dispose()`. `didChangeDependencies` no cambia: sigue poniendo
  `reducedMotion` **antes** de `show()` (el cielo se asienta con el
  movimiento reducido de ahora, test del PR #16) y sigue con su `_shown`
  (una llamada por vista).
- Por qué funciona al cruzar el breakpoint: al cambiar el tipo del layout,
  `Element.updateChild` desactiva el subárbol viejo y monta el nuevo en el
  mismo build; los `State` desactivados se desechan al final del frame
  (`BuildOwner.finalizeTree`). La vista nueva hace `show()` (1 → 2, nada) y
  después la vieja hace `hide()` (2 → 1). Sin frames intermedios: un solo
  ticker avanza la mascota en cada frame, como ahora.
- Cada caso de la HU:
  | Caso | Vistas | Resultado |
  |---|---|---|
  | Arranque con un tema de mascota | VM nuevo, 0 → 1 | aparece (como ahora) |
  | Bolas → mascota | la vista vieja de esa mascota ya se desechó, 0 → 1 | aparece: olvida los avisos que no vio |
  | Mascota A → mascota B | VM distinto (`PetModels`), el de B 0 → 1 | B sale contenta; A hace `hide()` al acabar su fundido |
  | Cruzar el breakpoint (también modo aula) | 1 → 2 → 1 | nada se reinicia: triste, temblor, postura y cielo intactos |
  | Volver a A durante el fundido de salida de A (< `themeSwapOut`) | A aún montada, 1 → 2 | sigue como estaba: no llegó a salir de pantalla |
- Movimiento reducido al cruzar: `didChangeDependencies` vuelve a poner
  `reducedMotion` (si es `true`, ya no había temblor); la tristeza sigue.
- Lectores de pantalla: `PetView` sigue siendo un nodo decorativo con la
  misma etiqueta; remontarse no anuncia nada (sin cambios de `Semantics`).
- Rechazados:
  - **El patrón de las bolas** (calmar en `_onSettings` al cambiar de tema).
    Las mascotas no encajan: (1) el VM de una mascota se crea perezosamente
    en el build *después* del cambio de tema (`PetModels.of`), así que su
    `_onSettings` nunca ve su primera aparición, ni el arranque: seguiría
    haciendo falta `show()` al montar, dos caminos para una regla; (2)
    `_sky.settle` necesita el movimiento reducido del sistema, que solo da
    el `BuildContext` (`isReducedMotion`); desde los ajustes se asentaría con
    el valor viejo (rompe «asleep, back on screen with reduced motion» del
    PR #16); (3) cada VM tendría que conocer su `BallThemeId` y escuchar
    `SettingsRepository`: parámetro nuevo en `PetModelFactory`, en los
    constructores de zorro, conejo y elefante y en sus tests.
  - Separar `show()` en «montar» y «aparecer»: las cuatro cosas de `show()`
    son de aparecer; el problema es saber *cuándo* se aparece, no *qué*.
  - `GlobalKey` en el área de juego para no remontarla: mismo motivo que en
    la HU-01 (Decisión 3), y además movería `AlertOverlay` y el aviso de
    micrófono con ella.
  - Que `MainScreen` recuerde el tema anterior y llame a `show()`: efectos
    en `build`, `MainScreen` pasaría a saber de la regla de las mascotas.

### Ficheros
| Fichero | Cambio |
|---|---|
| `lib/ui/pet/view_models/pet_view_model.dart` | `_views`, `show()` solo con la primera vista, `hide()`; comentarios de `show()` y de la clase |
| `lib/ui/pet/widgets/pet_view.dart` | `dispose()` → `viewModel.hide()`; comentario en `didChangeDependencies` |

Ningún fichero nuevo, ni constructores nuevos, ni tokens, ni textos ARB, ni
plataformas. `PetModels`, `Pets`, `MainScreen` y los VMs de cada mascota no
cambian.

### Datos y contratos
Sin red, sin disco, sin ajustes nuevos. Contrato interno: `PetViewModel.hide()`
(nuevo) y `show()` (mismo nombre; ahora idempotente mientras haya una vista).

### Estrategia de tests (Test-First, tiempo inyectado)
- **Widget pantalla** `test/ui/main/main_screen_alert_test.dart`, con los
  helpers `shout`/`noise` y el tema de cada mascota (`Pets.all`), VM leído
  de `PetModels` del árbol (como `integration_test/fox_theme_test.dart`):
  - de 600 a 1000 px y de 1000 a 600 con la mascota triste y ruido →
    `activity == PetActivity.sad` y el cielo `weight(SkyMood.sad) == 1`
    tras cruzar; luego 1,5 s de silencio → `walking` (la regla de siempre).
    **Rojo hoy.**
  - mismo cruce con movimiento reducido (`pumpApp(disableAnimations:
    true)`) → sigue triste, sin temblor. Rojo hoy.
  - bolas con aviso y ruido → mascota → contenta y triste con el siguiente
    aviso; zorro triste → conejo → conejo contento. Verdes hoy y después
    (guardan el «aparecer»).
- **Unit VM, reglas compartidas** `test/ui/pet/pets_test.dart` (grupo «its
  view model», para cada mascota): triste → `show()` de una segunda vista →
  sigue triste y el cielo no se asienta de nuevo; `hide()` de la vieja →
  sigue triste; `hide()` de todas y `show()` → contenta y cielo asentado.
  Rojo hoy (el segundo `show()` reinicia).
- **Unit VM, temblor y postura** `test/ui/fox/fox_view_model_test.dart`:
  aviso → `pose.shake != 0` → `show()` de una segunda vista dentro del
  temblor → `pose.shake` sigue distinto de 0 y `pose.sit` (sentado por
  triste) no vuelve a 0. Rojo hoy.
- **Widget** `test/ui/fox/fox_view_test.dart`: el test «asleep, back on
  screen with reduced motion» (PR #16) sigue en verde sin cambios (guarda
  el orden `reducedMotion` → `show()`).
- **Existentes**: los `..show()` de `fox|bunny|elephant_view_model_test.dart`
  son la primera vista de un VM nuevo → mismo comportamiento, sin cambios.
  `test/ui/fox|bunny|elephant/*_view_test.dart` y `pets_test.dart`, en verde.
- **integration_test**: no se añade. El remontaje lo hace el framework y el
  widget test ya pasa por `MainScreen` real cruzando el breakpoint; el modo
  aula a pantalla completa es el mismo cambio de layout (ancho ≥ 840).
  `fox_theme_test.dart` sigue en verde.

### Ponytail
- Dos ficheros, cero parámetros nuevos; un contador en vez de un listener
  de ajustes por mascota.
- `ponytail:` el contador confía en el orden de Flutter (montar la vista
  nueva antes de desechar la vieja en el mismo frame). Techo: si algún día
  la vista se moviera con una `GlobalKey` (reparenting), `show()` no se
  repetiría y el contador seguiría bien; si se desechara la vieja en un
  frame anterior a montar la nueva, la mascota volvería a aparecer
  contenta. Lo cubre el widget test del cruce 600 ↔ 1000. Mejora si
  falla: dar a la vista de la mascota una `GlobalKey` estable entre los dos
  layouts (reparenting: una sola vista, sin contador) o diferir el
  `hide()` al final del frame (`addPostFrameCallback`).
- `ponytail:` durante el fundido de un cambio de tema, dos vistas de la
  misma mascota (volver a ella en < `themeSwapOut`) avanzan el mismo VM:
  comportamiento previo, fuera de alcance. Mejora si se nota (la mascota
  va el doble de rápido ese instante): que solo la vista que entra avance
  el VM, p. ej. parando el ticker de la vista que sale en el
  `AnimatedSwitcher`.

### Fuera de alcance (de la HU)
Heredar la tristeza entre mascotas; que los avisos dejen de empujar a las
bolas ocultas; cambios de dibujo, del aviso o de `AlertUpset`.
