# Plan 012 — Cuenta atrás: diseño técnico

HUs: `.hu/012-cuenta-atras/` · Jira: épica NOISY-62.
Comportamiento visible, tokens, estados y accesibilidad: `design.md`.
Tareas: `tasks.md`. Propuesta aprobada: «C · Cinta por tramos» del lienzo
<https://claude.ai/artifact/Xp4NwVSBhxoosAbtJfgriX> (`PropuestaC.dc.html`).
Amplía `specs/001-noisyclass-v1/design.md` (§2.1, §2.4, §2.5, §4.2, §4.3,
§4.5 y §7, ya actualizados) y la tabla de ajustes de
`specs/001-noisyclass-v1/plan.md`.

## HU-01 — Activar la cuenta atrás y verla correr (NOISY-63)

### Resumen
Una regla en Dart puro (`Countdown`) guarda el estado y calcula el tiempo
que queda con el instante que se le pasa. Un ViewModel (`CountdownViewModel`)
lee el interruptor guardado, mueve la regla con un temporizador de 10 Hz solo
mientras corre y expone dos `ValueListenable`: la fracción que queda (la
cinta repinta con ella) y los segundos enteros (el tiempo `mm:ss` se
reconstruye una vez por segundo). La vista es una fila (`CountdownRibbon`)
que se mete bajo `MeterTrack` en los dos layouts y no ocupa nada apagada. Al
tocar el tiempo se abre el mismo contenido (`CountdownControl`) en un
popover (expandido) o en una hoja (compacto).

### Respuestas al Handoff de la HU
| Pregunta | Decisión |
|---|---|
| Qué aloja el control al tocar el tiempo | **Un solo contenido, dos anfitriones**, como Ajustes: `CountdownControl` dentro de un **popover** de vidrio anclado bajo la franja y alineado con el borde derecho del tiempo (expandido), y de una **hoja inferior** que se ajusta a su contenido (compacto). Razón: en la pizarra el docente está junto a la franja y HU-02 pide el control «junto al tiempo, sin tapar la barra del ruido»; en el móvil la hoja queda en la zona del pulgar y HU-02 pide que quepa en 360 px. Los dos se cierran con Esc, toque fuera o atrás, y devuelven el foco al tiempo. |
| Tokens de la cinta | Expandido: tramos de 12 de alto, 6 entre tramos. Compacto: 8 de alto, 3 entre tramos. Radio = alto / 2. Fila de 48 (diana) en los dos. Colores de fase en `AppColors` (`countdownGreen`, `countdownAmber`, `over` para el rojo, `countdownSpent` para lo pasado), con la tabla de contraste en `design.md` §2. |
| Clave `nc.*` | `nc.countdownEnabled` (bool, por defecto `false`), campo `AppSettings.countdownEnabled`. Mismo patrón que `nc.alertEnabled` y `nc.starsEnabled`. |
| Sección en Ajustes | «Cuenta atrás», **justo después de «Estrellas»** y antes de «Animación»: aviso, estrellas y cuenta atrás son las herramientas de clase de la franja, y van en el mismo orden en que se ven en ella. |

### Decisión del usuario (P1, 2026-12-13): fila de 48
La HU pedía que la franja creciera como mucho ~28 px y que el tiempo tuviera
una diana de 44/48 px (`design.md` §2.4 del plan 001: «mínimo 48×48 en todas
las plataformas»); las dos no caben (una diana de 48 necesita una fila de 48).
El usuario eligió la **fila de 48** en los dos layouts: la franja expandida
crece **48 px** (116 → 164 a 1376 × 768), se mantienen la regla de dianas y la
propuesta C. — fuente: usuario (2026-12-13)

Rechazadas por el usuario: fila de 32 con toda la fila como diana (crece
32 px, incumple la regla de 48); la cinta sola bajo la barra y el tiempo en la
fila de arriba (se aparta de la propuesta C).

### Decisión 1 — La regla: `Countdown`, Dart puro, con el instante como parámetro
`lib/domain/countdown/` (sin Flutter), como `StarProgress`: sin
temporizadores, cada llamada recibe `now` en segundos de un reloj cualquiera,
así los tests no esperan.

```dart
// countdown_status.dart
enum CountdownStatus { stopped, running, paused, finished }

// countdown_phase.dart
/// Color of what is left: green (> 50 %), amber (≤ 50 %), red (≤ 20 %),
/// grey once finished.
enum CountdownPhase { plenty, half, last, spent }

// countdown.dart
class Countdown {
  new({required this.durationSeconds});

  static const int segments = 10;
  /// 10:00, fixed in HU-01; HU-02 moves the default to AppSettings.
  static const int defaultDurationSeconds = 600;

  final int durationSeconds;            // HU-02 makes it settable
  CountdownStatus get status;

  /// stopped / finished → running from the full duration;
  /// paused → running from what was left. Ignored while running.
  void start(double now);
  /// running → paused, keeping what is left. Ignored otherwise.
  void pause(double now);
  /// Any state → stopped, full duration.
  void reset();
  /// running whose time is up → finished. True when the status changed.
  bool update(double now);

  /// Seconds left, 0–duration (never more, also if the clock goes back).
  double remainingSeconds(double now);
  /// remainingSeconds / duration, 0–1.
  double remainingFraction(double now);

  /// What the clock shows: whole seconds rounded **up** (10:00 at the
  /// start, 00:00 only when finished).
  static int wholeSeconds(double remaining);
  /// "mm:ss", two digits each: 605 → "10:05", 59 → "00:59".
  static String clockText(int wholeSeconds);
  /// From the whole seconds shown, in integers (no float edge):
  /// finished → spent; 2·s > d → plenty; 5·s > d → half; else last.
  static CountdownPhase phaseOf(int wholeSeconds, int duration, CountdownStatus status);
  /// Coloured share (0–1) of segment [index] (0 = left), from the right
  /// end: clamp((index + 1) − (1 − fraction) · segments, 0, 1).
  static double segmentFill(int index, double remainingFraction);
}
```

- En marcha guarda el **instante en que acaba** (`_endsAt = now + lo que
  queda`), no el de inicio: `remaining = _endsAt − now`. Así el tiempo se
  calcula con el reloj y no contando ticks (app en segundo plano, ventana
  minimizada, temporizadores retrasados en una pestaña oculta), y HU-03
  tiene ya el instante exacto del final (`_endsAt`) para sus 15 s.
- En pausa guarda `_remainingAtPause`. Parada o agotada no guarda instantes.
- El caso de la HU: 600 s, a los 210 s → `remaining` 390 → «06:30»,
  fracción 0,65 → tramos 0–2 a 0, tramo 3 a 0,5, tramos 4–9 a 1; fase
  `plenty` (2 × 390 > 600).
- Límites de fase con la duración de 10:00: 05:01 verde, 05:00 ámbar,
  02:01 ámbar, 02:00 rojo, 00:01 rojo, 00:00 agotada (`spent`).

Rechazados: un `Timer` dentro de la regla (no se prueba sin esperar y mete
Flutter/`dart:async` en el dominio); guardar el instante de inicio (hay que
sumar pausas; con `_endsAt` no).

