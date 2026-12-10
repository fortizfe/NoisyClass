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

## HU-02 — La franja de la pizarra en dos pisos

### 1. Anatomía (expandido, ≥ 840; el compacto no cambia)
```
╭────────────────────────────────────────────────────────────────────────────────────╮
│  42  de 100            ╭───────────╮ ╭───────────────╮ │ [🎤 Apagar micrófono]        │
│      Nivel de ruido    │ Avisos 2 ↺│ │★ Estrellas 1 ↺│ │ [⛶ Pantalla completa] [⚙ Ajustes]
│                        ╰───────────╯ ╰───────────────╯                              │
│  ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓│  Umbral 60 ┃│░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░  │
╰────────────────────────────────────────────────────────────────────────────────────╯
 (los tres botones van en la misma fila; aquí se parten solo por el ancho del dibujo)
 vidrio: margen 24, radio 24, relleno 16 a los lados, 8 arriba, 4 abajo
```
| Pieza | Medidas | Estilo / token |
|---|---|---|
| Número | 56–96 pt, el 7 % del alto de la ventana (decisión del usuario), siempre tan ancho como «100» | `meterValueExpanded`, `labelPrimary`, escala del texto hasta 130 % |
| «de 100» y estado | a 12 del número, en columna; estado debajo | `bodyMedium` (15/20) `labelSecondary`; «▲ Por encima del umbral» en `over`; sin nivel, `MeterStatusLine` con su icono |
| Hueco | flexible, al menos 16 | — |
| Píldora de contador | alto 48, cápsula `groupFill`; 12 de relleno inicial; [★ 32 + 8]; etiqueta corta + 8; número; ↺ 48 | etiqueta `bodyMedium` `labelSecondary`; número `counterExpanded` 24/28 w700 tabular `labelPrimary`; ↺ `ControlButton` (`accent`, icono 22) |
| Entre píldoras | 8 | — |
| Separador | 1 × 32, 12 a cada lado | `separator` (= `meterTrack`), decorativo |
| Botones | 48 de alto, 8 entre ellos; con etiqueta (`LabeledControlButton`) o solo icono (`ControlButton`, 48 × 48) | `accent`, `headline` |
| Barra | a todo el ancho de la franja, 24 de alto, como hoy (decisión del usuario), empieza 13,5 dentro | `MeterTrack` de HU-01, con su pastilla |

Alto a 1376 × 768, texto al 100 %: 8 + 56 + 48 + 4 = **116 px** (hoy ~200). Con
el número a 96 (pizarra alta): 156 px.

### 2. Recorte (poco ancho o texto grande)
| Paso | Cuándo | Qué se ve |
|---|---|---|
| 0 | cabe todo | como §1 |
| 1 | la fila no cabe con las etiquetas enteras | «Avisos» y «Estrellas» se desvanecen por el final (el número nunca encoge); los botones conservan su etiqueta |
| 2 | ni sin etiquetas caben los botones con etiqueta | botones solo con icono, con tooltip y el mismo nombre accesible; los contadores, sin etiqueta («2 ↺», «★ 1 ↺»), aunque sobre sitio: nunca vuelven las etiquetas que ya se fueron |
| 3 | ni con botones solo con icono cabe la fila | dos filas: número y estado arriba; contadores, separador y botones debajo, alineados al final (si aun así no caben, siguen en otra línea, nunca se cortan). La franja crece |

- El paso lo deciden el ancho de la ventana, el idioma y la escala del texto,
  nunca el estado. Pasar el umbral, apagar el micro o entrar en pantalla
  completa no cambia ningún botón de sitio (se mide la más larga de las dos
  etiquetas de cada botón, y el del micrófono mide siempre lo de la más
  larga). Tampoco los contadores: cada número se mide con al menos dos
  cifras, así que el aviso 10 o un reinicio no cambian el paso.
- Referencia (ES, 100 %): 1376 → paso 0; 1000 y 840 → paso 2, en una fila;
  840 y 1376 al 200 % → pasos 3 y 2.
- Los cambios de paso son instantáneos al redimensionar (sin animación).

