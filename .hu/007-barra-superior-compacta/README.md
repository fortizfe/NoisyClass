# Barra superior compacta — Plan de desarrollo
Jira: Epic [NOISY-34](https://fortizfe.atlassian.net/browse/NOISY-34) en el proyecto `NOISY` (sincronizado el 2026-12-10)

## Objetivo
La franja superior del layout expandido (pizarra, escritorio, tablet en
horizontal) mide hoy unos 200 px más 24 de margen: un 30 % de una ventana de
768 px de alto. La barra del nivel ocupa el centro y los controles se
amontonan a la derecha en tres filas. Este plan la reorganiza según la
**propuesta B, «Medidor en el borde»**: una sola fila con el número, los
contadores y los botones, y debajo la barra a todo el ancho. El umbral pasa
a ser una pastilla «Umbral 60» que se arrastra sobre la barra, en los dos
layouts.

Fuentes:
- **Usuarios:** docentes en el aula y el grupo, que mira la pantalla.
  — fuente: usuario (planes 001–006)
- **Problema:** la franja «es más grande de lo que me gustaría». La barra de
  ruido «se come mucho espacio» y el resto de controles «se quedan agolpados
  a la derecha». — fuente: usuario (2026-12-10)
- **Diseño elegido:** propuesta B del lienzo
  <https://claude.ai/artifact/6ZWC8JsnxbYYMAAfuhycgi> (hoy, A, B y C).
  — fuente: usuario (2026-12-10, «escojo la B»)
- **Éxito:** con la misma información y los mismos controles, la franja
  expandida baja de ~200 px a ~112 px en una ventana de 1376 × 768 (como
  mucho ~150 px en una pizarra alta). Las bolas ganan ese espacio.
  — fuente: usuario (2026-12-10, aceptó la propuesta B y el número de 56–96 pt)

## Contexto del proyecto
- Franja expandida: `MainExpandedLayout`
  (`lib/ui/main/widgets/main_expanded_layout.dart`). Usa `NoiseMeter`,
  `MeterValueText`, `MeterCaption`, `MeterStatusLine`, `MeterTrack`,
  `AlertCounter` / `StarCounter` (`showLabel: true`) y `MicToggleButton`,
  `FullscreenButton` y `SettingsButton` (`showLabel: true`).
- Franja compacta: `MainCompactLayout`. También usa `MeterTrack`, con la
  barra de 14 px.
- Umbral: `MeterTrack` apila `MeterBar` y `ThresholdSlider` (el `Slider` del
  SDK con `ThresholdMarkerShape`, `ThresholdTrackShape` y
  `ThresholdFocusShape`; solo se arrastra la marca,
  `SliderInteraction.slideThumb`), y debajo `ThresholdLabel`.
- Contadores: `SessionCounter` (`lib/ui/core/widgets/session_counter.dart`).
  Ya cambia «Reiniciar» por un botón de solo icono cuando falta sitio, y la
  etiqueta se desvanece antes de que el número encoja.
- Tamaños: `AppTypography.meterValueExpanded` (12 % del alto, 88–176),
  `AppSpacing.meterBarExpanded` = 24, `stripControlsMaxShare` = 0,35. Los
  tokens viven solo en `lib/ui/core/theme/`.
- El panel de ajustes se abre bajo la franja (`SettingsAnchor`): sigue el
  nuevo alto por sí solo.
- Diseño aprobado hasta ahora: `specs/001-noisyclass-v1/design.md` §4.2–4.3.
  Este plan lo cambia, así que `architect-agent` lo actualiza.

## HUs
| HU | Título | Prioridad | Clientes | Depende de | Jira |
|----|--------|-----------|----------|------------|------|
| [HU-01](HU-01-umbral-en-pastilla.md) | El umbral es una pastilla que se arrastra sobre la barra | P2 | todos | — | [NOISY-35](https://fortizfe.atlassian.net/browse/NOISY-35) |
| [HU-02](HU-02-franja-compacta.md) | La franja de la pizarra ocupa la mitad | P2 | todos (layout expandido) | HU-01 | [NOISY-36](https://fortizfe.atlassian.net/browse/NOISY-36) |

«Todos» = web, macOS, Windows, Linux, Android e iOS.

## Orden de ejecución
1. HU-01: la pastilla del umbral, en los dos layouts.
2. HU-02: la franja expandida en una fila, con la barra a todo el ancho
   (usa la pastilla de HU-01).

## Buenas prácticas del plan (aplican a todas las HUs) — fuente: usuario (2026-12-10, «todo igual»)
- **Tests:** Test-First / TDD con la skill `test-first`: rojo, verde,
  refactor. Capas unit, widget e integration_test. Los tests de layout fijan
  el tamaño de la ventana y la escala del texto: ninguno depende de la
  pantalla de quien los ejecuta.
- **Arquitectura:** skill `flutter-architecture`, una clase por fichero.
  Skill `flutter-design` para la UI: tokens solo en
  `lib/ui/core/theme/`, sin números mágicos en los widgets. SOLID, KISS y
  YAGNI: se reutilizan `SessionCounter`, `ControlButton`,
  `LabeledControlButton` y el `Slider` del SDK, sin control nuevo hecho a
  mano.
- **Calidad:** `dart format`, `flutter analyze` sin avisos
  (very_good_analysis), cobertura ≥ 80 % y CI en verde (test, integration y
  build × 6). Un PR por HU con revisión de `reviewer-agent`.
- **Accesibilidad:** WCAG 2.1 AA. Dianas de 48 px. Contraste 4,5:1 en el
  texto de la pastilla y de las píldoras. Foco visible. Teclado y lector de
  pantalla igual que hoy. Texto grande hasta 200 % sin cortes ni solapes.
  Movimiento reducido.
- **Privacidad:** sin red y sin disco (CI greps).
- **Rendimiento:** 60 fps en profile. El nivel sigue repintando solo la barra
  y el número, no la franja entera.
- **Documentación:** README (funcionalidades y guía de docentes),
  `specs/001-noisyclass-v1/design.md` §4.2–4.3 y
  `specs/007-barra-superior-compacta/`.

## Fuera de alcance
- Mover los controles del layout compacto (móvil), que siguen abajo: solo
  cambia su umbral (HU-01).
- Las propuestas A (una línea) y C (anillo y umbral con pasos): descartadas.
- Cambios en la regla del aviso, los contadores, las estrellas o los ajustes.
- Ocultar la franja o hacerla plegable: solo si se pide.

## Decisiones confirmadas
- Propuesta B del lienzo. — fuente: usuario (2026-12-10)
- Número del nivel en expandido: el 7 % del alto de la ventana, entre 56 y
  96 pt (hoy 12 %, 88–176). — fuente: usuario (2026-12-10)
- Con el aviso desactivado, la pastilla se atenúa (60 %, como la marca de
  hoy), dice «Umbral 60 · Aviso desactivado» y se puede seguir arrastrando.
  — fuente: usuario (2026-12-10)
- Contadores en píldora: «Avisos 2 [↺]» y «★ Estrellas 1 [↺]», con el
  reinicio solo como icono, tooltip y el mismo diálogo de confirmación.
  — fuente: usuario (2026-12-10)
- Con poco ancho o texto grande: primero se desvanecen las etiquetas de los
  contadores, después los botones quedan solo con icono y tooltip, y solo si
  aun así no cabe, la fila se parte en dos. — fuente: usuario (2026-12-10)
- La pastilla también va en el layout compacto, sin mover sus controles.
  — fuente: usuario (2026-12-10)
- La raya de la pastilla marca siempre el valor exacto y el texto va a un
  lado («┃ Umbral 30» en la mitad izquierda, «Umbral 70 ┃» pasada la mitad).
  En 0 y 100 la pastilla sobresale de la barra ~10 px, nunca de la franja.
  (Sustituye a «se queda en el borde y su raya interior marca el punto
  exacto».) — fuente: usuario (2026-12-10)
- Mismo texto «Umbral 60» en el móvil. — fuente: usuario (2026-12-10)
- La pastilla no cambia de color por encima del umbral. — fuente: usuario
  (2026-12-10)
- 2 HUs, P2, mismas buenas prácticas, Jira `NOISY`, label `barra-compacta`,
  puntos 2 (HU-01) y 3 (HU-02). — fuente: usuario (2026-12-10)

## Handoff
`architect-agent`, empezando por HU-01.