### Decisión 2 — El reloj es el de pared, no un cronómetro
`CountdownViewModel` usa por defecto `DateTime.now()` en segundos
(`microsecondsSinceEpoch / 1e6`), inyectable como el de las estrellas. Un
`Stopwatch` usa el reloj monotónico, que en iOS y Android **se para mientras
el dispositivo duerme**: con la pantalla bloqueada la cuenta atrás se
quedaría atrás, y la HU pide que al volver el tiempo sea el correcto. Un
cambio de hora del sistema hacia atrás no da más tiempo del que había:
`remainingSeconds` nunca pasa de lo que quedaba (clamp).
`ponytail:` un ajuste de hora del sistema en marcha adelanta o atrasa la
cuenta atrás lo mismo que el ajuste. Techo aceptable en un aula; si molesta,
usar el monotónico y corregir con el de pared al volver de
`AppLifecycleState.resumed`.

### Decisión 3 — `CountdownViewModel`
`lib/ui/countdown/view_models/countdown_view_model.dart`.

```dart
class CountdownViewModel extends ChangeNotifier {
  new({required SettingsRepository settings, double Function()? clock});

  bool get enabled;                // saved.countdownEnabled
  CountdownStatus get status;
  int get durationSeconds;         // 600 in HU-01
  ValueListenable<double> get remainingFraction; // 0–1, each tick
  ValueListenable<int> get remainingSeconds;     // whole, rounded up; once a second
  void start();                    // Empezar / Seguir
  void pause();
  void reset();                    // after the dialog (the view confirms)
}
```

- Escucha `SettingsRepository.saved` (como `StarsViewModel`): solo lo
  guardado cuenta. Al apagar: `reset()` y para el temporizador; al encender:
  parada, completa. Notifica al cambiar `enabled` o `status`.
- Un `Timer.periodic(MotionTokens.countdownTick)` (100 ms; vive en
  `lib/ui/core/theme/motion_tokens.dart` por la regla de tokens: ningún
  `Duration` fuera de `ui/core/theme/`) **solo en marcha**: en cada tick
  `update(now)`, `remainingFraction` y `remainingSeconds` (este último solo
  cambia cuando cambia el entero, así que el tiempo se reconstruye 1 vez/s).
  Si `update` devuelve true (agotada): cancela el temporizador, pone 0 y
  notifica. Pausa, reinicio, apagar y `dispose` cancelan el temporizador.
- Independiente del micrófono: no escucha a `ListeningViewModel` ni a
  `AlertViewModel`.
- Nada se guarda: ni el estado ni el tiempo (privacidad; CI ya prohíbe
  `File(` y `path_provider`).
- Se crea en `AppDependencies` tras `StarsViewModel`, con
  `clock: countdownClock`; `App` y `AppDependencies` reciben
  `double Function()? countdownClock` (como `starsClock`); `pumpApp` admite
  `countdown:`.

`ponytail:` 10 Hz es continuo a 10:00 (el tramo en curso avanza 0,2 px por
tick en una pizarra de 1376 px) pero a la duración mínima de HU-02 (1:00)
avanza ~2 px por tick. Techo: si se nota a saltos, mover la cinta con un
`Ticker` por frame en el widget (leyendo `remainingFraction(now)`) en lugar
del temporizador. No hace falta hoy.

Rechazados: escuchar las muestras del nivel como las estrellas (no llegan con
el micro apagado, y la cuenta atrás va por libre); un `Ticker` por frame
ahora (60 repintados/s para mover 0,2 px cada 100 ms).

### Decisión 4 — Ajustes
- `AppSettings.countdownEnabled` (bool, `false`), clave
  `nc.countdownEnabled`, en el constructor, `fromMap` (`_bool(...) ??
  defaults`), `copyWith`, `toMap`, `==`, `hashCode`. Lectura tolerante: un
  valor que no es bool o falta → `false`, sin tocar los demás.
- «Restablecer ajustes»: `SettingsRepository.reset()` ya vuelve a
  `AppSettings()`, así que la apaga sin código nuevo (se prueba).
- `SettingsViewModel.setCountdownEnabled(bool)` (como `setStarsEnabled`).
- `CountdownSettingsSection` (`lib/ui/settings/widgets/`): `SettingsSection`
  «Cuenta atrás» con un `SettingsSwitchRow` «Cuenta atrás». En
  `SettingsPanel`, entre `StarSettingsSection` y `AnimationSettingsSection`.
  HU-02 no añade nada aquí (la duración se elige en el control).

### Decisión 5 — La vista
Carpeta nueva `lib/ui/countdown/` (como `lib/ui/stars/`): es una función con
su ViewModel, no una pieza del medidor.

| Fichero | Clase | Qué hace |
|---|---|---|
| `widgets/countdown_ribbon.dart` | `CountdownRibbon({required bool expanded})` | `context.select` de `enabled`; apagada, `SizedBox.shrink()`. Encendida: fila de 48 con [reloj (solo expandido)] + cinta (`Expanded`, `RepaintBoundary` + `CustomPaint`) + `CountdownTimePill`. Un `ValueListenableBuilder<int>` sobre `remainingSeconds` reconstruye **solo esta fila** una vez por segundo (color de fase y texto). Envuelta en `AnimatedSize` (`MotionTokens.fade`, `fadeCurve`; `Duration.zero` con movimiento reducido). `static Color colorOf(AppColors, CountdownPhase)`. |
| `widgets/countdown_ribbon_painter.dart` | `CountdownRibbonPainter` | Como `StarRingPainter`: `super(repaint: remainingFraction)`. Pinta 10 cápsulas iguales; cada una entera en `spent` y, encima, recortada a su parte derecha `segmentFill(i, f)`, en el color de fase. Con `steps` (movimiento reducido, `reducedMotionSteps = 4` por tramo) la fracción se redondea **hacia arriba** al paso. `shouldRepaint` por cada parámetro. Decorativa (`ExcludeSemantics`): el tiempo habla por ella. |
| `widgets/countdown_time_pill.dart` | `CountdownTimePill` | `Pressable` (foco, anillo, pulsación) con la cápsula: borde 2 px y relleno al 8 % del color de fase, icono de pausa en pausa, texto `mm:ss` (`counterCompact` / `counterExpanded`, cifras tabulares, escala ≤ 130 %). `Semantics(button: true, label: …, onTapHint: …)`, sin `liveRegion`. Al pulsar: `showCountdownControl`. `static String semanticsLabel(AppLocalizations, CountdownStatus, int seconds)`. |
| `widgets/countdown_control.dart` | `CountdownControl` | El contenido del control, igual en los dos anfitriones: título «Cuenta atrás» (cabecera) y un `Wrap` con la acción principal (`CapsuleButton`: Empezar / Pausar / Seguir) y Reiniciar (`LabeledControlButton`, `Icons.restart_alt_rounded`). La principal actúa y cierra. Reiniciar abre `ConfirmDialog`; al confirmar reinicia y cierra; al cancelar el control sigue abierto. HU-02 mete aquí sus selectores, entre el título y los botones. |
| `widgets/countdown_popover.dart` | `CountdownPopover` | Expandido: `GlassSurface(floating: true)` de `countdownControlWidth` (320), arriba en `SettingsAnchor.bottomOf + xs` (bajo la franja: nunca tapa la barra), con su borde derecho en el del tiempo. Entra con fundido + escala 0,96 → 1 desde la esquina de arriba a la derecha (`MotionTokens.fade`, `pressCurve`); con movimiento reducido, solo fundido. |
| `widgets/show_countdown_control.dart` | función `showCountdownControl(BuildContext)` | Como `showSettings`: compacto → `showModalBottomSheet` (fondo transparente, `scrim`, `isScrollControlled`, `useSafeArea`, animación `sheet` o ninguna) con `GlassSurface` + `CountdownControl` a su alto, desplazable si no cabe (texto al 200 %); expandido → `showGeneralDialog` (barrera transparente, se cierra fuera) con `CountdownPopover`. |