```
paso 2 (840 × 800, 100 %)
╭──────────────────────────────────────────────────────────────╮
│  42  de 100              ╭──────╮ ╭────────╮ │ [🎤] [⛶] [⚙]  │
│      Nivel de ruido      │ 2  ↺ │ │ ★ 1  ↺ │ │               │
│  ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓│  Umbral 60 ┃│░░░░░░░░░░░░░░░░░░░░░░░ │
╰──────────────────────────────────────────────────────────────╯
paso 3 (840 × 800, 200 %)
╭──────────────────────────────────────────────────────────────╮
│  42  de 100                                                  │
│      Nivel de ruido                                          │
│                 ╭────────╮ ╭──────────╮ │ [🎤] [⛶] [⚙]       │
│                 │ 2   ↺  │ │ ★ 1   ↺  │ │                    │
│  ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓│   Umbral 60  ┃│░░░░░░░░░░░░░░░░░░░░░░░░░░ │
╰──────────────────────────────────────────────────────────────╯
```

### 3. Estados
| Estado | Número | Debajo de «de 100» | Barra |
|---|---|---|---|
| Escuchando | nivel | «Nivel de ruido» (`labelSecondary`) | `accent` |
| Por encima del umbral (aviso activado) | nivel | «▲ Por encima del umbral» en `over`, con icono: nunca solo el color | `over` |
| Micro apagado / en pausa / perdido | «—» | `MeterStatusLine`: icono + «Micrófono apagado» / «En pausa» / motivo | vacía |
| Estrellas desactivadas | — | — | — (la píldora de estrellas no está y no deja hueco) |
| Contador en 0 / estrellas sin progreso | — | — | — (su ↺ desactivado, al 40 %, sin foco) |

### 4. Píldoras de los contadores
- «Avisos 2 [↺]» y «★ Estrellas 1 [↺]» (EN «Alerts 2», «★ Stars 1»), con la
  estrella y su anillo de progreso de siempre.
- ↺ solo con icono, con tooltip y nombre accesible: «Reiniciar contador de
  avisos» / «Reset alert counter» y «Reiniciar estrellas» / «Reset stars».
  Abre el diálogo de siempre (§4.6 de `001/design.md`). Tras confirmar, el
  contador queda en 0 y el foco pasa a la lectura.
- Lector de pantalla: la lectura dice lo mismo que hoy («Avisos en esta
  sesión: 2», «Estrellas: 1»). La estrella nueva se anuncia una vez.
- Contraste (claro / oscuro): la etiqueta `labelSecondary` sobre `groupFill`
  sobre el vidrio da ≈ 5,5:1 / 6,5:1 y el número ≥ 15:1. Lo comprueba
  `expectAccessibilityGuidelines`.

### 5. Teclado y lector de pantalla
- Orden de Tab, el de lectura (`plan.md` Decisión 4): ↺ avisos, ↺ estrellas,
  Micrófono, Pantalla completa, Ajustes, pastilla del umbral. Los ↺
  desactivados se saltan. El foco siempre visible: anillo `focusRing` de
  `Pressable` y de la pastilla.
- Lector de pantalla, por geometría: medidor («Nivel de ruido: 42 de 100»),
  contadores, botones, umbral.
- Dianas de 48 en todos los controles, en los tres pasos.

### 6. Movimiento
Nada nuevo. El desvanecido de las etiquetas es un recorte (`TextOverflow.fade`),
no una animación. El cambio de paso al redimensionar es instantáneo. El ↺
desactivado conserva el `AnimatedOpacity` de `ControlButton`, que ya respeta
el movimiento reducido. La pastilla, como en HU-01.

### 7. Texto grande (hasta 200 %)
El número y el de las píldoras crecen hasta el 130 %, el resto hasta el
200 %. La fila llega como mucho al paso 3 y crece en alto. La franja crece,
nada se corta ni se solapa, y las bolas conservan su alto mínimo: si no
caben, la pantalla se desplaza, como hoy (`PlayAreaScrollView`).

### 8. Ajustes y pantalla completa
- El panel de Ajustes sale justo debajo de la franja, sea cual sea su alto
  (`SettingsAnchor`, sin cambios).
- Al entrar o salir de pantalla completa cambia el alto de la ventana. El
  número se recalcula (56–96) y el paso de recorte se vuelve a medir.
