# 001 — NoisyClass v1 · Identidad visual (propuesta)

**Estado: VALIDADA por el usuario el 2026-11-29** (con el acento cambiado a azul del sistema; ver §8). Estilo pedido:
"minimalista Apple-like": fondo neutro, materiales translúcidos y acentos de color.
Construida con `flutter-design`, `apple-design` y `emil-design-eng`. Tokens en
`lib/ui/core/theme/` (ningún hex, `Duration` ni `Curve` fuera de ahí).

## 1. Idea
La pantalla es de las **bolas**: son el único color fuerte. Todo lo demás (medidor, controles,
ajustes) es vidrio neutro y discreto que flota encima, con un solo acento azul (el azul del sistema) para lo
interactivo y un rojo reservado para "por encima del umbral". Sensación buscada: **calma
lúdica**, juguetona en las bolas y tranquila en el chrome. Debe verse bien en una pizarra
digital a 6 m y en un móvil en la mano.

## 2. Tokens

### 2.1 Color (claro / oscuro). Sigue al sistema; contraste medido con WCAG 2.x
Vidrio = relleno translúcido sobre el fondo. Los ratios se calculan con el color resultante
(vidrio al 80 % sobre el fondo neutro y sobre el fondo acuático de Burbujas, el peor caso).

| Rol | Claro | Oscuro | Contraste (claro / oscuro) |
|---|---|---|---|
| `canvas` (fondo de app) | `#F2F2F7` | `#000000` | — |
| `glass` (relleno) | `#FFFFFF` α 0,80 → `#FCFCFD` | `#1C1C1E` α 0,80 → `#161618` | — |
| `glassEdge` (borde 0,5 px) | `#000000` α 0,06 + brillo superior `#FFFFFF` α 0,6 | `#FFFFFF` α 0,10 | — |
| `labelPrimary` | `#000000` | `#FFFFFF` | 20,5 / 18,1 sobre vidrio · 19,3 / 15,6 sobre vidrio acuático |
| `labelSecondary` | `#3C3C43` α 0,78 | `#EBEBF5` α 0,70 | 5,56 / 7,92 · acuático 5,34 / 7,20 |
| `accent` (azul del sistema) | `#0066D6` | `#409CFF` | texto sobre vidrio 5,29 / 6,38 · acuático 4,98 / 5,53 · contra `canvas` 4,86 / 7,42 · contra `meterTrack` 4,19 / 4,06 |
| `onAccent` (texto sobre botón) | `#FFFFFF` | `#000000` | 5,42 / 7,42 |
| `over` (por encima del umbral) | `#D70015` | `#FF6961` | sobre vidrio con el lienzo detrás 5,25 / 6,41 · acuático 4,94 / 5,55. No sirve como texto sobre vidrio con bolas detrás: para eso, `destructiveOnGlass` |
| `onOver` | `#FFFFFF` | `#000000` | 5,38 / 7,45 |
| `destructiveOnGlass` (texto destructivo sobre vidrio: "Restablecer ajustes") | `#AD000E` | `#FFA8A1` | sobre vidrio con negro o blanco detrás (las bolas se amontonan ahí): 4,70–7,55 / 4,86–9,78. Antes en `over`: 4,29:1 en claro y 3,18:1 en oscuro sobre las bolas (2026-12-09) |
| `meterTrack` | `#787880` α 0,20 | `#787880` α 0,36 | decorativo: la información la dan el relleno y el número |
| `thresholdMarker` | `labelPrimary` + contorno opaco 1,5 px `#FFFFFF` | `labelPrimary` + contorno opaco 1,5 px `#000000` | el contorno da el contraste contra el relleno: 5,42 sobre `accent` y 5,38 sobre `over` (claro) / 7,42 y 7,45 (oscuro); contra vidrio 20,5 / 18,1. Atenuada al 60 % (alerta desactivada) solo se atenúa la barra: el contorno sigue opaco, así que sobre el relleno se mantiene ≥ 3:1 (revisión del PR #5, 2026-12-01; antes en claro no había contorno y quedaba a 2,67:1) |
| `focusRing` (2 px, separación 2 px) | `accent` | `accent` | contra `canvas`: 4,86 / 7,42 |
| `countdownGreen` / `countdownAmber` / rojo = `over` (cuenta atrás, plan 012) | `#1E7B34` / `#A84B00` / `#D70015` | `#30D158` / `#FF9F0A` / `#FF6961` | tramos sobre vidrio ≥ 5,20 / ≥ 6,41; texto sobre su cápsula (relleno del color al 8 %) ≥ 4,55 / ≥ 5,78. Detalle: `specs/012-cuenta-atras/design.md` §2 |
| `countdownSpent` (lo pasado de la cuenta atrás) | `#8E8E93` | `#6C6C70` | sobre vidrio 3,18 / 3,46; sobre vidrio sólido 3,26 / 3,25 |

- Todo texto que se usa para leer cumple ≥ 4,5:1; todo componente de UI ≥ 3:1, en ambos modos y sobre el fondo acuático.
- "Por encima del umbral" nunca solo por color: el número lleva un indicador ▲ y el texto "Por encima del umbral". (En claro, `accent` y `over` tienen casi la misma luminancia —1,01:1—, así que el indicador y el texto son obligatorios, no un extra.)
- No se usa `labelTertiary` para texto con información.
- **Alto contraste** (`MediaQuery.highContrastOf`): vidrio → sólido (`#FFFFFF` / `#1C1C1E`), borde 1 px `labelPrimary` α 0,5, pista del medidor α 0,45.

### 2.2 Paleta de las bolas (temas Bolas de colores y Números)
10 tonos del sistema; en Números el numeral usa la tinta que da ≥ 4,5:1 (verificado):

| # | Color | Numeral | Contraste |
|---|---|---|---|
| 1 | rojo `#FF3B30` | tinta `#1C1C1E` | 4,80 |
| 2 | naranja `#FF9500` | tinta | 7,74 |
| 3 | amarillo `#FFCC00` | tinta | 11,25 |
| 4 | verde `#34C759` | tinta | 7,66 |
| 5 | turquesa `#00C7BE` | tinta | 8,03 |
| 6 | cian `#32ADE6` | tinta | 6,69 |
| 7 | azul `#0062CC` | blanco | 5,80 |
| 8 | índigo `#5856D6` | blanco | 5,65 |
| 9 | morado `#8944AB` | blanco | 6,04 |
| 10 | rosa `#FF2D55` | tinta | 4,67 |

Las bolas son decorativas (no transmiten información por sí mismas): no se les exige contraste con el fondo.

### 2.3 Tipografía
- **Nativo**: fuente del sistema (SF Pro en iOS/macOS, Roboto en Android, Segoe UI en Windows, la de fontconfig en Linux). No se empaqueta.
- **Web**: Roboto empaquetada (necesaria para no pedir fuentes a Google; ver plan HU-11).
- Cifras del medidor y del contador con `FontFeature.tabularFigures()` (no bailan al cambiar).

| Estilo | Tamaño/interlineado, peso, tracking | Uso |
|---|---|---|
| `meterValueCompact` | 56/56, w700, −1,2 | Número del nivel (compacto) |
| `meterValueExpanded` | clamp(alto×0,07, 56, 96)/1,0, w700, −2,5 (plan 007 HU-02, decisión del usuario 2026-12-10) | Número del nivel (expandido; antes 0,12 y 88–176) |
| `counterExpanded` | 24/28, w700, cifras tabulares | Número de las píldoras de los contadores (expandido, plan 007 HU-02) |
| `alertCompact` | 44/48, w800, −0,8 | Mensaje del aviso (compacto) |
| `alertExpanded` | clamp(ancho×0,07, 72, 160)/1,05, w800, −2,0 | Mensaje del aviso (expandido) |
| `largeTitle` | 34/41, w700, −0,4 | "NoisyClass" en inicio, "Ajustes" |
| `title3` | 20/25, w600, −0,2 | Títulos de estado de error |
| `headline` | 17/22, w600, −0,2 | Etiquetas de fila, botones |
| `body` | 17/22, w400, 0 | Explicaciones |
| `subheadline` | 15/20, w400, 0 | Valores, etiqueta "Nivel de ruido". La pastilla "Umbral 60" usa `thresholdPill` = `subheadline` w600 con cifras tabulares (plan 007) |
| `footnote` | 13/18, w400, +0,1 | Nota de privacidad, ayuda de ajustes |

- Escalado de texto: todo el texto escala hasta 200 %. **Excepción justificada**: los dos estilos de número del medidor y los del aviso ya son "texto grande" y se limitan a `textScaler.clamp(maxScaleFactor: 1,3)` para no salirse de su contenedor; además el aviso usa `FittedBox(fit: scaleDown)` y admite dos líneas.

### 2.4 Espaciado, radios, sombras
- Espaciado (escala de 4 pt): 4, 8, 12, 16, 20, 24, 32, 44. Margen de pantalla: 16 (compacto) / 24 (expandido).
- Radios: 10 controles · 16 tarjetas y filas agrupadas · 24 hojas y paneles · cápsula (altura/2) para la barra de controles y botones redondos. `RoundedSuperellipseBorder` donde esté disponible.
- Sombras: vidrio pequeño `0 2 8` negro α 0,08; vidrio grande `0 8 32` negro α 0,12 (oscuro: α 0,4). Sin separadores de 1 px: se separa con espacio. Excepción: la franja expandida separa contadores y botones con una línea de 1 × 32 (`separator`), según la propuesta B (plan 007 HU-02).
- Objetivos táctiles: mínimo 48×48 en todas las plataformas (cumple 44 pt iOS y 48 dp Android a la vez).

### 2.5 Movimiento (`MotionTokens`)
| Token | Valor | Uso |
|---|---|---|
| `press` | 120 ms, `Cubic(0.23, 1, 0.32, 1)`, escala 0,96 | Pulsar botones (feedback en pointer-down) |
| `fade` | 200 ms ease-out | Cambios de estado, textos |
| `meterFollow` | 120 ms ease-out | Barra del nivel entre muestras |
| `sheet` | muelle 0,35 s, rebote 0 | Hoja y panel de ajustes (entra y sale por el mismo lado) |
| `alertIn` | muelle 0,45 s, rebote 0,35; escala 0,6→1 + opacidad | Aparición del mensaje (rebote justificado: es el momento lúdico) |
| `alertOut` | 250 ms ease-out fuerte `Cubic(0.23, 1, 0.32, 1)` (la curva de `press`); escala 1→0,96 + opacidad. Decisión del usuario 2026-11-30: ease-out en lugar de ease-in | Salida del mensaje |
| `alertShake` | 500 ms, 6 px con caída lineal, 12 Hz, solo traslación | Temblor de las bolas |
| `themeSwap` | 250 ms: 120 ms fundido a 0 → cambio → 130 ms a 1 | Cambio de tema |
| `bubblePop` | 180 ms: anillo 1→1,35 + opacidad a 0 | Reventar burbuja |
| `popoverScale` | 0,96 → 1 con `fade` (200 ms) y la curva de `press`; reducido: solo fundido | Popover del control de la cuenta atrás (plan 012) |
| `countdownPulse` · `countdownPulseCurve` · `countdownPulseMinOpacity` | 500 ms bajando y 500 ms subiendo (1 latido/s), `Curves.easeInOut`, opacidad 1 ↔ 0,7; reducido: rojo fijo | Latido rojo de 15 s de la cuenta atrás al llegar a 00:00 (plan 012, HU-03): tramos, reloj y cápsula del tiempo; el texto «00:00» no late |

## 3. Componentes compartidos (`lib/ui/core/widgets/`)
- `GlassSurface` — relleno `glass` + `glassEdge` + sombra; parámetro `blur` (por defecto **sin** desenfoque: el chrome está sobre fondo estático; con desenfoque σ 24 solo la cápsula del aviso y el panel de ajustes). Alto contraste → sólido.
- `Pressable` — escala 0,96 en pointer-down, vuelve con muelle; cursor de clic; háptico `selectionClick` en iOS al confirmar; movimiento reducido → atenuación de opacidad en vez de escala.
- `ControlButton` — botón redondo 48×48 sobre `Pressable`, icono 22, `tooltip` = etiqueta accesible, anillo de foco `focusRing`; variante "con etiqueta" (icono + texto) para expandido.

## 4. Pantallas

Breakpoint por ancho de ventana: **compacto < 840 ≤ expandido**.

### 4.1 Inicio
Compacto (390×844):
```
┌──────────────────────────────────┐
│                                  │
│                                  │
│           ●  ●                   │  ← marca: 3 bolas de colores apoyadas sobre una barra
│          ●●▁▁▁▁▁▁▁               │
│                                  │
│           NoisyClass             │  largeTitle
│                                  │
│   El grupo ve en tiempo real     │  body, centrado, máx. 34 caracteres por línea
│   cuánto ruido hace y recibe     │
│   un aviso si se pasa.           │
│                                  │
│  ╭────────────────────────────╮  │
│  │     Empezar a escuchar     │  │  botón cápsula 56 alto, accent / onAccent
│  ╰────────────────────────────╯  │
│                                  │
│   [candado] Solo se mide el      │  footnote, labelSecondary
│   nivel. Nada se graba ni se     │
│   envía.                         │
│ ●  ● ●   ●  ●  ●   ● ●  ●   ●  ● │  ← fila de bolas estáticas (decorativas, sin animación)
└──────────────────────────────────┘
```
Expandido: el mismo bloque centrado, ancho máximo 480, marca más grande; la fila de bolas ocupa todo el ancho inferior. Sin dos columnas: es una única acción.

Estados de error (sustituyen texto + botón por una tarjeta de vidrio con icono, título, instrucciones de la plataforma y "Reintentar"; `liveRegion`):
```
  ╭────────────────────────────────╮
  │ [micro tachado]                │
  │ Sin micrófono no se puede medir│  title3
  │ Para activarlo: Ajustes >      │  body, texto específico de la plataforma
  │ NoisyClass > Micrófono.        │
  │ ╭──────────────╮               │
  │ │  Reintentar  │               │
  │ ╰──────────────╯               │
  ╰────────────────────────────────╯
```
Variantes: permiso denegado · no se ha encontrado ningún micrófono (Linux: incluye `sudo apt install pulseaudio-utils ffmpeg`) · navegador no compatible (recomienda Chrome, Edge, Firefox o Safari recientes) · micrófono desconectado (este aparece en la pantalla principal como banner).

### 4.2 Principal — compacto (vertical)
```
┌──────────────────────────────────┐
│ ╭──────────────────────────────╮ │  franja del medidor: GlassSurface radio 24, margen 16
│ │ Nivel de ruido           42  │ │  subheadline · meterValueCompact
│ │ ▓▓▓▓▓▓▓▓▓[Umbral 60┃]░░░░░░░ │ │  barra 14 alto, radio 7; [Umbral 60┃] = pastilla del umbral sobre la barra (plan 007, HU-01)
│ ╰──────────────────────────────╯ │
│                                  │
│                                  │
│            área de juego         │  las bolas no pasan bajo la franja ni la barra
│        ●     ●                   │
│   ●  ●   ●  ●  ●   ●   ●  ●      │
│ ●●●●●●●●●●●●●●●●●●●●●●●●●●●●●●●● │
│ ╭──────────────────────────────╮ │  barra de controles: cápsula de vidrio, zona del pulgar
│ │ [Micro]  Avisos 2 [↺]  [⛶] [⚙]│ │  botones 48×48; "Avisos 2" es texto (no botón)
│ ╰──────────────────────────────╯ │
└──────────────────────────────────┘
```
- Por encima del umbral: el relleno pasa de `accent` a `over` y junto al número aparece "▲" (con semántica "por encima del umbral").
- Micrófono apagado: número "—", barra vacía, texto "Micrófono apagado" con icono de micro tachado; el botón de micro cambia icono y etiqueta ("Encender micrófono").
- Umbral (plan 007, HU-01; sustituye a la marca de 4 px y a la línea "Umbral 60" bajo la barra): una pastilla "Umbral 60" sobre la barra, igual en compacto y expandido. Cápsula de 32 de alto como mínimo (diana de 48), relleno `thresholdMarker`, texto, contorno de 1,5 px y raya 3×16 en `thresholdMarkerOutline`; no cambia de color por encima del umbral. La raya marca siempre el valor exacto y el texto va a un lado: «┃ Umbral 30» en la mitad izquierda, «Umbral 70 ┃» pasada la mitad, con histéresis de 3 pasos para que no parpadee al arrastrar por el centro. En 0 y 100 la pastilla sobresale de la barra como mucho 9,5 px (su relleno del lado de la raya), nunca de la franja (decisión del usuario, 2026-12-10). Solo se arrastra la pastilla; flechas de 1 en 1, anillo de foco alrededor de la pastilla, semántica "Umbral: 60". Sin animación de posición (también con movimiento reducido). La barra empieza 13,5 px dentro del control. Con texto grande la pastilla crece y la franja con ella; si el texto no cabe en su lado, llega al final de la barra y se desvanece el final del texto. Detalle: `specs/007-barra-superior-compacta/design.md`.
- Alerta desactivada (decisión del usuario, P7 = a; plan 007): la pastilla sigue visible y movible, con el relleno atenuado al 60 % (texto, raya y contorno opacos, ≥ 4,5:1) y el texto "Umbral 60 · Aviso desactivado".
- Cuenta atrás (plan 012, propuesta C «Cinta por tramos»): encendida en Ajustes, una fila de 48 bajo la barra, dentro de la tarjeta: 10 tramos de 8 de alto (3 entre ellos), lo pasado en `countdownSpent` y lo que queda en verde / ámbar / rojo, y el tiempo `mm:ss` en una cápsula del color de fase a la derecha. Tocar el tiempo abre una hoja con Empezar / Pausar / Seguir y Reiniciar (con diálogo). Apagada (por defecto), no está. Detalle: `specs/012-cuenta-atras/design.md`.
- Horizontal compacto (< 840 de ancho, poco frecuente): igual, con la franja más baja (número a la derecha de la barra en una sola fila).

### 4.3 Principal — expandido (pizarra, escritorio, tablet horizontal)
```
┌────────────────────────────────────────────────────────────────────────────────────┐
│ ╭────────────────────────────────────────────────────────────────────────────────╮ │
│ │ 42  de 100          (Avisos 2 ↺) (★ Estrellas 1 ↺) │ [🎤 Apagar micrófono] [⛶] [⚙ Ajustes]
│ │     Nivel de ruido                                                              │ │
│ │ ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓│ Umbral 60 ┃│░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░ │ │
│ ╰────────────────────────────────────────────────────────────────────────────────╯ │
│                                                                                    │
│                                   área de juego                                    │
│                  ●          ●                                                      │
│     ●    ●   ●      ●   ●       ●     ●   ●     ●    ●    ●      ●   ●    ●        │
│ ●●●●●●●●●●●●●●●●●●●●●●●●●●●●●●●●●●●●●●●●●●●●●●●●●●●●●●●●●●●●●●●●●●●●●●●●●●●●●●●●●● │
└────────────────────────────────────────────────────────────────────────────────────┘
```
Plan 007 HU-02 (propuesta B, «Medidor en el borde»). Detalle:
`specs/007-barra-superior-compacta/design.md` (HU-02).
- Franja de vidrio a todo el ancho (margen 24, radio 24, relleno 16 / 8
  arriba / 4 abajo), en **dos pisos**. ~116 px a 1376 × 768; antes ~200.
- **Fila superior**, de izquierda a derecha:
  - el número (`meterValueExpanded`, el 7 % del alto de la ventana, entre 56 y 96,
    siempre tan ancho como «100»);
  - «de 100» con el estado debajo: «Nivel de ruido», «▲ Por encima del
    umbral» en `over`, o el motivo de no tener nivel con su icono;
  - un hueco flexible;
  - las **píldoras** de los contadores, «Avisos 2 [↺]» y «★ Estrellas 1
    [↺]»: cápsula `groupFill` de 48, número de 24 (`counterExpanded`), ↺
    solo con icono, con tooltip y nombre «Reiniciar contador de avisos» /
    «Reiniciar estrellas» y el diálogo de §4.6. Sin estrellas, su píldora
    no está;
  - un separador de 1 × 32;
  - los botones Micrófono, Pantalla completa y Ajustes, con etiqueta visible
    si cabe.
- **Piso inferior**: la barra (alto 24, radio 12) a todo el ancho de la
  franja, con la pastilla del umbral de §4.2 (plan 007, HU-01).
- **Cuenta atrás** (plan 012): encendida, una fila de 48 bajo la barra con
  el reloj, 10 tramos de 12 de alto (6 entre ellos) y el tiempo `mm:ss` a
  la derecha; la franja crece 48 px, 116 → 164 a 1376 × 768
  (decisión del usuario, 2026-12-13). Tocar el tiempo abre un popover de
  320 bajo la franja, alineado con el tiempo.
- **Poco ancho o texto grande**, en este orden:
  1. se desvanecen las etiquetas de los contadores;
  2. los botones quedan solo con icono (tooltip y nombre accesible) y los
     contadores, sin etiqueta;
  3. la fila se parte en dos: número y estado arriba, contadores y botones
     debajo.
  Lo decide el ancho, el idioma y la escala del texto, nunca el estado. A
  840 con texto al 100 % cabe en una fila.
- Foco: orden de lectura (contadores, botones, umbral), igual que el lector
  de pantalla.
- Pantalla completa: la franja y las bolas se reajustan al nuevo tamaño
  (HU-02/HU-10). El número se recalcula y el recorte se vuelve a medir. El
  panel de Ajustes sale justo debajo de la franja.

### 4.4 Aviso
```
                ╭─────────────────────────╮
                │       ¡Shhh!            │   cápsula de vidrio con desenfoque σ 24, radio 28
                ╰─────────────────────────╯   alertCompact / alertExpanded, labelPrimary
     ●>  ●<   ●>    ●<  ●>   ●<   ●>   ●<      bolas "enfadadas" (cejas fruncidas) saltando
```
- Posición: centro del área de juego (nunca tapa el medidor). Ancho máx. 90 % del área; dos líneas como mucho.
- Entra con `alertIn`, se queda ~2 s y sale con `alertOut`. Si salta otro aviso mientras está visible, se reinicia la cuenta (sin parpadeo: no sale y vuelve a entrar).
- Bolas: cambian a su aspecto "enfadado" (motivo común a todos los temas: **cejas fruncidas**), dan un salto grande contra la gravedad y tiemblan (`alertShake`). Vuelven a su aspecto al desaparecer el mensaje. *Cambiado en el plan 006 (HU-01):* siguen enfadadas mientras dura el ruido y vuelven a su aspecto cuando el nivel lleva 1 s seguido por debajo del umbral, como las mascotas, aunque el mensaje siga en pantalla; con la alerta desactivada o sin escuchar, siempre tranquilas. Un salto y un temblor por aviso.
- Destellos: 0. No hay cambios de luminancia de áreas grandes; el cambio de aspecto ocurre 2 veces por aviso (entrada y salida), separado ≥ 2 s. *Cambiado en el plan 006 (HU-01):* la salida llega tras ≥ 1 s bajo el umbral y la siguiente entrada tras ≥ 0,5 s de ruido sostenido (el mínimo de los ajustes), así que hay como mucho 2 cambios cada 1,5 s, lejos del límite de 3 destellos por segundo.
- **Movimiento reducido**: el mensaje aparece y se va con `fade` (sin escala ni rebote), sin salto ni temblor; el cambio de aspecto de las bolas se mantiene.

### 4.5 Ajustes
Compacto: hoja inferior modal (92 % de alto, asa visible, arrastrable para cerrar, desenfoque en el fondo de la hoja, atenuación del fondo α 0,2), título grande "Ajustes" y botón "Cerrar". Expandido: panel lateral derecho de 400 de ancho, **debajo de la franja del medidor** (no lo tapa), sin atenuación, entra y sale por la derecha (`sheet`); Esc o "Cerrar".

```
╭──────────────────────────────────╮
│ Ajustes                 [Cerrar] │  largeTitle
│                                  │
│ AVISO                            │  encabezado de sección (footnote, mayúsculas, labelSecondary)
│ ╭──────────────────────────────╮ │
│ │ Aviso                  [ on ]│ │  Switch.adaptive
│ │ Umbral                    60 │ │
│ │ ─────────────●───────────    │ │  Slider 0–100
│ │ Tiempo por encima       2 s  │ │  0,5–10 s
│ │ ───●──────────────────────   │ │
│ │ Pausa entre avisos      5 s  │ │  0–30 s
│ │ ───●──────────────────────   │ │
│ │ Sonido   (•) Shh ( ) Pitido  │ │  selector segmentado, 3 opciones, vista previa al elegir
│ │          ( ) Sin sonido      │ │
│ ╰──────────────────────────────╯ │
│ ANIMACIÓN                        │
│ ╭──────────────────────────────╮ │
│ │ Tema                         │ │
│ │ ┌──────┐┌──────┐┌──────┐     │ │  rejilla de tarjetas 2 col (compacto) / 2 col (panel)
│ │ │ ●●●  ││ (:)  ││ 1 2 3│ ... │ │  vista previa estática + nombre; seleccionada: borde accent 2 px + marca ✓
│ │ │Bolas ││Caras ││Núm.  │     │ │
│ │ └──────┘└──────┘└──────┘     │ │
│ │ Sensibilidad          100 %  │ │  10–200 %
│ │ Número de bolas  [Automático]│ │  interruptor "Automático"; si está apagado, slider 25–máx
│ │ Reducir movimiento     [off] │ │  bloqueado y activado si el sistema lo pide ("Activado por el sistema")
│ ╰──────────────────────────────╯ │
│ ESTRELLAS (plan 005)             │
│ ╭──────────────────────────────╮ │
│ │ Estrellas              [ on ]│ │
│ │ Una estrella cada      5 min │ │
│ ╰──────────────────────────────╯ │
│ CUENTA ATRÁS (plan 012)          │
│ ╭──────────────────────────────╮ │
│ │ Cuenta atrás           [off] │ │  apagada por defecto; la duración se elige al tocar el tiempo
│ ╰──────────────────────────────╯ │
│ MICRÓFONO                        │
│ ╭──────────────────────────────╮ │
│ │ Micrófono   Interno (MacBook)│ │  lista desplegable; iOS: "Micrófono del sistema" + explicación
│ ╰──────────────────────────────╯ │
│ IDIOMA                           │
│ ╭──────────────────────────────╮ │
│ │ (•) Sistema ( ) Español      │ │
│ │ ( ) English                  │ │
│ ╰──────────────────────────────╯ │
│        Restablecer ajustes       │  botón de texto en `destructiveOnGlass`, con diálogo de confirmación
╰──────────────────────────────────╯
```
- Si "Aviso" está apagado, las filas de tiempos y sonido se ocultan (con `fade`).
- Cada slider anuncia nombre, valor y unidad; con texto al 200 % la etiqueta y el valor pasan a dos líneas.
- Orden de foco: de arriba abajo; "Cerrar" es el primero.

### 4.6 Diálogos de confirmación
`AlertDialog.adaptive` (Cupertino en iOS/macOS, Material en el resto): "¿Reiniciar contador?" — "Cancelar" / "Reiniciar"; "¿Restablecer ajustes?" — "Cancelar" / "Restablecer" (destructivo en `over`). El foco vuelve al botón que lo abrió.

## 5. Temas (arte propio, dibujado con vectores en código)
Todos se rasterizan a sprites (`SpriteAtlas`). "Enfadado" = mismo motivo en todos: dos cejas fruncidas en tinta `#1C1C1E` (blanco en Burbujas oscuro).

| Tema | Aspecto normal | Aspecto enfadado | Fondo |
|---|---|---|---|
| **Bolas de colores** (defecto) | Esferas con degradado radial del tono (paleta 2.2) a un 12 % más oscuro abajo a la derecha, reflejo especular elíptico blanco α 0,55 arriba a la izquierda (30 % del radio), borde interior sutil. Tamaños 0,7–1,3 | Aparecen cara enfadada: cejas fruncidas + dos ojos punto + boca en arco hacia abajo | `canvas` |
| **Caras** | Discos planos (amarillo, naranja, rosa, verde, cian, morado del sistema `#AF52DE`, solo en este tema: decisión del usuario 2026-12-01) con 6 expresiones: sonrisa, risa, guiño, sorpresa "o", lengua fuera, dormido. Trazo de tinta 8 % del radio. Ruedan | Todas pasan a cara enfadada con mejillas rojas α 0,25, pintada siempre derecha aunque la bola ruede (decisión del usuario 2026-12-01) | `canvas` |
| **Números** | Discos de la paleta 2.2 con el numeral 1–10 en w800 a 1,05×radio, tinta según la tabla de contraste, anillo interior α 0,15. No ruedan (el número siempre derecho) | Cejas fruncidas sobre el numeral, en la tinta del numeral (blancas en 7, 8 y 9; aprobado por el usuario 2026-12-01) | `canvas` |
| **Ojos** | Esclerótica blanca `#FFFFFF` con borde `#D1D1D6`, iris de 6 colores (azul, verde, avellana, marrón `#8E5B3A`, gris, violeta) al 45 % del radio, pupila negra al 20 %, brillo. Ruedan (el iris "gira") | Párpado superior oblicuo `#3A3A3C` tapando el 35 % + pupila más pequeña, sin las dos cejas comunes (aprobado por el usuario 2026-12-01); pintado siempre derecho aunque la bola ruede (decisión del usuario 2026-12-01) | `canvas` |
| **Burbujas** | Burbujas transparentes: relleno blanco α 0,08, borde iridiscente (cian → magenta α 0,6), reflejo en media luna. Suben (gravedad hacia arriba) | Cejas fruncidas (tinta en claro, blanco en oscuro) | Acuático: degradado vertical claro `#E3F4FD → #9ED8F2`, oscuro `#06263A → #0C4A66`; estático (sin rayos animados) |

- Reventar burbuja: anillo que se expande y se desvanece en 180 ms; movimiento reducido → fundido de 150 ms.
- Selector de temas: vista previa = 3 sprites estáticos sobre el fondo del tema; seleccionado con borde + ✓ + `Semantics(selected: true)`; nunca solo por color.
- Cambio de tema: `themeSwap` (fundido sin destello: nunca pasa por blanco ni por negro).

## 6. Marca e icono (decisión del usuario: icono propio en HU-01)
Icono: fondo azul `#0066D6` en superelipse; tres bolas (rojo, amarillo, cian) apoyadas sobre una barra blanca de nivel con una pequeña marca de umbral. Sin texto.

## 7. Movimiento reducido (sistema o interruptor propio) — resumen
| Elemento | Normal | Reducido |
|---|---|---|
| Saltos por ruido | hasta ~85 % del alto | hasta ~30 %, subida suavizada, menos rebote |
| Aviso: mensaje | muelle con rebote + escala | fundido 200 ms |
| Aviso: bolas | aspecto enfadado + salto + temblor | solo aspecto enfadado |
| Lanzar bolas | hasta 4 000 px/s | hasta 800 px/s |
| Inclinación | activa (Android/iOS) | desactivada |
| Reventar burbuja | anillo 180 ms | fundido 150 ms |
| Botones | escala 0,96 | atenuación de opacidad |
| Hoja/panel de ajustes | desliza | fundido |
| Cambio de tema | fundido | fundido (se mantiene; solo opacidad) |
| Cuenta atrás: tramo en curso | se vacía de forma continua | a pasos de ¼ de tramo |
| Cuenta atrás: aparecer la cinta / popover | `AnimatedSize` 200 ms / fundido + escala 0,96 | sin animación / solo fundido |
| Cuenta atrás: final (00:00) | latido de opacidad 1 ↔ 0,7, 1/s, 15 s | rojo fijo 15 s |

Destellos de la cuenta atrás (WCAG 2.3.1): el latido del final es 1 ciclo
por segundo, gradual (`easeInOut`, sin saltos de luminancia) y en un área
pequeña (una fila de tramos de 12 u 8 px de alto, el reloj y la cápsula):
lejos de 3 destellos por segundo. Detalle: `specs/012-cuenta-atras/design.md`
§14.

## 8. Validación del usuario (2026-11-29)
1. **Acento: cambiado a azul del sistema** `#0066D6` (claro) / `#409CFF` (oscuro) en lugar de índigo. Contraste AA verificado (§2.1). El rojo de "por encima del umbral" (`#D70015` / `#FF6961`) se mantiene.
2. Disposición del medidor (franja superior en expandido; franja + barra inferior de controles en compacto): **aprobada**.
3. Ajustes (hoja en compacto, panel lateral bajo la franja en expandido): **aprobado**. El tema solo se elige en Ajustes (sin acceso directo).
4. Cejas fruncidas como reacción común de todos los temas: **aprobadas**.
5. Arte de cada tema: aprobada la descripción; se revisa con capturas en los PR de HU-02 y HU-08/09 (DoD de esas HUs).
6. Fuente del sistema en nativo y Roboto en web: **aprobada**.

## 9. Validación del arte de HU-08 (decisiones del usuario 2026-12-01)
Revisado con las capturas del PR de HU-08 (los 4 temas, claro/oscuro, calma/aviso).
1. **Temas que ruedan (Caras, Ojos):** durante el aviso el aspecto enfadado se pinta **siempre derecho** aunque la bola siga rodando; en calma siguen girando con la bola.
2. **Caras:** el morado es el del sistema **`#AF52DE`** (solo en este tema; Bolas de colores y Números mantienen `#8944AB` de la paleta 2.2), para que la tinta de la cara se lea mejor.
3. **Números:** las cejas del aviso van en la **tinta del numeral** (blancas sobre azul, índigo y morado): **aprobado**.
4. **Ojos:** el aviso es el **párpado oblicuo** con pupila más pequeña, sin las dos cejas comunes: **aprobado**.
5. Resto del arte de Caras, Números y Ojos (expresiones, colores de iris, "z" de la cara dormida): **aprobado**.
6. Criterio de 60 fps por tema: el **máximo de bolas de cada tema** en la pantalla medida más una prueba de estrés con **250 bolas**: **aprobado**.

## 10. Tema Zorrito (HU-13, decisiones del usuario 2026-12-08)
Boceto animado aprobado sin cambios el 2026-12-08: https://claude.ai/artifact/C9oy5wYk5jzHhPUxFZWito
1. **Personaje:** zorrito kawaii hecho de formas simples. Cabeza grande (~60 % del alto), ojos oscuros con dos brillos, mejillas rosadas, boca en «ω», calcetines oscuros y cola con la punta crema.
2. **Paleta** (`FoxArtColors`): pelo `#FF8A3D`, crema `#FFF3E3`, interior de las orejas `#FFB89A`, patitas `#5B3A2E`, ojos y trazos `#3B2A25`, mejillas `#FF9AA8` al 75 %, lágrimas `#8FD3FF`, lengua `#FF7A93`, corazón `#FF5A7A` y "z" `#8E8E93`. Es decorativo, así que no exige contraste.
3. **Estados:**
   - Paseando: saltitos con aplastamiento al caer, cola que se mueve y parpadeo.
   - Gracias, con ojos sonrientes y boca abierta:
     - saludo con la patita en alto junto a la cara;
     - giro;
     - salto con corazón;
     - sentarse y menear la cola.
   - Triste: sentado, orejas caídas a los lados, cejas tristes, ojos cerrados hacia abajo, boca temblorosa y dos lágrimas que caen.
   - Dormido: sentado, ojos cerrados, boca en «o», respiración lenta y tres "z" que suben.
4. **Movimiento reducido:**
   - Pasea despacio sin saltitos.
   - La cola no se mueve.
   - La única gracia es el saludo, más suave.
   - Las lágrimas y las "z" se quedan quietas.
   - No hay temblor.
5. **Sin destellos:** las lágrimas, el corazón y las "z" aparecen y se desvanecen de forma gradual, y nada cambia de brillo de golpe.

