# Plan 007 — Barra superior compacta: diseño técnico

HUs: `.hu/007-barra-superior-compacta/` · Jira: épica NOISY-34.
Comportamiento visible, estados y accesibilidad: `design.md`. Tareas:
`tasks.md`. Propuesta aprobada: «B · Medidor en el borde» del lienzo
<https://claude.ai/artifact/6ZWC8JsnxbYYMAAfuhycgi> (`PropuestaB.dc.html`).

## HU-01 — El umbral es una pastilla que se arrastra sobre la barra (NOISY-35)

### Resumen
Hoy `MeterTrack` apila `MeterBar` y `ThresholdSlider` (el `Slider` del SDK
con `ThresholdMarkerShape`, `ThresholdTrackShape` y `ThresholdFocusShape`,
`SliderInteraction.slideThumb`) en una caja de 48 px, y debajo
`ThresholdLabel` («Umbral 60», que sigue a la marca). Pasa a ser una sola
pieza: una **pastilla** «Umbral 60» sobre la barra, con una raya en el valor
exacto. Desaparece la línea de debajo. El `Slider` del SDK sigue dando el
teclado, el foco y la semántica. La pastilla es un **widget** encima de él y
es la única pieza que se arrastra.

### Decisión 1 — La pastilla es un widget sobre el `Slider`, no un pulgar pintado con `TextPainter`
El `Slider` se queda para lo que ya hace bien: flechas de 1 en 1, Tab,
acciones de ajuste del lector de pantalla y la semántica «Umbral: 60» /
«Umbral: 60, aviso desactivado» (sin cambios). Lo que no puede hacer es el
arrastre de una pastilla que se aparta del valor:

- **Zona de agarre.** Con `slideThumb`, el SDK solo empieza a arrastrar si
  el puntero cae en `overlayRect = Rect.fromCircle(center: thumbCenter,
  radius: overlayShape.width / 2)` (`material_ui-1.11.1/lib/src/slider.dart`,
  líneas 1664 y 1834). Es un cuadrado **centrado en el valor**. En los
  extremos la pastilla se aparta hasta media anchura del valor: con el
  cuadrado del ancho de la pastilla, la mitad lejana no se agarra (umbral 0:
  la mitad derecha de una pastilla de ~100 px). Con el doble de ancho sí se
  agarra, pero entonces en el centro un arrastre que empieza hasta ~50 px
  fuera de la pastilla también la mueve. Las dos cosas incumplen la HU
  («solo se arrastra la pastilla»). El SDK no deja cambiar esa zona
  (`_RenderSlider` es privado).
- **Texto.** Un pulgar con `TextPainter` tendría que medir el texto en
  `build`, con la escala, la fuente y el idioma (`getPreferredSize` no recibe
  la escala del texto), y pintar a mano el desvanecido del final. Un `Text`
  con `overflow: TextOverflow.fade` ya lo hace, crece con el texto al 200 % y
  los tests lo siguen encontrando con `find.text` (también
  `integration_test/threshold_alert_test.dart`, sin cambios).
- **Movimiento reducido.** El pulgar del SDK se desliza 75 ms en cada cambio
  (`_positionAnimationDuration`). Su `AnimationController` solo obedece al
  ajuste del sistema, no al interruptor de la app (`isReducedMotion`). La
  pastilla en widget se coloca directamente con el valor: nunca se anima
  (ver Decisión 4).

Cómo queda el `Slider` (`ThresholdSlider`):
- `thumbShape: SliderComponentShape.noThumb` y
  `overlayShape: SliderComponentShape.noOverlay`. Con una superposición de
  tamaño 0, `_isPointerOnOverlay` nunca es cierto: un toque o un arrastre
  sobre la barra **nunca** mueve el umbral (el criterio «toque fuera de la
  pastilla» queda garantizado por el SDK, como hoy).
- `mouseCursor: SystemMouseCursors.basic` (la barra no es interactiva); la
  pastilla lleva `grab` / `grabbing`.
- Recibe un `FocusNode` propio para que la pastilla pinte el anillo de foco.
- `ThresholdTrackShape` se queda (pista invisible = rectángulo de la barra),
  con el nuevo margen (Decisión 3).

