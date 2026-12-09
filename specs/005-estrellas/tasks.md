# Contador de estrellas — Tareas

## HU-01 — Ganar estrellas por tiempo en calma
- [x] **T01.1 Tests** `star_progress_test.dart` (ganar, tope de paso, pausa, romper la calma, reinicio).
- [x] **T01.2 Impl.** `StarProgress`, `stopwatchClock`.
- [x] **T01.3 Tests** `alert_view_model_test.dart`: `noiseSerial` con el aviso encendido y apagado.
- [x] **T01.4 Impl.** `AlertViewModel.noiseSerial`.
- [x] **T01.5 Tests** `stars_view_model_test.dart`.
- [x] **T01.6 Impl.** `StarsViewModel`; `AppDependencies`; `pumpApp(stars:)`.
- [x] **T01.7 Impl.** `SessionCounter` extraído de `AlertCounter` (sus tests en verde sin cambios).
- [x] **T01.8 Tests** `star_counter_test.dart` (semantics, anuncio, reinicio, desactivado, pop y movimiento reducido, compacto/expandido, 200 %, guías a11y) y la pantalla principal.
- [x] **T01.9 Impl.** tokens, `StarRingPainter`, `StarBadge`, `StarCounter`, ARB ES/EN; `MainCounters` (compacto) y `MainExpandedLayout`.
- [x] **T01.10** Integración `stars_test.dart`; capturas; README y este plan (la guía de docentes aún no existe: HU-12 del plan 001).

## HU-02 — Ajustes de estrellas
- [x] T02.1 `AppSettings`: `starsEnabled`, `starIntervalMinutes` (1–30, 5), claves `nc.*`, lectura tolerante (test primero).
- [x] T02.2 `SettingsRepository.saved` (cambia con `update`/`reset`, no con `preview`).
- [x] T02.3 `StarsViewModel` lee los ajustes guardados: intervalo, apagar/encender, cambio de intervalo reinicia el progreso.
- [x] T02.4 `SettingsViewModel.setStarsEnabled` / `setStarIntervalMinutes`.
- [x] T02.5 `StarSettingsSection` + textos ES/EN; en el panel tras «Aviso».
- [x] T02.6 Contador oculto con las estrellas apagadas (compacto y expandido).
- [x] T02.7 integration_test: cambiar el intervalo y apagar/encender.
- [x] T02.8 README, tabla de ajustes (`specs/001-noisyclass-v1/plan.md`) y capturas en el PR (la guía de docentes aún no existe: HU-12 del plan 001).
