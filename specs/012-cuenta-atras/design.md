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

## HU-02 — Elegir la duración

### 9. El control con los selectores
```
expandido: popover de 320 (relleno 16 → 288 útiles)
╭──────────────────────────────╮
│ Cuenta atrás                 │ titleMedium, cabecera
│                              │ 16
│   Minutos         Segundos   │ footnote, labelSecondary, centrados
│ (−)  10  (+)  :  (−)  00 (+) │ ControlButton 48 · valor · ControlButton 48
│                              │ 16
│ ╭──────────────────────────╮ │
│ │         Aplicar          │ │ CapsuleButton, a todo el ancho
│ ╰──────────────────────────╯ │ (solo parada, en pausa o agotada)
│ ╭──────────╮ ╭─────────────╮ │ 8
│ │ Empezar  │ │ ↺ Reiniciar │ │ como en HU-01
│ ╰──────────╯ ╰─────────────╯ │
╰──────────────────────────────╯
compacto: el mismo contenido en la hoja (360 de ancho → 296 útiles)
```
| Pieza | Valor | Token |
|---|---|---|
| Botones − / + | círculo de 48, icono 22 (`remove_rounded` / `add_rounded`), color `accent`; en el límite, `disabledOpacity` | `ControlButton` (`AppSpacing.minTarget`, `controlIcon`) |
| Valor | dos cifras («01»–«99», «00»–«59»), `counterExpanded` (24/28 w700, tabular), `label`, ancho fijo = ancho de «00», escala ≤ 130 % | `AppTypography.counterExpanded`, `numberMaxTextScale` |
| Rótulo | «Minutos» / «Segundos» sobre su selector, `footnote`, `labelSecondary`, centrado, 4 sobre la fila | `AppTypography.footnote`, `AppSpacing.xxs` |
| Dos puntos | «:» en `counterExpanded`, `labelSecondary`, decorativo, 4 a cada lado | `AppSpacing.xxs` |
| Huecos | título → selectores 16; selectores → Aplicar 16; Aplicar → botones 8 | `AppSpacing.md` / `xs` |

- Cuentas del ancho (100 %): valor ≈ 30, selector 48 + 30 + 48 = 126; dos
  selectores + «:» con sus huecos ≈ 126 × 2 + 16 = 268 ≤ 288. Al 130 % (tope
  de las cifras): ≈ 284 ≤ 288. Por eso las cifras van en 24 y no en los 34 del
  lienzo: con dianas de 48 (regla del proyecto, más que los 44 del lienzo) en
  34 no caben en 320. Aprobado por el usuario (2026-12-13).
- **Si no caben** (otra fuente con cifras más anchas): la fila se apila en
  dos (minutos encima de segundos), **sin los dos puntos**, y nada se encoge
  (nunca `FittedBox`: rompería las dianas de 48). Se decide midiendo con
  `textWidth` (`lib/ui/core/widgets/text_width.dart`), como la franja y las
  pastillas.
- Los rótulos crecen hasta el 200 % y pueden pasar a dos líneas; la hoja se
  desplaza por dentro y el popover crece hacia abajo (está bajo la franja:
  nunca tapa la barra del ruido).

### 10. Estados del control
| Estado de la cuenta atrás | Selectores | Aplicar | Botones |
|---|---|---|---|
| Parada, sin cambios | activos, con la duración actual | se ve, **desactivado** | Empezar · Reiniciar |
| Parada / en pausa / agotada, con cambios | activos | activo | Empezar / Seguir **desactivado** hasta aplicar o deshacer el cambio · Reiniciar |
| En pausa, sin cambios | activos, con la **duración** (no lo que queda) | se ve, desactivado | Seguir · Reiniciar |
| Agotada (y el latido de HU-03) | activos | **activo aunque no haya cambios** | Empezar · Reiniciar |
| En marcha | **desactivados** (`disabledOpacity`, el lector dice «desactivado») | no está | Pausar · Reiniciar |

