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
pieza: una **pastilla** sobre la barra con una raya en el valor exacto y el
texto a un lado («┃ Umbral 30» en la mitad izquierda, «Umbral 70 ┃» pasada
la mitad). Desaparece la línea de debajo. El `Slider` del SDK sigue dando el
teclado, el foco y la semántica. La pastilla es un **widget** encima de él y
es la única pieza que se arrastra.

### Decisiones del usuario (2026-12-10)
- La raya marca **siempre** el valor exacto y el texto va **a un lado** de
  ella, sin taparlo: a la derecha en la mitad izquierda de la barra, a la
  izquierda pasada la mitad. — fuente: usuario (2026-12-10)
- En 0 y 100 la pastilla puede sobresalir del final de la barra ~10 px (su
  relleno del lado de la raya), nunca de la franja. La raya nunca cae sobre
  la punta redonda. Sustituye a «se queda en el borde de la barra y su raya
  interior se desplaza». — fuente: usuario (2026-12-10)

### Decisión 1 — La pastilla es un widget sobre el `Slider`, no un pulgar pintado con `TextPainter`
El `Slider` se queda para lo que ya hace bien: flechas de 1 en 1, Tab,
acciones de ajuste del lector de pantalla y la semántica «Umbral: 60» /
«Umbral: 60, aviso desactivado» (sin cambios). Lo que no puede hacer es el
arrastre de una pastilla que no está centrada en el valor:

- **Zona de agarre.** Con `slideThumb`, el SDK solo empieza a arrastrar si
  el puntero cae en `overlayRect = Rect.fromCircle(center: thumbCenter,
  radius: overlayShape.width / 2)` (`material_ui-1.11.1/lib/src/slider.dart`,
  líneas 1664 y 1834): un cuadrado **centrado en el valor**. La pastilla se
  extiende hacia un solo lado de la raya, así que con un cuadrado del ancho
  de la pastilla la mitad lejana no se agarra. Con el doble de ancho sí se
  agarra, pero un arrastre que empieza en la barra al otro lado de la raya
  también la mueve. Las dos cosas incumplen la HU («solo se arrastra la
  pastilla»). El SDK no deja cambiar esa zona (`_RenderSlider` es privado).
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
  (Decisión 5).

Cómo queda el `Slider` (`ThresholdSlider`):
- `thumbShape: SliderComponentShape.noThumb` y
  `overlayShape: SliderComponentShape.noOverlay`. Con una superposición de
  tamaño 0, `_isPointerOnOverlay` nunca es cierto: un toque o un arrastre
  sobre la barra **nunca** mueve el umbral.
- `mouseCursor: SystemMouseCursors.basic` (la barra no es interactiva); la
  pastilla lleva `grab` / `grabbing`.
- Recibe un `FocusNode` propio para que la pastilla pinte el anillo de foco.
- `ThresholdTrackShape` se queda (pista invisible = rectángulo de la barra),
  con el nuevo margen (Decisión 4).

