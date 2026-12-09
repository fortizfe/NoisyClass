# Mejoras del tema Zorrito — Plan de desarrollo
Jira: Epic [NOISY-15](https://fortizfe.atlassian.net/browse/NOISY-15) en el proyecto `NOISY` (sincronizado el 2026-12-09)

## Objetivo
El tema Zorrito (HU-13 del plan 001) es el que mejor conecta con los niños.
Con este plan pasa a ser la experiencia principal de NoisyClass:
- Es el tema por defecto.
- El docente puede ajustar el tamaño del zorro a su pantalla, del móvil a la pizarra.
- El zorro vive en un paisaje kawaii de montañas con sol, pensado para niños.

Fuentes:
- **Usuarios:** docentes en el aula y el grupo de niños que mira la pantalla. — fuente: usuario (plan 001) y usuario (2026-12-09)
- **Éxito:** al abrir la app por primera vez se ve el zorrito en su paisaje. El docente ajusta el tamaño en ajustes sin que el zorro se salga del área. El fondo acompaña el ánimo del zorro sin distraer ni restar contraste al medidor. — fuente: usuario (2026-12-09)

## Contexto del proyecto
- Este plan continúa `.hu/001-noisyclass-v1/` (HU-13, tema Zorrito, ya fusionada en `main`, PR #12).
- Temas: `BallThemeId` en `lib/domain/models/ball_theme_id.dart`. Hoy el tema por defecto es `colorBalls` (`lib/domain/models/app_settings.dart`).
- Ajustes: `AppSettings`, `SettingsRepository` y `SettingsViewModel` (`reset()`). Con el zorro se ocultan las filas de bolas en `lib/ui/settings/widgets/animation_settings_section.dart`.
- Tamaño del zorro hoy: 30 % del alto del área, entre 120 y 320 px (`AppSpacing.foxHeightShare`, `foxMinHeight` y `foxMaxHeight` en `lib/ui/core/theme/app_spacing.dart`, que usa `FoxViewModel`).
- Arte del zorro dibujado en código: `lib/ui/fox/widgets/fox_drawing.dart`, `fox_painter.dart` y `fox_preview_painter.dart`; colores en `lib/ui/core/theme/fox_art_colors.dart`.
- Estados del zorro: feliz, gracia, triste y dormido (`lib/domain/fox/`, `lib/ui/fox/view_models/`).
- La app tiene tema claro y oscuro (`AppTheme.light/dark`, `lib/app/app.dart`).
- Diseño técnico del plan 001: `specs/001-noisyclass-v1/`.

## HUs
| HU | Título | Prioridad | Clientes | Depende de | Jira |
|----|--------|-----------|----------|------------|------|
| [HU-01](HU-01-zorrito-por-defecto.md) | Zorrito como tema por defecto | P1 | todos | — | [NOISY-16](https://fortizfe.atlassian.net/browse/NOISY-16) |
| [HU-02](HU-02-tamano-del-zorrito.md) | Tamaño del zorrito configurable | P2 | todos | — | [NOISY-17](https://fortizfe.atlassian.net/browse/NOISY-17) |
| [HU-03](HU-03-fondo-montanas.md) | Fondo kawaii de montañas con sol (día y noche) | P2 | todos | — | [NOISY-18](https://fortizfe.atlassian.net/browse/NOISY-18) |
| [HU-04](HU-04-fondo-con-vida.md) | Fondo con vida: nubes, sol con cara y noche al dormir | P2 | todos | HU-03 | [NOISY-19](https://fortizfe.atlassian.net/browse/NOISY-19) |
| [HU-05](HU-05-modo-claro-oscuro.md) | Elegir modo claro u oscuro (Sistema / Claro / Oscuro) | P2 | todos | — | [NOISY-20](https://fortizfe.atlassian.net/browse/NOISY-20) |

"Todos" = web, macOS, Windows, Linux, Android e iOS.

## Orden de ejecución
1. HU-01, HU-02 y HU-03 son independientes y pueden ir en paralelo. Si van en serie: HU-01 → HU-02 → HU-03.
2. HU-04 va después de HU-03 (anima el fondo que dibuja HU-03).
3. HU-05 (añadida el 2026-12-09, tras cerrar HU-01 a HU-04) es independiente.

Si dos PRs tocan a la vez `AppSettings` o `AnimationSettingsSection` (HU-02 y HU-04), el segundo hace rebase sobre el primero.

## Buenas prácticas del plan (aplican a todas las HUs) — fuente: usuario (2026-12-09, las mismas del plan 001)
- **Tests:** Test-First / TDD con la skill `test-first`: rojo, verde, refactor. Capas unit, widget e integration_test.
- **Arquitectura:** skill `flutter-architecture` (View, ViewModel, Repository, Service; regla de dependencias; una clase por fichero). Las reglas van en Dart puro en `lib/domain/`. Además SOLID, KISS y YAGNI.
- **Calidad:** `dart format`, `flutter analyze` sin avisos (very_good_analysis), cobertura ≥ 80 % y CI en verde (test, integration y build × 6). Un PR por HU con review de `reviewer-agent`.
- **Accesibilidad:** WCAG 2.1 AA (contraste, escalado de texto, Semantics, objetivos de 44/48 px). Se respeta el movimiento reducido del sistema y el de la app. Nunca más de 3 destellos por segundo.
- **Privacidad:** sin red y sin disco más allá de los ajustes (CI greps).
- **Rendimiento:** 60 fps en profile (Android de gama media y Chrome).
- **i18n:** textos en ES y EN (gen-l10n).
- **Diseño:** `flutter-design`, `apple-design` y `animate`. Los tokens van solo en `lib/ui/core/theme/`.
- **Licencias:** el arte es propio y va registrado en `ASSETS_LICENSES.md`.
- **Documentación:** README (temas y ajustes), `docs/` (guía para docentes) y `specs/` actualizados.

## Fuera de alcance
- Fondo para los temas de bolas: si los docentes lo piden tras ver el del zorro.
- Varios paisajes o un selector de fondo: cuando haya más personajes o demanda.
- Quitar el fondo por completo: descartado por el usuario (solo animado o estático).
- Tocar o interactuar con el sol, las nubes o el paisaje: si el zorro se queda corto como juguete.
- Ciclo de día y noche según la hora real: no aporta en el aula.
- Que el tamaño del zorro dependa del nivel de ruido: el paseo no depende del ruido (HU-13).
- Un tema por defecto distinto según la plataforma o el idioma.

## Decisiones confirmadas
- Este trabajo va en un plan nuevo, `.hu/002-zorrito-mejoras/`, con su propia Epic si se sincroniza con Jira. — usuario (2026-12-09)
- El Zorrito es el tema por defecto: para instalaciones nuevas, para "Restablecer ajustes" y, **una sola vez**, para todos los usuarios actuales, aunque tuvieran otro tema guardado. Después se respeta lo que elijan. — usuario (2026-12-09)
- Tamaño del zorro: slider del 20 % al 60 % del alto del área, en pasos de 5 % y por defecto 30 %. Nunca baja de 80 px ni pasa del alto del área; el tope de 320 px desaparece. — usuario (2026-12-09)
- El slider de tamaño y el interruptor "Fondo animado" solo se ven con el tema Zorrito. Sus valores se guardan aunque se cambie de tema, y "Restablecer ajustes" los devuelve a 30 % y activado. — usuario (2026-12-09)
- Fondo: paisaje kawaii de montañas. En modo claro es de día, con sol; en modo oscuro es de noche, con luna y estrellas suaves. — usuario (2026-12-09)
- Vida del fondo:
  - Las nubes flotan.
  - El sol tiene cara: sonríe en calma y pone **solo cara triste** durante el aviso, sin nube. De noche, la luna hace lo mismo.
  - En modo claro, cuando el zorro duerme, el cielo pasa a noche.
  - Hay un interruptor "Fondo animado" para dejar el fondo quieto.
  - Con movimiento reducido el fondo está siempre quieto.
  — usuario (2026-12-09)
- Arte del fondo: dibujado en código (CustomPainter), sin imágenes ni paquetes nuevos. El usuario aprueba un boceto antes de programar y el PR lleva capturas. — usuario (2026-12-09)
- Prioridades: tema por defecto P1, tamaño P2 y fondo P2. El fondo se parte en dibujo (HU-03) y animación (HU-04). — usuario (2026-12-09)
- Buenas prácticas: las mismas del plan 001. — usuario (2026-12-09)
- Jira: Epic NOISY-15 y una Story por HU (NOISY-16 a NOISY-19), con los mismos convenios que el plan 001: puntos como label `sp-N` (3, 3, 5 y 5), P1/P2 → High/Medium, label del plan `zorrito-mejoras` y "blocks" NOISY-18 → NOISY-19. — sincronización 2026-12-09 (los puntos son la propuesta que el usuario no corrigió)

## Handoff
Siguiente paso: `architect-agent` con `HU-01-zorrito-por-defecto.md`, y
después HU-02, HU-03 y HU-04 en ese orden (o HU-01 a HU-03 en paralelo).
