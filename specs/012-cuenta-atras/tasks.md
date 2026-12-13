# Cuenta atrás — Tareas

Diseño: `plan.md` (respuestas al Handoff y decisiones 1–6) y `design.md`.
Un PR por HU, con revisión de `reviewer-agent`. Cada «Tests» va antes de su
«Impl.» y se ve en rojo primero. Rama de HU-01:
`hu-012-01-activar-y-ver-correr-NOISY-63`; título del PR terminado en
`(plan 012 HU-01, NOISY-63)`.

## HU-01 — Activar la cuenta atrás y verla correr (NOISY-63)

> Antes de T01.8: confirmar con el usuario la pregunta P1 de `plan.md`
> (alto de la fila: 48 por defecto). T01.1–T01.7 no dependen de ella.

- [ ] **T01.1 Tests** (`flutter-agent`, unit)
  `test/domain/countdown/countdown_test.dart`: lo de «Estrategia de tests»
  de `plan.md` (estados, `remainingSeconds` con instantes a mano, caso
  3:30 → 390 / «06:30», pausa y seguir, reloj hacia atrás, `update` en 0,
  `wholeSeconds`, `clockText`, `phaseOf` en 301/300/121/120/1/0 de 600 y
  agotada, `segmentFill`). Rojo: no compila.
- [ ] **T01.2 Impl.** (`flutter-agent`)
  `lib/domain/countdown/countdown_status.dart`,
  `countdown_phase.dart`, `countdown.dart` (Decisión 1), sin Flutter.
- [ ] **T01.3 Tests** (`flutter-agent`, unit)
  `test/domain/models/app_settings_test.dart`: `countdownEnabled`
  (`false` por defecto, lectura tolerante, `toMap`/`fromMap`, `copyWith`,
  `==`/`hashCode`); en el test del repositorio, «Restablecer ajustes» la
  deja en `false`.
- [ ] **T01.4 Impl.** (`flutter-agent`)
  `AppSettings.countdownEnabled` con `countdownEnabledKey =
  'nc.countdownEnabled'` (Decisión 4).
- [ ] **T01.5 Tests** (`flutter-agent`, unit con `fake_async`)
  `test/ui/countdown/countdown_view_model_test.dart` (Decisión 3 y
  «Estrategia de tests»).
- [ ] **T01.6 Impl.** (`flutter-agent`)
  `CountdownViewModel` (reloj de pared por defecto, `Timer.periodic` de
  100 ms solo en marcha); `App` / `AppDependencies` con `countdownClock`;
  `pumpApp(countdown:)`.
- [ ] **T01.7 Tests + Impl.** (`flutter-agent`)
  `SettingsViewModel.setCountdownEnabled`; `CountdownSettingsSection`
  (`lib/ui/settings/widgets/countdown_settings_section.dart`) entre
  «Estrellas» y «Animación» en `SettingsPanel`; ARB ES/EN
  `settingsSectionCountdown`, `settingsCountdownEnabled`. Test:
  `test/ui/settings/countdown_settings_section_test.dart` (orden, guarda,
  semántica del interruptor).
- [ ] **T01.8 Tests** (`flutter-agent`, widget)
  `test/ui/countdown/countdown_ribbon_test.dart` y
  `countdown_control_test.dart`, y los de los layouts (`main_screen` /
  `meter_strip`): todo lo de «Estrategia de tests» de `plan.md` (tramos y
  colores leyendo el painter, pausa, anchura fija del tiempo, semántica y
  plurales ES/EN sin región viva, teclado y foco, popover bajo la franja y
  alineado, hoja a 360 × 640, Reiniciar confirma/cancela, movimiento
  reducido, texto al 200 %, dianas ≥ 48, contrastes de `design.md` §2 con
  `test/helpers/contrast.dart`, `expectAccessibilityGuidelines` en claro y
  oscuro, crecimiento de la franja = alto de la fila y 0 apagada).
- [ ] **T01.9 Impl.** (`flutter-agent`)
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
- [ ] **T01.10 Integration** (`flutter-agent`)
  `integration_test/countdown_test.dart` (activar, empezar, reloj falso:
  verde → ámbar → rojo → agotada; Reiniciar con diálogo; apagar). Capturas
  para el PR: compacto y expandido, claro y oscuro, en verde, ámbar, rojo y
  agotada (`integration_test/screenshots_test.dart` si cabe ahí).
- [ ] **T01.11 Docs** (`docs-agent`)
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
