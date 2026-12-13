# Cuenta atrás — Tareas

Diseño: `plan.md` (respuestas al Handoff y decisiones 1–6) y `design.md`.
Un PR por HU, con revisión de `reviewer-agent`. Cada «Tests» va antes de su
«Impl.» y se ve en rojo primero. Rama de HU-01:
`hu-012-01-activar-y-ver-correr-NOISY-63`; título del PR terminado en
`(plan 012 HU-01, NOISY-63)`.

## HU-01 — Activar la cuenta atrás y verla correr (NOISY-63)

> P1 resuelta (usuario, 2026-12-13): fila de 48, la franja crece 48 px.
> T01.8–T01.9 desbloqueadas.

- [x] **T01.1 Tests** (`flutter-agent`, unit)
  `test/domain/countdown/countdown_test.dart`: lo de «Estrategia de tests»
  de `plan.md` (estados, `remainingSeconds` con instantes a mano, caso
  3:30 → 390 / «06:30», pausa y seguir, reloj hacia atrás, `update` en 0,
  `wholeSeconds`, `clockText`, `phaseOf` en 301/300/121/120/1/0 de 600 y
  agotada, `segmentFill`). Rojo: no compila.
- [x] **T01.2 Impl.** (`flutter-agent`)
  `lib/domain/countdown/countdown_status.dart`,
  `countdown_phase.dart`, `countdown.dart` (Decisión 1), sin Flutter.
- [x] **T01.3 Tests** (`flutter-agent`, unit)
  `test/domain/models/app_settings_test.dart`: `countdownEnabled`
  (`false` por defecto, lectura tolerante, `toMap`/`fromMap`, `copyWith`,
  `==`/`hashCode`); en el test del repositorio, «Restablecer ajustes» la
  deja en `false`.
- [x] **T01.4 Impl.** (`flutter-agent`)
  `AppSettings.countdownEnabled` con `countdownEnabledKey =
  'nc.countdownEnabled'` (Decisión 4).
- [x] **T01.5 Tests** (`flutter-agent`, unit con `fake_async`)
  `test/ui/countdown/countdown_view_model_test.dart` (Decisión 3 y
  «Estrategia de tests»).
- [x] **T01.6 Impl.** (`flutter-agent`)
  `CountdownViewModel` (reloj de pared por defecto, `Timer.periodic` de
  100 ms solo en marcha); `App` / `AppDependencies` con `countdownClock`;
  `pumpApp(countdown:)`.
- [x] **T01.7 Tests + Impl.** (`flutter-agent`)
  `SettingsViewModel.setCountdownEnabled`; `CountdownSettingsSection`
  (`lib/ui/settings/widgets/countdown_settings_section.dart`) entre
  «Estrellas» y «Animación» en `SettingsPanel`; ARB ES/EN
  `settingsSectionCountdown`, `settingsCountdownEnabled`. Test:
  `test/ui/settings/countdown_settings_section_test.dart` (orden, guarda,
  semántica del interruptor).
- [x] **T01.8 Tests** (`flutter-agent`, widget)
  `test/ui/countdown/countdown_ribbon_test.dart` y
  `countdown_control_test.dart`, y los de los layouts (`main_screen` /
  `meter_strip`): todo lo de «Estrategia de tests» de `plan.md` (tramos y
  colores leyendo el painter, pausa, anchura fija del tiempo, semántica y
  plurales ES/EN sin región viva, teclado y foco, popover bajo la franja y
  alineado, hoja a 360 × 640, Reiniciar confirma/cancela, movimiento
  reducido, texto al 200 %, dianas ≥ 48, contrastes de `design.md` §2 con
  `test/helpers/contrast.dart`, `expectAccessibilityGuidelines` en claro y
  oscuro, crecimiento de la franja = alto de la fila y 0 apagada).
- [x] **T01.9 Impl.** (`flutter-agent`)
  - Tokens: `AppColors.countdownGreen` / `countdownAmber` /
    `countdownSpent` (+ `lerp`), `countdownPillFillOpacity` (0,08);
    `AppSpacing.countdownSegmentExpanded` (12), `countdownSegmentCompact`
    (8), `countdownSegmentGapExpanded` (6), `countdownSegmentGapCompact`
    (3), `countdownPillBorder` (2), `countdownPillMinHeight` (32),
    `countdownControlWidth` (320); `MotionTokens.popoverScale` (0,96).
  - `lib/ui/countdown/widgets/`: `countdown_ribbon.dart`,
    `countdown_ribbon_painter.dart`, `countdown_time_pill.dart`,
    `countdown_control.dart`, `countdown_popover.dart`,
    `show_countdown_control.dart` (Decisión 5).
  - `MeterStrip` y `MainCompactLayout`: `CountdownRibbon` tras `MeterTrack`.
  - ARB ES/EN del resto de la Decisión 6.
