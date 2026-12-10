# Plan 007 — Barra superior compacta: diseño visual y de interacción

Base: propuesta B del lienzo
(<https://claude.ai/artifact/6ZWC8JsnxbYYMAAfuhycgi>, `PropuestaB.dc.html`).
Cambia `specs/001-noisyclass-v1/design.md` §4.2–4.3 (ya actualizado).
Decisiones técnicas: `plan.md`.

## HU-01 — La pastilla del umbral

### 1. Anatomía (los dos layouts, idéntica)
```
 umbral 30 (mitad izquierda)                umbral 70 (pasada la mitad)
          ╭───────────────╮                        ╭───────────────╮
 ▓▓▓▓▓▓▓▓▓│┃  Umbral 30   │░░░░░░░   ▓▓▓▓▓▓▓▓▓▓▓▓▓▓│  Umbral 70  ┃│░░░░   barra 14 / 24
          ╰───────────────╯                        ╰───────────────╯
           ↑ raya 3 × 16 en el valor exacto, a 9,5 px del borde (8 de relleno + media raya)
             ↑ 8 de hueco raya–texto · 12 de relleno del lado del texto
 cápsula ≥ 32 de alto, radio = alto/2 · la barra empieza 13,5 px dentro del control
```
| Parte | Claro | Oscuro | Token |
|---|---|---|---|
| Relleno de la cápsula | `#000000` | `#FFFFFF` | `thresholdMarker` (= `labelPrimary`) |
| Texto «Umbral 60» | `#FFFFFF` | `#000000` | `thresholdMarkerOutline`, estilo `AppTypography.thresholdPill` (15/20, w600, cifras tabulares) |
| Contorno 1,5 px (por fuera) | `#FFFFFF` | `#000000` | `thresholdMarkerOutline`, `AppSpacing.thresholdMarkerOutline` |
| Raya 3 × 16, extremos redondos | `#FFFFFF` | `#000000` | `thresholdMarkerOutline`, `thresholdMarkWidth` / `thresholdMarkHeight` |
| Anillo de foco 2 px a 2 px | `accent` | `accent` | `focusRing`, `focusRingWidth` / `focusRingGap` |

- Diana: toda la cápsula, con un alto de al menos 48 (zona transparente
  arriba y abajo de la cápsula de 32). Siempre ≥ 48 de ancho (el texto).
- Cursor (escritorio, web): `grab` sobre la pastilla, `grabbing` al
  arrastrar, flecha normal sobre la barra.
- Mismo texto en el móvil y en la pizarra: «Umbral 60» / «Threshold 60».
- La raya nunca tapa el texto ni cae en la punta redonda: a 9,5 px del
  borde, la cápsula de 32 (radio 16) tiene ±14,6 px de alto, más que la
  media raya (8).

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

### 3. Posición (decisión del usuario, 2026-12-10)
- La raya está siempre en el valor exacto: `bar.left + ancho × umbral / 100`.
- El texto va a un lado de la raya: a la derecha en la mitad izquierda de la
  barra, a la izquierda pasada la mitad. Así siempre tiene al menos el 47 %
  de la barra para él.
- Cambio de lado sin parpadeo (histéresis de 3 pasos): hasta 46 a la
  derecha, desde 54 a la izquierda; entre 47 y 53 se queda como estaba (al
  abrir la app, ≤ 50 a la derecha). Arrastrando de 30 a 70 cambia una vez,
  en 54; volviendo, una vez, en 46.
- En 0 y 100 la pastilla sobresale de la barra como mucho 9,5 px (su relleno
  del lado de la raya) y nunca sale de la franja: el control deja 13,5 px a
  cada lado de la barra (9,5 + el anillo de 4).
- Si el texto no cabe en su lado (aviso desactivado en un móvil de 320 o
  texto grande), la pastilla llega hasta el final de la barra (+9,5) y se
  desvanece el final del texto. La frase completa sigue en el lector de
  pantalla.

```
umbral 0                       umbral 50 / 54                     umbral 100
╭─────────────╮              ╭────────────╮ │ ╭────────────╮        ╭──────────────╮
│┃ Umbral 0   │▓░░░░░   ▓▓▓▓▓│┃ Umbral 50  │ │ │ Umbral 54 ┃│▓▓   ▓▓│ Umbral 100  ┃│
╰─────────────╯              ╰────────────╯ │ ╰────────────╯        ╰──────────────╯
 ↑ sobresale 9,5                           mitad                      sobresale 9,5 ↑
```

### 4. Estados
| Estado | Aspecto | Interacción |
|---|---|---|
| Normal (aviso activado) | como §1 | arrastrable; flechas ±1 |
| Nivel por encima del umbral | igual (la barra pasa a `over`, la pastilla no) | igual |
| Aviso desactivado | relleno al 60 %; texto, raya y contorno opacos; «Umbral 60 · Aviso desactivado» | igual: sigue arrastrable |
| Foco del teclado | anillo `accent` alrededor de la cápsula | flechas ±1, de 0 a 100 |
| Arrastrando | sigue al dedo o al ratón paso a paso desde el primer movimiento (nunca se queda atrás), sin anillo (vuelve al soltar si conserva el foco); cambia de lado una vez al cruzar la banda 47–53 | el valor se guarda en cada paso |
| Micrófono apagado o sin nivel | igual (la pastilla no depende del nivel) | igual |

### 5. Interacción
- Solo se arrastra la pastilla, por cualquier punto de ella (la raya o el
  texto). El arrastre es relativo: agarrarla no la hace saltar, y la
  pastilla va con el dedo desde el primer movimiento, también cuando la
  franja se desplaza (revisión del PR #31).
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
| Cambio de lado del texto | salto, una vez (histéresis) | igual |
| Flechas, cambio desde Ajustes | salta al nuevo sitio | igual |
| Anillo de foco | aparece sin transición (como `Pressable`) | igual |

Ninguna animación nueva: es manipulación directa, y un deslizamiento detrás
del dedo se notaría como retraso.

### 7. Texto grande (hasta 200 %)
- La cápsula crece con el texto (alto y ancho). La fila de la barra mide
  max(48, alto de la pastilla) y la franja crece con ella: nunca solapa el
  número ni los controles.
- El ancho máximo de la cápsula va de la raya al final de la barra del lado
  del texto (+9,5); lo que no cabe se desvanece. Con más alto, el radio
  crece y la raya sigue dentro de la parte llena.

### 8. Layouts
- Compacto (< 840): barra 14 y pastilla de 32 (48 de diana) encima. La fila
  pasa de 48 + la línea «Umbral 60» (~20) a 48: la franja baja ~20 px.
- Expandido (≥ 840): barra 24, la misma pastilla. La HU-02 reorganiza la
  franja después.
- En los dos layouts la barra empieza y acaba 13,5 px dentro del control
  (antes 24): es 21 px más larga.
