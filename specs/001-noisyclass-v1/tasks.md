# 001 — NoisyClass v1 · Tareas

Agrupadas por HU, en orden Test-First (test en rojo → implementación → refactor). Un PR por HU
(README del plan). Cada tarea indica agente y ficheros. Rutas relativas a la raíz del repo.
Decisiones del usuario (2026-11-29): D1–D10 en [plan.md](plan.md#decisiones-del-usuario-2026-11-29).
[design.md](design.md) está validado (acento azul del sistema). No queda nada que bloquee el inicio.

Agentes: **FP** = `flutter-platform-agent` (proyecto, carpetas nativas, CI, builds, Vercel) ·
**FA** = `flutter-agent` (`lib/`, `test/`, `integration_test/`, assets) · **QA** = `qa-agent`
(auditoría Test-First y cobertura al cerrar cada HU, opcional) · **DA** = `docs-agent` (HU-12).
Cada PR: `reviewer-agent` antes de fusionar.

## Oleadas

| Oleada | HUs en paralelo | Requisito |
|---|---|---|
| 0 | HU-01 | — (decisiones y diseño ya validados) |
| 1 | HU-02 ∥ HU-11 | HU-01 fusionada; HU-11 además necesita los secretos de Vercel creados por el usuario (D4) |
| 2 | HU-03 ∥ HU-06 ∥ HU-07 ∥ HU-10 | HU-02 fusionada |
| 3 | HU-04 ∥ HU-05 ∥ HU-08 | HU-03 fusionada; HU-04 además HU-06 |
| 4 | HU-09 ∥ HU-13 | HU-07 y HU-08 fusionadas (HU-13 además HU-03) |
| 5 | HU-12 | HU-01…HU-11 y HU-13 fusionadas |

Cambios frente al README, **aprobados por el usuario (D10)**: HU-08 pasa de la oleada 2 a la 3 (usa la API de
aspecto "enfadado" de HU-03) y HU-04 espera también a HU-06 (su selector vive en el panel).

### Ficheros compartidos (solape conocido)
Siempre solapan, con añadidos en bloques propios (conflictos triviales, se resuelven al rebasar):
`lib/l10n/app_es.arb`, `lib/l10n/app_en.arb` (claves con prefijo de HU), `lib/app/dependencies.dart`
(una línea por provider), `ASSETS_LICENSES.md`.

| Fichero | HUs que lo tocan | Oleada con choque | Orden de merge recomendado |
|---|---|---|---|
| `lib/ui/main/widgets/main_controls.dart` | 01, 05, 06, 10 | 2 (06, 10) · 3 (05) | HU-06 → HU-10; HU-05 rebasa |
| `lib/ui/main/widgets/main_screen.dart` | 01, 02, 03, 10 | 2 (03 overlay, 10 atajos) | HU-03 → HU-10 |
| `lib/ui/playground/view_models/playground_view_model.dart` | 02, 03, 07, 08 | 2 (03 `react()`, 07 inclinación/agarre) | HU-03 → HU-07 |
| `lib/ui/playground/widgets/playground_view.dart` | 02, 03, 07, 09 | 2 (03 temblor, 07 capa de punteros) | HU-03 → HU-07 |
| `lib/ui/playground/widgets/playground_painter.dart` | 02, 03, 09 | — (oleadas distintas) | — |
| `lib/domain/physics/ball_world.dart` | 02, 07, 09 | — | — |
| `lib/ui/playground/skins/ball_skins.dart` | 02, 08, 09 | — | — |
| `lib/ui/playground/skins/color_ball_skin.dart` | 02, 03 | — | — |
| `lib/ui/listening/view_models/listening_view_model.dart` | 01, 06 | — (HU-10 solo lo lee) | — |
| `lib/data/services/microphone_service.dart` | 01, 06 | — | — |
| `lib/ui/alert/view_models/alert_view_model.dart` | 03, 04, 05 | 3 (04 sonido, 05 reinicio) | HU-05 → HU-04 |
| `lib/ui/settings/widgets/alert_sound_picker.dart`, `settings_view_model.dart` | 06, 04 | — (HU-04 tras HU-06) | — |
| `lib/ui/start/widgets/start_screen.dart` | 01, 04 | — | — |
| `lib/app/app.dart` | 01, 06 (locale) | — | — |
| `lib/main.dart` | 01, 06 (`load()`), 10 (`window_manager`) | 2 (06, 10) | cualquiera, 1 línea cada una |
| `.github/workflows/ci.yml` | 01, 11 | — (HU-11 en oleada 1 no choca con HU-02) | — |
| `README.md` | 01, 11, 12 | — | — |
| `pubspec.yaml` | 01, 04 (assets/audioplayers), 07 (sensors_plus), 10 (wakelock/window_manager/web) | 2 (07, 10) | cualquiera |

Sin solape entre sí en la oleada 2 salvo lo de la tabla: HU-06 (settings/*, repositorio, micro) y HU-07
(física, punteros, inclinación) no comparten ficheros con nada más que los compartidos de siempre.

---

## HU-01 — Escuchar y medir (FP → FA) · oleada 0
Crea la base. FP primero (T01.1–T01.4), FA después (T01.5–T01.12), FP cierra (T01.13).

- [ ] **T01.1 (FP)** `flutter create --platforms=web,macos,windows,linux,android,ios --org io.github.fortizfe --project-name noisyclass .` en la raíz (→ `io.github.fortizfe.noisyclass`, D1; sin borrar `.hu/` ni `specs/`). `.gitignore` de Flutter (+ `.DS_Store`, `coverage/`). `CLAUDE.md` con el perfil de plan.md. `analysis_options.yaml` con `very_good_analysis` (desactivar `public_member_api_docs`), `strict-casts/inference/raw-types`. `l10n.yaml` (arb-dir `lib/l10n`, template `app_en.arb`, sin synthetic package). Dependencias de HU-01 en `pubspec.yaml`: `provider`, `record`, `flutter_localizations`, `intl`; fuentes Roboto (400/500/600/700) en `assets/fonts/` + `ASSETS_LICENSES.md` (Roboto, OFL 1.1, fuente y fecha).
  Ficheros: `pubspec.yaml`, `analysis_options.yaml`, `l10n.yaml`, `.gitignore`, `CLAUDE.md`, `ASSETS_LICENSES.md`, `assets/fonts/*`, carpetas nativas generadas.
- [ ] **T01.2 (FP)** Config nativa del micrófono (tabla de plan.md): `ios/Runner/Info.plist` + `ios/Runner/{es,en}.lproj/InfoPlist.strings` (+ alta en el proyecto Xcode, `CFBundleLocalizations`); `macos/Runner/Info.plist` + `InfoPlist.strings` es/en; `macos/Runner/DebugProfile.entitlements` y `Release.entitlements` (`audio-input`; Release sin `network.client`); comprobar que `android/app/src/main/AndroidManifest.xml` no tiene `INTERNET` y que el merged manifest tiene `RECORD_AUDIO`; nombres visibles "NoisyClass" en las 6; `web/index.html` (título, descripción) y `web/flutter_bootstrap.js` con `fontFallbackBaseUrl: "/fonts/"`. Icono propio (D6): PNG 1024 del arte de design.md §6 en `assets/icon/app_icon.png`, `flutter_launcher_icons` ^0.14.4 (dev) para Android, iOS, web, Windows y macOS; Linux con `gtk_window_set_icon_from_file` en `linux/runner/my_application.cc` (el paquete no cubre Linux). Android: sin texto propio en el diálogo de permiso (D2).
- [ ] **T01.3 (FP)** `.github/workflows/ci.yml` con jobs `test`, `integration`, `build` (matriz de 6) según plan.md; grep de red/privacidad; puerta de cobertura 80 % (awk, excluye `lib/l10n/`, `lib/main.dart`). `actionlint` limpio.
- [ ] **T01.4 (FP)** Tras el primer PR en verde (D5): protección de `main` con `gh api` (checks obligatorios `test`, `integration`, `build (*)`; PR obligatorio).
- [ ] **T01.5 (FA) Tests** `test/domain/audio/noise_level_meter_test.dart` (silencio → ~0; tono −20 dBFS → 80; saturación → 100; subida rápida/bajada lenta con dt; chunk de longitud impar; offset impar).
- [ ] **T01.6 (FA) Impl.** `lib/domain/audio/noise_level_meter.dart`, `lib/domain/models/listening_status.dart`.
- [ ] **T01.7 (FA) Tests** `test/fakes/fake_microphone_service.dart`; `test/ui/listening/listening_view_model_test.dart` (concedido → listening y nivel sube; denegado; sin micro; no compatible; on/off libera y reanuda; pausa/reanudación por ciclo de vida solo si estaba encendido; desconexión → disconnected; Reintentar).
- [ ] **T01.8 (FA) Impl.** `lib/data/services/microphone_service.dart` (record, `RecordConfig` del plan), `lib/ui/listening/view_models/listening_view_model.dart`.
- [ ] **T01.9 (FA) Tests** `test/helpers/pump_app.dart`; widget tests `test/ui/start/start_screen_test.dart` (textos ES/EN, botón, cada estado de error con live region y Reintentar, instrucciones por plataforma, Tab/Enter/Espacio, 200 %, guías a11y, compacto/expandido) y `test/ui/main/main_screen_test.dart` (medidor: número + barra, semántica "Nivel de ruido: N de 100" sin anuncios en bucle, micro apagado, interruptor con teclado, cabe sin scroll en 390×844, 200 %, guías a11y).
- [ ] **T01.10 (FA) Impl.** Tokens y widgets base de design.md: `lib/ui/core/theme/{app_colors,app_spacing,app_radii,motion_tokens,app_typography,app_theme}.dart`, `lib/ui/core/widgets/{glass_surface,pressable,control_button,reduced_motion}.dart`; `lib/ui/start/widgets/{start_screen,start_compact_layout,start_expanded_layout,permission_message}.dart`; `lib/ui/main/widgets/{main_screen,main_compact_layout,main_expanded_layout,noise_meter,main_controls,mic_toggle_button}.dart`; `lib/app/{app,home_switcher,dependencies}.dart`; `lib/main.dart`; `lib/l10n/app_{es,en}.arb`.
- [ ] **T01.11 (FA) Integration** `integration_test/start_to_meter_test.dart` (fake mic con PCM sintético: inicio → medidor > 0).
- [ ] **T01.12 (FA)** README: requisitos, `flutter run -d <plataforma>`, builds de las 6, dependencias de Linux (D3: `sudo apt install pulseaudio-utils ffmpeg` + GStreamer), cómo dar el permiso en cada SO.
- [ ] **T01.13 (FP)** Prueba manual inicio → permiso → medidor en macOS, iOS, Android y Chrome; documentar en el PR (indicador de micro del SO se apaga al pulsar el interruptor). Windows/Linux: CI.

## HU-02 — Bolas que rebotan (FA) · oleada 1
- [ ] **T02.1 Tests** `test/domain/physics/ball_count_test.dart` (radio medio, máximo y automático con los ejemplos del plan; tope 25/250; valor manual recortado).
- [ ] **T02.2 Impl.** `lib/domain/physics/ball_count.dart`, `lib/domain/physics/ball_physics_profile.dart`.
- [ ] **T02.3 Tests** `test/domain/physics/ball_world_test.dart` con `Random(seed)`: reposo en el suelo sin ruido; impulso ∝ nivel×sensibilidad; nunca fuera del área; sin interpenetración tras N pasos con 250 bolas; gravedad vector (abajo/arriba/lateral); `impulseAll`; ángulo avanza al rodar; `resize` recoloca y añade/quita en automático; energía → reposo; movimiento reducido limita la altura.
- [ ] **T02.4 Impl.** `lib/domain/physics/ball_world.dart`.
- [ ] **T02.5 Tests** `test/domain/models/app_settings_test.dart` (defaults; `fromMap` campo a campo corrupto/fuera de rango/enum desconocido → defecto; `toMap` ida y vuelta) y `test/data/repositories/settings_repository_test.dart` (en memoria: notifica al actualizar).
- [ ] **T02.6 Impl.** `lib/domain/models/{app_settings,alert_sound,ball_theme_id,app_language,input_device_option}.dart`, `lib/data/repositories/settings_repository.dart` (en memoria).
- [ ] **T02.7 Tests** `test/ui/playground/playground_view_model_test.dart` (nivel×sensibilidad llega al mundo; se detiene en reposo con micro apagado/pausa) y `test/ui/playground/playground_view_test.dart` (excluida de semántica con una etiqueta decorativa; no se solapa con franja/barra en compacto y expandido; ticker parado en reposo; pinta sin excepciones).
- [ ] **T02.8 Impl.** `lib/ui/playground/view_models/playground_view_model.dart`, `lib/ui/playground/widgets/{playground_view,playground_painter}.dart`, `lib/ui/playground/skins/{ball_skin,sprite_atlas,ball_skins,color_ball_skin}.dart`; integrar en `main_screen.dart`/layouts; `dependencies.dart`.
- [ ] **T02.9** Medición de 60 fps en modo profile (Android gama media + Chrome, 250 bolas) y capturas del tema para validar el arte; en el PR.

## HU-11 — Web en Vercel (FP) · oleada 1 (en paralelo con HU-02)
Acciones del usuario antes (D4): crear el token de Vercel y el secreto de "Protection Bypass for Automation"; guardar `VERCEL_TOKEN`, `VERCEL_ORG_ID`, `VERCEL_PROJECT_ID`, `VERCEL_AUTOMATION_BYPASS_SECRET` como secretos del repo.
- [x] **T11.1** `vercel link` / crear proyecto `noisyclass` (framework Other, sin conexión Git) en el equipo verificado; no se sube `.vercel/` (añadir a `.gitignore`).
- [x] **T11.2** `vercel.json` del plan.
- [x] **T11.3** Job `deploy-web` en `.github/workflows/ci.yml` (needs test/integration/build; preview en PR propio, prod en `main`; comentario único con URL; permisos mínimos). Verificado: run 46593054549 en verde publicó el comentario con la URL.
- [ ] **T11.4** Paso de smoke test (curl de rutas + cabecera CSP, con la cabecera `x-vercel-protection-bypass`; previews protegidas, D4). Primero se ejecuta contra una preview que debe fallar si falta `vercel.json` (rojo) y luego pasa (verde).
- [ ] **T11.5** Verificación manual en Chrome y Safari: flujo de HU-01, consola sin violaciones CSP, pestaña Red sin dominios externos; documentado en el PR. Sección "Despliegue" en `README.md`.

## HU-03 — Umbral y aviso (FA) · oleada 2
- [ ] **T03.1 Tests** `test/domain/alert/sustained_threshold_detector_test.dart`: < 2 s no dispara; 2 s dispara; por encima durante la pausa no dispara; tras la pausa necesita 2 s nuevos (y el caso "por encima todo el rato"); igual al umbral no cuenta; `reset`; `suppress`; tiempos configurables (0,5 s / 0 s de pausa).
- [ ] **T03.2 Impl.** `lib/domain/alert/sustained_threshold_detector.dart`.
- [ ] **T03.3 Tests** `test/fakes/fake_clock.dart`; `test/ui/alert/alert_view_model_test.dart` (dispara con el reloj falso; alerta off → nunca; micro apagado/pausa → reset; mensaje aleatorio del idioma activo sin repetir el anterior; `alertSerial`; llama a `playground.react()`).
- [ ] **T03.4 Impl.** `lib/ui/alert/view_models/alert_view_model.dart`; `PlaygroundViewModel.react()` (mood, `impulseAll`, temblor); `lib/ui/playground/skins/ball_mood.dart`; `paintSprite(..., mood)` en `ball_skin.dart` y cara enfadada en `color_ball_skin.dart`; mood + temblor en `playground_painter.dart`/`playground_view.dart`.
- [ ] **T03.5 Tests** widget: `test/ui/alert/alert_overlay_test.dart` (aparece ~2 s y se va; live region/anuncio; movimiento reducido → solo fundido, sin temblor; 200 % en compacto sin cortes; expandido usa `alertExpanded`); `noise_meter` (marca del umbral visible por forma; slider con flechas en pasos de 1; "Umbral: N"; refleja cambios del repositorio; con la alerta desactivada la marca sigue visible y movible, atenuada al 60 %, con "Aviso desactivado" en texto y semántica, D7).
- [ ] **T03.6 Impl.** `lib/ui/alert/widgets/alert_overlay.dart`; umbral en `lib/ui/main/widgets/noise_meter.dart`; overlay en `main_screen.dart`; ARB (mensajes ES/EN).
- [ ] **T03.7** Revisión de destellos (grabación a cámara lenta del aviso) documentada en el PR.

## HU-06 — Ajustes persistentes (FA; FP para T06.7) · oleada 2
- [ ] **T06.1 Tests** `test/data/repositories/settings_repository_test.dart` ampliado con `InMemorySharedPreferencesAsync`: carga de valores guardados; corruptos → defecto por campo; escribe al cambiar; `reset()`.
- [ ] **T06.2 Impl.** Persistencia en `lib/data/repositories/settings_repository.dart`; `load()` en `lib/main.dart`; dev dep `shared_preferences_platform_interface` y `shared_preferences` en `pubspec.yaml`.
- [ ] **T06.3 Tests** `test/ui/settings/settings_view_model_test.dart` (cada setter con clamp; dispositivos: lista, uno solo, no soportado; reset); `listening_view_model_test.dart` ampliado (cambio de micro en caliente; id guardado ausente → predeterminado + aviso).
- [ ] **T06.4 Impl.** `lib/ui/settings/view_models/settings_view_model.dart`; `listInputDevices` + `device` en `microphone_service.dart`; `selectDevice` en `listening_view_model.dart`.
- [ ] **T06.5 Tests** widget `test/ui/settings/settings_panel_test.dart`: abre desde la principal; cierra con botón, Esc y atrás; hoja en compacto / panel lateral en expandido sin tapar el medidor; sliders con flechas y semántica nombre+valor+unidad; alerta off oculta sonido y tiempos; movimiento reducido bloqueado si el sistema lo activa; idioma cambia los textos al momento (Sistema no ES/EN → inglés); tema guardado; restablecer con confirmación; orden de foco; 200 %; guías a11y.
- [ ] **T06.6 Impl.** `lib/ui/settings/widgets/{show_settings,settings_panel,settings_slider_row,theme_picker,alert_sound_picker,microphone_picker}.dart`; botón de ajustes en `main_controls.dart`; `locale` en `lib/app/app.dart`; ARB.
- [ ] **T06.7 Integration (FA) + nativo (FP)** `integration_test/settings_persistence_test.dart` (cambia ajustes → reinicia la app → se conservan). FP: `android:enableOnBackInvokedCallback="true"`; selector de micro probado en macOS, Android, Chrome e iOS ("Micrófono del sistema"); documentar.

## HU-07 — Jugar con las bolas (FA; FP para T07.6) · oleada 2
- [ ] **T07.1 Tests** `ball_world_test.dart` ampliado: `hitTest`; `pin`/`dragTo` empuja a las demás; `release` con velocidad; `kickGrounded`.
- [ ] **T07.2 Impl.** Métodos en `lib/domain/physics/ball_world.dart`.
- [ ] **T07.3 Tests** `test/domain/physics/tilt_gravity_test.dart` (4 rotaciones; plano < 0,35 g → defecto; solo dirección) y `test/ui/playground/ball_grab_controller_test.dart` (un puntero por bola; desfase del agarre; tap en vacío; límite de velocidad normal/reducido; burbujas: `popsOnTouch` delega en el reventado si existe).
- [ ] **T07.4 Impl.** `lib/domain/physics/tilt_gravity.dart`, `lib/data/services/tilt_service.dart` (`sensors_plus` en `pubspec.yaml`), `lib/ui/playground/view_models/ball_grab_controller.dart`, inclinación en `playground_view_model.dart`; `test/fakes/fake_tilt_service.dart`.
- [ ] **T07.5 Tests + Impl.** widget `test/ui/playground/ball_pointer_layer_test.dart` (arrastre y lanzamiento; dos dedos → dos bolas; toque sobre un control no llega a las bolas; movimiento reducido sin inclinación) → `lib/ui/playground/widgets/ball_pointer_layer.dart` + 1 línea en `playground_view.dart`.
- [ ] **T07.6 (FP)** Inclinación en un Android y un iPhone reales (las 4 orientaciones); 60 fps arrastrando con el máximo de bolas; documentar.

## HU-10 — Modo aula (FA; FP para T10.5) · oleada 2
- [ ] **T10.1 Tests** `test/ui/classroom/classroom_mode_view_model_test.dart` con `FakeScreenAwakeService` y `FakeFullscreenService`: wakelock solo en `listening`; se libera en micOff/pausa/error; web sin soporte → aviso una sola vez; alternar pantalla completa y reflejar cambios externos (Esc del navegador, botón verde de macOS).
- [ ] **T10.2 Impl.** `lib/data/services/{screen_awake_service,fullscreen_service,web_fullscreen,web_fullscreen_web,web_fullscreen_stub}.dart`, `lib/ui/classroom/view_models/classroom_mode_view_model.dart`; `wakelock_plus`, `window_manager`, `web` en `pubspec.yaml`; `window_manager` + tamaño mínimo en `lib/main.dart`.
- [ ] **T10.3 Tests** widget `test/ui/classroom/fullscreen_button_test.dart` (etiquetas "Pantalla completa"/"Salir de pantalla completa", foco, 48×48; `F`, `F11`/`⌃⌘F` según plataforma; Esc sale; Esc con ajustes abiertos cierra primero ajustes; oculto si la plataforma no lo soporta).
- [ ] **T10.4 Impl.** `lib/ui/classroom/widgets/fullscreen_button.dart`; botón en `main_controls.dart`; `CallbackShortcuts` en `main_screen.dart`; ARB.
- [ ] **T10.5 (FP)** Prueba en macOS, Chrome, Safari, Android (inmersivo) e iOS; la pantalla no se apaga en 10 min escuchando y sí al apagar el micro; Windows/Linux por CI; documentar.

## HU-04 — Sonido de alerta (FA; FP para T04.6) · oleada 3 (tras HU-03 y HU-06)
- [ ] **T04.1 Assets** Descargar de Freesound los 3 sonidos de HU-04, convertir a WAV mono 44,1 kHz 16-bit (pitido recortado a ~0,6 s con fundido), `assets/sounds/{shh_1,shh_2,beep}.wav`; registrar título, autor, URL, CC0 1.0, fecha y modificaciones en `ASSETS_LICENSES.md`; declarar assets en `pubspec.yaml` (+ `audioplayers`).
- [ ] **T04.2 Tests** `test/fakes/fake_alert_sound_player.dart`; `alert_view_model_test.dart` ampliado (Shh elige entre 2 variantes con `Random` inyectado; Pitido; Sin sonido no reproduce; `suppress` durante la duración del sonido + 3 × `fallSeconds` del medidor; un error de reproducción no rompe el aviso); `settings_view_model_test.dart` ampliado (vista previa salvo "Sin sonido").
- [ ] **T04.3 Impl.** `lib/data/services/alert_sound_player.dart` (lowLatency, `AudioContextIOS` del plan, `unlock()`); sonido en `alert_view_model.dart`; vista previa en `settings_view_model.dart`.
- [ ] **T04.4 Tests + Impl.** widget de `alert_sound_picker.dart` (3 opciones ES/EN, anuncio de la elegida, teclado); `AlertViewModel.unlockAudio()` (delega en `AlertSoundPlayer.unlock()`) llamado de forma síncrona en el `onPressed` de `start_screen.dart` antes de `ListeningViewModel.start()` (test: orden de llamadas con fakes).
- [ ] **T04.5** Test del criterio "el propio sonido no dispara un aviso" con pausa 0 s.
- [ ] **T04.6 (FP)** Prueba en iPhone real con captura activa (no se corta el micro, suena por el altavoz), Android, macOS, Chrome y Safari (el primer aviso suena); modo silencio sin fallos; documentar.

## HU-05 — Contador de avisos (FA) · oleada 3
- [x] **T05.1 Tests** `alert_view_model_test.dart` ampliado (empieza en 0; sube solo con disparos reales; `resetCount`; no se persiste).
- [x] **T05.2 Impl.** `count`/`resetCount()` en `alert_view_model.dart`.
- [x] **T05.3 Tests** widget `test/ui/alert/alert_counter_test.dart` ("Avisos en esta sesión: N"; no se anuncia al subir; Reiniciar → diálogo Cancelar/Reiniciar con teclado y lector; foco vuelve; 48×48; compacto/expandido sin tapar la animación).
- [x] **T05.4 Impl.** `lib/ui/alert/widgets/alert_counter.dart`; en `main_controls.dart` (compacto) y franja del medidor (expandido, `main_expanded_layout.dart`); ARB.

## HU-08 — Temas caras, números y ojos (FA) · oleada 3 (tras HU-03)
- [ ] **T08.1 Tests** `test/ui/playground/skins/skins_test.dart` (cada skin: perfil esperado, pinta todas las variantes y moods a 3 radios sin excepciones; Números: tinta según la tabla de contraste ≥ 4,5:1 calculada en el test); `theme_picker` (aparecen los 4 temas con nombre ES/EN y vista previa; seleccionado anunciado y marcado con ✓; se guarda); cambio de tema recalcula el automático con `sizeFactor` y hace el fundido.
- [ ] **T08.2 Impl.** `lib/ui/playground/skins/{face_ball_skin,number_ball_skin,eye_ball_skin}.dart`; 3 líneas en `ball_skins.dart`; fundido de cambio de tema en `playground_view.dart` si no existe; nombres en ARB; arte registrado como propio en `ASSETS_LICENSES.md`.
- [ ] **T08.3** Capturas de los 4 temas (claro/oscuro, normal/enfadado) para validación del usuario; 60 fps por tema en profile; en el PR.

## HU-09 — Tema burbujas (FA) · oleada 4
- [ ] **T09.1 Tests** `ball_world_test.dart` ampliado (gravedad −1: reposo en el techo e impulso hacia abajo; `respawn` fuera del área y el total no cambia); `ball_grab_controller_test.dart` (down sobre burbuja → reventar); widget de reventado (anillo; fundido con movimiento reducido); el selector muestra "Burbujas"/"Bubbles".
- [ ] **T09.2 Impl.** `respawn` en `ball_world.dart`; `lib/ui/playground/skins/bubble_skin.dart` (+ fondo acuático); 1 línea en `ball_skins.dart`; animación de reventado en `playground_painter.dart`; rama `popsOnTouch` en `ball_grab_controller.dart`; ARB.
- [ ] **T09.3** Capturas para validación del arte; 60 fps con el máximo; en el PR.

## HU-13 — Tema Zorrito kawaii (FA) · oleada 4 (añadida el 2026-12-08)
- [x] **T13.1** Boceto animado (paseando, saludando, triste, dormido) aprobado por el usuario el 2026-12-08.
- [x] **T13.2 Tests** `test/domain/fox/{fox_sadness,fox_brain}_test.dart`: triste desde el aviso hasta 1 s por debajo; aviso apagado o sin escuchar → feliz; paseo y giros en los bordes; gracias cada 20–40 s sin repetir; toque; triste y dormido sin gracias; movimiento reducido → solo saludo.
- [x] **T13.3 Impl.** `lib/domain/fox/{fox_activity,fox_trick,fox_sadness,fox_brain}.dart`.
- [x] **T13.4 Tests** `test/ui/fox/fox_view_model_test.dart`: con aviso, micro, umbral y reloj falsos reales; tamaño y sitio; toques; postura; temblor.
- [x] **T13.5 Impl.** `lib/ui/fox/view_models/{fox_view_model,fox_pose}.dart`; `lib/ui/alert/alert_shake.dart` (compartido con las bolas); tokens `AppSpacing.fox*`, `MotionTokens.fox*` y `FoxArtColors`.
- [x] **T13.6 Tests** `test/ui/fox/{fox_drawing,fox_view}_test.dart`; `theme_picker_test.dart` (5 temas, zorrito, filas ocultas); orden de Tab del panel.
- [x] **T13.7 Impl.** `lib/ui/fox/widgets/{fox_drawing,fox_painter,fox_view,fox_preview_painter}.dart`; `BallThemeId.fox`; `ThemeCard` con etiqueta y vista previa; zorrito en `theme_picker.dart`; filas ocultas en `animation_settings_section.dart`; fundido en `main_screen.dart`; provider; ARB.
- [x] **T13.8 Integration** `integration_test/fox_theme_test.dart` (aviso → triste → feliz, toque, micro apagado) en verde en macOS; capturas (`fox_screenshots_test.dart`) y fps (`fox_performance_test.dart`) en el PR (desde el plan 003, `pet_screenshots_test.dart` y `pet_performance_test.dart`, para cualquier mascota).
- [x] **T13.9** Arte en `ASSETS_LICENSES.md`; plan.md §HU-13 y design.md §10.
- [ ] **T13.10 (manual)** 60 fps en un Android de gama media y en Chrome; prueba en iPhone.

## HU-12 — Guía para docentes (DA) · oleada 5
- [ ] **T12.1** `docs/guia-docentes.es.md` y `docs/teacher-guide.en.md` con los apartados de la HU (incluye URL de producción, permisos por plataforma, requisitos de Linux, escala 0–100 y umbrales orientativos por actividad, aviso/pausa/sonido/contador, temas e interacción, modo aula, privacidad).
- [ ] **T12.2** Capturas en `docs/images/` con texto alternativo; verificar los pasos en web y en un móvil.
- [ ] **T12.3** Enlace desde `README.md`.

---

## Cierre de cada HU (todas)
- [ ] Tests en verde, cobertura ≥ 80 %, `dart format` y `flutter analyze` limpios, checks de dependencias y de una clase por fichero (plan.md).
- [ ] `qa-agent` (opcional) audita Test-First y calidad de tests.
- [ ] `reviewer-agent` en el PR; ticket de Jira movido con el enlace al PR (README del plan).