Dónde se mete:
- `MeterStrip` (expandido): `const CountdownRibbon(expanded: true)` tras
  `MeterTrack`, en su `Column`.
- `MainCompactLayout`: `const CountdownRibbon(expanded: false)` tras
  `MeterTrack`, dentro de la tarjeta de vidrio.
Los dos ya crecen con su contenido y `PlayAreaScrollView` da el resto a las
bolas: no hay que tocar el cálculo del alto. `StripFit` no cambia (la cinta
es otra fila).

Rechazados:
- La misma hoja en los dos layouts: en la pizarra aparece abajo, lejos del
  tiempo; HU-02 la pide junto al tiempo.
- `MenuAnchor` / `PopupMenuButton` para el popover: listas de opciones, no
  un panel con botones y (HU-02) selectores; además su foco y su aspecto son
  de Material.
- Un `Slider`/`LinearProgressIndicator` por tramo: 10 widgets que se
  reconstruirían 10 veces por segundo; un painter repinta solo.
- Un `CustomPainter` que elige el color de fase él mismo: necesita la
  duración y los segundos enteros; la fila ya se reconstruye 1 vez/s y le
  pasa el color, como a `StarRingPainter`.

### Decisión 6 — Textos (ARB ES / EN)
| Clave | ES | EN |
|---|---|---|
| `settingsSectionCountdown` | Cuenta atrás | Countdown |
| `settingsCountdownEnabled` | Cuenta atrás | Countdown |
| `countdownTitle` | Cuenta atrás | Countdown |
| `countdownStart` | Empezar | Start |
| `countdownPause` | Pausar | Pause |
| `countdownResume` | Seguir | Resume |
| `countdownReset` | Reiniciar | Reset |
| `countdownResetTitle` | ¿Reiniciar la cuenta atrás? | Reset the countdown? |
| `countdownResetCancel` | Cancelar | Cancel |
| `countdownResetConfirm` | Reiniciar | Reset |
| `countdownMinutes` (plural) | 1 minuto / {n} minutos | 1 minute / {n} minutes |
| `countdownSeconds` (plural) | 1 segundo / {n} segundos | 1 second / {n} seconds |
| `countdownStopped` ({time}) | Cuenta atrás parada: {time} | Countdown stopped: {time} |
| `countdownRunning` (plural en {lead}, {time}) | Cuenta atrás en marcha: queda / quedan {time} | Countdown running: {time} left |
| `countdownPaused` (plural en {lead}, {time}) | Cuenta atrás en pausa: queda / quedan {time} | Countdown paused: {time} left |
| `countdownFinished` | Cuenta atrás terminada | Countdown finished |
| `countdownOpenHint` | abrir los controles | open the controls |

`{time}` = «6 minutos 30 segundos»: minutos y segundos con su plural, sin la
parte que vale 0 («10 minutos», «45 segundos»). `{lead}` = el primer número
que se dice (los minutos, o los segundos si no hay), para «queda 1 minuto
30 segundos» / «quedan 6 minutos». Lo compone `CountdownTimePill.semanticsLabel`.

### Estrategia de tests (test-first)
- **Unit** `test/domain/countdown/countdown_test.dart`: estados y
  transiciones (start desde parada, en pausa y agotada; pause/start ignorados
  donde toca; reset desde todos); `remainingSeconds` con reloj falso (el
  caso 3:30 → 390; pausa congela; seguir continúa; reloj hacia atrás no da
  más tiempo; `update` pasa a `finished` exactamente en 0 y no antes);
  `wholeSeconds` redondea hacia arriba; `clockText` («10:00», «09:05»,
  «00:59», «00:00»); `phaseOf` en 301/300/121/120/1/0 de 600 y `finished`;
  `segmentFill` en 1,0, 0,65, 0,05 y 0, y que la suma de los 10 es
  `fraction × 10`.
- **Unit** `test/domain/models/app_settings_test.dart`: `countdownEnabled`
  por defecto `false`; `fromMap` con `true`, `"true"`, `1`, ausente; `toMap`
  ida y vuelta; `copyWith`, `==`.
- **Unit** `test/ui/countdown/countdown_view_model_test.dart` (`fake_async`,
  reloj falso): empezar, pausar, seguir, reiniciar; agotar a los 600 s
  (estado, fracción 0, «00:00», temporizador cancelado); `remainingSeconds`
  notifica una vez por segundo y `remainingFraction` cada tick; apagar en
  marcha y en pausa → parada y completa al volver a encender; no notifica con
  `preview`; ignora el micrófono (no recibe ninguno); `dispose` sin
  temporizadores pendientes. Repositorio: «Restablecer ajustes» la apaga.
- **Widget** `test/ui/countdown/countdown_ribbon_test.dart`: apagada no ocupa
  nada (alto del layout igual que sin la función); 10 tramos y colores de
  fase leyendo el painter (`shownFraction`, color); icono de pausa; anchura
  del tiempo igual en «09:59» y «10:00»; semántica en ES/EN y plurales
  («queda 1 minuto», «quedan 6 minutos 30 segundos»), sin `liveRegion`;
  movimiento reducido (pasos de 1/4 de tramo, sin `AnimatedSize`); texto al
  200 % (no se corta, cifras ≤ 130 %); diana ≥ 48;
  `expectAccessibilityGuidelines` en claro/oscuro; contraste de los colores
  con `test/helpers/contrast.dart` (texto ≥ 4,5 sobre vidrio y sobre el
  relleno al 8 %, tramos ≥ 3 sobre vidrio, también con alto contraste).
- **Widget** `test/ui/countdown/countdown_control_test.dart`: Empezar /
  Pausar / Seguir según el estado y que cierran; Reiniciar confirma y
  cancela; teclado (Intro/Espacio en el tiempo abre, Tab recorre, Esc
  cierra y el foco vuelve al tiempo); popover bajo la franja y alineado a la
  derecha (expandido) y hoja (compacto, 360 × 640 sin desplazarse al 100 %,
  desplazable al 200 %).
- **Widget** de los layouts (`main_screen` / `meter_strip`): la cinta bajo
  la barra en compacto y expandido, crecimiento de la franja = 48, sin
  hueco apagada.
- **Widget** `test/ui/settings/countdown_settings_section_test.dart`:
  sección tras «Estrellas», interruptor guarda.
- **Integration** `integration_test/countdown_test.dart`: activa en Ajustes,
  toca el tiempo, Empezar, mueve el reloj falso (`countdownClock`) y ve
  verde → ámbar → rojo → «00:00» agotada; Reiniciar con diálogo; apaga y la
  cinta desaparece.

### Notas de la implementación (HU-01)
- El reloj de pared es `wallClock()` en `lib/domain/time/wall_clock.dart`
  (Dart puro, junto a `stopwatchClock`).
- Con movimiento reducido la cinta no lleva `AnimatedSize` (uno de
  duración cero se vuelve a maquetar a sí mismo y falla); sin él aparece y
  desaparece al instante, como pide el diseño.
- `Pressable` y `CapsuleButton` admiten `autofocus` (falso por defecto):
  el control abre con el foco en la acción principal (`design.md` §5).
- `CountdownTimePill.timeWords` devuelve el tiempo en palabras y su primer
  número (`{lead}`); `semanticsLabel` lo usa.
