# Barra superior compacta — Tareas

Diseño: `plan.md` (decisiones del usuario y decisiones 1–6) y `design.md`.
Un PR por HU, con revisión de `reviewer-agent`. Cada «Tests» va antes de su
«Impl.» y se ve en rojo primero.

## HU-01 — El umbral es una pastilla que se arrastra sobre la barra (NOISY-35)
- [x] **T01.1 Tests** (`flutter-agent`, unit)
  `test/ui/main/threshold_geometry_test.dart`: casos fijos de la Decisión 2
  (barra 300, `anchor` 9,5, pastilla 100: 0 → izquierda −9,5; 50 → 140,5;
  51 sin anterior → texto a la izquierda, 62,5; 100 → 209,5);
  `textOnRight` con y sin `previous` y la secuencia de histéresis (30 → 53
  derecha, 54 izquierda, 47 izquierda, 46 derecha); invariantes para 0…100,
  los dos lados y varios anchos ≤ `maxPillWidth` (raya a `anchor` del borde
  del lado de la raya; nunca más de `anchor` fuera de la barra;
  `maxPillWidth ≥ 47 % de la barra + anchor`); `valueAfterDrag` (+60 px en
  300 → +20, redondeo, tope 0 y 100, barra de ancho 0 → `start`). Rojo: el
  fichero no compila.
- [x] **T01.2 Impl.** (`flutter-agent`)
  `lib/ui/main/widgets/threshold_geometry.dart`: `abstract final class
  ThresholdGeometry` (`markX`, `textOnRight`, `maxPillWidth`, `pillLeft`,
  `valueAfterDrag`), sin Flutter. `GestureTokens.thresholdFlipBand` = 3 en
  `lib/ui/core/theme/gesture_tokens.dart` (y el comentario de la clase).
- [x] **T01.3 Tests** (`flutter-agent`, widget)
  `test/ui/main/threshold_meter_test.dart`: reescribir los tests de la marca
  según «Estrategia de tests» de `plan.md`, en compacto y expandido:
  - raya en el valor exacto en 0, 1, 50, 99 y 100; texto a la derecha en
    30 y a la izquierda en 60; nunca más de 9,5 px fuera de la barra; el
    texto no corta la raya;
  - un solo cambio de lado al arrastrar de 45 a 55 y volver a 49;
  - sin texto bajo la barra; diana ≥ 48; margen de 13,5;
  - mismo color por encima del umbral;
  - arrastre de la pastilla desde la raya y desde el final del texto,
    frente a toque y arrastre en la barra;
  - flechas y anillo de foco; semántica EN/ES;
  - aviso desactivado: relleno 0,6, texto y raya opacos, «· Alert off»,
    arrastrable;
  - 320 × 640 al 200 % en ES, en 30 y en 70; texto al 200 % sin solapes en
    compacto y expandido;
  - salto sin animación con y sin `disableAnimations`;
  - `expectAccessibilityGuidelines` en claro/oscuro con el aviso activado y
    desactivado.
  Quitar el import de `ThresholdMarkerShape`; buscar la pastilla con
  `find.byType(ThresholdPill)`. Rojo: `ThresholdPill` no existe y las
  posiciones no cuadran.