- Al pulsar Aplicar: la cuenta atrás queda **parada** con la duración nueva
  (10 tramos verdes, tiempo nuevo en la cinta) sin diálogo, y se guarda. El
  control **se queda abierto**: los selectores ya coinciden (Aplicar se
  desactiva, Empezar se activa), el foco pasa a **Empezar** y el lector
  anuncia «Duración: 1 minuto 30 segundos». — usuario, 2026-12-13
- Cerrar sin aplicar (Esc, toque fuera, atrás, arrastrar la hoja): no cambia
  nada; al volver a abrir, los selectores enseñan la duración aplicada.
- Si la cuenta atrás se agota con el control abierto, los selectores se
  activan en el acto (el control escucha al ViewModel).

### 11. Teclado y lector de pantalla
- Orden de Tab: valor de minutos → valor de segundos → Aplicar → botón
  principal → Reiniciar (un botón desactivado no es parada). Al abrir no hay
  cambios, así que el botón principal está activo y el foco empieza en él
  (HU-01); tras aplicar, vuelve a él. Los botones − y + **no** son paradas de Tab
  (`ExcludeFocus`): el teclado usa las flechas sobre el valor, y así el
  recorrido no pasa de 5 a 9 paradas. Siguen en el árbol de accesibilidad
  como botones con su etiqueta («Menos minutos», «Más segundos»…), así que
  el lector los alcanza y los activa.
- El valor es enfocable (`Focus` con anillo `focusRing`, como el umbral):
  ↑ sube y ↓ baja uno, sin pasar de los límites; en marcha no se enfoca.
- Semántica del valor: un nodo ajustable (`Semantics` con `label` = rótulo,
  `value`, `increasedValue`, `decreasedValue`, `onIncrease`, `onDecrease`,
  `enabled`). VoiceOver lo ajusta deslizando arriba/abajo y TalkBack con sus
  gestos de ajuste. Dice **solo el número con su unidad y plural** (usuario,
  2026-12-13): «12 minutos» / «1 minuto», «30 segundos» / «1 segundo»
  («12 minutes» / «1 minute»…), con los plurales de HU-01
  (`countdownMinutes` / `countdownSeconds`); sin `label`: la unidad dice
  qué selector es.
