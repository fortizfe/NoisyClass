# Plan 012 — Cuenta atrás: diseño visual y de interacción

Base: propuesta C, «Cinta por tramos», del lienzo
(<https://claude.ai/artifact/Xp4NwVSBhxoosAbtJfgriX>, `PropuestaC.dc.html`).
Amplía `specs/001-noisyclass-v1/design.md` (ya actualizado). Decisiones
técnicas: `plan.md`. Hechos con `flutter-design`, `apple-design` y
`emil-design-eng`.

## HU-01 — Activar la cuenta atrás y verla correr

### 1. Anatomía
```
expandido (≥ 840), dentro de la franja, bajo la barra del ruido
╭──────────────────────────────────────────────────────────────────────────────╮
│ 42  de 100          (Avisos 2 ↺) (★ Estrellas 1 ↺) │ [🎤] [⛶] [⚙]            │
│     Nivel de ruido                                                           │
│ ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓│ Umbral 60 ┃│░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░ │  MeterTrack (48)
│ ⏱  ▒▒▒ ▒▒▒ ▒▒▒ ▒▒███ ███ ███ ███ ███ ███ ███               ╭─────────╮      │  fila de 48
│                                                           │  06:30  │      │
│                                                           ╰─────────╯      │
╰──────────────────────────────────────────────────────────────────────────────╯
 ⏱ icono 22 · 12 · cinta (Expanded) · 12 · tiempo   ▒ pasado (spent) · █ queda (fase)

compacto (< 840), dentro de la tarjeta del medidor
╭────────────────────────────────╮
│ Nivel de ruido             42  │
│ ▓▓▓▓▓▓▓▓[Umbral 60┃]░░░░░░░░░░ │  MeterTrack (48)
│ ▒▒ ▒▒ ▒▒ ▒█ ██ ██ ██ ██  (06:30)│  fila de 48, sin reloj
╰────────────────────────────────╯
```
| Pieza | Expandido | Compacto | Token |
|---|---|---|---|
| Fila | 48 de alto (la diana del tiempo; ver §8) | 48 | `AppSpacing.minTarget` |
| Reloj | `Icons.timer_outlined`, 22, color de fase, decorativo | — (no hay) | `AppSpacing.controlIcon` |
| Hueco reloj–cinta y cinta–tiempo | 12 | 8 (cinta–tiempo) | `AppSpacing.sm` / `AppSpacing.xs` |
| Tramo | alto 12, radio 6 | alto 8, radio 4 | `countdownSegmentExpanded` / `countdownSegmentCompact` |
| Entre tramos | 6 | 3 | `countdownSegmentGapExpanded` / `countdownSegmentGapCompact` |
| Tiempo: cápsula | borde 2 px del color de fase, relleno del color de fase al 8 %, relleno interior 12 × 4, alto mínimo 32, radio alto/2 | igual | `countdownPillBorder`, `AppColors.countdownPillFillOpacity`, `AppSpacing.sm` / `xxs` |
| Tiempo: texto | `counterExpanded` (24/28 w700, tabular), color de fase | `counterCompact` (17/22 w600, tabular) | escala ≤ 130 % (`numberMaxTextScale`) |
| Icono de pausa (solo en pausa) | `Icons.pause_rounded`, tamaño de la línea del texto, color de fase, 4 antes del número | igual | `AppSpacing.xxs` |

- La fila tiene el mismo margen a cada lado que la barra del ruido (13,5 px,
  `ThresholdSlider.inset`): en compacto la cinta empieza alineada con la
  barra; en expandido empieza el reloj. El tiempo acaba donde acaba la
  barra.
- 10 tramos iguales siempre, de izquierda (lo primero que pasa) a derecha.
  El tramo en curso se vacía **de izquierda a derecha**: su parte izquierda
  ya es gris y su parte derecha sigue en color.
- El tiempo y la cinta están centrados en vertical en la fila.

### 2. Color (contraste WCAG 2.x medido con el color resultante)
Vidrio = `glass` sobre el lienzo (`#FCFCFD` claro / `#161618` oscuro); alto
contraste = vidrio sólido (`#FFFFFF` / `#1C1C1E`). La franja nunca está sobre
las bolas.

| Fase | Cuándo | Claro | Oscuro | Token |
|---|---|---|---|---|
| Verde | quedan más de la mitad (2·s > d) | `#1E7B34` | `#30D158` | `countdownGreen` |
| Ámbar | ≤ 50 % | `#A84B00` | `#FF9F0A` | `countdownAmber` |
| Rojo | ≤ 20 % | `#D70015` | `#FF6961` | `over` (el rojo de la app; HU-03 lo pide) |
| Pasado / agotada | lo que ya pasó; agotada, todo | `#8E8E93` | `#6C6C70` | `countdownSpent` |

| Contraste (claro / oscuro) | Verde | Ámbar | Rojo | Pasado |
|---|---|---|---|---|
| Tramo sobre vidrio (≥ 3) | 5,20 / 8,94 | 5,58 / 8,79 | 5,25 / 6,41 | 3,18 / 3,46 |
| Tramo sobre vidrio sólido (≥ 3) | 5,33 / 8,42 | 5,72 / 8,28 | 5,38 / 6,03 | 3,26 / 3,25 |
| Texto sobre la cápsula (relleno al 8 %) (≥ 4,5) | 4,68 / 7,86 | 4,98 / 7,71 | 4,55 / 5,78 | — |

- El verde del lienzo (`#248A3D`) da 4,29:1 como texto sobre el vidrio: no
  llega; por eso `#1E7B34`. El ámbar del lienzo (`#B25000`) da 4,54 sobre la
  cápsula, justo en el límite; `#A84B00` deja margen.
- Agotada: tramos y borde en `countdownSpent`, texto «00:00» en
  `labelSecondary` (5,01 / 6,96 sobre la cápsula gris).
- La fase nunca solo por color: se cuentan los tramos que quedan y el tiempo
  se lee; el lector dice el estado en palabras.

### 3. Estados
| Estado | Cinta | Tiempo | Lector de pantalla |
|---|---|---|---|
| Apagada (por defecto) | no está, no deja hueco | — | — |
| Parada | 10 tramos en verde | «10:00» en verde | «Cuenta atrás parada: 10 minutos» |
| En marcha | pasados en gris, en curso vaciándose, el resto en el color de fase | `mm:ss` en el color de fase | «Cuenta atrás en marcha: quedan 6 minutos 30 segundos» |
| En pausa | congelada | ⏸ + `mm:ss` en el color de fase | «Cuenta atrás en pausa: quedan 6 minutos 30 segundos» |
| Agotada | 10 tramos grises | «00:00» en `labelSecondary`, borde gris | «Cuenta atrás terminada» |

El latido rojo de 15 s antes de «agotada» es de HU-03.

### 4. El control (al tocar el tiempo)
```
expandido: popover bajo la franja, borde derecho con el del tiempo
                                         ╭──────────────────────────────╮
                                         │ Cuenta atrás                 │ headline, cabecera
                                         │                              │ (HU-02: minutos : segundos)
                                         │ ╭──────────╮ ╭─────────────╮ │
                                         │ │ Empezar  │ │ ↺ Reiniciar │ │ CapsuleButton · LabeledControlButton
                                         │ ╰──────────╯ ╰─────────────╯ │
                                         ╰──────────────────────────────╯
compacto: hoja inferior con el mismo contenido, a su alto, en la zona del pulgar
```
- Ancho del popover 320 (`AppSpacing.countdownControlWidth`), vidrio
  flotante (`GlassSurface(floating: true)`, radio `AppRadii.panel`), relleno
  16. Arriba, 8 bajo la franja: **nunca tapa la barra del ruido**.
- Hoja (compacto): vidrio flotante con margen 16, radio 24, atenuación
  `scrim`, se arrastra para cerrar. Se ajusta al contenido; con texto al
  200 % se desplaza por dentro.
- Botón principal según el estado: **Empezar** (parada o agotada), **Pausar**
  (en marcha), **Seguir** (en pausa). Actúa y cierra el control.
- **Reiniciar**, en cualquier estado: `ConfirmDialog` «¿Reiniciar la cuenta
  atrás?» — «Cancelar» / «Reiniciar» (no destructivo, como el de las
  estrellas). Confirmar: parada con la duración completa y el control se
  cierra. Cancelar: nada cambia y el control sigue abierto.
- Con texto grande los dos botones pasan a dos líneas (`Wrap`), nunca se
  cortan.
- Se cierra con Esc, un toque fuera o atrás (Android/iOS). El foco vuelve al
  tiempo.

### 5. Teclado y lector de pantalla
- El tiempo es un botón enfocable (`Pressable`, anillo `focusRing`), tras la
  pastilla del umbral en el orden de Tab. Intro o Espacio abren el control.
- En el control, el foco empieza en el botón principal; Tab recorre
  principal → Reiniciar; Esc cierra.
- El nodo del tiempo dice el estado y lo que queda (§3), con plurales y
  concordancia («queda 1 minuto 30 segundos», «quedan 45 segundos»), y la
  pista «abrir los controles». **No es una región viva**: no se anuncia cada
  segundo. La cinta y el reloj son decorativos.
- Dianas: el tiempo ocupa toda la fila de 48 de alto y al menos 48 de ancho.

### 6. Movimiento
| | Normal | Movimiento reducido |
|---|---|---|
| Tramo en curso | se vacía de forma continua (10 veces por segundo: `MotionTokens.countdownTick`, 100 ms) | a pasos de ¼ de tramo (cada 15 s a 10:00) |
| Cambio de fase | instantáneo, en el cambio de segundo | igual |
| Aparecer / desaparecer la cinta (interruptor) | `AnimatedSize` 200 ms ease-out (`fade`) | sin animación |
| Abrir el popover | fundido + escala 0,96 → 1 desde arriba a la derecha, 200 ms, `pressCurve` (un solo fundido: la ruta no añade el suyo) | solo fundido |
| Abrir la hoja | `sheet` (como Ajustes) | sin animación |
| Tiempo al pulsar | `Pressable` (escala 0,96) | atenuación |

Sin destellos: ningún cambio de luminancia repetido (el latido es HU-03).

### 7. Texto grande (hasta 200 %)
Las cifras del tiempo crecen como mucho al 130 % (expandido: 28 × 1,3 + 4 + 8
≈ 49, la fila crece 1 px). El resto del texto (control, lector) hasta el
200 %. Nada se corta ni se solapa; si la franja no cabe, la pantalla se
desplaza como hoy (`PlayAreaScrollView`).

### 8. Layouts y alto
- Expandido: la fila va dentro de la franja, bajo `MeterTrack`, a todo su
  ancho. La franja crece **48 px** (116 → 164 a 1376 × 768, texto al 100 %).
- Compacto: dentro de la tarjeta de cristal, bajo `MeterTrack`. Las bolas
  pierden esos 48 px y nada más.
- Apagada: la fila no existe; la franja y la tarjeta miden lo de hoy.
- Fila de 48 (diana de 48) confirmada por el usuario el 2026-12-13 en lugar
  de «crece como mucho ~28 px» (P1 de `plan.md`).