- `fake_async` (ya fijado por `flutter_test`) pasa a `dev_dependencies`
  para los tests del ViewModel.
- La transición del popover dura lo de `showGeneralDialog` por defecto
  (200 ms = `MotionTokens.fade`), pero con `transitionBuilder` que devuelve
  el hijo tal cual: el único fundido es el del popover, en `pressCurve`
  (sin un segundo fundido lineal encima).

### Preparado para HU-02 y HU-03 (sin implementarlo ahora)
- HU-02: `Countdown.durationSeconds` pasa a venir de un ajuste guardado (su
  clave la decide HU-02) y el ViewModel reinicia al cambiar; los selectores
  van dentro de `CountdownControl`, entre el título y los botones; el
  popover ya tiene ancho fijo (320) y la hoja ya se ajusta al contenido.
- HU-03: `_endsAt` ya da el instante exacto del final; el estado de los 15 s
  se añade a `CountdownStatus` y a `Countdown.update`; el latido es una
  animación de la fila (`CountdownRibbon`) con el alto fijo; el anuncio usa
  `AnnounceOnChange` como las estrellas.

## HU-02 — Elegir la duración de la cuenta atrás (NOISY-64)

### Resumen
La duración pasa a ser un ajuste guardado (`AppSettings.countdownSeconds`,
segundos totales). La regla (`Countdown`) gana `applyDuration`: parada, en
pausa o agotada, deja la cuenta atrás parada con la duración nueva; en marcha
no hace nada. El ViewModel la aplica, la guarda y escucha «Restablecer
ajustes». En la vista, `CountdownControl` pasa a tener estado (el borrador de
minutos y segundos, que se pierde al cerrar sin aplicar) y muestra dos
`CountdownStepper` (un único widget para minutos y segundos) y un botón
**Aplicar**. Nada nuevo en Ajustes.

### Respuestas al Handoff de la HU
| Pregunta | Decisión |
|---|---|
| Cómo se aplica la duración | **Botón «Aplicar»** en el control. «Al cerrar el control» queda descartado por la propia HU: «cuando lo cierro sin aplicar, entonces la duración y el estado no cambian». Con un cambio pendiente el botón principal se desactiva, y Aplicar no cierra el control (P1, usuario, abajo). |
| Clave `nc.*` | `nc.countdownSeconds`, campo `AppSettings.countdownSeconds`. |
| Cómo se guarda | **Segundos totales** (`int`, 60–5999, por defecto 600). Un solo valor que siempre es coherente: con dos claves (minutos y segundos) una podría leerse bien y la otra no, y saldría una duración que nadie puso (p. ej. 0:45). La división en minutos y segundos es solo de la vista (`~/ 60`, `% 60`). |

### Decisiones del usuario (2026-12-13): P1 y P2
- **P1a — (a).** Con un cambio sin aplicar en los selectores, el botón
  principal (Empezar / Seguir) está **desactivado** hasta que se aplica o se
  deshace (los selectores vuelven a la duración actual). Empezar nunca
  arranca con un tiempo distinto del que se ve. — fuente: usuario
  (2026-12-13)
- **P1b — (a).** «Aplicar» **no cierra** el control: se queda abierto, el
  foco pasa a «Empezar» y el lector anuncia la duración nueva. — fuente:
  usuario (2026-12-13)
- **P2 — (c).** El lector dice de cada selector **solo el número con su
  unidad y plural**: «12 minutos» / «1 minuto», «30 segundos» / «1 segundo»
  (EN «12 minutes» / «1 minute», «30 seconds» / «1 second»). Sin nombre
  aparte: la unidad ya dice qué selector es. — fuente: usuario (2026-12-13)
- **Cifras de 24 px** en los selectores (no los 34 del lienzo) para que dos
  selectores con dianas de 48 quepan en el popover de 320. — fuente:
  usuario (2026-12-13)

Rechazadas por el usuario: P1a (b) Empezar aplica y arranca, (c) Empezar
ignora el borrador; P1b (b) Aplicar cierra; P2 (a) «Minutos, 12», (b)
«Minutos, 12 minutos».

Lo demás de «Aplicar» sale de los criterios y de las decisiones ya
confirmadas:
- **Se ve** solo con la cuenta atrás parada, en pausa o agotada (en marcha
  «solo se ofrecen Pausar y Reiniciar»).
- **Está activo** cuando los selectores difieren de la duración actual, **o**
  con la cuenta atrás agotada aunque no difieran («nueva o la misma»). Parada
  o en pausa sin cambios, desactivado: aplicar la misma duración en pausa
  sería un reinicio sin el diálogo que Reiniciar «siempre» pide.
- Agotada y sin cambios, Empezar sigue activo (no hay cambio pendiente) y
  Aplicar también: las dos salidas de la HU-01 y la HU-02.

### Decisión 7 — Ajuste: `AppSettings.countdownSeconds`
- Constantes en `AppSettings` (el único sitio de rangos):
  `minCountdownSeconds = 60`, `maxCountdownSeconds = 5999` (99:59),
  `countdownSecondsKey = 'nc.countdownSeconds'`. Campo `countdownSeconds`
  (`int`, por defecto 600) en el constructor, `fromMap`
  (`_int(map[key], min, max) ?? defaults.countdownSeconds`: fuera de rango,
  `double`, `String` o ausente → 600 sin tocar los demás), `copyWith`,
  `toMap`, `==`, `hashCode`. `SettingsRepository._keys` lo recoge solo (sale
  de `toMap`).
- «Restablecer ajustes»: `SettingsRepository.reset()` ya vuelve a
  `AppSettings()`, así que vuelve a 600 sin código nuevo (se prueba).
- Fila nueva en la tabla de ajustes de `specs/001-noisyclass-v1/plan.md`.
- `Countdown.defaultDurationSeconds` se borra: el defecto es el de
  `AppSettings` (lo anunciaba su comentario). Su test se cambia por el de
  `AppSettings`.

### Decisión 8 — La regla: `Countdown.applyDuration`
```dart
class Countdown {
  new({required int durationSeconds});   // clamped to the range

  int get durationSeconds;               // no longer final

  /// Stopped, paused or finished: stopped with [seconds] clamped to
  /// AppSettings.minCountdownSeconds–maxCountdownSeconds (same or new).
  /// Running: ignored. True when applied.
  bool applyDuration(int seconds);
}
```
- Dart puro en `lib/domain/countdown/countdown.dart`; importa
  `lib/domain/models/app_settings.dart` (dominio → dominio) para el rango.
- Los selectores no necesitan regla de dominio propia: minutos 1–99 y
  segundos 0–59 ya hacen imposible bajar de 1:00 o pasar de 99:59
  (`minCountdownSeconds ~/ 60 = 1`, `maxCountdownSeconds ~/ 60 = 99`). Los
  límites de cada selector se derivan de esas constantes en la vista, no se
  escriben otra vez.
- Una duración larga no cambia nada más: `segments`, `phaseOf` y
  `segmentFill` ya trabajan con fracciones (se prueba con 5999).

Rechazado: crear un `Countdown` nuevo al aplicar (el ViewModel tendría que
reemplazar su campo y la regla «no en marcha» quedaría fuera del dominio,
donde la HU pide probarla).

