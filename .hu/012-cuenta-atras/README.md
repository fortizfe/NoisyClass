# Cuenta atrás — Plan de desarrollo
Jira: Epic [NOISY-62](https://fortizfe.atlassian.net/browse/NOISY-62) en el proyecto `NOISY` (sincronizado el 2026-12-13)

## Objetivo
Una cuenta atrás que el docente pone a su gusto (de 1:00 a 99:59) para que el
grupo **vea** cuánto tiempo ha pasado y cuánto queda de una actividad, sin
tener que leer la hora. Es la **propuesta C, «Cinta por tramos»**: una cinta
fina bajo la barra del ruido, partida en 10 tramos. Los pasados se apagan en
gris y los que quedan van en color (verde, ámbar, rojo). El tiempo `mm:ss` se
ve a la derecha. Se activa o se desactiva en Ajustes, y desactivada no se ve.

Fuentes:
- **Usuarios:** docentes en el aula y el grupo de niños que mira la
  pantalla. — fuente: usuario (planes 001–011)
- **Petición:** minutos y segundos; de 1:00 a 99:59; configurable a
  voluntad; activable y desactivable (desactivada = oculta); parciales por
  colores de lo pasado y lo que queda, «para que los niños puedan apreciarlo
  de manera visual»; con el estilo de la app; que ocupe poco. — fuente:
  usuario (2026-12-13)
- **Diseño elegido:** propuesta C del lienzo
  <https://claude.ai/artifact/Xp4NwVSBhxoosAbtJfgriX> (hoy, A, B y C).
  — fuente: usuario (2026-12-13)
- **Éxito:** con la cuenta atrás activada, el docente pone 10:00, pulsa
  Empezar y el grupo ve la cinta vaciarse tramo a tramo, de verde a ámbar y a
  rojo. En 00:00 la cinta late en rojo 15 s y se queda agotada. La franja
  crece una fila de 48 px (116 → 164 en expandido a 1376 × 768).
  — fuente: usuario (2026-12-13, aceptó el diseño y el desglose; los 48 px
  sustituyen a «~28 px», 2026-12-13)

## Contexto del proyecto
- Franja expandida: `MeterStrip` (`lib/ui/main/widgets/meter_strip.dart`),
  dentro de `MainExpandedLayout`. Tiene una fila con el número, los
  contadores y los botones, y la barra (`MeterTrack`) a todo el ancho
  (plan 007). La cinta va bajo esa barra.
- Franja compacta: la tarjeta de cristal de `MainCompactLayout` (número +
  `MeterTrack` de 14 px). La cinta va bajo la barra, dentro de la tarjeta.
- Patrón de progreso ya existente: `StarRingPainter`
  (`lib/ui/stars/widgets/star_ring_painter.dart`). Repinta con un
  `ValueListenable` sin reconstruir y, con movimiento reducido, avanza a
  pasos.
- Tiempo inyectable: `lib/domain/time/stopwatch_clock.dart`. La regla de las
  estrellas (`lib/domain/stars/star_progress.dart`) es Dart puro probado con
  reloj falso.
- Ajustes persistentes: `AppSettings` (`lib/domain/models/app_settings.dart`,
  claves `nc.*`, rangos en constantes, lectura tolerante campo a campo) y el
  panel por secciones (`lib/ui/settings/widgets/*_settings_section.dart`,
  `SettingsSwitchRow`, `ResetSettingsButton`).
- Tokens: `AppColors` (`over` = rojo de la app), `AppSpacing`,
  `MotionTokens`, `AppTypography` (cifras tabulares), solo en
  `lib/ui/core/theme/`.
- Movimiento reducido: `ReducedMotion` (`lib/ui/core/widgets/reduced_motion.dart`),
  del sistema y de la app.
- Diseño aprobado hasta ahora: `specs/001-noisyclass-v1/design.md`. Este plan
  lo amplía, así que `architect-agent` lo actualiza.

## HUs
| HU | Título | Prioridad | Clientes | Depende de | Jira |
|----|--------|-----------|----------|------------|------|
| [HU-01](HU-01-activar-y-ver-correr.md) | Activar la cuenta atrás y verla correr | P2 | todos | — | [NOISY-63](https://fortizfe.atlassian.net/browse/NOISY-63) |
| [HU-02](HU-02-elegir-la-duracion.md) | Elegir la duración de la cuenta atrás | P2 | todos | HU-01 | [NOISY-64](https://fortizfe.atlassian.net/browse/NOISY-64) |
| [HU-03](HU-03-final-visible.md) | El final se ve: latido rojo de 15 s y cinta agotada | P3 | todos | HU-01 | [NOISY-65](https://fortizfe.atlassian.net/browse/NOISY-65) |

«Todos» = web, macOS, Windows, Linux, Android e iOS.

## Orden de ejecución
1. HU-01: el interruptor en Ajustes, la cinta, los colores y Empezar, Pausar
   y Reiniciar, con una duración fija de 10:00.
2. HU-02 y HU-03, en paralelo (las dos solo dependen de HU-01): elegir la
   duración, y el final con latido y cinta agotada.

## Buenas prácticas del plan (aplican a todas las HUs) — fuente: usuario (2026-12-13, «todo igual»)
- **Tests:** Test-First / TDD con la skill `test-first`: rojo, verde,
  refactor. Capas unit, widget e integration_test. El tiempo se inyecta
  (reloj falso / `fake_async`): ningún test espera minutos reales. Los tests
  de layout fijan el tamaño de la ventana y la escala del texto.
- **Arquitectura:** skill `flutter-architecture` (View, ViewModel,
  Repository, Service; regla de dependencias; una clase por fichero). La
  regla de la cuenta atrás (estados, tiempo restante, tramos, fase de color)
  va en Dart puro en `lib/domain/`. SOLID, KISS y YAGNI: se reutilizan
  `SettingsSection`, `SettingsSwitchRow`, `ControlButton` y `GlassSurface`.
- **Diseño:** skills `flutter-design`, `apple-design` y `animate`. Tokens
  solo en `lib/ui/core/theme/` (colores de fase, tamaños de la cinta,
  duración del latido), sin números mágicos en los widgets. Capturas de la
  app en el PR (compacto y expandido, claro y oscuro).
- **Calidad:** `dart format`, `flutter analyze` sin avisos
  (very_good_analysis), cobertura ≥ 80 % y CI en verde (test, integration y
  build × 6). Un PR por HU con revisión de `reviewer-agent`.
- **Accesibilidad:** WCAG 2.1 AA. Dianas de 44/48 px. Contraste 4,5:1 en el
  texto y 3:1 en los tramos frente al fondo, en claro y en oscuro. La fase
  no se distingue solo por el color: los tramos que quedan se cuentan y el
  tiempo se lee. Foco visible, teclado y lector de pantalla. Texto al 200 %
  sin cortes. Movimiento reducido del sistema y de la app. Nunca más de 3
  destellos por segundo.
- **Privacidad:** sin red; nada en disco salvo los ajustes (interruptor y
  duración). El tiempo en curso no se guarda (CI greps).
- **Rendimiento:** 60 fps en profile. La cinta repinta sola con su progreso,
  sin reconstruir la franja cada segundo.
- **i18n:** textos en ES y EN (gen-l10n), con plurales en lo que lee el
  lector de pantalla.
- **Documentación:** README (funcionalidades), guía de docentes y `specs/`
  actualizados.

## Fuera de alcance
- Sonido al terminar: descartado (solo visual); si el grupo no se entera.
- Mensaje grande «¡Tiempo!» sobre las bolas: descartado; si se pide.
- Varias cuentas atrás a la vez o una lista de duraciones guardadas: si se pide.
- Arranque automático al activar el micrófono: descartado (se empieza a mano).
- Que la cuenta atrás siga tras cerrar o recargar la app: el tiempo en curso
  es de la sesión; si se pide.
- Duraciones por debajo de 1:00 o por encima de 99:59: fuera del rango pedido.
- Número de tramos configurable o un tramo por minuto: descartado (siempre 10).
- Que la cuenta atrás se pause con el micrófono: descartado (va por libre).
- Las propuestas A (píldora con barra) y B (disco que se vacía): descartadas.

## Decisiones confirmadas
- Propuesta C del lienzo, «Cinta por tramos». — fuente: usuario (2026-12-13)
- Siempre 10 tramos iguales, sea cual sea la duración. — fuente: usuario
  (2026-12-13)
- Fila de la cinta de 48 px (diana del tiempo de 48): la franja expandida
  crece 48 px, 116 → 164 a 1376 × 768; sustituye a «~28 px». — fuente:
  usuario (2026-12-13)
- Colores de lo que queda: verde con más de la mitad, ámbar por debajo del
  50 % y rojo en el último 20 %. Lo pasado, en gris. — fuente: usuario
  (2026-12-13)
- Duración de 1:00 a 99:59, con segundos de 00 a 59; por defecto 10:00;
  se guarda. — fuente: usuario (2026-12-13)
- Controles: Empezar, Pausar y Reiniciar, al tocar el tiempo. Reiniciar
  siempre pide confirmación con un diálogo. — fuente: usuario (2026-12-13)
- «Restablecer ajustes» apaga la cuenta atrás y vuelve a 10:00. — fuente:
  usuario (2026-12-13)
- La duración solo se cambia con la cuenta atrás parada o en pausa. Aplicar
  una nueva la reinicia. — fuente: usuario (2026-12-13, aceptó la propuesta)
- Va por libre del micrófono: corre aunque esté en pausa o perdido. —
  fuente: usuario (2026-12-13)
- Interruptor «Cuenta atrás» en Ajustes, apagado por defecto; apagada, la
  cinta se oculta. Se guarda. — fuente: usuario (2026-12-13)
- Al terminar, solo visual: latido rojo durante 15 s y después cinta
  agotada (gris, 00:00) hasta que el docente vuelva a poner un tiempo
  (Reiniciar o una duración nueva). — fuente: usuario (2026-12-13)
- Tres HUs, mismas buenas prácticas que los planes anteriores. — fuente:
  usuario (2026-12-13)

## Handoff
`architect-agent`, empezando por HU-01.