- [x] **T01.4 Impl.** (`flutter-agent`)
  - Tokens: `AppSpacing.thresholdPillHeight` (32), `thresholdMarkWidth` (3),
    `thresholdMarkHeight` (16); borrar `thresholdMarkerWidth`;
    `AppTypography.thresholdPill`. Comentarios de los tokens del umbral en
    `app_spacing.dart` y `app_colors.dart` (pastilla, no marca).
  - `lib/ui/main/widgets/render_threshold_pill_box.dart`
    (`RenderThresholdPillBox extends RenderShiftedBox`: layout con
    `ThresholdGeometry.maxPillWidth` y `pillLeft`, sin `paint` propio) y
    `lib/ui/main/widgets/threshold_pill_box.dart`
    (`ThresholdPillBox extends SingleChildRenderObjectWidget`: `threshold`,
    `inset`, `anchor`, `textOnRight`).
  - `git mv lib/ui/main/widgets/threshold_label.dart
    lib/ui/main/widgets/threshold_pill.dart` → `ThresholdPill`
    (`threshold`, `alertEnabled`, `textOnRight`, `focused`): cápsula; `Row`
    con raya y texto (`fade`) en el orden del lado, relleno `xs` del lado de
    la raya y `sm` del lado del texto, hueco `xs`; atenuación solo del
    relleno; anillo de foco como `Pressable`; diana de 48.
  - `threshold_slider.dart`: `StatefulWidget` con `FocusNode`, arrastre y
    `_textOnRight` (recalculado en `build` con `previous`); `noThumb`,
    `noOverlay`, `mouseCursor` básico; `anchor` = `xs + thresholdMarkWidth /
    2`, `inset` = `anchor + focusRingGap + focusRingWidth`; `Stack` con el
    `Slider` y `ThresholdPillBox` → `MouseRegion(grab/grabbing)` →
    `GestureDetector(excludeFromSemantics: true)` →
    `ListenableBuilder(focusNode)` → `ThresholdPill`.
  - `meter_track.dart`: sin `ThresholdLabel` ni `Column`; `ConstrainedBox
    (minHeight: minTarget)`; comentario de la clase.
  - `git rm lib/ui/main/widgets/threshold_marker_shape.dart
    lib/ui/main/widgets/threshold_focus_shape.dart`.
  - `lib/l10n/app_en.arb`: descripciones de `@thresholdLabel` y
    `@thresholdAlertOff`; `flutter gen-l10n`.
- [x] **T01.5 Tests** (`flutter-agent`, widget)
  `test/ui/settings/settings_panel_test.dart`: el test del umbral del panel
  y del medidor arrastra desde `tester.getCenter(find.byType(ThresholdPill))`
  (sin `ThresholdSlider.inset`). Comprobar que `main_screen_test.dart`
  (orden de Tab) sigue en verde sin tocarlo.
- [x] **T01.6 integration_test** (`qa-agent`)
  `integration_test/threshold_alert_test.dart` sin cambios en verde
  (`find.text(thresholdLabel(60))`, ajuste por semántica). Si falla, es un
  fallo de T01.4.
- [x] **T01.7 Docs** (`docs-agent`): README, en funcionalidades y en la guía
  de docentes: el umbral es una pastilla «Umbral 60» que se arrastra sobre
  la barra, con la raya en el valor; con el aviso desactivado se ve atenuada
  y se puede seguir moviendo. (`specs/001-noisyclass-v1/design.md` §4.2–4.3
  ya está actualizado en este plan.) El README no tiene secciones de
  funcionalidades ni de guía de docentes: va en una sección propia, «The
  threshold (plan 007, HU-01)».
- [x] **T01.9 Revisión del PR #31** (`flutter-agent`)
  - Tests: un solo movimiento del 10 % de la barra desde la raya → 70,
    también en 320 × 640 al 200 % (la franja se desplaza y compite por el
    gesto); los arrastres paso a paso comprueban que 10 pasos son el 10 %
    de la barra. Arrastrando no hay anillo de foco (`design.md` §4).
  - `dragStartBehavior: DragStartBehavior.down` en el arrastre de la
    pastilla (no se pierde el *slop*).
  - Ponytail: `Padding` + `Align(heightFactor: 1)` en el `LayoutBuilder` de
    `ThresholdSlider` en vez de `RenderThresholdPillBox`/`ThresholdPillBox`
    (borrados); fuera `ThresholdGeometry.maxPillWidth`/`pillLeft` y sus
    tests. Mismo comportamiento: raya en el valor, ≤ 9,5 px fuera en 0 y
    100, lado con histéresis, desvanecido, texto al 200 %.
  T01.1, T01.2 y T01.4 describen el diseño previo a esta revisión.