- [x] **T01.10 Integration** (`flutter-agent`)
  `integration_test/countdown_test.dart` (activar, empezar, reloj falso:
  verde → ámbar → rojo → agotada; Reiniciar con diálogo; apagar). Capturas
  para el PR: compacto y expandido, claro y oscuro, en verde, ámbar, rojo y
  agotada (`integration_test/screenshots_test.dart` si cabe ahí).
- [x] **T01.11 Docs** (`docs-agent`)
  README (funcionalidades: la cuenta atrás, cómo se activa y se usa). La
  guía de docentes aún no existe (HU-12 del plan 001): nada que tocar.
  Marcar estas tareas y, si cambió algo al implementar, `plan.md` /
  `design.md`.
- [ ] **T01.12 Calidad** (`qa-agent`)
  Test-first visible en el historial; `dart format`, `flutter analyze`,
  cobertura ≥ 80 %; comprobar a mano con TalkBack y VoiceOver que el tiempo
  no se lee solo cada segundo al tenerlo enfocado (si TalkBack lo lee,
  avisar: ver «Riesgos» abajo).

### Riesgos
- TalkBack puede volver a leer un nodo enfocado cuyo texto cambia. Si pasa
  con el tiempo, la salida es que la etiqueta cambie por minutos mientras
  corre (pregunta al usuario: cambia lo que dice el lector).

## HU-02 — Elegir la duración de la cuenta atrás (NOISY-64)

Diseño: `plan.md` (HU-02: respuestas al Handoff, P1, P2, decisiones 7–11) y
`design.md` §9–12. Rama `hu-012-02-elegir-la-duracion-NOISY-64`; título del
PR terminado en `(plan 012 HU-02, NOISY-64)`.

> P1 y P2 resueltas (usuario, 2026-12-13; `plan.md`): con un cambio sin
> aplicar Empezar / Seguir se desactivan; Aplicar no cierra (foco a Empezar y
> anuncio); el lector dice «12 minutos» / «1 minuto»; cifras de 24 px.
> Nada bloqueado.

- [x] **T02.1 Tests** (`flutter-agent`, unit)
  `test/domain/models/app_settings_test.dart`: `countdownSeconds` (600 por
  defecto; `fromMap` con 90, 60, 5999 válidos y 59, 6000, `90.0`, `"90"`,
  `null`, ausente → 600 sin tocar los demás; `toMap`/`fromMap`; `copyWith`;
  `==`/`hashCode`). En el del repositorio: «Restablecer ajustes» → 600.
  Rojo: no compila.
- [x] **T02.2 Impl.** (`flutter-agent`)
  `AppSettings.countdownSeconds`, `minCountdownSeconds` (60),
  `maxCountdownSeconds` (5999), `countdownSecondsKey =
  'nc.countdownSeconds'` (Decisión 7).
- [x] **T02.3 Tests** (`flutter-agent`, unit)
  `test/domain/countdown/countdown_test.dart`: `applyDuration` (parada,
  pausa, agotada con la misma, en marcha ignorado), recorte 60/5999 también
  en el constructor, porcentajes con 5999; quitar la expectativa de
  `defaultDurationSeconds`.
- [x] **T02.4 Impl.** (`flutter-agent`)
  `Countdown.applyDuration`, `durationSeconds` mutable y recortado; borrar
  `defaultDurationSeconds` (Decisión 8).
- [x] **T02.5 Tests** (`flutter-agent`, unit con `fake_async`)
  `test/ui/countdown/countdown_view_model_test.dart`: lo de Decisión 9 y
  «Estrategia de tests» (nace con la guardada, aplica y guarda, agotada +
  misma → parada, en marcha nada, «Restablecer ajustes» → 600 y apagada,
  1:30 se agota a los 90 s).
- [x] **T02.6 Impl.** (`flutter-agent`)
  `CountdownViewModel.applyDuration` y duración desde `saved` (Decisión 9);
  `CountdownRibbon` con `select` de `durationSeconds`.
