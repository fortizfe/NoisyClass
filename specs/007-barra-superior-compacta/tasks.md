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

## HU-02 — La franja de la pizarra ocupa la mitad (NOISY-36)
Pendiente de diseño, después de HU-01.