El arrastre es un `GestureDetector` horizontal sobre la pastilla
(`excludeFromSemantics: true`, para no añadir acciones de desplazamiento al
nodo del slider): al empezar guarda el umbral, al moverse acumula `dx` y
llama a `onChanged` con `ThresholdGeometry.valueAfterDrag` si el valor
cambia. Es relativo, como el `slideThumb` de hoy: agarrar la pastilla por
cualquier punto no la hace saltar. Lleva `dragStartBehavior:
DragStartBehavior.down`: con el `start` por defecto, cuando otro recognizer
compite (la franja que se desplaza con texto grande) se pierde el *slop*
(18 px en táctil) y la pastilla iría ~6 pasos detrás del dedo todo el
arrastre (revisión del PR #31). Mientras se arrastra no hay anillo de foco
(`design.md` §4); al soltar vuelve si sigue con el foco. Son unas 15
líneas, no un control nuevo: teclado, foco y semántica siguen siendo del
SDK.

Rechazados:
- Pulgar pintado con `TextPainter` (lo que proponía la HU): zona de agarre
  imposible, texto medido a mano, deslizamiento que ignora el interruptor de
  la app.
- `overlayShape` del doble del ancho de la pastilla: arrastra desde fuera de
  la pastilla.
- `SliderInteraction.slideOnly`: cualquier arrastre sobre la barra movería
  el umbral.
- Envolver el `Slider` en `IgnorePointer`: bloquea las acciones semánticas
  del nodo (lector de pantalla).

### Decisión 2 — La geometría: `ThresholdGeometry`, funciones puras
`lib/ui/main/widgets/threshold_geometry.dart`, `abstract final class
ThresholdGeometry` sin dependencias de Flutter (solo `dart:math`). Todo en
coordenadas de la barra (0 = inicio de la barra). `anchor` = distancia del
borde de la pastilla del lado de la raya al centro de la raya =
`AppSpacing.xs + AppSpacing.thresholdMarkWidth / 2` (8 + 1,5 = 9,5 px, el
«~10 px» del usuario).

```dart
/// Where value [threshold] (0–100) is on a bar [barWidth] wide.
static double markX({required int threshold, required double barWidth});

/// Whether the text goes right of the mark (left half) or left of it
/// (past the middle). Within [GestureTokens.thresholdFlipBand] of 50 it
/// keeps [previous] (no flicker while dragging); with no [previous],
/// threshold <= 50 → right.
static bool textOnRight({required int threshold, bool? previous});

/// The threshold after dragging [dx] px from [start]: 1 per bar %, 0–100.
static int valueAfterDrag({required int start, required double dx, required double barWidth});
```

**Regla del lado (sin parpadeo).** Con una regla fija «≤ 50 derecha, > 50
izquierda», un dedo que tiembla entre 50 y 51 haría saltar la pastilla de
lado (todo su ancho) en cada paso. Se usa **histéresis** de
`GestureTokens.thresholdFlipBand` = 3 pasos:
- `threshold < 50 - 3` (≤ 46) → texto a la derecha;
- `threshold > 50 + 3` (≥ 54) → texto a la izquierda;
- 47–53 → se queda el lado anterior; sin lado anterior (al montar),
  `threshold <= 50` → derecha.

Arrastrando hacia la derecha desde 30 cambia al llegar a 54; volviendo, al
bajar a 46. Un temblor dentro de 47–53 no cambia nada. El lado se elige por
la mitad (lo que dijo el usuario) porque es el lado con más sitio: la
pastilla siempre tiene al menos ~47 % de la barra para el texto.
Rechazados: regla fija en 50 (parpadea); «cambiar solo cuando no cabe»
(cambiaría cerca del final y casi siempre con el texto a la derecha, no lo
que pidió el usuario); recordar el lado entre sesiones (no aporta nada).

- El lado anterior lo guarda el estado de `ThresholdSlider` (`bool?
  _textOnRight`, recalculado en `build` con `previous: _textOnRight`). Mismo
  valor + mismo lado anterior = mismo dibujo: determinista y testeable.
- **Invariantes** (test de propiedad, 0…100, varios anchos): raya en
  `barWidth * t / 100`; del lado que da `textOnRight` (con y sin lado
  anterior) quedan al menos `barWidth * (50 - 3) / 100` de barra. La raya a
  `anchor` del borde y el sobresaliente ≤ `anchor` en 0 y 100 los
  comprueban los tests de widget (posiciones en 0, 1, 50, 99 y 100).
- **Casos fijos** (barra 300): `markX` 0 → 0, 50 → 150, 51 → 153,
  100 → 300;
  - `textOnRight(52, previous: true)` → true; `(54, true)` → false;
    `(48, false)` → false; `(46, false)` → true; `(50)` → true; `(51)` →
    false;
  - `valueAfterDrag`: +60 px en 300 → +20, redondeo, tope 0 y 100, barra de
    ancho 0 → `start`.
- Vive en `lib/ui/main/widgets/`, junto a su único usuario: es geometría de
  la vista, no una regla del ruido (no va a `lib/domain/`).
- La aplican un `Padding` y un `Align` dentro del `LayoutBuilder` de
  `ThresholdSlider` (revisión del PR #31; sustituye a la caja de layout
  propia `RenderThresholdPillBox`, que se borra):
  - texto a la derecha: `Padding(left: inset + markX - anchor, right:
    inset)` + `Align(centerLeft, heightFactor: 1)`; texto a la izquierda:
    `Padding(left: inset, right: inset + barWidth - markX - anchor)` +
    `Align(centerRight, heightFactor: 1)`. Los rellenos nunca son negativos
    (`inset > anchor`, `0 ≤ markX ≤ barWidth`, `barWidth ≥ 0`);
  - el ancho máximo de la pastilla es el hueco que deja el `Padding`: de la
    raya al final de la barra del lado del texto, + `anchor`. Si el texto no
    cabe, la pastilla mide eso y su `Text` se desvanece. El `Align` la
    coloca por su borde del lado de la raya sin conocer su ancho, así que
    la raya queda a `anchor` de ese borde, en el valor exacto;
  - `heightFactor: 1`: la caja mide lo que la pastilla, que crece con el
    texto al 200 % (la franja crece, no solapa);
  - `Padding` y `Align` solo aciertan dentro de la pastilla: lo demás pasa
    al `Slider` de debajo, que lo ignora.

### Decisión 3 — Ficheros: qué se borra, qué cambia
- **Se borran** `threshold_marker_shape.dart` y `threshold_focus_shape.dart`:
  los sustituyen `noThumb` / `noOverlay` del SDK, la raya de la pastilla y su
  anillo.
- **`git mv threshold_label.dart threshold_pill.dart`**: `ThresholdLabel` →
  `ThresholdPill` (`threshold`, `alertEnabled`, `textOnRight`, `focused`).
  Conserva el texto (`thresholdLabel`, y con el aviso apagado
  `'$label · ${thresholdAlertOff}'`), `ExcludeSemantics`, una línea con
  `TextOverflow.fade`. Gana:
  - la cápsula (`ShapeDecoration` con `StadiumBorder`, relleno
    `thresholdMarker`, contorno `thresholdMarkerOutline` de
    `AppSpacing.thresholdMarkerOutline`, por fuera), mín.
    `thresholdPillHeight`;
  - el contenido en una `Row`: con `textOnRight`, `[raya, xs, Flexible(texto)]`
    y relleno `xs` a la izquierda y `sm` a la derecha; sin él, el espejo
    (`[Flexible(texto), xs, raya]`, relleno `sm` / `xs`). Raya
    `thresholdMarkWidth × thresholdMarkHeight`, color
    `thresholdMarkerOutline`, extremos redondeados. Así el centro de la raya
    queda a `anchor` del borde (lo que suponen los rellenos de la Decisión 2);
  - el texto en `thresholdMarkerOutline` con `AppTypography.thresholdPill`;
  - la atenuación (Decisión 6), el anillo de foco con el patrón de
    `Pressable` (`Positioned.fill` a `-(focusRingGap + focusRingWidth)`,
    borde `focusRing`) y la diana: `ConstrainedBox(minHeight:
    AppSpacing.minTarget)` transparente con la cápsula centrada.
  Sigue siendo `StatelessWidget`.
- **`threshold_slider.dart`**: `ThresholdSlider` pasa a `StatefulWidget`
  (`FocusNode`, arrastre `_dragStart`/`_dragDx`, lado `_textOnRight`).
  `build`: `LayoutBuilder` (ancho de la barra = `maxWidth - 2 * inset`) →
  `Stack(alignment: center)` con el `Slider` (alto `minTarget`) y
  `Padding → Align → MouseRegion(grab) → GestureDetector(drag, down) →
  ListenableBuilder(focusNode) → ThresholdPill` (Decisión 2). Constantes estáticas
  `anchor` y `inset` (Decisión 4).
- **`meter_track.dart`**: quita `ThresholdLabel` y el `Column`. Queda el
  `Stack` con `MeterBar` (con `ThresholdSlider.inset` como hoy) y
  `ThresholdSlider`. El `SizedBox(height: minTarget)` pasa a
  `ConstrainedBox(minHeight: minTarget)`: crece con la pastilla. El nivel
  sigue repintando solo la barra (`ValueListenableBuilder` sin cambios): la
  pastilla no escucha el nivel.
- **Nuevo**: `threshold_geometry.dart` (en `lib/ui/main/widgets/`).
  `threshold_pill_box.dart` y `render_threshold_pill_box.dart` existieron
  hasta la revisión del PR #31: los sustituyen `Padding` + `Align`.
- `threshold_track_shape.dart`, `meter_bar.dart`, `main_compact_layout.dart`
  y `main_expanded_layout.dart`: sin cambios (los layouts ya pasan
  `thickness`).

### Decisión 4 — Margen de la barra: `anchor` + anillo = 13,5 px
`ThresholdSlider.inset` pasa de `minTarget / 2` (24) a `anchor +
focusRingGap + focusRingWidth` (9,5 + 4 = 13,5). En 0 y 100 la pastilla
sobresale de la barra como mucho `anchor` y el anillo 4 px más: todo queda
dentro del control, y el control dentro de la franja. La barra se alarga
21 px.

### Decisión 5 — Sin animación de posición, en ningún modo
La pastilla se coloca con el valor actual. Al arrastrar sigue al dedo paso a
paso (1 % de barra, 3–13 px): es manipulación directa, y un deslizamiento
detrás del dedo se notaría como retraso. El cambio de lado también es un
salto (una vez, gracias a la histéresis). Con las flechas o un cambio desde
Ajustes salta un paso, o detrás del panel modal. Así «movimiento reducido →
salta sin animación» se cumple sin ramificar (`isReducedMotion` no hace
falta). Solo el pulgar invisible del SDK sigue deslizándose 75 ms, y eso solo
se ve en el rectángulo semántico, como hoy. Rechazado: `AnimatedPositioned`
+ `isReducedMotion` (más código para una animación que estorba al
arrastrar).

### Decisión 6 — Colores y atenuación
- Relleno `thresholdMarker` (= `labelPrimary`: negro / blanco). Texto, raya y
  contorno en `thresholdMarkerOutline` (blanco / negro), como la propuesta B.
  No cambian por encima del umbral: la pastilla no lee el nivel.
- Aviso desactivado: **solo el relleno** baja a
  `AppColors.thresholdDimmedOpacity` (0,6). Texto, raya y contorno siguen
  opacos. Si se atenuara todo, el texto quedaría a ~3,3:1 en claro; así se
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
| `GestureTokens.thresholdFlipBand` | 3 (pasos) | histéresis del cambio de lado (Decisión 2); el comentario de la clase pasa a cubrir también el umbral |

Se reutilizan: `AppSpacing.xs` (8: relleno del lado de la raya y hueco
raya–texto), `AppSpacing.sm` (12: relleno del lado del texto),
`thresholdMarkerOutline` (1,5), `focusRingGap`/`focusRingWidth`,
`minTarget`, `AppColors.thresholdMarker`, `thresholdMarkerOutline`,
`focusRing`, `thresholdDimmedOpacity`. Ningún color nuevo.

### Textos (l10n)
Sin claves nuevas ni textos visibles nuevos: `thresholdLabel`,
`thresholdAlertOff`, `thresholdSemantics` y `thresholdOffSemantics` siguen
igual en ES y EN. Solo se actualizan las descripciones `@thresholdLabel` y
`@thresholdAlertOff` de `app_en.arb` («inside the threshold pill on the
meter, beside its mark»). El separador `' · '` sigue en el widget, como hoy.

### Datos y contratos
Sin red, sin disco, sin ajustes nuevos. El umbral se guarda como hoy
(`onThresholdChanged` → `SettingsRepository`), en cada paso del arrastre.

### Estrategia de tests (Test-First)
- **Unit** `test/ui/main/threshold_geometry_test.dart` (nuevo): los casos
  fijos y las invariantes de la Decisión 2, la secuencia de histéresis
  (30 → 53 derecha, 54 izquierda, 47 izquierda, 46 derecha) y
  `valueAfterDrag`.
- **Widget** `test/ui/main/threshold_meter_test.dart` (se reescribe la parte
  de la marca; los grupos «over the threshold» y a11y se quedan), en
  compacto y expandido:
  - en 60: raya en el 60 % exacto de la barra, texto «Threshold 60» a la
    izquierda de la raya; en 30, a la derecha; ningún `Text` del umbral
    fuera de la pastilla (`find.text` es descendiente de `ThresholdPill`;
    `ThresholdLabel` ya no existe);
  - posiciones en 0, 1, 50, 99 y 100: centro de la raya en `bar.left +
    bar.width * t / 100`; la pastilla no pasa de `bar.left - 9,5` ni de
    `bar.right + 9,5`; el rectángulo del texto no corta el de la raya;
  - arrastre de 45 a 55 y vuelta a 49: un solo cambio de lado (a la ida, en
    54) y ninguno a la vuelta;
  - diana: alto de la zona de la pastilla ≥ 48; control a 13,5 px de la
    barra por cada lado;
  - mismo relleno y contorno antes y después de `makeNoise` (no cambia de
    color);
  - arrastrar la pastilla (desde la raya y desde el final del texto) → 1 en
    1, guardado en `settings`, y 10 pasos con el 10 % de la barra, no más;
    un solo movimiento del 10 % desde la raya → 70, también en 320 × 640
    al 200 % (la franja se desplaza y compite por el gesto: sin el *slop*
    perdido); arrastrar o tocar la barra fuera de la pastilla → sin
    cambios;
  - arrastrando no hay anillo de foco; al soltar vuelve si sigue con el
    foco;
  - flechas → ±1 y anillo de foco alrededor de la pastilla (el rectángulo del
    anillo contiene el de la pastilla, color `focusRing`); sin foco, sin
    anillo;
  - semántica igual que hoy (EN/ES, aviso apagado);
  - aviso apagado: relleno con alfa 0,6, texto, raya y contorno opacos,
    «Threshold 60 · Alert off», arrastrable;
  - 320 × 640 al 200 % con el aviso apagado (ES), en 30 y en 70: la
    pastilla ocupa justo su hueco (de la raya al final de la barra del lado
    del texto, + 9,5), `Text` con `fade`, sin excepciones;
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
  marca, y `Padding` + `Align` para colocar la pastilla. Se borran dos
  formas a medida. Balance: 2 ficheros borrados y 1 nuevo, de funciones
  puras.
- Revisión del PR #31: la caja de layout propia (`RenderThresholdPillBox` +
  `ThresholdPillBox`) y `ThresholdGeometry.maxPillWidth`/`pillLeft` se
  borran. Su premisa («ningún widget del SDK coloca un hijo según su ancho y
  a la vez crece con su alto») era falsa: `Align` con `heightFactor: 1` lo
  hace.
- `ponytail:` el arrastre propio no tiene inercia ni háptica, igual que el
  `Slider` de hoy. Si se pidiera háptica por paso en iOS, se añade en
  `onChanged` del arrastre.
- `ponytail:` solo LTR (la app está en ES/EN). Con un idioma RTL habría que
  reflejar `markX`, el lado del texto y el signo de `dx`, todo en
  `ThresholdGeometry`.

### Fuera de alcance (de la HU)
Reorganizar la franja expandida (HU-02); cambiar rango, paso o guardado del
umbral; un globo con el valor al arrastrar.

## HU-02 — La franja de la pizarra ocupa la mitad (NOISY-36)
Pendiente de diseño (después de HU-01). Usará `MeterTrack` con la pastilla
de HU-01 tal cual (barra a todo el ancho, `meterBarExpanded`).