### Decisión 9 — `CountdownViewModel`
```dart
int get durationSeconds;                 // the applied (and saved) one
/// Not while running. Stopped with [seconds] at once, then saved.
Future<void> applyDuration(int seconds);
```
- Guarda el `SettingsRepository` (hoy solo su `saved`). El `Countdown` nace
  con `saved.value.countdownSeconds`.
- `applyDuration`: si está en marcha, nada. Si no:
  `_countdown.applyDuration(s)`, para el temporizador, `_publish()`,
  `notifyListeners()` y después
  `settings.update(settings.settings.copyWith(countdownSeconds: s))`. Primero
  la regla y luego el guardado: así, al aplicar la misma duración agotada
  (el ajuste no cambia y `saved` no avisa), la cuenta atrás vuelve a estar
  parada igualmente.
- `_onSettings` (escucha `saved`): además del interruptor, si
  `saved.countdownSeconds != _countdown.durationSeconds` →
  `_countdown.reset()` + `applyDuration(saved)`, `_publish()`, notifica.
  Solo pasa con «Restablecer ajustes» (que también la apaga), o con lo que se
  acaba de aplicar (ya igual: no hace nada).
- Sigue sin guardar el estado ni el tiempo en curso (privacidad).

### Decisión 10 — La vista
| Fichero | Clase | Qué cambia |
|---|---|---|
| `widgets/countdown_stepper.dart` (nuevo) | `CountdownStepper` | Un selector, el mismo para minutos y segundos: `label` («Minutos»), `value`, `min`, `max`, `onChanged` (`null` = desactivado), `decreaseLabel` / `increaseLabel`. Columna: rótulo arriba (`footnote`, `labelSecondary`) y fila `ControlButton(Icons.remove_rounded)` · valor de dos cifras (`AppTypography.counterExpanded`, tabular, escala ≤ 130 %, ancho fijo de «00») · `ControlButton(Icons.add_rounded)`. El botón del límite recibe `onPressed: null` (se desactiva, `AppColors.disabledOpacity`). Detalles de foco y semántica en `design.md` §9. |
| `widgets/countdown_control.dart` | `CountdownControl` → `StatefulWidget` | Estado: el borrador (`_minutes`, `_seconds`), sacado de `durationSeconds` al abrir y otra vez cuando la duración aplicada cambia. Entre el título y los botones: los dos `CountdownStepper` (desactivados en marcha) y, si no está en marcha, «Aplicar». El borrador vive solo en el widget: cerrar sin aplicar lo pierde, que es lo que pide la HU. Con borrador ≠ duración, el botón principal (Empezar / Seguir) va con `onPressed: null` (P1a). Al aplicar no hace `pop`: mueve el foco a Empezar (un `FocusNode` del botón principal, `requestFocus` tras el frame) y anuncia `countdownApplied` (P1b). |
| `widgets/countdown_ribbon.dart` | `CountdownRibbon` | `context.select` también de `durationSeconds` (hoy lo lee con `read` dentro del builder): la fase tiene que salir con la duración nueva aunque el entero de segundos no cambie. |
| `widgets/countdown_popover.dart`, `show_countdown_control.dart` | — | Sin cambios: el popover ya es de 320 y la hoja ya se ajusta y se desplaza. |

- «Aplicar»: `CapsuleButton` (el mismo primitivo que la acción principal),
  bajo los selectores y a todo el ancho del control (`design.md` §9).
- Nada en `lib/ui/settings/`: la duración se elige solo en el control
  (decisión confirmada de la HU).

Rechazados:
- Un `Slider` o un `CupertinoPicker` de rueda: la HU y el lienzo piden − y +
  (y la rueda no cumple dianas ni teclado igual en las 6 plataformas).
- Un ViewModel para el borrador: es estado efímero de un formulario que se
  tira al cerrar; vive en el `State` del control (`flutter-architecture`).
- Guardar el borrador en `SettingsRepository.preview`: cerrar sin aplicar
  tendría que deshacerlo, y otras vistas lo verían.

### Decisión 11 — Textos (ARB ES / EN)
| Clave | ES | EN |
|---|---|---|
| `countdownMinutesLabel` | Minutos | Minutes |
| `countdownSecondsLabel` | Segundos | Seconds |
| `countdownMinutesDecrease` | Menos minutos | Fewer minutes |
| `countdownMinutesIncrease` | Más minutos | More minutes |
| `countdownSecondsDecrease` | Menos segundos | Fewer seconds |
| `countdownSecondsIncrease` | Más segundos | More seconds |
| `countdownApply` | Aplicar | Apply |
| `countdownApplied` ({time}) | Duración: {time} | Duration: {time} |

`countdownApplied` es el anuncio al aplicar; `{time}` con
`CountdownTimePill.timeWords` («1 minuto 30 segundos»).
El valor de cada selector para el lector (P2, usuario) **reutiliza** los
plurales de HU-01 `countdownMinutes(n)` / `countdownSeconds(n)` («12
minutos», «1 minuto», «0 segundos»): no hacen falta claves nuevas para él.
`countdownMinutesLabel` / `countdownSecondsLabel` son solo los rótulos
visibles (fuera de la semántica).

### Estrategia de tests (test-first)
- **Unit** `test/domain/countdown/countdown_test.dart`: `applyDuration` desde
  parada (nueva), en pausa (nueva → parada, completa), agotada (la misma →
  parada), en marcha (ignorado, devuelve false, sigue corriendo con la de
  antes); recorte a 60 y a 5999 (también en el constructor); con 5999:
  `remainingFraction`, `segmentFill` y `phaseOf` en los mismos porcentajes
  (3000/2999 y 1200/1199 de 5999).
- **Unit** `test/domain/models/app_settings_test.dart`: `countdownSeconds`
  600 por defecto; `fromMap` con 90, 60, 5999, 59, 6000, `90.0`, `"90"`,
  `null`, ausente (inválidos → 600 y los demás campos intactos); `toMap` ida y
  vuelta; `copyWith`, `==`/`hashCode`. Repositorio: «Restablecer ajustes» la
  deja en 600; `load` lee la clave.
- **Unit** `test/ui/countdown/countdown_view_model_test.dart`: nace con la
  guardada; `applyDuration` en parada / pausa / agotada (estado, fracción 1,
  segundos = nueva, notifica, `saved.countdownSeconds` guardado); agotada +
  misma → parada; en marcha → nada; «Restablecer ajustes» → 600 y apagada;
  aplicar 90 y empezar con reloj falso → agotada a los 90 s.
- **Widget** `test/ui/countdown/countdown_stepper_test.dart`: −/+ de uno en
  uno; botón del límite desactivado (1 y 99, 0 y 59); desactivado entero con
  `onChanged: null` (y el lector lo dice); valor semántico «12 minutos» /
  «1 minuto», «30 segundos» / «1 segundo» en ES y EN (P2), sin rótulo;
  flechas ↑/↓ con el foco en el
  valor; Tab llega al valor y salta −/+; etiquetas de −/+ en ES/EN; valor y
  anuncio al cambiar; dianas ≥ 48; texto al 200 % sin cortes.