- [ ] **T01.8 Gates** (`qa-agent`): `dart format`, `flutter analyze`,
  cobertura ≥ 80 %, CI (test, integration, build × 6). Revisión a ojo en
  compacto (390) y expandido (1376), en claro y oscuro, con el umbral en 0,
  45–55 (cambio de lado), 60 y 100 y el aviso desactivado. 60 fps en
  profile: el nivel no repinta la pastilla (`debugRepaintRainbowEnabled` o
  el test de rendimiento existente).
  Estado (2026-12-10, cierre del plan): format, analyze, cobertura (98,95 %)
  y CI completo en verde (PR #31). Revisión a ojo confirmada por el usuario.
  Falta: 60 fps medidos en profile.

## HU-02 — La franja de la pizarra ocupa la mitad (NOISY-36)
Diseño: `plan.md` (HU-02: decisiones del usuario y decisiones 1–4) y
`design.md` (HU-02). Rama `hu-007-02-franja-compacta`. Las cifras del
número: 7 % del alto, entre 56 y 96 (decisión del usuario, 2026-12-10).

- [x] **T02.1 Tests** (`flutter-agent`, unit)
  - `test/ui/main/strip_fit_test.dart` (nuevo): `StripFit.choose`. Igual
    al límite → `labelled`; 0,5 por debajo → `iconButtons`; los mismos dos
    casos entre `iconButtons` y `twoRows`, con `fixed = lead + md + counters
    + 2·sm + stripDividerWidth`. Propiedad: para `available` de 0 a 2000, el
    paso nunca empeora al crecer.
  - `test/ui/core/theme/app_typography_test.dart` (nuevo):
    `meterValueExpanded` en 400 y 768 → 56; 1080 → 75,6; 1440 y 2160 → 96;
    con cifras tabulares. `counterExpanded`: 24, w700, tabulares.
  Rojo: `StripFit` no existe y los valores son 88–176 y 34.
- [x] **T02.2 Impl.** (`flutter-agent`)
  - `lib/ui/main/widgets/strip_fit.dart`: `enum StripFit` con `choose`, que
    solo importa `app_spacing.dart`.
  - `lib/ui/core/theme/app_typography.dart`: `meterValueExpanded` (alto × 0,07,
    56–96) y `counterExpanded` (24/28 w700 tabular).
  - `lib/ui/core/theme/app_spacing.dart`: `stripDividerWidth` (1) y
    `stripDividerHeight` (32). `stripControlsMaxShare` se borra en T02.6,
    cuando deja de usarse.
  - `lib/ui/core/theme/app_colors.dart`: `Color get separator =>
    meterTrack;`.
- [x] **T02.3 Tests** (`flutter-agent`, widget)
  `test/ui/alert/alert_counter_test.dart` y
  `test/ui/stars/star_counter_test.dart`: los casos `showLabel: true` pasan
  a `pill: true`, según la «Estrategia de tests» de `plan.md`:
  - píldora con etiqueta corta, número de 24 y ↺ solo con icono;
  - tooltip y semántica «Reset alert counter» / «Reiniciar contador de
    avisos» y «Reset stars»;
  - desactivado en 0;
  - diálogo de siempre, luego 0 y foco en la lectura;
  - lectura de siempre;
  - `showLabel: false` sin etiqueta;
  - `SessionCounter.pillMinWidth` == ancho real sin etiqueta (0, 7 y 12;
    100 % y 200 %; con y sin estrella);
  - la estrella anunciada una vez;
  - a11y en claro y oscuro.
  Fuera los tests del «Reset» con etiqueta y del cambio a icono por falta
  de sitio. Rojo: `pill` y `pillMinWidth` no existen y el nombre accesible
  es «Reset counter».
- [x] **T02.4 Impl.** (`flutter-agent`)
  - `lib/ui/core/widgets/text_width.dart` (nuevo): función `textWidth`.
    `LabeledControlButton.widthFor` la usa, y se borra
    `LabeledControlButton.semanticLabel`.
  - `session_counter.dart`: `showLabel` → `pill`. La píldora (fondo
    `groupFill` en cápsula, relleno inicial `sm`, `counterExpanded` limitado
    al 130 %, `ControlButton` ↺) y `pillMinWidth`. Se borran la rama del
    «Reiniciar» con etiqueta y `_widthOf`. Comentario de la clase.
  - `session_counter_texts.dart`: se borran `labelLong` y `reset`.
  - `alert_counter.dart` / `star_counter.dart`: `pill` y `showLabel`, con
    la etiqueta según `plan.md` Decisión 2.
  - `lib/l10n/app_es.arb` / `app_en.arb`: `alertCounterResetLabel` →
    «Reiniciar contador de avisos» / «Reset alert counter»; se borran
    `alertCounterLabelLong`, `alertCounterReset` y `starCounterReset`;
    descripciones `@alertCounterLabel` / `@starCounterLabel`. Después,
    `flutter gen-l10n`.
  - `main_expanded_layout.dart`: en este paso, solo `pill: true` (la franja
    nueva llega en T02.6), para que todo compile y siga en verde.
- [x] **T02.5 Tests** (`flutter-agent`, widget)
  `test/ui/main/meter_strip_test.dart` (nuevo). Fija tamaño y escala del
  texto en cada caso, según la «Estrategia de tests» de `plan.md`:
  - 1376 × 768: ≤ 120 px, orden y fila única, barra a todo el ancho,
    etiquetas visibles;
  - número 56 / 96 según el alto, con su alto máximo; no se mueve al cambiar
    de cifras;
  - 1000 y 840 al 100 %: una fila, botones solo con icono, sin etiquetas;
  - 840 y 1376 al 200 %: dos filas a 840; sin cortes entre rectángulos, todo
    dentro del vidrio, sin excepciones, bolas con su mínimo;
  - por encima del umbral, la leyenda en rojo y los botones quietos;
  - micro apagado: «—» y el motivo;
  - estrellas desactivadas, sin hueco;
  - el panel de Ajustes debajo de la franja;
  - cambio de alto de la ventana;
  - orden de Tab;
  - a11y a 840 y 1376 en claro y oscuro.
  Actualizar también:
  - `main_screen_test.dart`: número de 56 a 96;
  - `main_screen_counter_test.dart`: «expanded: in the meter strip», con
    píldoras;
  - `threshold_meter_test.dart`: tope del bucle de Tab en expandido.
  Rojo: `MeterStrip` no existe; la franja mide ~200.
  Hecho así: `meter_strip_test` mide con Roboto (la fuente que lleva la
  web, cargada con `FontLoader`): la fuente de los tests dibuja cada glifo
  de 1 em, el doble que una real, y con ella ni 840 ni 1376 caben como
  promete el diseño. Con Roboto, 1376 → paso 0 (116 px), 1000 y 840 → paso
  2, 840 al 200 % → paso 3, 1376 al 200 % → paso 2. Se añaden un barrido de
  840 a 2000 px (EN, ES y 150 %: nada se desborda ni se solapa, ninguna
  píldora aprieta el número de la otra) y el arrastre de la pastilla con la
  franja desplazada (840 × 340 al 200 %). Los tests que piden los botones
  con etiqueta con la fuente de los tests usan `boardSize` (2048 × 800);
  `ball_pointer_layer_test` usa 932 × 360 para que la página siga
  desplazándose. `threshold_meter_test` no necesitó cambios: sus bucles de
  Tab corren en compacto.
- [x] **T02.6 Impl.** (`flutter-agent`)
  - `lib/ui/main/widgets/meter_strip.dart` (nuevo): `MeterStrip` según
    `plan.md` Decisión 3. `LayoutBuilder` y medidas (`lead` con la leyenda
    más ancha; `counters` con `pillMinWidth`; botones con la etiqueta más
    ancha de cada uno), `StripFit.choose`, los dos pisos, el `Wrap` del paso
    3, el separador con `ExcludeSemantics`, `MeterTrack(meterBarExpanded)`.
    El nivel solo llega al `builder` de `NoiseMeter` y a `MeterTrack`.
  - `main_expanded_layout.dart`: la franja pasa a ser `GlassSurface(padding
    fromSTEB(md, xs, md, xxs)) → MeterStrip`. Fuera el `Row` de tres
    columnas, el `ValueListenableBuilder` de la leyenda y los imports sin
    uso. Comentario de la clase.
  - `app_spacing.dart`: se borra `stripControlsMaxShare`.
  Hecho así: el separador es `StripDivider` (`strip_divider.dart`, una
  clase por fichero). Las píldoras no van en `Flexible`: con dos `Flexible`
  el `Row` reparte el sitio a medias y una píldora podía quedar por debajo
  de su ancho sin etiqueta (lo encontró el barrido al 150 %). Cada una
  recibe su `pillMinWidth` más una parte igual del sitio que sobra
  (`LayoutBuilder` + `ConstrainedBox`); su etiqueta se desvanece dentro.
  `SessionCounter.leadingWidth` se borra (sin uso: `pillMinWidth` usa
  `starBadge`).
- [x] **T02.7 integration_test** (`qa-agent`)
  `integration_test/expanded_strip_test.dart` (nuevo, 1376 × 768): arrastrar
  la pastilla de 60 a 70 (guardado), provocar un aviso, reiniciarlo con el ↺
  (por su semántica «Reset alert counter») y confirmar, y entrar y salir de
  pantalla completa (el número se recalcula). Los demás tests de integración
  siguen en verde sin cambios. `screenshots_test` (1280 × 800) regenera sus
  capturas.
  Hecho así: dos casos. El de la franja (pastilla 60 → 70 y ↺ con su
  diálogo) corre en todas las plataformas; el de pantalla completa, con la
  ventana real, solo en macOS, como `classroom_mode_test`.
- [x] **T02.8 Docs**
  - `docs-agent`: en el README, la línea «Board or desktop: in the meter
    strip…» y la sección del plan 007: la franja en dos pisos, las píldoras
    con ↺ y el recorte con poco ancho.
  - `architect-agent`, ya hecho en este PR:
    `specs/001-noisyclass-v1/design.md` §2.3, §2.4 y §4.3.
- [x] **T02.10 Revisión del PR #32** (`flutter-agent`)
  - El paso no depende de los contadores: `pillMinWidth` con
    `max(cuenta, 99)`. Tests en rojo antes: en el ancho límite, de 9 a 10
    avisos el paso no cambia; un reinicio desde 10 en el límite de dos filas
    deja el paso y el foco en la lectura.
  - El botón del micrófono, con etiqueta, mide como mínimo su etiqueta más
    larga: apagarlo o encenderlo no mueve nada (test).
- [ ] **T02.9 Gates** (`qa-agent`)
  - `dart format`, `flutter analyze`, cobertura ≥ 80 % y CI (test,
    integration, build × 6).
  - Revisión a ojo a 840, 1000, 1376 y 1920 px de ancho, en claro y en
    oscuro, al 100 % y al 200 %, con las estrellas activadas y desactivadas,
    por encima del umbral y con el micro apagado.
  - 60 fps en profile: el nivel no reconstruye el `LayoutBuilder` de
    `MeterStrip` (`debugRepaintRainbowEnabled` / `debugPrintRebuildDirtyWidgets`
    o el test de rendimiento existente).
  Estado (2026-12-10, `flutter-agent`): format, analyze, greps de red y
  disco, `flutter test --coverage` (98,96 %, calculada como el CI) y
  `flutter test integration_test -d macos` en verde. El nivel no reconstruye
  la fila de `MeterStrip` (test de widget). Revisión a ojo hecha solo con
  `screenshots_test` a 1280 × 800 (ES, claro y oscuro: paso 0); falta a
  840, 1000, 1376 y 1920, al 200 %, y los builds × 6 del CI.
  Estado (2026-12-10, cierre del plan): CI completo en verde, builds × 6
  incluidos (PR #32). Faltan la revisión a ojo a 840, 1000, 1376 y 1920 px
  (claro, oscuro y al 200 %) y los 60 fps medidos en profile.
