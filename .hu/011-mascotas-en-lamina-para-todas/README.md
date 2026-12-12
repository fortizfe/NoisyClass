# Mascotas en lámina para todas — Plan de desarrollo
Jira: Epic [NOISY-54](https://fortizfe.atlassian.net/browse/NOISY-54) en el proyecto `NOISY` (sincronizado el 2026-12-12)

## Objetivo
Que las cinco mascotas dibujadas en código (Zorrito, Conejito, Elefantito,
Pandita y Gatito) se rehagan con la skill `crear-mascota` y el formato
«NoisyClass Pet Sheet v1», como el Pingüinito. La app se queda con un único
motor de mascotas: el de láminas. Además, el ciclo de cada HU mueve solo su
tarjeta de Jira.

- **Flujo de Jira:** las skills y los agentes globales mueven las tarjetas
  por «Por hacer → En curso → En revisión → Listo» cuando el proyecto declara
  su flujo. NoisyClass estrena el nuevo estado «En revisión».
- **Skill:** `crear-mascota` gana un modo para sustituir una mascota que ya
  existe.
- **Mascotas:** cada mascota se rediseña con la skill (boceto nuevo y
  aprobado), pasa a lámina y se borra su código de dibujo de `lib/`.

Fuentes:
- **Usuarios:** docentes en el aula y el grupo de niños que mira la pantalla,
  en la app; quien desarrolla el proyecto con Claude Code, en las skills y en
  Jira. — fuente: usuario (planes 001–010; 2026-12-12)
- **Por qué ahora:** el formato y la skill ya funcionan con el pingüino
  (plan 010), y el usuario quiere que todas las mascotas se construyan igual.
  — fuente: usuario (2026-12-12)
- **Éxito:** las seis mascotas salen de su lámina y en `lib/` no queda ningún
  dibujo de mascota en código. Cada tarjeta del plan pasa sola por sus
  estados hasta «Listo». — fuente: usuario (2026-12-12, aceptó el desglose)

## Contexto del proyecto
- Plan 010 fusionado en `main` (PR #41): formato (`docs/pet-sheet-v1.md`),
  validador (`lib/domain/pet_sheet/`), exportador (`tool/pet_sheet/`), skill
  `.claude/skills/crear-mascota`, motor de láminas (`SheetPetViewModel`,
  `SheetPetView`, `SheetPetPreviewPainter`) y el Pingüinito
  (`tool/pets/penguin/`, `assets/pets/penguin/`).
- Mascotas en código: `lib/ui/{fox,bunny,elephant,panda,kitten}/` (drawing,
  painter, preview painter, view, ViewModel, pose) y sus gracias en
  `lib/domain/{fox,bunny,elephant,panda,kitten}/`. Los paisajes
  (`mountain_scenery`, `meadow_scenery`, `savanna_scenery`, `bamboo_scenery`,
  `rooftops_scenery`) se quedan.
- La lámina de referencia del Gatito para los tests del formato
  (`test/ui/kitten/kitten_sheet_art.dart`) usa el dibujo actual del gato.
- Registro único: `BallThemeId` (se guarda por nombre) y `Pets`
  (`lib/ui/pet/pets.dart`).
- Jira: proyecto `NOISY`, estados «Por hacer», «En curso» y «Listo»; tipos
  Epic e Historia; labels `P<n>`, `sp-<n>` y de tema.
- Skills y agentes que tocan Jira, globales (`~/.claude/`): `plan-hu`,
  `user-story`, `product-owner-agent`. Hoy todos dicen «nunca transiciones
  tickets salvo que te lo pidan».

## HUs
| HU | Título | Prioridad | Clientes | Depende de | Jira |
|----|--------|-----------|----------|------------|------|
| [HU-01](HU-01-flujo-jira-automatico.md) | Las tarjetas de Jira se mueven solas durante el ciclo de una HU | P2 | skills y agentes (Claude Code) | — | [NOISY-55](https://fortizfe.atlassian.net/browse/NOISY-55) |
| [HU-02](HU-02-skill-modo-sustituir.md) | Modo «sustituir una mascota existente» en `crear-mascota` | P2 | repositorio (Claude Code) | — | [NOISY-56](https://fortizfe.atlassian.net/browse/NOISY-56) |
| [HU-03](HU-03-zorrito-en-lamina.md) | Zorrito rediseñado en lámina | P2 | todos | HU-01, HU-02 | [NOISY-57](https://fortizfe.atlassian.net/browse/NOISY-57) |
| [HU-04](HU-04-conejito-en-lamina.md) | Conejito rediseñado en lámina | P2 | todos | HU-03 | [NOISY-58](https://fortizfe.atlassian.net/browse/NOISY-58) |
| [HU-05](HU-05-elefantito-en-lamina.md) | Elefantito rediseñado en lámina | P2 | todos | HU-04 | [NOISY-59](https://fortizfe.atlassian.net/browse/NOISY-59) |
| [HU-06](HU-06-pandita-en-lamina.md) | Pandita rediseñado en lámina | P2 | todos | HU-05 | [NOISY-60](https://fortizfe.atlassian.net/browse/NOISY-60) |
| [HU-07](HU-07-gatito-en-lamina.md) | Gatito rediseñado en lámina | P2 | todos | HU-06 | [NOISY-61](https://fortizfe.atlassian.net/browse/NOISY-61) |

«Todos» = web, macOS, Windows, Linux, Android e iOS.

## Orden de ejecución
1. HU-01 y HU-02 (independientes entre sí). HU-01 va primero para que el
   resto del plan ya mueva sus tarjetas solo.
2. HU-03 → HU-07, una detrás de otra en orden de llegada de las mascotas:
   todas tocan `pets.dart`, los tests comunes de mascotas y
   `ASSETS_LICENSES.md`.

## Buenas prácticas del plan (aplican a todas las HUs) — fuente: usuario (2026-12-12, «todo igual que el 010»)
- **Tests:** Test-First / TDD con la skill `test-first` (rojo, verde,
  refactor), en las capas unit, widget e integration_test. Los tests comunes
  del registro de mascotas cubren cada mascota sin escribirlos de nuevo.
- **Arquitectura:** skill `flutter-architecture` (View, ViewModel,
  Repository, Service; regla de dependencias; una clase por fichero). Las
  reglas van en Dart puro en `lib/domain/`. SOLID, KISS y YAGNI.
- **Calidad:** `dart format`, `flutter analyze` sin avisos
  (very_good_analysis), cobertura ≥ 80 % y CI en verde (test, integration y
  build × 6). Un PR por HU, con review de `reviewer-agent`.
- **Accesibilidad:** WCAG 2.1 AA (contraste, Semantics, objetivos de
  44/48 px). Movimiento reducido del sistema y de la app. Nunca más de 3
  destellos por segundo.
- **Privacidad:** sin red y sin escribir en disco más allá de los ajustes
  (lo comprueban los greps de la CI). Las láminas van incluidas en la app.
- **Rendimiento:** 60 fps en profile (Android de gama media y Chrome).
- **i18n:** textos en ES y EN (gen-l10n).
- **Diseño:** skills `flutter-design`, `apple-design` y `animate`. Tokens
  solo en `lib/ui/core/theme/`. El usuario aprueba el boceto de cada mascota
  antes de dibujarla, y el PR lleva capturas.
- **Licencias:** arte propio, registrado en `ASSETS_LICENSES.md`.
- **Documentación:** README, `specs/`, la especificación del formato y las
  skills.
- **Jira:** rama y título de cada PR con la clave `NOISY-NN` de su HU.

## Fuera de alcance
- El Pingüinito: ya está en lámina (plan 010). — fuente: usuario (2026-12-12)
- Rediseñar los paisajes: cada mascota conserva el suyo. — fuente: usuario
  (2026-12-12)
- Que `crear-mascota` registre la mascota en la app o borre el código viejo:
  lo hace cada HU de mascota. — fuente: usuario (2026-12-12)
- Una GitHub Action (o cualquier CI) que mueva las tarjetas: lo hacen las
  skills y los agentes en la sesión. — fuente: usuario (2026-12-12)
- Volver de «En revisión» a «En curso» cuando la review pide cambios. —
  fuente: usuario (2026-12-12)
- Sonidos propios de las mascotas, cambiar el tema por defecto, importar
  láminas o crear mascotas con IA.

## Decisiones confirmadas
- Rediseño libre con la skill: boceto nuevo, gracias y colores nuevos. Se
  mantienen el animal, el `id`/`BallThemeId` (no se pierde el tema guardado),
  los nombres ES/EN, el paisaje y el Zorrito como tema por defecto. —
  fuente: usuario (2026-12-12)
- Al pasar a lámina se borran el dibujo, el painter, el preview painter, la
  vista, el ViewModel y las gracias de `lib/domain/<pet>/` de cada mascota.
  Usará `SheetPetViewModel`/`SheetPetView` como el pingüino. — fuente:
  usuario (2026-12-12)
- Una HU (y un PR) por mascota, en orden de llegada: zorro, conejo,
  elefante, panda y gato. — fuente: usuario (2026-12-12)
- `crear-mascota` gana solo el modo «sustituir una mascota existente»; el
  registro en la app queda fuera de la skill. — fuente: usuario (2026-12-12)
- Flujo de Jira de NOISY: «Por hacer → En curso → En revisión → Listo». El
  estado nuevo «En revisión» lo crea el usuario en Jira (el MCP de Atlassian
  no puede cambiar workflows). — fuente: usuario (2026-12-12)
- Transiciones: al sincronizar, «Por hacer». Cuando `architect-agent` empieza
  la HU, «En curso», y el Epic también si estaba en «Por hacer». Al abrir el
  PR, «En revisión» (si sigue «En curso», la mueve `reviewer-agent` al
  empezar). Con el PR fusionado, «Listo», y el Epic con la última HU. No se
  vuelve a «En curso». — fuente: usuario (2026-12-12)
- «Listo» lo pone la acción «cerrar HU» de las skills, que comprueba el merge
  con `gh`. Sin GitHub Action ni secretos nuevos. — fuente: usuario
  (2026-12-12)
- La lógica va en las skills y los agentes globales, y solo se activa si el
  `Project profile` del proyecto declara un `Jira workflow`. — fuente:
  usuario (2026-12-12)
- La clave de Jira va en cada HU, en la rama y en el título del PR. —
  fuente: usuario (2026-12-12)
- Sincronización con Jira sin volver a preguntar, con las convenciones del
  plan 010. — fuente: usuario (2026-12-12)
- Buenas prácticas iguales que el plan 010. — fuente: usuario (2026-12-12)

## Handoff
Siguiente paso: `architect-agent` con
`.hu/011-mascotas-en-lamina-para-todas/HU-01-flujo-jira-automatico.md`
(después HU-02, y HU-03 → HU-07 en orden).