- **Widget** `test/ui/countdown/countdown_control_test.dart` (ampliar):
  selectores con la duración actual («10» «00»); en marcha desactivados y sin
  Aplicar; Aplicar visible/activo según las reglas de arriba; con un cambio
  pendiente Empezar / Seguir desactivados y activos otra vez al deshacerlo
  (P1a); tras Aplicar el control sigue abierto, el foco en Empezar y se
  anuncia «Duración: 1 minuto 30 segundos» (P1b); aplicar
  1:30 → parada en 01:30 y guardada; agotada + Aplicar sin cambios → parada;
  cerrar (Esc, fuera, atrás) sin aplicar → nada cambia y al reabrir los
  selectores vuelven a la duración aplicada;
  compacto 360 × 640 sin desplazarse al 100 % y desplazable al 200 %;
  expandido: el popover bajo la franja (no tapa la barra) y los selectores en
  una fila a 100 % y 130 %, apilados sin cortar al 200 %;
  `expectAccessibilityGuidelines` en claro y oscuro.
- **Widget** `countdown_ribbon_test.dart`: tras aplicar, fase y tramos con la
  duración nueva (99:59: 10 tramos, verde > 50 %).
- **Integration** `integration_test/countdown_test.dart` (ampliar): activa,
  toca el tiempo, pone 1:30 con −/+, Aplicar, Empezar, reloj falso 90 s →
  «00:00» agotada; reinicia la app (como
  `integration_test/settings_persistence_test.dart`) y la ve parada en
  «01:30». Capturas del control (compacto y expandido, claro y oscuro).

### Notas de la implementación (HU-02)
- **Desviación (tests, no diseño):** la «Estrategia de tests» pedía los
  selectores «apilados sin cortar al 200 %» en el popover, pero según
  `design.md` §9 las cifras crecen como mucho al 130 % y la regla de apilar
  mide solo cifras, «:» y dianas; al 200 % miden lo mismo que al 130 % y
  caben en una fila (≈ 279 ≤ 288 con Roboto). Se sigue §9: los tests
  comprueban la fila al 100, 130 y 200 % midiendo con Roboto (como
  `meter_strip_test`), y el apilado con la fuente de los tests, que dibuja
  las cifras a un em y no caben («otra fuente con cifras más anchas»). Los
  rótulos crecen al 200 % y pasan a dos líneas dentro del ancho del
  selector.
- La fila de los dos selectores es su propio widget,
  `widgets/countdown_steppers.dart` (`CountdownSteppers`: fila centrada o
  apilada), por la regla de una clase por fichero.
- `CountdownStepper` recibe además `valueLabel` (`int → String`, los
  plurales `countdownMinutes` / `countdownSeconds`), para el valor que dice
  el lector y sus `increasedValue` / `decreasedValue`; y
  `CountdownStepper.rowWidth(context)` para la medida, como
  `LabeledControlButton.widthFor`.
- `Pressable` y `CapsuleButton` admiten `focusNode`: Aplicar lleva el foco
  a Empezar con él tras el frame.
- El anuncio de Aplicar: `AnnounceOnChange` con un contador de aplicaciones
  como disparador (también al aplicar la misma duración agotada) y, para
  Android y la web, un punto de 1 × 1 con región viva como el de las
  estrellas.
- **Revisión del PR #50 — el anuncio de los selectores (desviación de
  `design.md` §11, corregida allí).** El valor no es región viva: sin
  `label` (P2: dice solo «12 minutos») Android y la web no hablan una región
  viva, así que el valor nuevo va a un punto de 1 × 1 con región viva
  propio (`LiveRegionOverlay`, en `ui/core/widgets/`, el mismo que usan las
  estrellas y Aplicar), vacío hasta el primer cambio.
- **Qué anuncia y qué no (sin dispositivo, a comprobar en T02.11).** Solo
  − / + y las flechas anuncian el valor nuevo (`AnnounceOnChange` en iOS,
  macOS, Windows y Linux; la región viva en Android y la web). Las acciones
  de ajuste del lector (deslizar arriba / abajo en VoiceOver, ajuste de
  TalkBack) no anuncian y vacían la región viva: el lector ya dice el valor
  nuevo de un nodo ajustable, y anunciarlo además lo diría dos veces. Si en
  algún lector el ajuste queda mudo, se vuelve a anunciar en ese camino
  (`_step(…, announce: true)` en `CountdownStepper`).
- ↑ / ↓ aceptan también la repetición de tecla del sistema (mantener la
  flecha); − y + no repiten, como pide §12.
- `CountdownRibbon` selecciona `durationSeconds`, como decía la Decisión 10;
  en la práctica aplicar siempre cambia el estado o los segundos enteros,
  así que el test de la cinta con 99:59 pasa con o sin ese `select`.
- `Countdown.remainingFraction` ya no protege la división por 0: la
  duración nunca baja de 60.

### Preparado para HU-03 (NOISY-65), sin implementarlo ahora
- HU-03 añade el estado del latido de 15 s a `CountdownStatus`. Para HU-02
  ese estado cuenta como **agotada**: selectores activos y Aplicar activo
  aunque no haya cambios («Tras agotarse, se vuelve a poner un tiempo con
  Reiniciar o aplicando una duración»). `Countdown.applyDuration` debe
  aceptarlo (hoy: «todo menos `running`»; si HU-03 lo modela como otro valor
  del enum, entra solo).
- `applyDuration` deja el estado en `stopped`: el latido termina igual que con
  Reiniciar. HU-03 solo tiene que parar su animación cuando el estado deja de
  ser el suyo.
- Si HU-02 y HU-03 se cruzan en `countdown.dart`,
  `countdown_view_model.dart` o `countdown_control.dart`, el segundo PR en
  entrar rebasa sobre el primero: los cambios son independientes (HU-02 toca
  la duración; HU-03 el final).

## HU-03 — El final se ve: latido rojo de 15 s y cinta agotada (NOISY-65)

### Resumen
La regla gana un estado entre «en marcha» y «agotada»: `ending` (el
latido), que dura `Countdown.endingSeconds` (15) contados desde el instante
exacto del final (`_endsAt`), no desde que la app se entera. Así, al volver
de segundo plano, la regla ya sabe si toca latido o cinta agotada, sin
observar el ciclo de vida de la app. El ViewModel sigue con su temporizador
de 10 Hz durante el latido (lo para al quedar agotada) y cuenta los finales
para el anuncio. En la vista, un widget nuevo (`CountdownPulse`) da una
animación de opacidad que la cinta, el reloj y la cápsula del tiempo usan;
el texto «00:00» no late (contraste). Sin sonido, sin nada guardado.

### Respuestas al Handoff de la HU
| Pregunta | Decisión |
|---|---|
| El estado nuevo de la regla para los 15 s | `CountdownStatus.ending`, otro valor del enum (como preveía HU-02: `applyDuration` lo acepta sin cambios). `update(now)` lleva `running → ending` en 0 y `ending → finished` en `_endsAt + 15`; o `running → finished` directo si al llamarla ya pasaron los 15 s (segundo plano). Detalle: Decisión 12. |
| Cómo late (opacidad o escala, curva) dentro del alto fijo | Opacidad de tramos, reloj y borde/relleno de la cápsula entre 1 y 0,7, 1 latido/s, `easeInOut`; el texto fijo (P3 a y P4 a, usuario, 2026-12-13). Con opacidad el alto no cambia por construcción. |

### Decisiones del usuario (2026-12-13): P3–P6
Las cuatro preguntas abiertas del diseño se resolvieron con la opción
recomendada. — fuente: usuario (2026-12-13)
- **P3 (a) — Qué late.** Late la **opacidad** de los 10 tramos, del reloj
  (expandido) y del borde y el relleno de la cápsula, de 1 a **0,7**; el
  texto «00:00» queda rojo fijo (`over`), porque el rojo como texto sobre su
  cápsula da 4,55:1 en claro y cualquier atenuación bajaría de 4,5:1. En el
  punto más tenue los tramos dan ≥ 3,58:1 (claro 3,79 / 3,84, oscuro
  3,72 / 3,58 sobre vidrio / vidrio sólido); el texto, 4,55 / 5,78 como
  siempre. Descartadas: (b) que también lata el texto (exigía otro rojo) y
  (c) latir con escala (mueve un elemento).
