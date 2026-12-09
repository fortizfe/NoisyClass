# Contador de estrellas — Plan de desarrollo
Jira: Epic [NOISY-28](https://fortizfe.atlassian.net/browse/NOISY-28) en el proyecto `NOISY` (sincronizado el 2026-12-09)

## Objetivo
Un premio positivo para el grupo: además de contar avisos, NoisyClass cuenta
**estrellas** ganadas por mantener la calma. Cada intervalo completo sin aviso
de ruido (5 minutos por defecto, configurable) suma una estrella; empieza en 0
en cada sesión y el docente puede reiniciarlo cuando quiera.

Fuentes:
- **Usuarios:** docentes en el aula y el grupo de niños que mira la pantalla.
  — fuente: usuario (planes 001–004)
- **Regla:** una estrella por intervalo completo en calma; un aviso reinicia
  el intervalo en curso sin quitar estrellas. — fuente: usuario (2026-12-09)
- **Éxito:** con el micro activo y el aula en calma 5 minutos, el grupo ve
  «★ 1» con su pequeña celebración; el docente puede ponerlo a 0 y cambiar el
  intervalo en Ajustes. — fuente: usuario (2026-12-09, aceptó el desglose)

## Contexto del proyecto
- Continúa `.hu/004-elefantito/`, todo fusionado en `main` (PR #22–#24).
- Patrón de referencia: el contador de avisos (plan 001, HU-05):
  `lib/ui/alert/widgets/alert_counter.dart` y `AlertViewModel`
  (`count`, `resetCount`), solo de sesión, reinicio con `ConfirmDialog`.
  Vive en `MainControls` (compacto) y en la franja del medidor de
  `MainExpandedLayout` (expandido).
- El aviso lo decide `SustainedThresholdDetector`
  (`lib/domain/alert/`), alimentado por `AlertViewModel` **solo con el aviso
  activado**: con el aviso apagado la regla de calma necesita su propia
  detección (lo decide `architect-agent`).
- Ajustes persistentes en `AppSettings` (claves `nc.*`, rangos en constantes,
  lectura tolerante campo a campo) y panel de Ajustes por secciones
  (`lib/ui/settings/widgets/*_settings_section.dart`).
- Estado de escucha: `ListeningViewModel` / `ListeningStatus`.

## HUs
| HU | Título | Prioridad | Clientes | Depende de | Jira |
|----|--------|-----------|----------|------------|------|
| [HU-01](HU-01-ganar-estrellas.md) | Ganar estrellas por tiempo en calma | P2 | todos | — | [NOISY-29](https://fortizfe.atlassian.net/browse/NOISY-29) |
| [HU-02](HU-02-ajustes-de-estrellas.md) | Ajustes de estrellas: interruptor e intervalo | P2 | todos | HU-01 | [NOISY-30](https://fortizfe.atlassian.net/browse/NOISY-30) |

"Todos" = web, macOS, Windows, Linux, Android e iOS.

## Orden de ejecución
1. HU-01: contador, progreso, celebración y reinicio, con el intervalo fijo
   de 5 minutos.
2. HU-02: el interruptor y el deslizador del intervalo en Ajustes, guardados.

## Buenas prácticas del plan (aplican a todas las HUs) — fuente: usuario (2026-12-09, «todo igual» que los planes 001–004)
- **Tests:** Test-First / TDD con la skill `test-first`: rojo, verde,
  refactor. Capas unit, widget e integration_test. El tiempo se inyecta
  (reloj falso / `fake_async`): ningún test espera minutos reales.
- **Arquitectura:** skill `flutter-architecture` (View, ViewModel,
  Repository, Service; regla de dependencias; una clase por fichero). La
  regla de las estrellas va en Dart puro en `lib/domain/`. SOLID, KISS y
  YAGNI.
- **Calidad:** `dart format`, `flutter analyze` sin avisos
  (very_good_analysis), cobertura ≥ 80 % y CI en verde (test, integration y
  build × 6). Un PR por HU con review de `reviewer-agent`.
- **Accesibilidad:** WCAG 2.1 AA (contraste, escalado de texto, Semantics,
  objetivos de 44/48 px). Movimiento reducido del sistema y de la app. Nunca
  más de 3 destellos por segundo.
- **Privacidad:** sin red; nada en disco salvo los ajustes. Las estrellas no
  se guardan (CI greps).
- **Rendimiento:** 60 fps en profile; el progreso no reconstruye más de lo
  necesario.
- **i18n:** textos en ES y EN (gen-l10n), con plurales.
- **Diseño:** `flutter-design`, `apple-design` y `animate`. Tokens solo en
  `lib/ui/core/theme/`. Capturas de la app en el PR.
- **Documentación:** README (funcionalidades), guía de docentes y `specs/`
  actualizados.

## Fuera de alcance
- Sonido al ganar una estrella: si el grupo no se entera solo con la animación.
- Guardar estrellas entre sesiones, historial o estadísticas: si se pide.
- Quitar estrellas por aviso: descartado (un aviso solo reinicia el intervalo en curso).
- Metas o recompensas al llegar a N estrellas: en un plan posterior, si se pide.
- Que la mascota reaccione a la estrella: si se pide.
- Un único botón que reinicie avisos y estrellas a la vez: descartado (cada contador el suyo).

## Decisiones confirmadas
- Se gana 1 estrella por cada intervalo completo sin aviso; un aviso reinicia
  el intervalo en curso y no quita estrellas. — fuente: usuario (2026-12-09)
- El tiempo solo corre escuchando; se pausa sin perder lo avanzado si se para
  o se pierde el micro. — fuente: usuario (2026-12-09)
- Con el aviso desactivado, cuenta igual que el detector «habría saltado»
  (mismo umbral, mismos tiempos). — fuente: usuario (2026-12-09)
- Intervalo en Ajustes, deslizador de 1 a 30 min en pasos de 1, por defecto 5,
  guardado entre sesiones. — fuente: usuario (2026-12-09)
- Interruptor «Estrellas» en Ajustes, encendido por defecto. — fuente:
  usuario (2026-12-09)
- En pantalla, ★ N y un indicador de progreso hacia la siguiente. — fuente:
  usuario (2026-12-09)
- Celebración breve (pop y brillo; quieta con movimiento reducido) y anuncio
  al lector de pantalla; sin sonido. — fuente: usuario (2026-12-09)
- Reinicio con diálogo «¿Reiniciar estrellas?»; pone a 0 las estrellas y el
  progreso. — fuente: usuario (2026-12-09)
- Cambiar el intervalo reinicia el progreso (no las estrellas). — fuente:
  usuario (2026-12-09)
- Va junto al contador de avisos, en compacto y en expandido. — fuente:
  usuario (2026-12-09)
- En compacto, los dos contadores pasan a una cápsula justo encima de la
  barra de controles (en la barra no cabían). — fuente: usuario
  (2026-12-09, durante el desarrollo de HU-01)
- Dos HUs, P2, mismas buenas prácticas, Jira `NOISY`. — fuente: usuario
  (2026-12-09)

## Handoff
`architect-agent`, empezando por HU-01.
