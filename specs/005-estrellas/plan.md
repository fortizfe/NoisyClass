# Plan 005 — Contador de estrellas: diseño técnico

HUs: `.hu/005-estrellas/` · Jira: épica NOISY-28.

## HU-01 — Ganar estrellas por tiempo en calma (NOISY-29)

### Dominio (Dart puro)
- `StarProgress` (`lib/domain/stars/star_progress.dart`): máquina de estados
  sin temporizadores, como `SustainedThresholdDetector`. Cada muestra trae
  su instante (`tick(now, intervalSeconds:)`); el tiempo entre dos muestras
  cuenta como calma, con un tope de `maxStepSeconds` (1 s): un hueco mayor
  (app en segundo plano, temporizadores retrasados, micro parado) nunca da
  estrellas «de golpe». `pause()` olvida la última muestra (micro parado o
  perdido: lo avanzado se conserva); `breakCalm()` pone el progreso a 0 sin
  tocar las estrellas; `reset()` pone ambos a 0.
  `defaultIntervalSeconds` = 300.
- `stopwatchClock()` (`lib/domain/time/stopwatch_clock.dart`): el reloj
  monotónico que ya tenía `AlertViewModel`, ahora compartido.

### El aviso «habría saltado» (`AlertViewModel`)
- Nuevo `noiseSerial`: crece con cada aviso y, con el aviso desactivado, con
  cada vez que el detector habría saltado (mismo umbral, segundos sostenidos
  y pausa). Con el aviso apagado no hay mensaje, ni sonido, ni reacción de
  las bolas, ni cambia `alertSerial` / `count`: solo `noiseSerial` y una
  notificación a los oyentes (los que miran `alertSerial` la ignoran).
- El detector ya no se reinicia por estar el aviso apagado, sino cuando
  cambia `alertEnabled` (en los dos sentidos): los segundos de antes no
  cuentan, como hasta ahora.

### ViewModel
- `StarsViewModel` (`lib/ui/stars/view_models/stars_view_model.dart`):
  escucha las muestras de `ListeningViewModel.level` (solo llegan
  escuchando), el estado de escucha (`pause()` al dejar de escuchar) y
  `AlertViewModel.noiseSerial` (`breakCalm()`). Expone `stars`, `progress`
  (`ValueListenable<double>` 0–1, cambia con cada muestra sin reconstruir el
  contador), `canReset` (estrellas o progreso > 0) y `reset()`. Notifica solo
  cuando cambian `stars` o `canReset`. Intervalo por constructor
  (`intervalSeconds`, por defecto 300); HU-02 lo leerá de los ajustes.
- Se crea en `AppDependencies` tras `AlertViewModel`; `pumpApp` admite
  `stars:`.

### UI
- `SessionCounter` (`lib/ui/core/widgets/session_counter.dart`): se extrae
  de `AlertCounter` todo lo común (lectura con etiqueta que se desvanece,
  número que nunca encoge, botón de reinicio que pierde su texto sin sitio,
  diálogo de confirmación, foco a la lectura tras reiniciar). Recibe el
  número, los textos, `canReset`, `onReset` y un `leading` opcional.
  `AlertCounter` queda como envoltorio sin cambios de comportamiento (sus
  tests siguen igual).
- `StarCounter` (`lib/ui/stars/widgets/star_counter.dart`): `SessionCounter`
  con `StarBadge` delante del número. Compacto: «★ N» (sin etiqueta).
  Expandido: «★ Estrellas N» y «Reiniciar».
- `StarBadge` (`lib/ui/stars/widgets/star_badge.dart`): la estrella
  (`Icons.star_rounded`, color `AppColors.star`) dentro de un anillo de
  progreso (`StarRingPainter`, repinta con `progress`, sin reconstruir);
  pista `meterTrackHighContrast`, arco `AppColors.star` (#9A5F00 / #FFD60A,
  ≥ 3:1 sobre el cristal en claro y oscuro). Al ganar una estrella, un «pop»
  (`MotionTokens.starPop`, escala 1 → `starPopScale` → 1, `starPopCurve`) y
  un halo que se apaga una vez. Con movimiento reducido, nada.