- **P4 (a) — Ritmo.** **1 latido por segundo**: 500 ms bajando y 500 ms
  subiendo, `Curves.easeInOut`, 15 latidos que acaban en opacidad 1 (no hay
  salto al pasar a gris). Descartado: (b) 1 latido cada 2 s.
- **P5 (a) — Lo que dice el lector del tiempo durante el latido.** «Cuenta
  atrás terminada» / «Countdown finished», igual que agotada (el anuncio ya
  dijo «¡Tiempo!»). Descartado: (b) «¡Tiempo!» como etiqueta en el latido.
- **P6 (a) — Volver de segundo plano con los 15 s ya pasados.** Se anuncia
  «¡Tiempo!» **una vez** al volver, aunque la cinta vaya directa a agotada:
  quien usa lector no lo oyó. `timesUp` sube al salir de `running`, a
  `ending` o directa a `finished`. Descartado: (b) anunciar solo si el latido
  se llega a ver.

### Decisión 12 — La regla: `CountdownStatus.ending`
```dart
enum CountdownStatus {
  stopped, running, paused,
  /// Reached 00:00 less than Countdown.endingSeconds ago: the red pulse.
  ending,
  finished;

  /// Ending or finished: the time is up (Start runs from the full
  /// duration; the control offers Apply without changes).
  bool get isOver => this == ending || this == finished;
}

class Countdown {
  /// How long the red pulse lasts after 00:00 (HU-03).
  static const int endingSeconds = 15;
  /// running, out of time: ending if now < _endsAt + endingSeconds, else
  /// finished. ending and now ≥ _endsAt + endingSeconds: finished.
  /// True when the status changed.
  bool update(double now);
}
```
- `start`: `ending` como `finished` (desde la duración completa). `pause`:
  ignorado en `ending`. `reset` y `applyDuration` ya lo aceptan.
- `remainingSeconds`: 0 en `ending`. `phaseOf(…, ending)` → `last` (el rojo
  `over`); `finished` → `spent` como hoy.
- El reloj hacia atrás durante el latido no lo devuelve a `running`: `ending`
  solo sale hacia `finished`, `stopped` o `running` (Empezar).
- Sin `Timer` en la regla (Decisión 1). El final se mide desde `_endsAt`,
  no desde la llamada: con la app minimizada el primer `update` tras volver
  decide (criterio de segundo plano de la HU).

`ponytail:` un cambio de hora del sistema hacia atrás durante el latido lo
alarga lo mismo que el cambio (como Decisión 2). Techo aceptable; misma
salida que allí.

Rechazados: un `bool` «latiendo» fuera del enum (dos fuentes de verdad, y la
HU-02 ya contaba con un valor del enum); guardar el instante en que la app se
enteró del final (el latido se alargaría tras segundo plano, contra la HU).

### Decisión 13 — `CountdownViewModel`
- El temporizador de 10 Hz sigue durante `ending` y se cancela en
  `finished` (un solo camino: tras segundo plano, el primer tick decide). En
  el latido publica 0 y 0, que no cambian: no notifica hasta `finished`.
- `start()`: ahora puede venir de `ending`, con el temporizador vivo:
  **cancela el anterior antes de crear otro**.
- `int get timesUp`: cuántas veces la cuenta atrás ha llegado a su final
  (sube cuando `update` la saca de `running`, a `ending` o directa a
  `finished`). Es el disparador del anuncio, como `starSerial`. No sube con
  reiniciar, aplicar ni encender/apagar. Sube también en el salto directo a
  `finished` tras segundo plano (P6 a, usuario, 2026-12-13).
- Notifica en cada cambio de estado (`ending`, `finished`), como hoy.
- Apagar en el latido: `_onSettings` ya reinicia y para el temporizador; la
  cinta desaparece (criterio de la HU).
- Reiniciar / aplicar en el latido: ya dejan `stopped` y paran el
  temporizador; la vista deja de latir al dejar de ser `ending`.

