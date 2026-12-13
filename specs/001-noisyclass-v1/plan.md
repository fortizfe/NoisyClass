# 001 — NoisyClass v1 · Plan técnico

Entrada: `.hu/001-noisyclass-v1/` (HU-01…HU-12) · [spec.md](spec.md) · [design.md](design.md) · [tasks.md](tasks.md)
Entorno verificado (2026-11-29): Flutter 3.50.1 stable, Dart 3.14.0, macOS con Xcode 27.2,
Android SDK 36.1, Chrome. Windows y Linux solo en CI.

---

## Decisiones del usuario (2026-11-29)

Respuestas del usuario a las preguntas abiertas de la primera versión de este plan. Ya no hay
preguntas pendientes que bloqueen la implementación.

| # | Tema | Decisión | Dónde se aplica |
|---|---|---|---|
| D1 (P1) | Identificador de la app | `--org io.github.fortizfe` → **`io.github.fortizfe.noisyclass`** (bundle id iOS/macOS y applicationId Android, fijo para siempre) | HU-01 T01.1 |
| D2 (P2) | Texto del diálogo de permiso en Android | **Se ajusta el criterio**: en iOS y macOS el diálogo del sistema muestra el texto de uso ES/EN (`NSMicrophoneUsageDescription` localizado); en Android la explicación es la frase de la pantalla de inicio, que se lee antes de pulsar "Empezar a escuchar", y el diálogo lo pone el sistema con su texto fijo. Actualizado en `.hu/001-noisyclass-v1/HU-01-escuchar-y-medir.md` | HU-01 T01.2, T01.9 |
| D3 (P3) | Linux necesita `pulseaudio-utils` (`parecord`, `pactl`) y `ffmpeg` | **Se documenta** en README y guía (`sudo apt install pulseaudio-utils ffmpeg`) y, si faltan, la app muestra "No se ha encontrado ningún micrófono" con esa instrucción | HU-01 T01.8, T01.10, T01.12; HU-12 |
| D4 (P4) | Previews de Vercel | **Protegidas** (Vercel Authentication); el smoke test de la CI usa la cabecera `x-vercel-protection-bypass` con el secreto `VERCEL_AUTOMATION_BYPASS_SECRET`. El usuario crea en Vercel el token y el secreto de bypass y los guarda como secretos del repo | HU-11 |
| D5 (P5) | Protección de `main` | **`flutter-platform-agent` la configura con `gh api`** cuando exista la CI (checks obligatorios `test`, `integration`, `build (×6)`; PR obligatorio) | HU-01 T01.4 |
| D6 (P6) | Icono de la app | **Icono propio sencillo en HU-01** (design.md §6), generado con `flutter_launcher_icons` (dev, MIT) en Android, iOS, web, Windows y macOS; en Linux, `gtk_window_set_icon_from_file` en el runner (el paquete no cubre Linux) | HU-01 T01.2 |
| D7 (P7) | Umbral con la alerta desactivada | **La marca sigue visible, atenuada, con la etiqueta "Aviso desactivado"**, y se puede mover. Añadido a `.hu/001-noisyclass-v1/HU-03-umbral-y-aviso.md` | HU-03 T03.5–T03.6 |
| D8 (P8) | Acceso directo al tema | **Solo en Ajustes** (sin botón en la barra de controles) | HU-06, HU-08 |
| D9 | Identidad visual (`design.md` §8) | **Validada**, con un cambio: el acento es el **azul del sistema `#0066D6` (claro) / `#409CFF` (oscuro)**, no índigo; el rojo de "por encima del umbral" se mantiene. Aprobados la disposición de pantallas, las cejas fruncidas y la tipografía | Toda la UI |
| D10 | Orden de ejecución | **Aprobado el cambio**: HU-08 va tras HU-03 y HU-04 tras HU-06 ([tasks.md](tasks.md#oleadas)) | tasks.md |

---

## Perfil de proyecto para `CLAUDE.md` (lo crea HU-01, T01.1)

No existe `CLAUDE.md` ni `CONSTITUTION.md`. Estas decisiones se repetirán en cada HU; propongo
que HU-01 cree `CLAUDE.md` con este bloque (tarea T01.1):

```md
## Project profile
- App root: repo root (pubspec.yaml). Package: noisyclass. App id: io.github.fortizfe.noisyclass (iOS/macOS bundle id, Android applicationId). Platforms: web, macos, windows, linux, android, ios.
- Architecture: flutter-architecture (provider + ChangeNotifier, no router). Physics/level/detector = pure Dart in lib/domain/.
- Network rule: the app makes NO network calls. No INTERNET permission in android/app/src/main, no network.client in macOS Release, CSP connect-src 'self' on web. CI greps lib/ for HttpClient/package:http.
- Privacy: audio only in memory; never written to disk. CI greps lib/ for File(/path_provider.
- Breakpoint: compact < 840 ≤ expanded (window width).
- Tokens: lib/ui/core/theme/ only. Web font: bundled Roboto; native: system font.
- Gates: dart format, flutter analyze (very_good_analysis), coverage ≥ 80 % (generated l10n excluded), build of 6 platforms.
- i18n: ES + EN via gen-l10n (lib/l10n/*.arb); fallback EN.
```

---

## Paquetes (verificados en pub.dev el 2026-11-29)

Compatibles con Flutter 3.50.1 / Dart 3.14.0 (se comprobaron las restricciones `environment`).

| Paquete | Versión | Licencia | Plataformas | Uso | Por qué |
|---|---|---|---|---|---|
| `material_ui` | ^1.1.0 (la que fije `flutter create`) | BSD-3 | 6 | Widgets Material | Lo importa la plantilla de Flutter 3.50 |
| `flutter_localizations` + `intl` | SDK + `any` (lo fija el SDK, hoy 0.20.x) | BSD-3 | 6 | i18n ES/EN con `gen-l10n` | Estándar del SDK |
| `provider` | ^6.1.5+1 | MIT | 6 | DI + `ChangeNotifier` | Guía oficial de arquitectura |
| `record` | ^7.2.0 | BSD-3 | 6 | Captura de micro en **stream PCM16**, permisos, lista de micrófonos, desconexión | Único paquete con stream PCM + selección de dispositivo en las 6 (incluida web) |
| `audioplayers` | ^6.8.1 | MIT | 6 | Sonido del aviso (assets WAV) | Cubre las 6. `just_audio` no tiene Windows/Linux nativos |
| `shared_preferences` | ^2.5.6 | BSD-3 | 6 | Ajustes locales (`SharedPreferencesWithCache`) | Flutter favorite; localStorage en web |
| `wakelock_plus` | ^1.8.2 | BSD-3 | 6 | Pantalla siempre encendida | Cubre las 6; en web usa Screen Wake Lock con `no_sleep.js` local (sin CDN) |
| `window_manager` | ^0.7.1 | MIT | macOS, Windows, Linux | Pantalla completa de escritorio + tamaño mínimo de ventana | Flutter no tiene API de pantalla completa en escritorio. **No cubre web ni móvil** → web usa `package:web`, móvil usa `SystemChrome` (SDK) |
| `web` | ^1.1.2 | BSD-3 | web | `requestFullscreen` / `fullscreenchange` | Interop oficial de Dart |
| `sensors_plus` | ^7.1.1 | BSD-3 | Android, iOS, web | Acelerómetro para la inclinación | Flutter favorite. **No cubre escritorio**: correcto, la inclinación solo existe en Android/iOS (HU-07); en web no se usa (fuera de alcance) |
| dev `very_good_analysis` | ^11.0.0 | MIT | — | Lints estrictos | Más estricto que `flutter_lints`; se desactiva `public_member_api_docs` (es una app) |
| dev `shared_preferences_platform_interface` | ^2.4.2 | BSD-3 | — | `InMemorySharedPreferencesAsync` en tests | Almacenamiento falso sin escribir un Service envoltorio |
| dev `flutter_test`, `integration_test` | SDK | BSD-3 | — | Tests | SDK |
| dev `flutter_launcher_icons` | ^0.14.4 | MIT | Android, iOS, web, Windows, macOS | Icono propio (D6) | Genera ~30 tamaños; a mano sería un error. **No cubre Linux**: allí el icono se fija en `linux/runner/my_application.cc` con `gtk_window_set_icon_from_file` sobre el PNG empaquetado como asset (`data/flutter_assets/assets/icon/app_icon.png`, ruta relativa al ejecutable) |

Descartados (una línea cada uno):
- `flutter_sound`, `mic_stream`, `noise_meter`: sin escritorio y/o sin web.
- `just_audio`: sin Windows/Linux sin `just_audio_media_kit` (dependencia extra pesada).
- `fullscreen_window` 1.2.1: restricción `sdk: <3.0.0`, no compila con Dart 3.
- `flame` / `forge2d`: motor de juego completo para 250 círculos; trae su propio bucle y widgets; un motor propio de ~300 líneas basta y es testeable sin Flutter.
- `go_router`: una sola pantalla con estados; ninguna ruta ni deep link.
- `permission_handler`: `record.hasPermission()` ya pide y comprueba el permiso en Android/iOS/macOS/web; Windows/Linux no tienen permiso de app.
- `native_device_orientation`: la rotación de la interfaz llega por un `EventChannel` propio de ~60 líneas por plataforma (ver HU-07).
- `freezed`/`json_serializable`: un único modelo persistido (`AppSettings`) con `fromMap` a mano.
- Fuentes de Google en runtime (`google_fonts`): hacen peticiones a terceros (prohibido).

**Requisitos de sistema que imponen los paquetes**
- Linux runtime: `pulseaudio-utils` (`parecord`, `pactl`) y `ffmpeg` para `record` (D3: se documenta y la app lo indica);
  GStreamer (`gstreamer1.0-plugins-good`) para `audioplayers_linux`.
- Linux build (CI): `clang cmake ninja-build pkg-config libgtk-3-dev libgstreamer1.0-dev libgstreamer-plugins-base1.0-dev`.
- Android minSdk ≥ 23 (`record`); se usa el de la plantilla de Flutter 3.50 si es mayor.
- macOS ≥ 10.15 (`record`); iOS: el mínimo de la plantilla (≥ 13).

---

## Estructura del proyecto

Proyecto en la raíz del repo (`pubspec.yaml` en `/`), paquete `noisyclass`. Capas de
`flutter-architecture`; `domain/` es Dart puro (sin `package:flutter`), la física, el
medidor y el detector viven ahí porque son lógica pura y se testean sin widgets.

```
lib/
  main.dart                                   ensureInitialized, windowManager (solo escritorio), runApp(App(...))
  app/
    app.dart                                  MaterialApp: temas claro/oscuro, l10n, locale desde ajustes, home = HomeSwitcher
    home_switcher.dart                        StartScreen o MainScreen según ListeningViewModel.status
    dependencies.dart                         MultiProvider: crea services → repositories → view models
  l10n/
    app_es.arb · app_en.arb                   claves agrupadas por prefijo de HU (start*, meter*, alert*, settings*…)
    (generados por gen-l10n, excluidos de cobertura)
  domain/
    models/
      app_settings.dart                       inmutable, defaults, clamp, fromMap/toMap tolerante
      alert_sound.dart                        enum {shh, beep, none}
      ball_theme_id.dart                      enum {colorBalls, faces, numbers, eyes, bubbles}
      app_language.dart                       enum {system, es, en}
      listening_status.dart                   enum {idle, requesting, listening, micOff, paused, denied, noMicrophone, unsupported, disconnected}
      input_device_option.dart                id + label (sin depender de record)
    audio/
      noise_level_meter.dart                  PCM16 → RMS → dBFS → 0–100 + suavizado
    alert/
      sustained_threshold_detector.dart       máquina de estados del aviso (sostenido + pausa + supresión)
    physics/
      ball_world.dart                         estado SoA + paso fijo + colisiones + impulsos
      ball_physics_profile.dart               gravedad (dirección), factor de tamaño, rueda sí/no, revienta sí/no
      ball_count.dart                         funciones puras: radio medio, máximo y automático por área
      tilt_gravity.dart                       (HU-07) acelerómetro → vector de gravedad en pantalla
  data/
    services/
      microphone_service.dart                 record: permiso, soporte, dispositivos, startStream PCM16, stop, onStopped
      alert_sound_player.dart                 (HU-04) audioplayers: unlock, play(sound), duración
      screen_awake_service.dart               (HU-10) wakelock_plus
      fullscreen_service.dart                 (HU-10) web / escritorio / móvil en una clase
      web_fullscreen.dart                     (HU-10) export condicional → web_fullscreen_web.dart | web_fullscreen_stub.dart (funciones, no clases)
      app_window.dart                         (HU-10) ventana de escritorio (window_manager), encontrada tarde en Windows
      window_minimum_size.dart                (HU-10) tamaño mínimo 420×600 en escritorio, reintentado hasta encontrar la ventana
      tilt_service.dart                       (HU-07) sensors_plus, isSupported solo Android/iOS nativos
    repositories/
      settings_repository.dart                ChangeNotifier; HU-02 en memoria, HU-06 añade SharedPreferencesWithCache
      tilt_repository.dart                    (HU-07) acelerómetro + rotación de la interfaz → inclinación
      screen_repository.dart                  (HU-10) une ScreenAwakeService y FullscreenService para el view model
  ui/
    core/
      theme/  app_colors.dart · app_spacing.dart · app_radii.dart · motion_tokens.dart · app_typography.dart · app_theme.dart
      widgets/ glass_surface.dart · pressable.dart · control_button.dart · reduced_motion.dart (función `isReducedMotion(context)`)
    start/widgets/
      start_screen.dart · start_compact_layout.dart · start_expanded_layout.dart · permission_message.dart
    listening/view_models/
      listening_view_model.dart               estado del micro, nivel (ValueListenable), on/off, ciclo de vida, dispositivo (HU-06)
    main/widgets/
      main_screen.dart                        Stack: área de juego + capa de aviso + chrome; elige layout; atajos (HU-10)
      main_compact_layout.dart · main_expanded_layout.dart
      noise_meter.dart                        número + barra + (HU-03) control de umbral
      main_controls.dart                      fila/columna de botones: micro, (HU-05) contador, (HU-10) pantalla completa, (HU-06) ajustes
      mic_toggle_button.dart
    playground/
      view_models/playground_view_model.dart  posee BallWorld, aplica nivel×sensibilidad, reacción de aviso (HU-03), inclinación (HU-07)
      view_models/ball_grab_controller.dart   (HU-07) punteros → agarrar/arrastrar/soltar/tocar vacío/reventar
      widgets/playground_view.dart            Ticker, LayoutBuilder → bounds, RepaintBoundary, ExcludeSemantics
      widgets/playground_painter.dart         drawRawAtlas sin asignaciones por frame
      widgets/ball_pointer_layer.dart         (HU-07) Listener multipuntero
      widgets/held_ball_gesture_recognizer.dart (HU-07) el dedo que sujeta una bola gana el gesto: la página no se desplaza
      skins/ball_skin.dart                    abstract: perfil físico, variantes, paintSprite(mood), fondo, nombre
      skins/ball_mood.dart                    (HU-03) enum {calm, angry}
      skins/sprite_atlas.dart                 rasteriza variantes×moods en un ui.Image por skin/DPR/brillo
      skins/ball_skins.dart                   registro id → skin (lista const)
      skins/color_ball_skin.dart              (HU-02)
      skins/face_ball_skin.dart · number_ball_skin.dart · eye_ball_skin.dart   (HU-08)
      skins/bubble_skin.dart                  (HU-09)
    alert/
      view_models/alert_view_model.dart       (HU-03) detector + mensaje + serie de avisos; (HU-04) sonido; (HU-05) contador
      widgets/alert_overlay.dart              (HU-03) mensaje animado + live region
      widgets/alert_counter.dart              (HU-05) contador + reinicio con diálogo
    classroom/
      view_models/classroom_mode_view_model.dart   (HU-10) pantalla completa + wakelock según escucha
      widgets/fullscreen_button.dart               (HU-10)
      widgets/fullscreen_shortcuts.dart            (HU-10) F, ⌃⌘F (macOS), F11 (Windows/Linux), Esc
      widgets/screen_on_warning.dart               (HU-10) aviso único si la pantalla no puede quedarse encendida
    settings/
      view_models/settings_view_model.dart    (HU-06) lectura/escritura de ajustes, lista de micros, restablecer
      widgets/show_settings.dart              función: hoja (compacto) o panel lateral (expandido)
      widgets/settings_panel.dart             contenido común con secciones
      widgets/settings_slider_row.dart        fila de slider con nombre, valor y unidad accesibles
      widgets/theme_picker.dart               (HU-06, lo llenan HU-08/09 vía registro)
      widgets/alert_sound_picker.dart         (HU-06 UI; HU-04 añade vista previa)
      widgets/microphone_picker.dart          (HU-06)
assets/
  sounds/shh_1.wav · shh_2.wav · beep.wav     (HU-04) WAV mono 44,1 kHz 16-bit
  fonts/Roboto-*.ttf                          (HU-01) solo se usa en web
ASSETS_LICENSES.md                            registro de licencias de sonidos, fuentes y arte (HU-01 crea; HU-04/08/09 añaden)
test/                                         espejo de lib/ + test/fakes/ (un fake por fichero)
integration_test/
  start_to_meter_test.dart                    (HU-01) flujo con micrófono falso
  settings_persistence_test.dart              (HU-06) shared_preferences real
vercel.json                                   (HU-11)
.github/workflows/ci.yml                      (HU-01; HU-11 añade el job deploy-web)
docs/guia-docentes.es.md · docs/teacher-guide.en.md   (HU-12)
```

Reglas que se comprueban en el PR (comandos de `flutter-architecture`):
- `cd lib && grep -rnE "import 'package:(flutter|material_ui|cupertino_ui)/" domain` → vacío.
- `grep -rn "data/services/" lib/ui` → vacío (la UI no importa services; los ViewModels los reciben por constructor desde `app/`). Excepción justificada: ninguna.
- Una clase por fichero (`grep -rcE ... | grep -vE ":(0|1)$"`; solo `StatefulWidget` + `State`).

Ponytail aplicado a la estructura:
- **Sin router**: `HomeSwitcher` cambia entre inicio y principal según el estado; Ajustes y diálogos son rutas modales del `Navigator`.
- **Sin Service de almacenamiento**: `SettingsRepository` usa `SharedPreferencesWithCache` directamente; los tests usan `InMemorySharedPreferencesAsync`. *ponytail: si aparece un segundo repositorio persistente, extraer `PreferencesStorage`.*
- **Sin interfaces abstractas para services**: los fakes hacen `implements` de la clase concreta. Única abstracción: `BallSkin`, porque tiene 5 implementaciones reales en v1.
- **`AppSettings` y los enums nacen completos en HU-02** (todos los campos ya están confirmados en el README). Así HU-03/04/06/08 no editan el modelo a la vez. No es especulativo: cada campo tiene su HU en v1.
- **`BallWorld` nace en HU-02 con vector de gravedad, ángulo de rotación e `impulseAll`**: los usan HU-03, HU-07, HU-08 y HU-09; meterlos después obligaría a cuatro HUs paralelas a editar el bucle de física.
- **Sin carpeta `config/`**: no hay URLs ni `--dart-define`.

---

## Flujo de datos y estado

```
MicrophoneService ──PCM16──▶ ListeningViewModel ──level (ValueListenable<double>)──▶ NoiseMeter
        ▲                         │  status (ChangeNotifier)                    ├──▶ PlaygroundViewModel ──▶ BallWorld ──▶ PlaygroundPainter
        │ start/stop/device       │                                             └──▶ AlertViewModel ──▶ SustainedThresholdDetector
AppLifecycleListener (MainScreen) ┘                                                    │  alertSerial, message, count
                                                                                       ├──▶ AlertOverlay (mensaje + live region)
SettingsRepository (ChangeNotifier<AppSettings>) ──▶ todos los ViewModels              ├──▶ PlaygroundViewModel.react() (salto + temblor + mood)
                                                                                       └──▶ AlertSoundPlayer (HU-04)
ClassroomModeViewModel ◀── ListeningViewModel.status ──▶ ScreenAwakeService / FullscreenService
```

- **ViewModels**: `ListeningViewModel`, `PlaygroundViewModel`, `AlertViewModel`, `SettingsViewModel`, `ClassroomModeViewModel`. Cada uno recibe solo lo que usa.
- **Nivel**: `ValueNotifier<double>` aparte del `ChangeNotifier` de estado, para que 20 actualizaciones/s no reconstruyan la pantalla; solo `NoiseMeter` (vía `ValueListenableBuilder`) y los ViewModels lo escuchan.
- **Frames**: `PlaygroundView` posee el `Ticker`; en cada tick llama `vm.tick(elapsed)` y el painter repinta con `repaint:` (sin `setState`, sin reconstruir widgets).
- **Ciclo de vida**: `MainScreen` registra `AppLifecycleListener(onHide: vm.pause, onShow: vm.resume)`; cubre segundo plano en móvil, pestaña oculta en web y ventana minimizada en escritorio.
- **Movimiento reducido efectivo** = `MediaQuery.disableAnimationsOf(context) || MediaQuery.reduceMotionOf(context) || settings.reduceMotion`, calculado en `isReducedMotion(context)` (ui/core) y pasado a los ViewModels desde los widgets (`vm.reducedMotion = …`).
- **Errores**: los services lanzan; los ViewModels los convierten en `ListeningStatus` con mensaje y "Reintentar". Ningún error interno llega a la UI.

---

## HU-01 · Nivel 0–100

### Captura (todas las plataformas: `record` en modo stream)
`MicrophoneService.start(deviceId)` → `AudioRecorder.startStream(RecordConfig(...))` con:
- `encoder: AudioEncoder.pcm16bits`, `sampleRate: 16000`, `numChannels: 1`.
- `autoGain: false`, `echoCancel: false`, `noiseSuppress: false` — **imprescindible**: en web
  `getUserMedia` activa el control automático de ganancia por defecto y aplanaría el nivel
  (todo sonaría igual de alto); en iOS/macOS `autoGain` además activa cancelación de eco.
- `audioRouteChange: AudioRouteChangeMode.stop` → si el micro desaparece, el stream termina y
  `onStopped` avisa; si no lo pidió la app → `ListeningStatus.disconnected` + "Reintentar".
- iOS: `IosRecordConfig(categoryOptions: [defaultToSpeaker, mixWithOthers, allowBluetooth])` (ver HU-04).
- Calcular el nivel desde el PCM (y no con `onAmplitudeChanged`) da **la misma fórmula en las 6
  plataformas** y se prueba con buffers sintéticos.

Estados (`ListeningStatus`) y cómo se detectan:
| Estado | Detección |
|---|---|
| `unsupported` | `isEncoderSupported(pcm16bits) == false` (web sin `mediaDevices`/AudioWorklet) |
| `denied` | `hasPermission()` → `false` (Android/iOS/macOS/web). Windows: `start` lanza por privacidad del SO → se muestra como `denied` con instrucciones de Windows |
| `noMicrophone` | `listInputDevices()` vacío o `start` lanza (Linux sin `parecord` cae aquí, con la instrucción de D3) |
| `disconnected` | `onStopped` no iniciado por la app |
| `micOff` / `paused` | interruptor del usuario / app oculta (se reanuda sola si estaba encendido) |

### Cálculo (`NoiseLevelMeter`, Dart puro, en el isolate principal)
```
para cada chunk PCM16 (Uint8List little-endian; copiar si el offset es impar):
  rms   = sqrt( Σ s² / n ) / 32768
  dbfs  = 20 · log10( max(rms, 1e-6) )                 // suelo −120 dBFS
  raw   = clamp( (dbfs − (−60)) / 50 · 100, 0, 100 )   // −60 dBFS → 0, −10 dBFS → 100
  dt    = duración del chunk (n / sampleRate)
  τ     = raw > level ? 0,08 s : 0,40 s                // sube rápido, baja despacio
  level = level + (raw − level) · (1 − e^(−dt/τ))
```
- Coste: ~1 600 muestras por chunk de 100 ms a 16 kHz → microsegundos; no bloquea la UI y no
  necesita isolate. *ponytail: si el perfilado muestra jank por el cálculo, moverlo a un isolate con `Isolate.run`.*
- Referencia de calibración aproximada: habla normal a 1 m ≈ −35/−30 dBFS (≈ 50–60), clase ruidosa
  ≈ −25 dBFS (≈ 70). El umbral por defecto 60 ≈ −30 dBFS. Se ajusta en la prueba manual de HU-01 si
  hace falta (cambiar las dos constantes, sin ajuste de usuario).
- *ponytail: sin calibración por dispositivo; techo: micrófonos con ganancias muy distintas dan
  niveles distintos con el mismo ruido. Mejora: offset en dB en Ajustes.*
- La UI anima la barra con una transición implícita de 120 ms entre muestras (fluido sin saltos).

### Privacidad (verificable)
- Los bytes PCM solo existen en el `Uint8List` del chunk; no se guardan ni se copian a otra estructura.
- CI: `! grep -rnE "HttpClient|package:http/|WebSocket|Socket\.connect|File\(|path_provider|writeAs(Bytes|String)" lib` (paso del job `test`).
- Android: **sin** `INTERNET` en `android/app/src/main/AndroidManifest.xml` (la plantilla solo lo pone en debug/profile; se deja así). macOS: **sin** `com.apple.security.network.client` en `Release.entitlements`. Web: CSP `connect-src 'self'`. El propio SO bloquea cualquier llamada de red accidental.

---

## HU-02 · Motor de física y render a 60 fps

### Motor propio (`BallWorld`, Dart puro)
- **Datos en estructura de arrays** con capacidad fija 250: `Float64List x, y, vx, vy, r, angle`, `Uint8List variant, flags` (pinned/popping). Cero asignaciones por frame.
- **Paso fijo** `h = 1/120 s` con acumulador; máximo 4 subpasos por frame (si el frame llega tarde se descarta el resto, sin espiral).
- **Integración** Euler semiimplícito (`v += g·h; p += v·h`). Se descarta Verlet: con lanzamientos (HU-07) e impulsos directos hace falta la velocidad explícita.
- **Colisiones** bola-bola con rejilla uniforme (celda = 2·r_max, `Int32List` de cabezas + siguientes, reconstruida cada paso: O(n)); 2 iteraciones de resolución por paso; corrección posicional del 80 % de la penetración; restitución 0,45 entre bolas, 0,35 contra paredes; fricción tangencial en suelo 0,985 por paso.
- **Gravedad** como vector `(gx, gy)` de módulo `g = 2,2 · altoÁrea px/s²` (comportamiento igual en cualquier tamaño). Dirección por defecto `(0, +1)`; los temas (`BallPhysicsProfile.gravityDirection`) y la inclinación (HU-07) la cambian.
- **Impulso por ruido**: en cada paso, a las bolas "apoyadas" (a < 1,5 px de la pared hacia la que apunta la gravedad y con velocidad hacia ella ≤ 30 px/s) se les fija `v = −ĝ · s`, con `s = nivel/100 · sensibilidad · v_max · aleatorio[0,7..1]` y `v_max = √(2·g·0,85·alto)` (a nivel 100 y 100 % llegan al ~85 % de la altura). Solo si `nivel > 5`.
- **Rotación**: `angle += (componente tangencial de v) / r · h` para que caras y ojos rueden (los temas que no ruedan ignoran el ángulo al pintar).
- **`impulseAll(vx, vy)`** para el salto del aviso (HU-03) y **`resize(w, h)`**: recoloca dentro del área y, en automático, añade/quita bolas.
- **Reposo**: si el micro está apagado o pausado y la energía cinética total < ε durante 0,5 s, `PlaygroundView` detiene el `Ticker` (0 % CPU) y lo reactiva al volver el nivel/gesto/redimensión.
- **Movimiento reducido**: `v_max` al 30 % de la altura (`√(2·g·0,30·alto)`), nivel con τ de subida 0,3 s (sin cambios bruscos), restitución 0,2.
- **Aleatoriedad** con `Random(seed)` inyectado → tests deterministas.

### Número de bolas (`ball_count.dart`, funciones puras)
```
A    = ancho × alto del área de juego (px lógicos)
r̄    = clamp( √A / 45, 14, 30 ) × profile.sizeFactor      // radio medio; cada bola r̄·[0,7..1,3]
max  = clamp( ⌊ 0,40·A / (π·r̄²·1,03) ⌋, 25, 250 )         // 1,03 = E[(r/r̄)²] de la variación
auto = clamp( round(0,6·max), 25, max )
```
Ejemplos: móvil 390×600 → r̄ 14, máx 147, auto 88 · tablet 1024×1200 → r̄ 24,6, máx 250, auto 150 ·
1920×960 → r̄ 29,5, máx 250, auto 150. Un valor manual guardado mayor que el máximo de la
pantalla actual se recorta a ese máximo (sin sobrescribir el guardado).

### Render
- **Un solo `CustomPainter`** con `canvas.drawRawAtlas(atlas, rstTransforms, rects, colors?, …)`: una llamada de dibujo para las 250 bolas en Skia/Impeller/CanvasKit. `Float32List` preasignados; el ángulo y la escala van en el RSTransform.
- **`SpriteAtlas`**: por skin rasteriza `variantes × moods` con `PictureRecorder` → `toImageSync` al radio máximo × `devicePixelRatio`. Se regenera solo al cambiar skin, brillo o DPR.
- `RepaintBoundary` alrededor del área de juego; `ExcludeSemantics` + `Semantics(label: "Animación decorativa…")` una sola vez (HU-02).
- **Vidrio sin desenfoque donde no hace falta**: el área de juego excluye los rectángulos del chrome (la franja del medidor y la barra de controles), así que bajo ellos solo hay fondo estático → `GlassSurface` sin `BackdropFilter` (relleno translúcido + borde). El desenfoque solo se usa en superficies que sí pasan sobre bolas en movimiento: la cápsula del aviso (2 s) y el panel lateral de ajustes. Motivo: `BackdropFilter` sobre contenido animado recalcula el blur en cada frame y es lo primero que rompe los 60 fps en gama media y en web.
- Medición obligatoria en el PR: `flutter run --profile`, DevTools Performance, 250 bolas, en un Android de gama media + Chrome; se documenta dispositivo, nº de bolas y p90 de frame.

---

## HU-03 · Detector de umbral sostenido

`SustainedThresholdDetector` (Dart puro, sin temporizadores: recibe el instante de cada muestra).

```
estado: aboveSince: Duration?, cooldownUntil: Duration, suppressedUntil: Duration
update(level, now, {threshold, sustain, cooldown}) → bool fired
  si now < suppressedUntil:            aboveSince = null; return false     // sonido del aviso sonando (HU-04)
  si level <= threshold:               aboveSince = null; return false
  aboveSince ??= now
  si now < cooldownUntil:              return false                         // en pausa: se acumula pero no dispara
  si now − aboveSince >= sustain:      cooldownUntil = now + cooldown; aboveSince = null; return true
  return false
reset()        → aboveSince = null (micro apagado, app oculta, alerta desactivada)
suppress(until)→ suppressedUntil = max(suppressedUntil, until)
```
- Lectura del criterio "no salta otro aviso hasta que pasa la pausa **y vuelven a cumplirse los 2 s seguidos**": tras disparar, `aboveSince` vuelve a `null`, así que hay que acumular 2 s nuevos; los que caen dentro de la pausa sí cuentan, pero el disparo no ocurre antes de que termine la pausa. Test explícito para ambos casos (por encima todo el rato → segundo aviso a los `max(cooldown, sustain)` s).
- "Por encima" es estricto (`level > threshold`).
- Reloj inyectado (`Duration Function() now`, por defecto un `Stopwatch`) → tests sin esperas reales.
- `AlertViewModel` lo alimenta con cada muestra de nivel solo si `status == listening` y `alertEnabled`; si no, `reset()`.
- Al disparar: `alertSerial++`, elige mensaje con `Random` inyectado (sin repetir el anterior), `playground.react()`, y (HU-04) sonido.

Control de umbral: en el propio medidor, un `Slider` de Material (0–100, `divisions: 100`) con
pista transparente y pulgar personalizado (marca del umbral), superpuesto a la barra de nivel.
Se reutiliza el widget del SDK por su teclado (flechas) y semántica
(`semanticFormatterCallback: "Umbral: N"`). El mismo valor se edita en Ajustes (HU-06): ambos
escriben en `SettingsRepository`.
Con la alerta desactivada (D7) la marca y su control siguen visibles y operables, atenuados al 60 % de opacidad (sigue ≥ 3:1: 5,69 claro / 7,09 oscuro sobre el vidrio),
con la etiqueta "Aviso desactivado" (también en su semántica: "Umbral: N, aviso desactivado").

Reacción de las bolas (`PlaygroundViewModel.react()`): mood `angry` durante la vida del mensaje
(2 s), `impulseAll` hacia arriba (contra la gravedad) a `v_max`, temblor del canvas 500 ms
(amplitud 6 px con caída lineal, 12 Hz, solo desplazamiento: sin cambios de luminancia). En
movimiento reducido: solo el cambio de mood. Detalle visual en `design.md`.
Cambiado en el plan 006 (HU-01): el mood `angry` ya no dura los 2 s del mensaje, sino desde el
aviso hasta que el nivel lleva 1 s seguido por debajo del umbral (`AlertUpset`, la misma regla que
la tristeza de las mascotas); con la alerta desactivada o sin escuchar, siempre `calm`. Un salto y
un temblor por aviso. Ver `specs/006-bolas-enfadadas/`.

Anuncio: el texto del mensaje en `Semantics(liveRegion: true)` (Android/web) y
`SemanticsService.sendAnnouncement(View.of(context), msg, dir, assertiveness: Assertiveness.assertive)`
en iOS/macOS/Windows/Linux (en Flutter 3.50 `announce` está deprecado). El contador (HU-05) no
se anuncia al subir: su semántica solo se lee al enfocarlo.

---

## HU-04 · Sonido

- `AlertSoundPlayer` con un `AudioPlayer` por grabación (3) en `PlayerMode.lowLatency`, fuentes `AssetSource`: cada clip queda precargado y suena sin esperar. `AlertViewModel` lo usa a través de `AlertSoundRepository` (vista → view model → repositorio → servicio, como el resto), que además absorbe los fallos de reproducción.
- **Formato**: WAV PCM 16-bit mono 44,1 kHz, normalizado a −1 dBFS de pico. WAV porque se
  reproduce en las 6 (AVPlayer de iOS/macOS **no** reproduce OGG, el formato original del pitido).
  El pitido (1,7 s) se recorta a ~0,6 s con fundido de salida de 30 ms ("pitido corto"); las
  modificaciones se anotan en `ASSETS_LICENSES.md`. Tamaño total < 200 KB.
  Comando de referencia: `ffmpeg -i in -ac 1 -ar 44100 -sample_fmt s16 [-t 0.6 -af afade=t=out:st=0.57:d=0.03] out.wav`.
- **iOS**: la sesión de audio la comparte con `record`. Se configura
  `AudioPlayer.global.setAudioContext(AudioContext(iOS: AudioContextIOS(category: playAndRecord, options: {defaultToSpeaker, mixWithOthers})))`
  para que sonar no interrumpa la captura ni salga por el auricular. **Riesgo a validar en
  dispositivo real** en HU-04 (DoD).
- **Web**: `AlertViewModel.unlockAudio()` → `AlertSoundPlayer.unlock()` se llama de forma síncrona en el `onPressed` de "Empezar a escuchar" (antes de
  cualquier `await` y de `ListeningViewModel.start()`; la UI nunca llama al service): reproduce las tres grabaciones a volumen 0 y las detiene (cada reproductor necesita su propio desbloqueo). Así Safari/Chrome consideran
  el audio activado por el gesto.
- **Silencio / volumen 0**: `play` envuelto en `try/catch`; un fallo nunca llega a la UI.
- **No retroalimentación**: `AlertViewModel` llama `detector.suppress(now + duración del sonido + 3 × NoiseLevelMeter.fallSeconds)` (≈ 1,2 s) al reproducir: el medidor tarda en bajar, y con 300 ms un fondo justo bajo el umbral volvía a disparar el aviso con el propio sonido (revisión del PR #11).
- **Vista previa**: `SettingsViewModel.selectSound(s)` guarda y reproduce (excepto "Sin sonido").

---

## HU-05 · Contador
`AlertViewModel.count` (int, solo memoria) sube en cada disparo real; `resetCount()` tras
confirmar en `showAdaptiveDialog` (Cupertino en Apple, Material en el resto). No se persiste.
Ubicación: ver `design.md` (barra de controles en compacto, franja superior en expandido).

---

## HU-06 · Ajustes y persistencia

### Modelo (`AppSettings`, creado completo en HU-02)
| Campo | Tipo | Defecto | Rango / valores | Clave |
|---|---|---|---|---|
| threshold | int | 60 | 0–100 | `nc.threshold` |
| sensitivity | double | 1.0 | 0,10–2,00 | `nc.sensitivity` |
| ballCount | int? | null (automático) | 25–250 | `nc.ballCount` |
| inputDeviceId | String? | null (predeterminado) | — | `nc.inputDeviceId` |
| alertEnabled | bool | true | — | `nc.alertEnabled` |
| alertSound | AlertSound | shh | shh/beep/none (`name`) | `nc.alertSound` |
| sustainSeconds | double | 2.0 | 0,5–10 (paso 0,5) | `nc.sustainSeconds` |
| cooldownSeconds | double | 5.0 | 0–30 (paso 1) | `nc.cooldownSeconds` |
| themeId | BallThemeId | fox (desde el plan 002, HU-01; antes colorBalls) | enum (`name`) | `nc.themeId` |
| reduceMotion | bool | false | — | `nc.reduceMotion` |
| language | AppLanguage | system | system/es/en | `nc.language` |
| foxSize | double | 0.30 (plan 002, HU-02) | 0,20–0,60 (paso 0,05) | `nc.foxSize` |
| animatedBackground | bool | true (plan 002, HU-04) | — | `nc.animatedBackground` |
| themeMode | AppThemeMode | system (plan 002, HU-05) | system/light/dark | `nc.themeMode` |
| starsEnabled | bool | true (plan 005, HU-02) | — | `nc.starsEnabled` |
| starIntervalMinutes | int | 5 (plan 005, HU-02) | 1–30 (paso 1) | `nc.starIntervalMinutes` |
| countdownEnabled | bool | false (plan 012, HU-01) | — | `nc.countdownEnabled` |
| countdownSeconds | int | 600 (plan 012, HU-02) | 60–5999 (1:00–99:59, paso 1) | `nc.countdownSeconds` |

- `AppSettings.fromMap` es tolerante campo a campo: tipo incorrecto, fuera de rango o enum
  desconocido → defecto de ese campo (no del objeto entero). Test por cada campo.
- Un `themeId` cuyo skin aún no existe en el registro se pinta con `colorBalls` sin perder el valor.

### Almacenamiento
`SharedPreferencesWithCache` (API nueva de `shared_preferences`, con lista `allowList` de las 11
claves): NSUserDefaults (iOS/macOS), SharedPreferences/DataStore (Android), `localStorage` (web),
fichero JSON en el directorio de soporte de la app (Windows/Linux). Escritura en cada cambio
(son 11 valores pequeños; sin debounce). `SettingsRepository.load()` se espera en `main()` antes
de `runApp` → sin parpadeo de valores por defecto.

### Selector de micrófono
| Plataforma | Cómo | Comportamiento |
|---|---|---|
| Web | `listInputDevices()` (enumerateDevices; etiquetas visibles tras conceder permiso) | Lista |
| Android | `listInputDevices()` (AudioDeviceInfo) | Lista |
| macOS / Windows / Linux | `listInputDevices()` (AVFoundation / MediaFoundation / `pactl`) | Lista |
| iOS | `record` no permite elegir (la ruta la decide el sistema: micro interno, auriculares, BT) | "Micrófono del sistema" + explicación |
Cambio en caliente: `ListeningViewModel.selectDevice(id)` → `stop()` + `start(id)` sin salir de la
pantalla. Si el id guardado no está en la lista al arrancar → predeterminado + aviso accesible
(banner con live region) y el ajuste guardado no se borra (si el micro vuelve, se usa).

### Panel
Hoja en compacto / panel lateral en expandido, con `PopScope`/Esc/botón cerrar; secciones y
controles en `design.md`. Sliders: `Slider.adaptive` con `semanticFormatterCallback` que incluye la
unidad ("Sensibilidad: 100 %", "Tiempo sostenido: 2 segundos"). Movimiento reducido propio:
`Switch.adaptive` con `value: sistema || propio` y `onChanged: null` si el del sistema está activo
(texto de ayuda "Activado por el sistema"). Idioma: `MaterialApp.locale` = `null` (Sistema) o
`Locale('es'|'en')`; `localeResolutionCallback` → `es*` → es, resto → en.

---

## HU-07 · Interacción

- `BallPointerLayer` = `Listener` (eventos crudos, no entra en la arena de gestos) bajo el chrome
  en el `Stack`: los controles están encima y son opacos al hit-test → siempre ganan.
- `BallGrabController` mantiene `Map<int pointer, _Grab(ballIndex, offset, VelocityTracker)>`:
  - **down** sobre una bola (búsqueda en la rejilla de `BallWorld.hitTest(x, y)`) → `pin(i)` y se guarda el desfase del agarre (sin saltar al centro).
  - **move** → `dragTo(i, p − offset)`; la bola fijada empuja a las demás en las colisiones (masa infinita).
  - **up** → `release(i, v)` con la velocidad del `VelocityTracker` del puntero, limitada a 4 000 px/s (800 px/s en movimiento reducido). Continuidad total entre arrastre y vuelo (velocity hand-off).
  - **tap en vacío** (down+up < 10 px y < 250 ms sin bola) → `kickGrounded(0,6·v_max)`.
  - Multitáctil: una entrada por `pointer` → varias bolas a la vez.
- **Inclinación** (`TiltService`, solo `!kIsWeb && (android || iOS)`): `accelerometerEventStream(samplingPeriod: SensorInterval.gameInterval)`, filtro paso bajo τ 0,15 s. `tilt_gravity.dart` convierte a coordenadas de pantalla:
  - La rotación de la interfaz (0/90/180/270°) la envía un `EventChannel` propio (`io.github.fortizfe.noisyclass/screen_rotation`): `ScreenRotationStreamHandler.kt` (rotación del display) y `ScreenRotationStreamHandler.swift` (`effectiveGeometry` en iOS 16+; en iOS 15, la notificación de orientación del dispositivo y una comprobación al acabar la animación de giro). Deducirla del acelerómetro fallaba cerca de 45° y en orientaciones que la app no permite. `TiltRepository` une acelerómetro y rotación para el view model. Tabla de 4 casos en unit tests; **se valida en un Android y un iPhone reales** (DoD).
  - Si la componente en el plano de la pantalla es < 0,35 g → se mantiene la dirección por defecto del tema (tablet plana sobre la mesa).
  - Se aplica solo la dirección; el módulo `g` no cambia.
  - Sin permisos: el acelerómetro no requiere permiso en Android ni `NSMotionUsageDescription` en iOS.
  - Movimiento reducido → inclinación desactivada.
- Con el tema Burbujas (`profile.popsOnTouch`), el *down* sobre una burbuja la revienta en lugar de agarrarla (HU-09).

---

## HU-08 / HU-09 · Modelo de temas

```
BallPhysicsProfile (domain, const)      gravityDirection: +1 abajo / −1 arriba · sizeFactor · rolls · popsOnTouch
BallSkin (ui, abstract)                 id · profile · variantCount · paintSprite(canvas, radius, variant, mood)
                                        · paintBackground(canvas, size, brightness)  [por defecto: nada → fondo del tema de la app]
                                        · label(AppLocalizations)
ball_skins.dart                          const lista [ColorBallSkin(), FaceBallSkin(), NumberBallSkin(), EyeBallSkin(), BubbleSkin()]
```
| Tema | sizeFactor | gravedad | rueda | revienta | variantes |
|---|---|---|---|---|---|
| Bolas de colores | 1,0 | abajo | no (brillo fijo) | no | 10 colores |
| Caras | 1,15 | abajo | sí | no | 6 expresiones × 6 colores |
| Números | 1,15 | abajo | no (número siempre derecho) | no | 10 (1–10) |
| Ojos | 1,1 | abajo | sí | no | 6 iris |
| Burbujas | 1,2 | arriba | no | sí | 3 tamaños de reflejo |

- Añadir un tema = un fichero de skin + una línea en `ball_skins.dart` + su nombre en los ARB.
  La física no cambia (abierto/cerrado).
- Cambio de tema: el área de juego hace un fundido de 250 ms (opacidad a 0 → cambia atlas y perfil → opacidad a 1); en automático se recalcula `max/auto` con el nuevo `sizeFactor`.
- **Burbujas**: con `gravityDirection = −1` el "suelo" es el techo y el impulso del ruido va hacia
  abajo, sin tocar el bucle (ya usa el vector de gravedad). Reventar: `BallWorld.respawn(i)` coloca
  la burbuja fuera del área por el borde opuesto a la gravedad (abajo) con velocidad hacia dentro;
  el total no cambia. Animación de reventado en el painter (anillo 180 ms; fundido 150 ms en
  movimiento reducido), con la burbuja ya respawneada en física.
- Contraste AA de los números: tabla de colores verificada en `design.md`.
- Sin golden tests en v1 (ver spec "Fuera de alcance"); los widget tests comprueban que cada skin
  pinta sin excepciones a varios tamaños/moods y que el selector expone `selected`.

---

## HU-13 · Tema Zorrito (añadido el 2026-12-08)

Un tema sin bolas: un zorrito kawaii dibujado en código que pasea feliz, hace gracias, llora mientras el ruido
supera el umbral tras un aviso y duerme con el micro apagado. Decisiones del usuario en
[HU-13](../../.hu/001-noisyclass-v1/HU-13-tema-zorrito.md); arte aprobado en el boceto del 2026-12-08.

- **Dominio (Dart puro, `lib/domain/fox/`)**
  - `FoxSadness`: triste desde `alertFired()`; sigue triste mientras el nivel esté por encima del umbral
    (`isOverThreshold`, la regla del medidor); vuelve a feliz tras `recoverySeconds` = 1 s seguido por debajo.
    Nunca triste con el aviso apagado o sin escuchar.
  - `FoxBrain`: actividad (`FoxActivity`: paseando, gracia, triste, dormido), posición en su pista (0–1) y
    sentido. Una gracia (`FoxTrick`) cada 20–40 s al azar, nunca la misma dos veces seguidas; tocarlo lanza
    una si pasea. Con movimiento reducido solo el saludo. La duración de cada gracia la da la UI (tokens).
- **View model (`lib/ui/fox/view_models/`)**
  - `FoxViewModel` (no notifica: un `frame` como las bolas) une el cerebro al micro (`ListeningViewModel`), al
    aviso (`AlertViewModel.alertSerial`, umbral, aviso on/off) y al tamaño del área. Calcula cada frame un
    `FoxPose` (salto, aplastamiento, sentado y orejas suavizados con τ 120 ms, cola, ojos, boca, patita,
    lágrimas, corazón, "z", respiración y el temblor del aviso).
  - El temblor se comparte con las bolas: `alertShakeOffset` (`lib/ui/alert/alert_shake.dart`).
  - Tamaño: 30 % del alto del área, entre 120 y 320 px lógicos (`AppSpacing.fox*`). Desde el plan 002 (HU-02) es el ajuste "Tamaño del zorrito" (20–60 %, mínimo 80 px, sin tope): ver `specs/002-zorrito-mejoras/plan.md`.
- **Vista (`lib/ui/fox/widgets/`)**
  - `FoxDrawing` dibuja el boceto aprobado (caja 200 × 212, suelo abajo) con `Canvas`.
  - `FoxPainter` repinta con `frame`; `FoxView` tiene el ticker (siempre en marcha mientras se ve: el zorrito
    nunca está quieto), el toque y la etiqueta decorativa.
  - `FoxPreviewPainter` en el selector de temas.
- **Integración**
  - `BallThemeId.fox`: el ajuste se guarda como los demás temas.
  - `MainScreen` cambia `PlaygroundView` ↔ `FoxView` con un fundido (`themeSwap*`).
  - `ThemeCard` recibe etiqueta y vista previa (sirve a bolas y zorrito).
  - Con el zorrito, `AnimationSettingsSection` oculta sensibilidad y número de bolas.
  - El aviso no cambia: `AlertViewModel` sigue llamando a `PlaygroundViewModel.react()`, sin efecto visible
    porque las bolas no se ven.
- **Rendimiento**: medido en profile en macOS (1440 × 900 lógicos, @2x): p99 6,4 ms y 3 de 1.538 frames
  por encima de 16,7 ms (`integration_test/pet_performance_test.dart`).

## HU-10 · Modo aula

`FullscreenService` (una clase, ramas internas por plataforma — no tres clases):
| Plataforma | Entrar / salir | Estado |
|---|---|---|
| Web | `document.documentElement.requestFullscreen()` / `document.exitFullscreen()` (vía `web_fullscreen.dart` con export condicional) | `fullscreenchange`; `document.fullscreenEnabled == false` (Safari de iPhone) → botón oculto |
| macOS / Windows / Linux | `windowManager.setFullScreen(bool)` | `WindowListener.onWindowEnterFullScreen/LeaveFullScreen` (también si se usa el botón verde o el menú de macOS) |
| Android / iOS | `SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky)` / `edgeToEdge` | estado propio; el gesto del sistema muestra las barras sin salir |

- Atajos (`CallbackShortcuts` en `MainScreen`): `F` (todas con teclado), `⌃⌘F` (macOS; además el menú "Ver → Pantalla completa" de la plantilla), `F11` (Windows/Linux). En web, `F11` es la pantalla completa del navegador y no se puede interceptar; el botón y `F` usan la API de elemento. `Esc` sale (en web lo hace el navegador; se sincroniza por `fullscreenchange`). Si hay una hoja/diálogo abierto, `Esc` la cierra primero (la ruta modal consume el `DismissIntent`).
- `window_manager` en `main.dart` solo en escritorio: `ensureInitialized()` + `setMinimumSize(Size(420, 600))`.
- `ClassroomModeViewModel` escucha `ListeningViewModel.status`: `listening` → `ScreenAwakeService.enable()`; cualquier otro (micOff, paused, error) → `disable()`. En web, tras `enable()` se comprueba `WakelockPlus.enabled`; si es `false`, se muestra **una vez por sesión** un aviso accesible ("Este navegador no puede mantener la pantalla encendida").

---

## HU-11 · Vercel

**Integración elegida: CLI con `--prebuilt` desde GitHub Actions**, con despliegues Git de Vercel desactivados (`"git": {"deploymentEnabled": false}`).
- Rechazada la integración Git de Vercel: su imagen de build no trae Flutter (habría que instalarlo en cada build, ~3 min) y desplegaría antes de que pase la CI, incumpliendo "cuando la CI pasa".
- Job `deploy-web` (needs: `test`, `integration`, `build`): descarga el artefacto `build/web`, `npm i -g vercel@latest`, `vercel pull --yes --environment=preview|production`, `vercel build [--prod]` (proyecto "Other", `outputDirectory: build/web`, sin comando de build), `vercel deploy --prebuilt [--prod]`. En PR, el job aparte `preview-comment` (`needs: deploy-web`, sin checkout) publica la URL (output `url` de `deploy-web`) con `gh pr comment --edit-last --create-if-none` (un único comentario que se actualiza; revisión del PR #4). Producción (`--prod`) solo desde `main`: `push` a `main` o `workflow_dispatch` sobre `main` para redesplegar en una emergencia (`if: github.ref == 'refs/heads/main'`; un dispatch sobre otra rama no despliega). `VERCEL_TOKEN`/`ORG_ID`/`PROJECT_ID` solo en el `env` de los pasos de build y deploy; `checkout` con `persist-credentials: false`; `set -o pipefail` en el deploy (revisión del PR #2).
- PRs de forks: no hay secretos → el job se salta (`if: github.event.pull_request.head.repo.full_name == github.repository`).
- Secretos (solo en GitHub, nunca en el repo): `VERCEL_TOKEN` (token con alcance solo al equipo del proyecto), `VERCEL_ORG_ID`, `VERCEL_PROJECT_ID`, y `VERCEL_AUTOMATION_BYPASS_SECRET` (D4). Los crea el usuario. `permissions:` mínimos por job (`contents: read` en `deploy-web`; `pull-requests: write` solo en `preview-comment`, que no instala paquetes).
- **Smoke test** (paso tras el deploy, con cabecera `x-vercel-protection-bypass`, D4): `tool/smoke_test_web.sh <url>`: `/` y `/ruta/inexistente` devuelven el `index.html` (reescritura SPA); `/flutter_bootstrap.js`, `/main.dart.js`, `/canvaskit/canvaskit.wasm`, `/canvaskit/chromium/canvaskit.wasm`, `/assets/AssetManifest.bin.json` y el worklet de `record` dan 200 y no `text/html`; un fichero inexistente (`/fonts/…`) da 404; y `/` lleva CSP, Permissions-Policy, Referrer-Policy, nosniff y COOP. En producción hay una segunda pasada **sin** bypass contra los dominios de producción del proyecto (API de Vercel), que deben ser públicos. La verificación de red en navegador (DevTools → Network, sin dominios de terceros) se documenta a mano en el PR (DoD).

`vercel.json` (raíz):
```json
{
  "$schema": "https://openapi.vercel.sh/vercel.json",
  "git": { "deploymentEnabled": false },
  "framework": null,
  "buildCommand": "",
  "outputDirectory": "build/web",
  "installCommand": "",
  "rewrites": [{ "source": "/((?!.*\\.).*)", "destination": "/index.html" }],
  "headers": [
    { "source": "/(.*)", "headers": [
      { "key": "Content-Security-Policy", "value": "default-src 'self'; script-src 'self' 'wasm-unsafe-eval'; style-src 'self' 'unsafe-inline'; img-src 'self' data: blob:; font-src 'self' data:; connect-src 'self'; media-src 'self' data: blob:; worker-src 'self' blob:; manifest-src 'self'; object-src 'none'; base-uri 'self'; form-action 'none'; frame-ancestors 'none'" },
      { "key": "Permissions-Policy", "value": "microphone=(self), fullscreen=(self), screen-wake-lock=(self), camera=(), geolocation=(), accelerometer=(), gyroscope=(), magnetometer=(), payment=(), usb=()" },
      { "key": "Referrer-Policy", "value": "no-referrer" },
      { "key": "X-Content-Type-Options", "value": "nosniff" },
      { "key": "Cross-Origin-Opener-Policy", "value": "same-origin" }
    ]}
  ]
}
```
Notas: `'wasm-unsafe-eval'` lo necesita CanvasKit; `'unsafe-inline'` en estilos lo necesita el motor web (inserta `<style>`); el worklet de captura de `record` se carga desde `assets/packages/record_web/...` (mismo origen); `no_sleep.js` de `wakelock_plus` también es local. Las reescrituras de Vercel no afectan a ficheros que existen, y solo se reescriben rutas sin extensión: un fichero que falta da 404 (no `index.html`). Sin regla de `Cache-Control`: Vercel ya sirve los estáticos con `max-age=0, must-revalidate`. HSTS lo añade Vercel.
El implementador verifica en la preview que no hay violaciones CSP en la consola; si una aparece, se documenta y se ajusta la directiva mínima.

**Sin peticiones a terceros desde Flutter web** (además de la CSP):
- `flutter build web --release --no-web-resources-cdn` (CanvasKit local, no gstatic).
- La fuente **Roboto se empaqueta** como familia `Roboto` en `pubspec.yaml`: el motor CanvasKit descarga Roboto de `fonts.gstatic.com` si no la encuentra en el manifiesto (comprobado en el código del motor de 3.50.1).
- `web/flutter_bootstrap.js` propio con `config: { fontFallbackBaseUrl: "/fonts/" }`: si algún glifo no está en Roboto, el motor pide la fuente de reserva al propio dominio (404 inocuo) y no a Google. La app no usa emoji en texto (las caras se dibujan).
- No se pasa `--pwa-strategy` (deprecado); el service worker que genere Flutter queda bajo `worker-src 'self'`.

---

## Configuración nativa por plataforma

| Plataforma | Cambios (todos en HU-01 salvo que se indique) |
|---|---|
| Android | `RECORD_AUDIO` lo añade el manifiesto de `record` (verificar en el merged manifest); **no** añadir `INTERNET` a `src/main`. El diálogo de permiso es el del sistema, con su texto fijo (D2): la explicación está en la pantalla de inicio. `android:label` "NoisyClass". Sin permisos de sensores (HU-07). Atrás predictivo: `android:enableOnBackInvokedCallback="true"` (HU-06, para `PopScope`). |
| iOS | `Info.plist`: `NSMicrophoneUsageDescription` (base EN) + `es.lproj/InfoPlist.strings` y `en.lproj/InfoPlist.strings`; `CFBundleLocalizations` = [en, es] (requisito de `gen-l10n` en iOS); `CFBundleDisplayName` "NoisyClass"; `UIRequiresFullScreen` no se toca. Sin modos de fondo (se deja de escuchar en segundo plano). |
| macOS | `Info.plist`: `NSMicrophoneUsageDescription` + `InfoPlist.strings` es/en; `DebugProfile.entitlements` y `Release.entitlements`: `com.apple.security.device.audio-input = true`; **Release sin** `com.apple.security.network.client` (Debug conserva `network.server` de la plantilla para el depurador). Tamaño mínimo vía `window_manager` (HU-10) — hasta entonces el de la plantilla. |
| Windows | Nada en el runner. Permiso de micrófono: Configuración → Privacidad → Micrófono → "Permitir que las aplicaciones de escritorio accedan" (texto en el mensaje de denegado). Tamaño mínimo vía `window_manager` (HU-10). |
| Linux | Runtime: `pulseaudio-utils`, `ffmpeg`, GStreamer good plugins (README). `linux/runner/my_application.cc`: título "NoisyClass" e icono con `gtk_window_set_icon_from_file` (D6). |
| Web | `web/index.html`: `<title>`, `lang` (se actualiza desde la app no es necesario), meta descripción; `web/flutter_bootstrap.js` propio (fontFallbackBaseUrl); `web/manifest.json` nombre/colores. HTTPS lo pone Vercel; en local `flutter run -d chrome` usa `localhost` (contexto seguro). |

Textos de uso del micrófono (iOS/macOS):
- ES: "NoisyClass usa el micrófono solo para medir el nivel de ruido. No graba ni envía ningún sonido."
- EN: "NoisyClass uses the microphone only to measure the noise level. It never records or sends any sound."

---

## CI — `.github/workflows/ci.yml`

Disparadores: `pull_request` y `push` a `main`; `concurrency` por rama con `cancel-in-progress`.
Flutter fijado: `subosito/flutter-action@v2` con `flutter-version: 3.50.1`, `channel: stable`, `cache: true`.

| Job | Runner | Pasos |
|---|---|---|
| `test` | ubuntu-latest | `flutter pub get` · `dart format --output=none --set-exit-if-changed lib test integration_test` · `flutter analyze --fatal-infos --fatal-warnings` · grep de red/privacidad (HU-01) · `flutter test --coverage` · puerta de cobertura ≥ 80 % (awk sobre `coverage/lcov.info` excluyendo bloques `SF:lib/l10n/`; sin dependencias) |
| `integration` | ubuntu-latest | deps de Linux + `xvfb-run flutter test integration_test -d linux` (services falsos; `shared_preferences` real en HU-06) |
| `build` (matriz) | web/android/linux: ubuntu · windows: windows-latest · macos/ios: macos-latest | web: `flutter build web --release --no-web-resources-cdn` + `upload-artifact build/web` · android: `actions/setup-java` 17 + `flutter build apk --release` (firma debug de la plantilla; sin firma de tienda) · linux: apt deps + `flutter build linux --release` · windows: `flutter build windows --release` · macos: `flutter build macos --release` · ios: `flutter build ios --release --no-codesign` |
| `deploy-web` | ubuntu-latest | (HU-11) ver arriba |

- Cobertura: el umbral se aplica sobre `lib/` salvo `lib/l10n/` (generado) y `lib/main.dart`. Los
  adaptadores de plugins son finos y se cubren con tests que usan sus clases de plataforma falsas
  cuando el paquete las ofrece; si no, quedan fuera del 20 % restante. No se excluyen más ficheros
  sin anotarlo en el PR.
- Los checks obligatorios para la protección de `main` (D5, la configura `flutter-platform-agent` con `gh api`): `test`, `integration`, `build (web|android|linux|windows|macos|ios)`.
- `actionlint` en local antes de subir el workflow (no es un job).
- *ponytail: matriz de 6 builds en cada PR (~10–15 min en macOS). Techo: minutos de Actions si el repo deja de ser público. Mejora: builds de macOS/iOS/Windows solo en `main` o con label.*

---

## Estrategia de tests (Test-First en cada HU)

| Capa | Qué | Herramienta / fake |
|---|---|---|
| Unit (Dart puro) | `NoiseLevelMeter` (silencio, tono −20 dBFS, saturación, suavizado, chunk impar), `SustainedThresholdDetector` (todos los casos de HU-03 + supresión HU-04), `BallWorld` (impulso, colisiones sin atravesar, límites, reposo, resize, gravedad invertida, pin/drag/release, respawn), `ball_count`, `tilt_gravity` (tabla de 4 rotaciones + plano), `AppSettings.fromMap` (cada campo corrupto) | `test`, `Random(seed)`, reloj inyectado |
| Unit (ViewModels/repos) | `ListeningViewModel` (todos los estados, on/off, pausa/reanudación, desconexión, cambio de dispositivo), `AlertViewModel` (disparo, mensaje sin repetir, contador, sonido, alerta off), `SettingsRepository` (defaults, persistencia, reset), `ClassroomModeViewModel` (wakelock según estado, aviso web una vez), `BallGrabController` | fakes en `test/fakes/` (`FakeMicrophoneService implements MicrophoneService`, `FakeAlertSoundPlayer`, `FakeScreenAwakeService`, `FakeFullscreenService`, `FakeTiltService`), `InMemorySharedPreferencesAsync` |
| Widget | Cada pantalla × {compacto 390×844, expandido 1280×800} × estados; textScaler 2.0 sin overflow; semántica (medidor, umbral, contador, aviso live region, área decorativa excluida); teclado (Tab/Enter/Espacio/flechas/Esc/F); multitáctil simulado (`tester.createGesture` ×2); guías `androidTapTargetGuideline`, `iOSTapTargetGuideline`, `labeledTapTargetGuideline`, `textContrastGuideline` en cada pantalla | `flutter_test` |
| Integration | Inicio → permiso (fake) → medidor sube con PCM sintético; persistencia real de ajustes tras reiniciar la app | `integration_test` en Linux (CI) y en local por plataforma |
| Manual (documentado en el PR) | Diálogos de permiso del sistema, indicador de micro del SO al apagar, 60 fps en perfil, inclinación real, sonido en iPhone con captura activa, pantalla completa por plataforma, red en DevTools | — |

Helpers compartidos: `test/helpers/pump_app.dart` (envuelve con `MaterialApp`, l10n, tema y
providers falsos; parámetros `size` y `textScale`). Se crea en HU-01 y lo reutilizan todas.

---

## Rendimiento: presupuesto por frame (16,6 ms)
- Física 250 bolas, 2 subpasos × 2 iteraciones con rejilla: objetivo < 2 ms en gama media (medir).
- Render: 1 `drawRawAtlas` + chrome estático: < 3 ms raster.
- Sin `BackdropFilter` sobre contenido animado salvo cápsula del aviso (2 s) y panel de ajustes abierto.
- Nivel: ~10–20 Hz, sin reconstruir la pantalla.
- *ponytail: si web/CanvasKit no llega a 60 fps con 250, primer paso bajar el tope automático en web (no el manual); después evaluar `--wasm`.*

---

## Riesgos
| Riesgo | Mitigación |
|---|---|
| iOS: reproducir el aviso interrumpe la captura o suena por el auricular | `AudioContextIOS(playAndRecord, defaultToSpeaker, mixWithOthers)`; prueba en dispositivo en HU-04 |
| Linux sin `parecord`/`ffmpeg` | Mensaje con instrucción (D3); README |
| Nivel distinto entre dispositivos | Constantes en un sitio; ajuste en la prueba manual; calibración fuera de v1 |
| Rotación de la interfaz mal leída (iOS 15 sin `effectiveGeometry`) | Canal nativo con comprobación tras la animación de giro; validación en dispositivo real (T07.6) |
| CSP bloquea algo del motor web | Verificar consola en la preview; ajustar la directiva concreta |
| Conflictos de merge en ficheros compartidos (ARB, `dependencies.dart`, `main_controls.dart`) | Bloques por HU; orden de merge en `tasks.md`; rebase antes de pedir review |

## Alternativas descartadas (una línea cada una)
- Calcular nivel con `onAmplitudeChanged` de `record`: cada plataforma lo calcula a su manera; el PCM da una fórmula única.
- Media del espectro FFT (como la referencia): más coste y menos intuitivo que RMS→dBFS para un medidor de nivel.
- Medidor vertical en expandido: dos widgets distintos; uno horizontal largo en la franja superior se lee igual desde el fondo.
- Una clase de pantalla completa por plataforma con interfaz común: tres ficheros para unas 40 líneas.
- `Flame`: ver Paquetes.
- Persistir el contador: la HU lo prohíbe.