- Anuncio al cambiar con − / + o las flechas: un punto de 1 × 1 con región
  viva propio, vacío hasta el primer cambio (Android y la web; el valor no
  es región viva porque no tiene `label`), y además
  `AnnounceOnChange(announceOnAppear: false)` (iOS, macOS, Windows, Linux),
  el mismo reparto que el resto de la app. Al pulsar − o + se oye el valor
  nuevo aunque el foco esté en el botón. Al ajustar el valor con el lector
  (deslizar en VoiceOver, ajuste de TalkBack) no se anuncia nada más: el
  lector ya dice el valor nuevo del nodo ajustable (revisión del PR #50).
- Al aplicar se anuncia «Duración: 1 minuto 30 segundos»
  (`countdownApplied`, `AnnounceOnChange` sobre la duración aplicada, sin
  anuncio al abrir).
- Rótulos visibles con `ExcludeSemantics`: la unidad ya va en el valor. Los dos puntos, decorativos.

### 12. Movimiento
| | Normal | Movimiento reducido |
|---|---|---|
| Cambio de valor | instantáneo (sin rodar cifras: se pulsa muchas veces seguidas y debe leerse al momento) | igual |
| − / + al pulsar | `Pressable` (escala 0,96) | atenuación |
| Desactivar en el límite o en marcha | `AnimatedOpacity` de `ControlButton` (`fade`) | igual (es un fundido corto, sin desplazamiento) |
| Aparecer «Aplicar» (al pausar/agotarse con el control abierto) | aparece sin animación; el popover/hoja crece a su alto | igual |
| Cinta tras aplicar | tramos a verde y tiempo nuevo en el acto | igual |

Sin destellos ni repeticiones automáticas: mantener pulsado − o + no repite
(fuera de alcance: ver `tasks.md`).

## HU-03 — El final se ve

Las preguntas P3–P6 de `plan.md` (HU-03) se resolvieron con la opción
recomendada (usuario, 2026-12-13): late la opacidad y no el texto (P3 a), un
latido por segundo (P4 a), el lector dice «Cuenta atrás terminada» en el
latido (P5 a) y «¡Tiempo!» se anuncia también al volver de segundo plano
tras los 15 s (P6 a).

### 13. Estados del final
| Estado | Cinta | Reloj (expandido) | Tiempo | Lector de pantalla |
|---|---|---|---|---|
| Latido (`ending`, 15 s desde 00:00) | los 10 tramos en `over`, laten | `over`, late | «00:00» en `over` fijo; borde y relleno de la cápsula en `over`, laten | «Cuenta atrás terminada» (P5 a, usuario) · al entrar, se anuncia una vez «¡Tiempo!» |
| Latido con movimiento reducido | los 10 tramos en `over`, fijos | `over`, fijo | «00:00» en `over`, cápsula `over`, fija | igual |
| Agotada (`finished`) | 10 tramos `countdownSpent` | `countdownSpent` | «00:00» en `labelSecondary`, cápsula gris (HU-01 §3) | «Cuenta atrás terminada» |

- Del latido a agotada: cambio de color al instante (como los cambios de
  fase, §6).
- El control en el latido es el de agotada (§10): selectores activos,
  Aplicar activo aunque no haya cambios, **Empezar** (corre desde la
  duración completa) y Reiniciar. Cualquiera de los tres acaba el latido al
  momento.
- Apagar la cuenta atrás en el latido: la fila se va como siempre (§6), sin
  esperar al latido.
- Segundo plano: al volver, latido solo si no han pasado 15 s desde el
  00:00; si no, agotada. En los dos casos se anuncia «¡Tiempo!» una vez
  (P6 a, usuario, 2026-12-13).

### 14. El latido (P3 a, P4 a; usuario, 2026-12-13)
| | Valor | Token |
|---|---|---|
| Qué late | opacidad de la capa roja de los tramos, del reloj y del borde y relleno de la cápsula; **no** el texto | — |
| Recorrido | 1 → 0,7 → 1 | `MotionTokens.countdownPulseMinOpacity` |
| Ritmo | 1 latido/s: 500 ms bajando, 500 ms subiendo (15 latidos) | `MotionTokens.countdownPulse` (500 ms) |
| Curva | `Curves.easeInOut` (suave en los dos extremos: respira, no parpadea) | `MotionTokens.countdownPulseCurve` |
| Duración | 15 s desde el instante del 00:00 | `Countdown.endingSeconds` |
| Movimiento reducido (sistema o app) | sin latir: opacidad 1 los mismos 15 s | — |

- WCAG 2.3.1: 1 ciclo/s, gradual, en un área pequeña (una fila de 12 u 8 px
  de alto): lejos de 3 destellos/s.
- No cambia el alto ni la posición de nada: solo opacidad.
- Contraste en el punto más tenue (0,7), tramos sobre vidrio / vidrio sólido:
  claro 3,79 / 3,84, oscuro 3,72 / 3,58 (≥ 3). Texto «00:00» siempre al 100 %:
  4,55 / 5,78 sobre su cápsula (≥ 4,5), como §2.
- Igual en compacto y expandido (en compacto no hay reloj).

### 15. Lector de pantalla
- Al llegar a 00:00: «¡Tiempo!» / «Time's up!» **una vez**, cortés (no
  interrumpe): `AnnounceOnChange` (iOS, macOS, Windows, Linux) con el
  contador de finales como disparador, sin anunciar al aparecer; y en
  Android y la web la región viva de 1 × 1 de la fila (`LiveRegionOverlay`),
  vacía hasta el final, con «¡Tiempo!» en el latido y agotada, vacía otra
  vez al reiniciar, aplicar o empezar. Como las estrellas.
- El tiempo sigue sin ser región viva.

### 16. Movimiento (resumen, amplía §6)
| | Normal | Movimiento reducido |
|---|---|---|
| Latido | opacidad 1 ↔ 0,7, 1 Hz, `easeInOut`, 15 s | rojo fijo 15 s |
| Latido → agotada | al instante | igual |
| Reiniciar / Aplicar / Empezar en el latido | se para al instante | igual |