### Decisión 14 — La vista
| Fichero | Clase | Qué cambia |
|---|---|---|
| `widgets/countdown_pulse.dart` (nuevo) | `CountdownPulse({required bool active, required Widget Function(BuildContext, Animation<double> opacity) builder})` | `StatefulWidget` con `SingleTickerProviderStateMixin`. Con `active` y sin movimiento reducido: `AnimationController(duration: MotionTokens.countdownPulse)..repeat(reverse: true)` a través de `Tween(1, MotionTokens.countdownPulseMinOpacity)` y `CurvedAnimation(MotionTokens.countdownPulseCurve)`, empezando en 1. Si no: `AlwaysStoppedAnimation(1)` y el controlador parado. Reacciona a `active` y al movimiento reducido en `didUpdateWidget` / `didChangeDependencies` (pasar a reducido a mitad: queda rojo fijo). Una sola animación para la fila: tramos, reloj y cápsula laten juntos. |
| `widgets/countdown_ribbon.dart` | `CountdownRibbon` | La fila va dentro de `CountdownPulse(active: status == ending)`. En `ending`: color de fase = `over` (sale de `phaseOf`) y el painter con `fillAll: true`; reloj en `FadeTransition(opacity: pulse)`. Anuncio (solo encendida, dentro de `_row`): `AnnounceOnChange(message: l10n.countdownTimesUp, trigger: model.timesUp, announceOnAppear: false)` + `TimesUpLiveRegion(message: l10n.countdownTimesUp, timesUp: model.timesUp, over: status.isOver)` (Android y web: un `LiveRegionOverlay` con «¡Tiempo!» solo si `timesUp` cambió después de montar; ver la nota de riesgo). |
| `widgets/times_up_live_region.dart` (nuevo, revisión del PR #51) | `TimesUpLiveRegion` | `StatefulWidget`: guarda `timesUp` en `initState`; etiqueta `over && timesUp != alMontar ? message : ''`. Una cinta montada otra vez ya terminada lleva la región vacía. |
| `widgets/countdown_ribbon_painter.dart` | `CountdownRibbonPainter` | Parámetros nuevos `fillAll` (bool, por defecto `false`: los 10 tramos enteros en `color`, sin la capa `spent`) y `pulse` (`Animation<double>?`): la capa en `color` se pinta con su alfa × `pulse.value`; `repaint: Listenable.merge([remainingFraction, pulse])`. Ambos en `shouldRepaint`. |
| `widgets/countdown_time_pill.dart` | `CountdownTimePill` | Parámetro `pulse` (`Animation<double>?`): borde y relleno con su alfa × `pulse.value` (`AnimatedBuilder` solo sobre la decoración); el texto, rojo fijo. `semanticsLabel`: `ending` → `countdownFinished`, como agotada (P5 a). El texto va en `labelSecondary` solo en `finished` (como hoy); en `ending`, en el color de fase (rojo). |
| `widgets/countdown_control.dart` | `CountdownControl` | El `switch` del botón principal: `ending` con `stopped`/`finished` (Empezar: corre desde la duración completa y acaba el latido, regla de HU-01). Aplicar activo sin cambios con `status.isOver` (seam de HU-02). |

- Tokens (`MotionTokens`, P3 a y P4 a): `countdownPulse` (500 ms,
  medio latido), `countdownPulseCurve` (`Curves.easeInOut`),
  `countdownPulseMinOpacity` (0,7). `Countdown.endingSeconds` (15) en la
  regla, como pide la HU.
- Al pasar de `ending` a `finished`: cambio de color al instante, como todo
  cambio de fase (`design.md` §6); el latido (P4 a) acaba en opacidad 1,
  sin salto.
- El alto no cambia: la opacidad no maqueta. Se prueba igualmente.

Rechazados:
- `FadeTransition` sobre toda la fila: atenuaría el texto (bajo 4,5:1 en
  claro).
- Un `Ticker` o temporizador propio en el ViewModel para el latido: la
  animación es de la vista; la duración de los 15 s, de la regla.
- `AppLifecycleListener`: la regla ya resuelve el segundo plano con el
  reloj de pared y `_endsAt`.
- Un `AnimationController` en cada pieza (tramos, reloj, cápsula): tres
  latidos que pueden desfasarse.

### Decisión 15 — Textos (ARB ES / EN)
| Clave | ES | EN |
|---|---|---|
| `countdownTimesUp` | ¡Tiempo! | Time's up! |

`countdownFinished` («Cuenta atrás terminada») ya existe (HU-01) y es
también la etiqueta del tiempo en `ending` (P5 a).

### Estrategia de tests (test-first)
- **Unit** `test/domain/countdown/countdown_test.dart` (reloj a mano, 600 s
  desde 0): `update(600)` → `ending` y true; `update(614.9)` → `ending` y
  false; `update(615)` → `finished` y true; otra vez → false. Segundo plano:
  primer `update` en 610 → `ending`; primer `update` en 620 → `finished`
  directo y true. En `ending`: `remainingSeconds` 0, `phaseOf` → `last`,
  `pause` ignorado, `start` corre desde 600, `reset` y `applyDuration` →
  `stopped`; reloj hacia atrás (`update(605)` tras `ending`) sigue `ending`.
  `isOver` de cada estado.
- **Unit** `test/ui/countdown/countdown_view_model_test.dart` (`fake_async`,
  reloj falso): a los 600 s `ending` y notifica; el temporizador sigue; a los
  615 `finished`, notifica y no quedan temporizadores; `timesUp` 0 → 1 (y no
  sube con reiniciar ni aplicar); reiniciar / aplicar / apagar en el latido →
  `stopped`, sin temporizadores; `start` en el latido → `running` desde 600
  con **un solo** temporizador; reloj saltando de 599 a 620 en un tick →
  `finished` directo y `timesUp` 1 (P6 a).
- **Widget** `countdown_ribbon_test.dart`: en `ending`, painter con
  `fillAll` y color `over`, alto de la fila igual (48) en compacto y
  expandido; la opacidad leída del painter/cápsula baja a 0,7 a los 500 ms y
  vuelve a 1 a los 1000 ms (P3 a, P4 a); nunca más de 1 ciclo por segundo; el
  texto con el color `over` a toda opacidad; movimiento reducido (sistema y
  app) → opacidad 1 fija, sin animaciones en curso, también al activarlo a
  mitad; a los 15 s gris (`countdownSpent`, texto `labelSecondary`);
  contraste en el punto más tenue con `test/helpers/contrast.dart` (tramos
  ≥ 3 sobre vidrio y vidrio sólido, claro y oscuro; texto ≥ 4,5); anuncio:
  en iOS y macOS `SemanticsService` recibe «¡Tiempo!» una vez (ES/EN), y no
  al montar la cinta ya agotada ni al reiniciar; región viva vacía hasta el
  final y con «¡Tiempo!» en `ending`/`finished`; etiqueta del tiempo en
  `ending` (P5 a: «Cuenta atrás terminada») y en `finished` («Cuenta atrás terminada»);
  `expectAccessibilityGuidelines` claro/oscuro en `ending`.
- **Widget** `countdown_control_test.dart`: en `ending`, selectores
  activos, Aplicar activo sin cambios (→ `stopped`, deja de latir), botón
  «Empezar» (→ `running` desde la duración completa), Reiniciar con diálogo
  → `stopped`.
- **Integration** `integration_test/countdown_test.dart` (ampliar): 1:00,
  Empezar, reloj falso a 60 s → los 10 tramos rojos y «00:00» rojo latiendo;
  +15 s → agotada (gris); Reiniciar → «01:00» parada. Otro caso: Aplicar
  durante el latido lo para al momento. Vídeo/GIF del latido y capturas de
  agotada (compacto y expandido, claro y oscuro) para el PR.

### Notas de la implementación (HU-03)
- `CountdownRibbonPainter.pulse` y `CountdownTimePill.pulse` son
  **obligatorios** (`Animation<double>`, no `Animation<double>?` como decía
  la Decisión 14): solo los crea la cinta, que siempre les pasa el de
  `CountdownPulse` (1 fuera del latido). Sin rama muerta para `null`.
- `Countdown.update` decide el destino con el instante del final
  (`_endsAt + endingSeconds`) en los dos casos (`running` sin tiempo y
  `ending`), así que el salto de segundo plano a más de 15 s va directo a
  `finished`, y un reloj hacia atrás en el latido no cambia nada.
- `CountdownPulse` empieza en opacidad 1 y arranca en el primer frame tras
  entrar en `ending` (hasta 100 ms después del 00:00, el tick); al volver
  de segundo plano dentro de los 15 s el latido no va en fase con el 00:00
  (no se ve: 1 latido/s). Al pasar a `finished` el controlador se para y
  queda en 1 (sin salto, P4 a).
- Al montarse otra vez la cinta (punto de corte, apagar y encender) el
  latido vuelve a empezar en 1: es estado de la vista, no de la regla.
- No hay vídeo/GIF automático del latido: las capturas incluyen el
  principio del latido y un frame a medio latido (opacidad mínima); el
  vídeo para el PR, a mano.
- Pruebas: `CountdownPulse` queda cubierto por las de la cinta (latido,
  reducido de la app y del sistema, también a mitad, parada al reiniciar y
  al quedar agotada); sin fichero de test propio.

### Notas para la implementación
- HU-02 ya está en `main`: sin rebase cruzado.
- Riesgo (resuelto en la revisión del PR #51): al cruzar el punto de corte
  (840), o al apagar y encender la cuenta atrás, la cinta se monta otra
  vez. `AnnounceOnChange(announceOnAppear: false)` no repite, pero la web
  (`LiveRegion.update` anuncia si la etiqueta difiere de la última dicha,
  y un nodo nuevo no ha dicho ninguna) y previsiblemente TalkBack leían la
  región viva nueva con «¡Tiempo!». Ahora `TimesUpLiveRegion` la deja vacía
  hasta que `timesUp` cambia después de montar: una cinta montada ya
  terminada no dice nada en ninguna plataforma; un 00:00 real, también al
  volver del segundo plano (P6 a), se dice una vez. Tests de widget en
  todas las plataformas (remontar en `ending` y `finished`) y en Android
  (un final nuevo tras remontar, la vuelta del segundo plano).
- Pendiente conocido (fuera de esta HU): `StarCounter` tiene el mismo
  patrón (`LiveRegionOverlay` con la etiqueta puesta al montar), así que
  la web y quizá TalkBack pueden repetir la estrella al cruzar 840. Se
  arregla igual, en su propia HU o tarea.
