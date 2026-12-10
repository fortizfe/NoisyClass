# Plan 007 — Barra superior compacta: diseño visual y de interacción

Base: propuesta B del lienzo
(<https://claude.ai/artifact/6ZWC8JsnxbYYMAAfuhycgi>, `PropuestaB.dc.html`).
Cambia `specs/001-noisyclass-v1/design.md` §4.2–4.3 (ya actualizado).
Decisiones técnicas: `plan.md`.

## HU-01 — La pastilla del umbral

### 1. Anatomía (los dos layouts, idéntica)
```
            ╭──────────────────╮
 ▓▓▓▓▓▓▓▓▓▓▓│    Umbral ┃60    │░░░░░░░░░░░░░   barra 14 (compacto) / 24 (expandido)
            ╰──────────────────╯
            ↑ cápsula ≥ 32 de alto, radio = alto/2, relleno 12 a los lados
                      ↑ raya 3 × 16 en el valor exacto (pregunta abierta 1)
 ├┤ 4 px: la barra empieza a 4 px del borde del control (sitio para el anillo)
```
| Parte | Claro | Oscuro | Token |
|---|---|---|---|
| Relleno de la cápsula | `#000000` | `#FFFFFF` | `thresholdMarker` (= `labelPrimary`) |
| Texto «Umbral 60» | `#FFFFFF` | `#000000` | `thresholdMarkerOutline`, estilo `AppTypography.thresholdPill` (15/20, w600, cifras tabulares) |
| Contorno 1,5 px (por fuera) | `#FFFFFF` | `#000000` | `thresholdMarkerOutline`, `AppSpacing.thresholdMarkerOutline` |
| Raya 3 × 16 | `#FFFFFF` | `#000000` | `thresholdMarkerOutline`, `thresholdMarkWidth` / `thresholdMarkHeight` |
| Anillo de foco 2 px a 2 px | `accent` | `accent` | `focusRing`, `focusRingWidth` / `focusRingGap` |

- Diana: toda la cápsula, con un alto de al menos 48 (zona transparente
  arriba y abajo de la cápsula de 32). Siempre ≥ 48 de ancho (el texto).
- Cursor (escritorio, web): `grab` sobre la pastilla, `grabbing` al
  arrastrar, flecha normal sobre la barra.
- Mismo texto en el móvil y en la pizarra: «Umbral 60» / «Threshold 60».

### 2. Contraste (WCAG 2.x, medido con el color resultante)
| Caso | Claro | Oscuro |
|---|---|---|
| Texto sobre la cápsula | 21:1 | 21:1 |
| Texto, aviso desactivado (relleno al 60 %) sobre vidrio / pista / `accent` / `over` detrás | 5,84 / 6,86 / 14,5 / 15,0 | 8,21 / 9,69 / 14,1 / 13,8 |
| Lo mismo si se atenuara también el texto (rechazado) | 3,26 / 3,66 / … | 4,01 / 4,33 / … |
| Contorno contra el relleno de la barra (`accent` / `over`) | 5,42 / 5,38 | 7,42 / 7,45 |
| Cápsula contra el vidrio | 20,5 | 18,1 |

- Por encima del umbral la barra se vuelve `over`, pero la pastilla no
  cambia: el contorno la separa del rojo (≥ 5,38:1).
- Alto contraste: sin cambios (la cápsula ya es negro/blanco); la pista usa
  `meterTrackHighContrast` como hoy.

### 3. Posición
- Lejos de los extremos: la cápsula está centrada en el valor y la raya en
  su centro.
- Cerca de 0 o de 100: la cápsula se para en el borde de la barra y la raya
  sigue al valor dentro de ella (`ThresholdGeometry`). Nunca sale de la
  barra ni se corta.
- Si el texto no cabe (aviso desactivado en un móvil de 320 o texto
  grande), la cápsula mide la barra entera y se desvanece el final del
  texto. La frase completa sigue en el lector de pantalla.

```
umbral 2                      umbral 60                      umbral 98
╭┃──────────╮                       ╭────┃────╮                 ╭─────────┃╮
│┃Umbral 2  │▓▓░░░░░░░░   ▓▓▓▓▓▓▓▓▓▓│Umbral┃60│░░░░   ░░░░░░░░░│Umbral 98┃│
╰┃──────────╯                       ╰────┃────╯                 ╰─────────┃╯
```
(Dibujo de la opción por defecto de la pregunta abierta 1: la raya por
encima del texto. Pregunta abierta 2: en 0 y 100 la raya cae en la punta
redonda.)

### 4. Estados
| Estado | Aspecto | Interacción |
|---|---|---|
| Normal (aviso activado) | como §1 | arrastrable; flechas ±1 |
| Nivel por encima del umbral | igual (la barra pasa a `over`, la pastilla no) | igual |
| Aviso desactivado | relleno al 60 %; texto, raya y contorno opacos; «Umbral 60 · Aviso desactivado» | igual: sigue arrastrable |
| Foco del teclado | anillo `accent` alrededor de la cápsula | flechas ±1, de 0 a 100 |
| Arrastrando | sigue al dedo o al ratón paso a paso, sin anillo | el valor se guarda en cada paso |
| Micrófono apagado o sin nivel | igual (la pastilla no depende del nivel) | igual |

### 5. Interacción
- Solo se arrastra la pastilla, por cualquier punto de ella, también la
  parte apartada del valor en los extremos. El arrastre es relativo:
  agarrarla no la hace saltar.
- Un toque o un arrastre en la barra fuera de la pastilla no hace nada.
- Teclado: Tab llega al umbral antes que al micrófono (como hoy). Flechas
  izquierda/derecha ±1.
- Lector de pantalla: el mismo nodo de hoy, «Umbral: 60» o «Umbral: 60,
  aviso desactivado», con las acciones subir/bajar. El texto de la pastilla
  no se lee dos veces.

### 6. Movimiento
| | Normal | Movimiento reducido |
|---|---|---|
| Arrastrar | sigue al dedo, sin animación | igual |
| Flechas, cambio desde Ajustes | salta al nuevo sitio | igual |
| Anillo de foco | aparece sin transición (como `Pressable`) | igual |

Ninguna animación nueva: es manipulación directa, y un deslizamiento detrás
del dedo se notaría como retraso.

### 7. Texto grande (hasta 200 %)
- La cápsula crece con el texto (alto y ancho). La fila de la barra mide
  max(48, alto de la pastilla) y la franja crece con ella: nunca solapa el
  número ni los controles.
- El ancho máximo de la cápsula es el de la barra; lo que no cabe se
  desvanece.

### 8. Layouts
- Compacto (< 840): barra 14 y pastilla de 32 (48 de diana) encima. La fila
  pasa de 48 + la línea «Umbral 60» (~20) a 48: la franja baja ~20 px.
- Expandido (≥ 840): barra 24, la misma pastilla. La HU-02 reorganiza la
  franja después.
- En los dos layouts la barra empieza y acaba 4 px dentro del control (antes
  24): es más larga.
