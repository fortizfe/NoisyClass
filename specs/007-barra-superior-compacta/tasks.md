# Barra superior compacta — Tareas

Diseño: `plan.md` (decisiones 1–5, preguntas abiertas) y `design.md`. Un PR
por HU, con revisión de `reviewer-agent`. Cada «Tests» va antes de su
«Impl.» y se ve en rojo primero.

## HU-01 — El umbral es una pastilla que se arrastra sobre la barra (NOISY-35)
Las preguntas abiertas 1 y 2 de `plan.md` no bloquean: se implementa la
lectura literal de la HU. Si la respuesta es otra, cambian T01.2 y el
pintado de la raya en T01.4.

- [ ] **T01.1 Tests** (`flutter-agent`, unit)
  `test/ui/main/threshold_geometry_test.dart`: `markX`, `pillLeft` en 0, 1,
  50, 99 y 100 (barra 300, pastilla 100: 0/0, 0/3, 100/150, 200/297,
  200/300); invariante para 0…100 con pastilla estrecha, mediana e igual a la
  barra (`pillLeft ≤ markX ≤ pillLeft + pillWidth`, dentro de la barra);
  `valueAfterDrag` (+60 px en 300 → +20, redondeo, tope 0 y 100, barra de
  ancho 0 → `start`). Rojo: el fichero no compila.
- [ ] **T01.2 Impl.** (`flutter-agent`)
  `lib/ui/main/widgets/threshold_geometry.dart`: `abstract final class
  ThresholdGeometry` con las tres funciones estáticas, sin Flutter.
- [ ] **T01.3 Tests** (`flutter-agent`, widget)
  `test/ui/main/threshold_meter_test.dart`: reescribir los tests de la marca
  según «Estrategia de tests» de `plan.md` (posición de pastilla y raya en
  0, 1, 50, 99 y 100 en compacto y expandido; sin texto bajo la barra; diana
  ≥ 48 y margen de 4; mismo color por encima del umbral; arrastre de la
  pastilla, también desde su borde lejano en 0, frente a toque y arrastre en
  la barra; flechas y anillo de foco; semántica EN/ES; aviso desactivado:
  relleno 0,6, texto opaco, texto «· Alert off», arrastrable; 320 × 640 al
  200 % en ES; texto al 200 % sin solapes en compacto y expandido; salto sin
  animación con y sin `disableAnimations`; `expectAccessibilityGuidelines`
  en claro/oscuro con el aviso activado y desactivado). Quitar el import de
  `ThresholdMarkerShape`; buscar la pastilla con `find.byType(ThresholdPill)`.
  Rojo: `ThresholdPill` no existe y las posiciones no cuadran.
- [ ] **T01.4 Impl.** (`flutter-agent`)
  - Tokens: `AppSpacing.thresholdPillHeight` (32), `thresholdMarkWidth` (3),
    `thresholdMarkHeight` (16); borrar `thresholdMarkerWidth`;
    `AppTypography.thresholdPill`. Comentarios de los tokens del umbral en
    `app_spacing.dart` y `app_colors.dart` (pastilla, no marca).
  - `lib/ui/main/widgets/render_threshold_pill_box.dart`
    (`RenderThresholdPillBox extends RenderShiftedBox`: layout con
    `ThresholdGeometry`, raya pintada encima) y
    `lib/ui/main/widgets/threshold_pill_box.dart`
    (`ThresholdPillBox extends SingleChildRenderObjectWidget`:
    `threshold`, `inset`, `markColor`).
  - `git mv lib/ui/main/widgets/threshold_label.dart
    lib/ui/main/widgets/threshold_pill.dart` → `ThresholdPill`
    (`threshold`, `alertEnabled`, `focused`): cápsula, texto con `fade`,
    atenuación solo del relleno, anillo de foco como `Pressable`, diana de
    48.
  - `threshold_slider.dart`: `StatefulWidget` con `FocusNode` y arrastre;
    `noThumb`, `noOverlay`, `mouseCursor` básico, `inset` = `focusRingGap +
    focusRingWidth`; `Stack` con el `Slider` y `ThresholdPillBox` →
    `MouseRegion(grab/grabbing)` → `GestureDetector(excludeFromSemantics:
    true)` → `ListenableBuilder(focusNode)` → `ThresholdPill`.
  - `meter_track.dart`: sin `ThresholdLabel` ni `Column`; `ConstrainedBox
    (minHeight: minTarget)`; comentario de la clase.
  - `git rm lib/ui/main/widgets/threshold_marker_shape.dart
    lib/ui/main/widgets/threshold_focus_shape.dart`.
  - `lib/l10n/app_en.arb`: descripciones de `@thresholdLabel` y
    `@thresholdAlertOff`; `flutter gen-l10n`.
- [ ] **T01.5 Tests** (`flutter-agent`, widget)
  `test/ui/settings/settings_panel_test.dart`: el test del umbral del panel
  y del medidor arrastra desde `tester.getCenter(find.byType(ThresholdPill))`
  (sin `ThresholdSlider.inset`). Comprobar que `main_screen_test.dart`
  (orden de Tab) sigue en verde sin tocarlo.
- [ ] **T01.6 integration_test** (`qa-agent`)
  `integration_test/threshold_alert_test.dart` sin cambios en verde
  (`find.text(thresholdLabel(60))`, ajuste por semántica). Si falla, es un
  fallo de T01.4.
- [ ] **T01.7 Docs** (`docs-agent`): README, en funcionalidades y en la guía
  de docentes: el umbral es una pastilla «Umbral 60» que se arrastra sobre
  la barra; con el aviso desactivado se ve atenuada y se puede seguir
  moviendo. (`specs/001-noisyclass-v1/design.md` §4.2–4.3 ya está
  actualizado en este plan.)
- [ ] **T01.8 Gates** (`qa-agent`): `dart format`, `flutter analyze`,
  cobertura ≥ 80 %, CI (test, integration, build × 6). Revisión a ojo en
  compacto (390) y expandido (1376), en claro y oscuro, con el umbral en 0,
  60 y 100 y el aviso desactivado. 60 fps en profile: el nivel no repinta la
  pastilla (`debugRepaintRainbowEnabled` o el test de rendimiento
  existente).

## HU-02 — La franja de la pizarra ocupa la mitad (NOISY-36)
Pendiente de diseño, después de HU-01.