- [x] **T02.7 Tests** (`flutter-agent`, widget)
  `test/ui/countdown/countdown_stepper_test.dart` (nuevo) y ampliar
  `countdown_control_test.dart` y `countdown_ribbon_test.dart`: todo lo de
  «Estrategia de tests» de HU-02 (límites desactivados, desactivado en
  marcha, flechas, Tab salta −/+, valor «12 minutos» / «1 minuto» y
  etiquetas y anuncios ES/EN, Aplicar según `design.md` §10, Empezar /
  Seguir desactivados con un cambio pendiente, Aplicar no cierra y deja el
  foco en Empezar con el anuncio, cerrar sin aplicar, 360 × 640 al 100 % y 200 %, fila /
  apilado en el popover al 100 / 130 / 200 %, dianas ≥ 48,
  `expectAccessibilityGuidelines` claro/oscuro).
- [x] **T02.8 Impl.** (`flutter-agent`)
  `lib/ui/countdown/widgets/countdown_stepper.dart` (nuevo);
  `CountdownControl` con estado, selectores y Aplicar (Decisión 10,
  `design.md` §9–12); ARB ES/EN de la Decisión 11.
- [x] **T02.9 Integration** (`flutter-agent`)
  Ampliar `integration_test/countdown_test.dart`: 1:30 con −/+, Aplicar,
  Empezar, reloj falso → agotada; reiniciar la app → parada en «01:30».
  Capturas del control: compacto y expandido, claro y oscuro.
- [x] **T02.10 Docs** (`docs-agent`)
  README (cómo poner la duración: tocar el tiempo, − y +, Aplicar; se
  recuerda). Guía de docentes: aún no existe (HU-12 del plan 001), nada que
  tocar. Marcar estas tareas y ajustar `plan.md` / `design.md` si algo
  cambió al implementar.
  Hecho por `flutter-agent` (solo el README; la guía no existe).
- [ ] **T02.11 Calidad** (`qa-agent`)
  Test-first visible en el historial; `dart format`, `flutter analyze`,
  cobertura ≥ 80 %; probar a mano el ajuste con VoiceOver (deslizar arriba /
  abajo) y TalkBack, y que − / + anuncian el valor nuevo. Tras la revisión
  del PR #50: con VoiceOver (iOS y macOS) y TalkBack el valor ajustado se
  oye **una** vez (ni repetido ni mudo); − / + lo dicen una vez en iOS,
  macOS, Android y la web (lector de pantalla del navegador); Aplicar dice
  «Duración: …» una vez.

### Recortado (ponytail)
- Repetir al mantener pulsado − o + (de 1 a 99 son 98 toques; con el teclado,
  flechas): si los docentes se quejan. Un `Timer` en `CountdownStepper`.
- Saltos de 5 en 5 o Re Pág / Av Pág: si se pide.
- Escribir los números (fuera de alcance de la HU).

## HU-03 — El final se ve: latido rojo de 15 s y cinta agotada (NOISY-65)

Diseño: `plan.md` (HU-03: Handoff, P3–P6, decisiones 12–15) y `design.md`
§13–16. Rama `hu-012-03-final-visible-NOISY-65`; título del PR terminado en
`(plan 012 HU-03, NOISY-65)`.

> P3–P6 resueltas (usuario, 2026-12-13; `plan.md`), todas con la opción
> recomendada: late la opacidad (1 → 0,7) de tramos, reloj y cápsula, no el
> texto; 1 latido/s (500 ms + 500 ms, `easeInOut`); el lector dice «Cuenta
> atrás terminada» en el latido; «¡Tiempo!» también al volver de segundo
> plano tras los 15 s. Nada bloqueado.

- [x] **T03.1 Tests** (`flutter-agent`, unit)
  `test/domain/countdown/countdown_test.dart`: lo de «Estrategia de tests»
  de HU-03 (`ending` en 600, `finished` en 615, salto de segundo plano a 610
  y a 620, `start`/`pause`/`reset`/`applyDuration` en `ending`, reloj hacia
  atrás, `phaseOf` → `last`, `isOver`). Rojo: no compila.
- [x] **T03.2 Impl.** (`flutter-agent`)
  `CountdownStatus.ending` + `isOver`; `Countdown.endingSeconds` (15),
  `update`, `start`, `remainingSeconds`, `phaseOf` (Decisión 12). Arreglar
  los `switch` exhaustivos que dejen de compilar del modo que dice la
  Decisión 14 (pill: P5 a; control: `ending` con Empezar).
