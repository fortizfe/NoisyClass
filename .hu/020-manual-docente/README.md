# Manual del docente — Plan de desarrollo
Jira: Epic [NOISY-81](https://fortizfe.atlassian.net/browse/NOISY-81) en el proyecto `NOISY` (sincronizado el 2026-12-16)

## Objetivo
Un manual de uso dentro de NoisyClass, escrito para docentes con lenguaje
sencillo y claro, que se abre desde la vista inicial y desde Ajustes.

Fuentes:
- **Usuarios:** docentes que usan la app en el aula, sin conocimientos
  técnicos. — fuente: usuario (2026-12-16)
- **Petición:** «un manual de usuario orientado a usuarios docentes.
  Lenguaje sencillo y claro. Debe enlazarse en la barra de settings y en la
  vista inicial». — fuente: usuario (2026-12-16)
- **Éxito:** un docente que no conoce la app abre el manual desde la vista
  inicial o desde Ajustes y entiende, sin ayuda, cómo empezar, cómo ajustar
  el umbral y qué hacer si el micro no funciona. — fuente: usuario
  (2026-12-16)

## Contexto del proyecto
- Vista inicial: `lib/ui/start/widgets/start_body.dart` (marca, lema,
  «Empezar a escuchar» o el mensaje de permiso, nota de privacidad),
  compartida por `start_compact_layout.dart` y `start_expanded_layout.dart`.
- Ajustes: `lib/ui/settings/widgets/settings_panel.dart` (barra de título
  con «Cerrar» y secciones; la última es `ResetSettingsButton`), igual en
  la hoja (compacto) y en el panel lateral (expandido).
- Los pasos del permiso del micro por plataforma ya existen:
  `lib/ui/start/widgets/permission_instructions.dart` (textos `denied*`).
- Sin router (`flutter-architecture` con provider); sin red; textos ES/EN
  con gen-l10n (`lib/l10n/*.arb`), con tuteo.

## HUs
| HU | Título | Prioridad | Clientes | Depende de | Jira |
|----|--------|-----------|----------|------------|------|
| [HU-01](HU-01-manual-del-docente.md) | Manual del docente en la app, enlazado desde la vista inicial y Ajustes | P2 | todos | — | [NOISY-82](https://fortizfe.atlassian.net/browse/NOISY-82) |

«Todos» = web, macOS, Windows, Linux, Android e iOS.

## Orden de ejecución
1. HU-01.

## Buenas prácticas del plan (aplican a todas las HUs) — fuente: usuario (2026-12-16, «las mismas que los planes anteriores»)
- **Tests:** Test-First / TDD con la skill `test-first`, en las capas unit,
  widget e integration_test.
- **Arquitectura:** skill `flutter-architecture` (regla de dependencias, una
  clase por fichero). SOLID, KISS y YAGNI.
- **Calidad:** `dart format`, `flutter analyze` sin avisos
  (very_good_analysis), cobertura ≥ 80 % y CI en verde. Un PR por HU, con
  review de `code-review-ponytail --post` antes de fusionar.
- **Accesibilidad:** WCAG 2.1 AA (contraste, escalado de texto, Semantics,
  teclado, objetivos de 44/48 px, movimiento reducido).
- **Privacidad:** sin red y sin escribir en disco (greps de la CI).
- **i18n:** textos en ES y EN (gen-l10n).
- **Diseño:** skills `flutter-design` y `apple-design`; tokens solo en
  `lib/ui/core/theme/`. El usuario aprueba un boceto antes de programar y
  el PR lleva capturas de la app.
- **Documentación:** el manual en sí se escribe con la skill `user-docs`;
  README y `specs/` actualizados.

## Fuera de alcance
- Página web pública del manual: entraría si se pide compartirlo fuera de
  la app.
- Capturas o vídeos: se quedan viejos con cada tema o idioma.
- Búsqueda dentro del manual: si crece mucho.
- Consejos pedagógicos de uso en el aula: si se piden.
- Tutorial guiado o ayuda contextual en cada control.
- Otros idiomas además de ES y EN.

## Decisiones confirmadas
- Pantalla dentro de la app (sin red, sin dependencias nuevas). — fuente:
  usuario (2026-12-16)
- Texto con los iconos de la app junto a cada control; sin capturas. —
  fuente: usuario (2026-12-16)
- Guía completa por tareas (secciones en HU-01). — fuente: usuario
  (2026-12-16)
- Una HU y una PR; Epic y Story en Jira (NOISY). — fuente: usuario
  (2026-12-16)
- Enlace en Ajustes: fila al final, antes de «Restablecer ajustes». —
  fuente: usuario (2026-12-16)
- Enlace en la vista inicial: botón de texto bajo «Empezar a escuchar»,
  también visible con el mensaje de permiso. — fuente: usuario (2026-12-16)
- Pantalla completa con «Cerrar» (Esc, atrás), índice que salta a la
  sección, todo en una página. — fuente: usuario (2026-12-16)
- Tuteo; permisos del micro solo de la plataforma actual; P2. — fuente:
  usuario (2026-12-16)

## Handoff
`architect`, empezando por HU-01.