El arrastre es un `GestureDetector` horizontal sobre la pastilla
(`excludeFromSemantics: true`, para no añadir acciones de desplazamiento al
nodo del slider): al empezar guarda el umbral, al moverse acumula `dx` y
llama a `onChanged` con `ThresholdGeometry.valueAfterDrag` si el valor
cambia. Es relativo, como el `slideThumb` de hoy: agarrar la pastilla por
cualquier punto no la hace saltar. Son unas 15 líneas, no un control nuevo:
teclado, foco y semántica siguen siendo del SDK.

Rechazados:
- Pulgar pintado con `TextPainter` (lo que proponía la HU): zona de agarre
  imposible en los extremos, texto medido a mano, deslizamiento que ignora
  el interruptor de la app.
- `overlayShape` del doble del ancho de la pastilla: arrastra desde fuera de
  la pastilla.
- `SliderInteraction.slideOnly`: cualquier arrastre sobre la barra movería
  el umbral.
- Envolver el `Slider` en `IgnorePointer`: bloquea las acciones semánticas
  del nodo (lector de pantalla).

### Decisión 2 — La cuenta de los extremos: `ThresholdGeometry`, funciones puras
`lib/ui/main/widgets/threshold_geometry.dart`, `abstract final class
ThresholdGeometry` sin dependencias de Flutter (solo `dart:math`). Todo en
coordenadas de la barra (0 = inicio de la barra):

```dart
/// Where value [threshold] (0–100) is on a bar [barWidth] wide.
static double markX({required int threshold, required double barWidth});
/// Left edge of a pill [pillWidth] wide: centred on markX, kept inside the
/// bar (clamp(markX - pillWidth / 2, 0, max(0, barWidth - pillWidth))).
static double pillLeft({required int threshold, required double barWidth, required double pillWidth});
/// The threshold after dragging [dx] px from [start]: 1 per bar % , 0–100.
static int valueAfterDrag({required int start, required double dx, required double barWidth});
```

- Invariante (test de propiedad, 0…100): `pillLeft ≤ markX ≤ pillLeft +
  pillWidth` y `0 ≤ pillLeft`, `pillLeft + pillWidth ≤ barWidth`. Así la
  raya siempre cae dentro de la pastilla y la pastilla nunca sale de la
  barra.
- Casos fijos (barra 300, pastilla 100): 0 → izquierda 0, raya 0; 1 → 0, 3;
  50 → 100, 150 (centrada); 99 → 200, 297; 100 → 200, 300. Pastilla igual
  de ancha que la barra → izquierda 0. `barWidth ≤ 0` → `valueAfterDrag`
  devuelve `start`.
- Vive en `lib/ui/main/widgets/`, junto a su único usuario: es geometría de
  la vista, no una regla del ruido (no va a `lib/domain/`).
- La aplica una caja de layout mínima, en dos ficheros (una clase por
  fichero): `ThresholdPillBox` (`SingleChildRenderObjectWidget`) y
  `RenderThresholdPillBox` (`RenderShiftedBox`):
  - `performLayout`: el hijo (la pastilla) se mide con
    `constraints.loosen()` y `maxWidth = barWidth` (si el texto no cabe, la
    pastilla mide la barra y su `Text` se desvanece); la caja mide
    `(maxWidth, child.height)`; el hijo se coloca en
    `inset + ThresholdGeometry.pillLeft(...)`, centrado en vertical.
  - `paint`: pinta el hijo y, encima, la raya en `inset +
    ThresholdGeometry.markX(...)`, centrada en vertical (ver la pregunta
    abierta 1).
  - Hit test de `RenderShiftedBox`: solo acierta dentro de la pastilla. Lo
    demás pasa al `Slider` de debajo, que lo ignora.
- Por qué una caja propia y no `CustomSingleChildLayout`: su tamaño sale de
  `getSize(constraints)` y no puede crecer con la pastilla (texto al 200 %:
  la franja debe crecer, no solapar). Medir el texto con `TextPainter` en
  `build` para darle un alto duplicaría el layout del `Text`.
  `Align`/`FractionalTranslation` no pueden hacer el clamp sin conocer el
  ancho de la pastilla.

### Decisión 3 — Ficheros: qué se borra, qué cambia
- **Se borran** `threshold_marker_shape.dart` y `threshold_focus_shape.dart`:
  los sustituyen `noThumb` / `noOverlay` del SDK y el anillo de la pastilla.