- Anuncio: `AnnounceOnChange` con «¡Nueva estrella! N estrellas»
  (plural) en iOS y escritorio, solo con estrellas nuevas
  (`announceOnAppear: false`). En Android y web, un nodo propio de 1×1 con
  `liveRegion`, cuyo texto es ese mensaje o vacío a 0 y tras reiniciar: no
  se dice nada al reiniciar. La lectura enfocable dice «Estrellas: N» y no
  es live region (review del PR #25).
- Movimiento reducido: el anillo avanza en 12 pasos por estrella
  (`StarRingPainter.reducedMotionSteps`, cada 25 s a 5 min), no con cada
  muestra.
- `canReset` se enciende con el primer momento de calma y solo se apaga al
  reiniciar: un aviso a 0 estrellas no hace parpadear Reiniciar ni le quita
  el foco (review del PR #25).
- Ubicación (decisión del usuario, 2026-12-09, tras ver que en la barra
  no cabía: a 390 px faltaban 14 px y a 320 px con texto al 200 %, ~70):
  - compacto: `MainCounters`, una cápsula de cristal justo encima de la
    barra con «Avisos N ⟲» y «★ N ⟲»; la barra queda con micro, pantalla
    completa y ajustes;
  - expandido: en la columna de controles de la franja, «★ Estrellas N»
    debajo de «Avisos en esta sesión» (en una fila no caben a 840–900 px
    con texto al 200 %). En ventanas bajas con texto grande la franja crece
    y se desplaza, como ya preveía `PlayAreaScrollView`.
- Textos ARB (ES/EN): `starCounterLabel`, `starCounterSemantics`,
  `starCounterEarned` (plural), `starCounterReset`, `starCounterResetLabel`,
  `starCounterResetTitle`, `starCounterResetCancel`,
  `starCounterResetConfirm`.
- `StarsViewModel.starSerial` crece con cada estrella y no baja al
  reiniciar: el pop y el anuncio solo salen con estrellas nuevas
  (`AnnounceOnChange.announceOnAppear: false`, nada a 0).

Tests: `star_progress_test.dart`, `alert_view_model_test.dart`
(`noiseSerial`), `stars_view_model_test.dart`, `session_counter` vía
`alert_counter_test.dart` (sin cambios) y `star_counter_test.dart`,
`main_screen` (dónde aparece), integración `stars_test.dart`.

## HU-02 — Ajustes de estrellas (NOISY-30)

### Modelo (`AppSettings`)
- `starsEnabled` (bool, por defecto `true`, clave `nc.starsEnabled`) y
  `starIntervalMinutes` (int 1–30, por defecto 5, clave
  `nc.starIntervalMinutes`). Rango en `minStarIntervalMinutes` /
  `maxStarIntervalMinutes`. Lectura tolerante como el resto: un valor
  inválido da el valor por defecto de ese campo. «Restablecer ajustes» los
  devuelve a encendido y 5 min (`reset` del repositorio).
- `StarProgress.defaultIntervalSeconds` desaparece: el valor por defecto
  vive en `AppSettings`.

### «Al soltar», no en cada paso (`SettingsRepository.saved`)
- El deslizador usa `preview` mientras se arrastra y `update` al soltar
  (como todos). El repositorio no avisa a sus oyentes al soltar si el valor
  ya se veía (contrato de `preview`), así que se añade
  `ValueListenable<AppSettings> saved`: los ajustes tal y como están
  guardados, que cambia con `update` y `reset`, nunca con `preview`.
- `StarsViewModel` escucha solo `saved`: el intervalo en vigor es el
  guardado. Arrastrar de 5 a 7 y volver a 5 no reinicia nada.

### ViewModel (`StarsViewModel`)
- Recibe `settings: SettingsRepository` en lugar de `intervalSeconds`.
  `intervalSeconds = starIntervalMinutes × secondsPerMinute`;
  `secondsPerMinute` (60) es una costura para tests (minutos cortos con el
  reloj falso), como `clock`.
- `enabled` (= `saved.starsEnabled`). Apagado: no corre el tiempo
  (`pause` en cada muestra) y el progreso vuelve a 0; las estrellas y
  `canReset` se quedan. Al encender, progreso 0 y sigue contando.
- Cambio del intervalo guardado: `breakCalm` (progreso a 0, estrellas
  iguales). Notifica cuando cambia `enabled`.

### UI
- `StarSettingsSection` (`lib/ui/settings/widgets/`), justo después de
  «Aviso» (las dos hablan de ruido y calma): `SettingsSwitchRow`
  «Estrellas» y, encendido, `SettingsSliderRow` «Una estrella cada»
  («5 min»; lector: «5 minutos» con plural), en el mismo `AnimatedSwitcher`
  con fundido que los tiempos del aviso (sin duración con movimiento
  reducido).
- `SettingsViewModel.setStarsEnabled` y `setStarIntervalMinutes(value,
  save:)`.
- Contador oculto: `MainCounters` (compacto) y la columna derecha del
  expandido muestran `StarCounter` solo con `StarsViewModel.enabled`
  (`context.select`). Con las estrellas apagadas el compacto vuelve a la
  cápsula con solo los avisos.
