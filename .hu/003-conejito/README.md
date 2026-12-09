# Tema Conejito kawaii — Plan de desarrollo
Jira: Epic [NOISY-21](https://fortizfe.atlassian.net/browse/NOISY-21) en el proyecto `NOISY` (sincronizado el 2026-12-09)

## Objetivo
Una segunda mascota para NoisyClass: un conejito kawaii, con las mismas reglas
y el mismo cuidado que el Zorrito, para que el docente pueda cambiar de
personaje y mantener el interés del grupo.
- El conejito reacciona al ruido como el zorro: feliz y haciendo gracias en
  calma, triste y llorando con el aviso, dormido sin micro.
- Es un conejo de verdad: avanza a saltos y sus gracias son de conejo.
- Vive en su propio paisaje: un prado con zanahorias, de día y de noche, con
  el cielo vivo del zorro.

Fuentes:
- **Usuarios:** docentes en el aula y el grupo de niños que mira la pantalla.
  — fuente: usuario (plan 001 y plan 002)
- **Decisiones de diseño:** las mismas que con el zorrito (plan 001 HU-13 y
  plan 002). — fuente: usuario (2026-12-09)
- **Éxito:** el docente elige "Conejito" en ajustes y el grupo ve al conejo
  saltando por su prado, con el mismo comportamiento ante el ruido que el
  zorro. — fuente: usuario (2026-12-09)

## Contexto del proyecto
- Continúa `.hu/001-noisyclass-v1/` (HU-13, tema Zorrito) y
  `.hu/002-zorrito-mejoras/` (zorro por defecto, tamaño, paisaje de montañas,
  cielo vivo, modo claro u oscuro), todo fusionado en `main`.
- Temas: `BallThemeId` en `lib/domain/models/ball_theme_id.dart`; hoy el último
  es `fox`, y es el tema por defecto.
- El zorro es todo código propio: reglas en `lib/domain/fox/` (`FoxBrain`,
  `FoxSadness`, `FoxTrick`, `FoxSky`, `FoxHeight`, `LandscapeLayout`), estado en
  `lib/ui/fox/view_models/`, dibujo en `lib/ui/fox/widgets/` (`FoxDrawing`,
  `FoxPainter`, `FoxPreviewPainter`, `LandscapePainter`) y colores en
  `lib/ui/core/theme/fox_art_colors.dart` y `fox_landscape_colors.dart`.
- Ajustes del zorro: `foxSize` (`nc.foxSize`) y `animatedBackground`
  (`nc.animatedBackground`) en `AppSettings`; se muestran en
  `animation_settings_section.dart` solo con el zorro.

## HUs
| HU | Título | Prioridad | Clientes | Depende de | Jira |
|----|--------|-----------|----------|------------|------|
| [HU-01](HU-01-tema-conejito.md) | Tema Conejito | P2 | todos | — | [NOISY-22](https://fortizfe.atlassian.net/browse/NOISY-22) |
| [HU-02](HU-02-prado-con-zanahorias.md) | Prado con zanahorias (día, noche y cielo vivo) | P2 | todos | HU-01 | [NOISY-23](https://fortizfe.atlassian.net/browse/NOISY-23) |

"Todos" = web, macOS, Windows, Linux, Android e iOS.

## Orden de ejecución
1. HU-01: el conejito, en el paisaje de montañas del zorro mientras no exista
   su prado.
2. HU-02: el prado propio del conejito.

## Buenas prácticas del plan (aplican a todas las HUs) — fuente: usuario (2026-12-09, las mismas de los planes 001 y 002)
- **Tests:** Test-First / TDD con la skill `test-first`: rojo, verde, refactor.
  Capas unit, widget e integration_test.
- **Arquitectura:** skill `flutter-architecture` (View, ViewModel, Repository,
  Service; regla de dependencias; una clase por fichero). Las reglas van en
  Dart puro en `lib/domain/`. SOLID, KISS y YAGNI: lo común a las dos mascotas
  se comparte, no se copia.
- **Calidad:** `dart format`, `flutter analyze` sin avisos (very_good_analysis),
  cobertura ≥ 80 % y CI en verde (test, integration y build × 6). Un PR por HU
  con review de `reviewer-agent`.
- **Accesibilidad:** WCAG 2.1 AA (contraste, escalado de texto, Semantics,
  objetivos de 44/48 px). Movimiento reducido del sistema y de la app. Nunca
  más de 3 destellos por segundo.
- **Privacidad:** sin red y sin disco más allá de los ajustes (CI greps).
- **Rendimiento:** 60 fps en profile (Android de gama media y Chrome).
- **i18n:** textos en ES y EN (gen-l10n).
- **Diseño:** `flutter-design`, `apple-design` y `animate`. Tokens solo en
  `lib/ui/core/theme/`. Boceto aprobado por el usuario antes de programar y
  capturas de la app en el PR.
- **Licencias:** arte propio dibujado en código, registrado en
  `ASSETS_LICENSES.md`.
- **Documentación:** README (temas) y `specs/` actualizados.

## Fuera de alcance
- Más mascotas: cuando haya demanda tras el conejito.
- Zorro y conejo juntos en el área: si un personaje se queda corto en pizarras grandes.
- Tamaño o "Fondo animado" distintos por mascota: descartado por el usuario (valores compartidos).
- El prado para el zorro, o las montañas como opción para el conejo: si se pide un selector de fondo.
- Sonidos propios del conejito: el aviso usa los sonidos de HU-04 del plan 001.
- Cambiar el tema por defecto: el Zorrito sigue siéndolo (decisión del usuario).