- **`git mv threshold_label.dart threshold_pill.dart`**: `ThresholdLabel` →
  `ThresholdPill`. Conserva el texto (`thresholdLabel`, y con el aviso
  apagado `'$label · ${thresholdAlertOff}'`), `ExcludeSemantics`, una línea
  con `TextOverflow.fade`. Gana: la cápsula (`ShapeDecoration` con
  `StadiumBorder`, relleno `thresholdMarker`, contorno
  `thresholdMarkerOutline` de `AppSpacing.thresholdMarkerOutline`, por fuera),
  el texto en `thresholdMarkerOutline` con `AppTypography.thresholdPill`, la
  atenuación (Decisión 5), el anillo de foco (`focused`) con el patrón de
  `Pressable` (`Positioned.fill` a `-(focusRingGap + focusRingWidth)`, borde
  `focusRing`) y la diana: `ConstrainedBox(minHeight: AppSpacing.minTarget)`
  transparente con la cápsula (mín. `thresholdPillHeight`) centrada. Sigue
  siendo `StatelessWidget`.
- **`threshold_slider.dart`**: `ThresholdSlider` pasa a `StatefulWidget`
  (`FocusNode` y el arrastre: `_dragStart`, `_dragDx`). `build`:
  `LayoutBuilder` (ancho de la barra = `maxWidth - 2 * inset`) →
  `Stack(alignment: center)` con el `Slider` (alto `minTarget`) y
  `ThresholdPillBox(threshold, inset, markColor, child: MouseRegion(grab) →
  GestureDetector(drag) → ListenableBuilder(focusNode) → ThresholdPill)`.
  `inset` pasa de `minTarget / 2` (24) a `focusRingGap + focusRingWidth` (4):
  el margen solo existía para agarrar la marca de 4 px en 0 y 100. Ahora la
  pastilla no sale de la barra y solo hace falta sitio para el anillo. La
  barra se alarga 40 px (como en la propuesta B, margen 4).
- **`meter_track.dart`**: quita `ThresholdLabel` y el `Column`. Queda el
  `Stack` con `MeterBar` (con `ThresholdSlider.inset` como hoy) y
  `ThresholdSlider`. El `SizedBox(height: minTarget)` pasa a
  `ConstrainedBox(minHeight: minTarget)`: crece con la pastilla. El nivel
  sigue repintando solo la barra (`ValueListenableBuilder` sin cambios): la
  pastilla no escucha el nivel.
- **Nuevos**: `threshold_geometry.dart`, `threshold_pill_box.dart`,
  `render_threshold_pill_box.dart` (los tres en `lib/ui/main/widgets/`).
- `threshold_track_shape.dart`, `meter_bar.dart`, `main_compact_layout.dart`
  y `main_expanded_layout.dart`: sin cambios (los layouts ya pasan
  `thickness`).

### Decisión 4 — Sin animación de posición, en ningún modo
La pastilla y la raya se colocan con el valor actual, en cada layout. Al
arrastrar siguen al dedo paso a paso (1 % de barra, 3–13 px): es
manipulación directa, y un deslizamiento detrás del dedo se notaría como
retraso. Con las flechas o un cambio desde Ajustes saltan un paso, o detrás
del panel modal. Así «movimiento reducido → salta sin animación» se cumple
sin ramificar (`isReducedMotion` no hace falta). Solo el pulgar invisible del
SDK sigue deslizándose 75 ms; se ve únicamente en el rectángulo semántico,
como hoy. Rechazado: `AnimatedPositioned` + `isReducedMotion`, más código
para una animación que estorba al arrastrar.

### Decisión 5 — Colores y atenuación
- Relleno `thresholdMarker` (= `labelPrimary`: negro / blanco). Texto, raya y
  contorno en `thresholdMarkerOutline` (blanco / negro), como la propuesta B.
  No cambian por encima del umbral: la pastilla no lee el nivel.
- Aviso desactivado: **solo el relleno** baja a
  `AppColors.thresholdDimmedOpacity` (0,6). Texto, raya y contorno siguen
  opacos. Si se atenuara todo, el texto quedaría a ~3,2:1 en claro; así se
  queda por encima de 4,5:1 (cuentas en `design.md` §2). Es la misma regla de
  hoy: la marca se atenúa, el contorno no.