- [x] **T03.3 Tests** (`flutter-agent`, unit con `fake_async`)
  `test/ui/countdown/countdown_view_model_test.dart`: Decisión 13 (latido y
  agotada, `timesUp`, reiniciar/aplicar/apagar/empezar en el latido con un
  solo temporizador, salto de reloj → `finished` directo con `timesUp` 1,
  P6 a).
- [x] **T03.4 Impl.** (`flutter-agent`)
  `CountdownViewModel`: tick hasta `finished`, `_stopTimer()` al empezar,
  `timesUp` (Decisión 13).
- [x] **T03.5 Tests** (`flutter-agent`, widget)
  `countdown_ribbon_test.dart` y `countdown_control_test.dart` (y una prueba
  de `CountdownPulse` si no queda cubierto por la cinta): todo lo de
  «Estrategia de tests» de HU-03 (rojo y `fillAll`, opacidad 0,7 a 500 ms y 1
  a 1000 ms, texto fijo, reducido del sistema y de la app, también a mitad,
  gris a los 15 s, alto 48 en los dos layouts, contraste en el punto más
  tenue, anuncio una vez ES/EN y región viva, etiquetas, control en el
  latido, `expectAccessibilityGuidelines` claro/oscuro).
- [x] **T03.6 Impl.** (`flutter-agent`)
  Tokens `MotionTokens.countdownPulse` (500 ms), `countdownPulseCurve`
  (`easeInOut`), `countdownPulseMinOpacity` (0,7);
  `lib/ui/countdown/widgets/countdown_pulse.dart` (nuevo);
  `CountdownRibbon`, `CountdownRibbonPainter` (`fillAll`, `pulse`),
  `CountdownTimePill` (`pulse`, etiqueta en `ending`), `CountdownControl`
  (Decisión 14); ARB ES/EN `countdownTimesUp` (Decisión 15).
- [x] **T03.7 Integration** (`flutter-agent`)
  Ampliar `integration_test/countdown_test.dart`: 1:00 → 00:00 latido rojo →
  +15 s agotada → Reiniciar; Aplicar durante el latido. Vídeo/GIF del latido
  y capturas de agotada (compacto y expandido, claro y oscuro) para el PR.
  Capturas en `integration_test/screenshots_test.dart` (`ending`,
  `ending_mid`, `finished`); el vídeo/GIF, a mano (ver notas de HU-03 en
  `plan.md`).
- [x] **T03.8 Docs** (`docs-agent`)
  README (qué pasa al terminar: latido rojo 15 s, sin sonido, luego cinta
  gris hasta Reiniciar o Aplicar). Guía de docentes: aún no existe (HU-12
  del plan 001), nada que tocar. `specs/001-noisyclass-v1/design.md`: §2.5
  (tokens `countdownPulse*`) y la nota de destellos (el latido: 1 Hz,
  gradual, área pequeña). Marcar estas tareas y ajustar `plan.md` /
  `design.md` si algo cambió.
  Hecho por `flutter-agent` (README y `specs/001-noisyclass-v1/design.md`
  §2.5 y §7; la guía no existe).
- [ ] **T03.9 Calidad** (`qa-agent`)
  Test-first visible en el historial; `dart format`, `flutter analyze`,
  cobertura ≥ 80 %. A mano: «¡Tiempo!» se oye **una** vez con VoiceOver
  (iOS, macOS), TalkBack y el lector del navegador; al cruzar el punto de
  corte (840) en el latido o agotada no se vuelve a oír (riesgo de
  `plan.md`, resuelto en la revisión del PR #51 con `TimesUpLiveRegion`;
  cubierto por tests de widget, a confirmar a mano con TalkBack y el lector
  del navegador); la app
  minimizada durante el final (antes y después de 15 s) en Android, iOS y
  la web (pestaña oculta).
- [ ] **T03.10 Cierre del plan** (quien cierre la HU)
  Al fusionar: **Close HU** de NOISY-65 y, por ser la última HU, la épica
  NOISY-62 (En curso → En revisión → Listo).

### Recortado (ponytail)
- Sonido o vibración al terminar, reacción de la mascota o las bolas,
  mensaje grande «¡Tiempo!»: fuera de alcance de la HU y del plan.
- Duración del latido configurable: si los docentes la piden; hoy una
  constante de la regla.
- Observar el ciclo de vida de la app: la regla resuelve el segundo plano
  con el reloj de pared; si algún navegador congela los temporizadores tanto
  que el latido se ve tarde, `AppLifecycleListener` → `tick()` al volver.