- Alto contraste: igual (ya es el máximo contraste: negro/blanco).

### Tokens (`lib/ui/core/theme/`)
| Token | Valor | Motivo |
|---|---|---|
| `AppSpacing.thresholdPillHeight` | 32 | alto mínimo visible de la cápsula (propuesta B); crece con el texto |
| `AppSpacing.thresholdMarkWidth` | 3 | raya (propuesta B); sustituye a `thresholdMarkerWidth` (4), que se borra |
| `AppSpacing.thresholdMarkHeight` | 16 | raya (propuesta B) |
| `AppTypography.thresholdPill` | `subheadline` (15/20) w600 + cifras tabulares | «Umbral 60» legible sobre la barra; las cifras tabulares evitan que la pastilla baile de ancho al arrastrar |

Se reutilizan: `AppSpacing.sm` (12, relleno horizontal de la cápsula),
`thresholdMarkerOutline` (1,5), `focusRingGap`/`focusRingWidth`, `minTarget`,
`AppColors.thresholdMarker`, `thresholdMarkerOutline`, `focusRing`,
`thresholdDimmedOpacity`. Ningún color nuevo.

### Textos (l10n)
Sin claves nuevas ni textos visibles nuevos: `thresholdLabel`,
`thresholdAlertOff`, `thresholdSemantics` y `thresholdOffSemantics` siguen
igual en ES y EN. Solo se actualizan las descripciones `@thresholdLabel` y
`@thresholdAlertOff` de `app_en.arb` («inside the threshold pill on the
meter»). El separador `' · '` sigue en el widget, como hoy.

### Datos y contratos
Sin red, sin disco, sin ajustes nuevos. El umbral se guarda como hoy
(`onThresholdChanged` → `SettingsRepository`), en cada paso del arrastre.

### Estrategia de tests (Test-First)
- **Unit** `test/ui/main/threshold_geometry_test.dart` (nuevo): casos fijos
  0, 1, 50, 99 y 100; invariante 0…100 con varios anchos (pastilla estrecha,
  igual a la barra); `valueAfterDrag` (+20 % → +20, redondeo, tope en 0 y
  100, barra de ancho 0).
- **Widget** `test/ui/main/threshold_meter_test.dart` (se reescribe la parte
  de la marca; los grupos «over the threshold» y a11y se quedan):
  compacto y expandido →
  - pastilla «Threshold 60» centrada en el 60 % de la barra, raya en el 60 %
    exacto; ningún `Text` del umbral fuera de la pastilla (`find.text` es
    descendiente de `ThresholdPill`; `ThresholdLabel` ya no existe);
  - posiciones en 0, 1, 50, 99 y 100: pastilla dentro de la barra, raya en
    `bar.left + bar.width * t / 100` (`paints..rect`/`rrect` de
    `RenderThresholdPillBox`);
  - diana: alto de la zona de la pastilla ≥ 48; control a 4 px de la barra
    por cada lado;
  - mismo relleno y contorno antes y después de `makeNoise` (no cambia de
    color);
  - arrastrar la pastilla (desde su centro y, en 0, desde su borde derecho)
    → 1 en 1, guardado en `settings`; arrastrar o tocar la barra fuera de la
    pastilla → sin cambios;
  - flechas → ±1 y anillo de foco alrededor de la pastilla (rectángulo del
    anillo contiene el de la pastilla, color `focusRing`); sin foco, sin
    anillo;
  - semántica igual que hoy (EN/ES, aviso apagado);
  - aviso apagado: relleno con alfa 0,6, texto y contorno opacos, «Threshold
    60 · Alert off», arrastrable;
  - 320 × 640 al 200 % con el aviso apagado (ES): pastilla dentro de la
    barra, `Text` con `fade`, sin excepciones;
  - texto al 200 % en compacto (390) y expandido (1280 × 800): el
    rectángulo de la pastilla no corta el del número ni el de los controles;
  - movimiento reducido (`disableAnimations: true`) y normal: tras
    `settings.update(threshold: 20)` y **un** `pump()`, la pastilla ya está
    en su sitio;
  - `expectAccessibilityGuidelines` (contraste del texto) en claro y oscuro,
    con el aviso activado y desactivado, por encima del umbral.
- **Widget** `test/ui/settings/settings_panel_test.dart`: el test «the
  threshold of the panel and the one of the meter» arrastra desde el centro
  de `ThresholdPill` en vez de calcular la marca con `ThresholdSlider.inset`.
- **Widget** `test/ui/main/main_screen_test.dart`: el orden de Tab (umbral,
  luego micro) debe seguir en verde sin cambios.
- **integration_test** `integration_test/threshold_alert_test.dart`: sin
  cambios (`find.text(thresholdLabel(60))` y el ajuste por semántica siguen
  valiendo). Red de seguridad.

### Ponytail
- Se reutilizan el `Slider` del SDK (teclado, foco, semántica), sus formas
  `noThumb`/`noOverlay`, `ThresholdTrackShape`, el texto de `ThresholdLabel`
  (renombrado), el patrón del anillo de `Pressable` y los colores de la
  marca. Se borran dos formas a medida. Balance: 2 ficheros borrados y 3
  nuevos, uno de ellos de funciones puras.
- `ponytail:` la caja de layout propia (`RenderThresholdPillBox`) existe
  solo porque ningún widget del SDK coloca un hijo con clamp y a la vez
  crece con su alto. Techo: un solo hijo. Si la HU-02 necesitara otra cosa
  sobre la barra, se amplía esta caja, no se crea otra.
- `ponytail:` el arrastre propio no tiene inercia ni háptica, igual que el
  `Slider` de hoy. Si se pidiera háptica por paso en iOS, se añade en
  `onChanged` del arrastre.
- `ponytail:` solo LTR (la app está en ES/EN). Con un idioma RTL habría que
  reflejar `markX` y el signo de `dx`, que están en `ThresholdGeometry`.

### Fuera de alcance (de la HU)
Reorganizar la franja expandida (HU-02); cambiar rango, paso o guardado del
umbral; un globo con el valor al arrastrar.

## HU-02 — La franja de la pizarra ocupa la mitad (NOISY-36)
Pendiente de diseño (después de HU-01). Usará `MeterTrack` con la pastilla
de HU-01 tal cual (barra a todo el ancho, `meterBarExpanded`).

## Preguntas abiertas (HU-01)
Las dos cambian lo que ve el usuario y la HU no las resuelve. El diseño las
deja en un solo sitio para que cambiar la respuesta sea local. Mientras no
haya respuesta, se implementa **la lectura literal de la HU**, que es la que
está escrita aquí.

1. **¿Dónde va la raya respecto al texto?** La HU pide la pastilla
   «centrada en el 60 %» con la raya «dentro» marcando el 60 exacto, es
   decir, en el centro, **cruzando el texto** «Umbral 60». En la propuesta B
   la raya va a la izquierda del texto («┃ Umbral 60») y la pastilla está
   centrada, así que la raya no cae en el 60. Opciones:
   a) (literal HU, por defecto) pastilla centrada, raya en el centro, por
      encima del texto;
   b) como la propuesta B: la raya al principio y la pastilla anclada en
      ella (no centrada; en los extremos la raya acaba cruzando el texto
      igual);
   c) pastilla centrada y raya que asoma por arriba y por abajo de la
      pastilla (marca el valor sin tapar el texto; dentro de la diana de
      48).
   Impacto: a) y c) solo cambian el pintado de la raya en
   `RenderThresholdPillBox.paint`; b) cambia además el ancla de
   `ThresholdGeometry.pillLeft`.
2. **En 0 y 100 exactos (y en 1–4 / 96–99), la raya cae sobre el extremo
   redondo de la pastilla**, donde casi no hay relleno: medio fuera, poco
   visible en claro (blanco sobre vidrio). Opciones:
   a) (literal HU, por defecto) raya exacta y pastilla dentro de la barra,
      aunque en 0/100 la raya quede en la punta;
   b) la pastilla puede sobresalir de la barra hasta su radio (16 px,
      dentro de la franja) para que la raya caiga en la parte recta;
   c) la raya no se acerca al borde de la pastilla más que su radio: deja
      de marcar el valor exacto en los extremos (hasta ~5 % en un móvil).
   Impacto: b) y c) añaden un margen mínimo en `ThresholdGeometry.pillLeft`
   / `markX` y cambian sus casos de test.
