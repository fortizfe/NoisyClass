# Pandita de perfil — Plan de desarrollo
Jira: Epic [NOISY-74](https://fortizfe.atlassian.net/browse/NOISY-74) en el proyecto `NOISY` (sincronizado el 2026-12-14)

## Objetivo
Rehacer desde cero al Pandita en perfil puro, como se hizo con el Zorrito
(plan 014), el Conejito (plan 015) y el Elefantito (plan 016), usando la
skill `crear-mascota` en modo rehacer y su sección «Perspectiva lateral».

- **Usuarios:** docentes en el aula y el grupo que mira la pantalla.
  — fuente: usuario (planes 001–016)
- **Problema:** «reconstruir el pandita con las mejoras de perspectiva,
  desde cero». La lámina actual (plan 011, HU-06) es un panda de perfil con
  la cara de tres cuartos, el mismo fallo que tenían el zorro, el conejo y
  el elefante; además, su gracia «rodar como una bola» gira el cuerpo.
  — fuente: usuario (2026-12-14) y `ASSETS_LICENSES.md` («in profile with
  its face in three-quarter view»), `assets/pets/panda/pet.json`
- **Éxito:** un Pandita nuevo, en perfil puro y coherente en todas las
  filas, aprobado por el usuario en su boceto, y su lámina válida.
  — fuente: usuario (2026-12-14)

## Contexto del proyecto
- Formato de lámina: `docs/pet-sheet-v1.md`; validador en
  `lib/domain/pet_sheet/`; exportador en `tool/pet_sheet/`.
- Muñeco 3D compartido: `tool/pet_sheet/rig/` (`RigPoint`, `RigHead`,
  `RigView`, `RigPainter`), con el que se dibujan el Zorrito, el Conejito y
  el Elefantito.
- El Pandita ya sale de su lámina (plan 011, HU-06,
  [NOISY-60](https://fortizfe.atlassian.net/browse/NOISY-60)): dibujo en
  `tool/pets/panda/`, lámina en `assets/pets/panda/`, test en
  `test/tool/pets/panda/`. Pasea por el bosque de bambú
  (`lib/ui/panda/widgets/bamboo_scenery.dart`). La app lee la lámina
  (`lib/ui/pet/pets.dart`), salvo el texto del lector, que sale de
  `pandaSemantics` en `lib/l10n/app_{es,en}.arb`.
- Filas actuales (`assets/pets/panda/pet.json`): `walk`, `idle`,
  `sad-enter`, `sad`, `sleep-enter`, `sleep`, `trick-paw-wave` (la suave),
  `trick-eat-bamboo`, `trick-roll` (gira) y `trick-belly-up`.

## HUs
| HU | Título | Prioridad | Clientes | Depende de | Jira |
|----|--------|-----------|----------|------------|------|
| [HU-01](HU-01-pandita-de-perfil.md) | El Pandita, rehecho desde cero de perfil | P2 | todos | — | [NOISY-75](https://fortizfe.atlassian.net/browse/NOISY-75) |

«Todos» = web, macOS, Windows, Linux, Android e iOS.

## Orden de ejecución
1. HU-01.

## Buenas prácticas del plan — fuente: usuario (2026-12-14, «igual que 016»)
- **Tests:** Test-First con la skill `test-first`: «de perfil, un solo
  ojo» primero y en rojo sobre la lámina actual (que muestra dos), y la
  forma nueva (gracias y suave elegidas en el boceto) en rojo también.
- **Arquitectura:** `flutter-architecture` (una clase por fichero),
  reutilizando el muñeco 3D de `tool/pet_sheet/rig/`. SOLID, KISS y YAGNI.
  En `lib/` solo, si cambia, el texto `pandaSemantics` de las ARB.
- **Accesibilidad:** silueta ≥ 3:1 sobre su paisaje (día, noche al dormir y
  noche), ≤ 3 destellos por segundo y movimiento reducido con la gracia
  suave nueva.
- **Privacidad:** sin red ni disco; la lámina sigue siendo un asset.
- **Calidad:** `dart format`, `flutter analyze` sin avisos, cobertura
  ≥ 80 % y CI en verde (test, integration y build × 6). Un PR con revisión
  `code-review-ponytail --post`.
- **Licencias:** el arte nuevo, en `ASSETS_LICENSES.md`.

## Fuera de alcance
- Rediseñar el bosque de bambú.
- Cambiar el `id`, los nombres ES/EN o el paisaje del Pandita (el modo
  rehacer los conserva).
- Rehacer otras mascotas en perfil (gato, pingüino): cada una, su HU.
- Cambiar el formato de lámina, el validador, el motor de la app o la
  skill `crear-mascota` (salvo que el boceto destape algo que la skill no
  cubra; entonces se pregunta).

## Decisiones confirmadas
- Plan nuevo (017), una sola HU y un solo PR; P2, 3 puntos; labels `P2`,
  `sp-3`, `temas`, `animación`, `láminas`, `pandita`; en Jira la Historia
  se enlaza con NOISY-60 («relates to»). — fuente: usuario (2026-12-14,
  «igual que 016»)
- Desde cero: se conservan `id` (`panda`), nombres ES/EN y bosque; colores,
  paseo, gracias y texto del lector se rediseñan en el paso 1 y el boceto
  de `crear-mascota`. — fuente: usuario (2026-12-14)
- Perfil puro, como el Zorrito, el Conejito y el Elefantito. — fuente:
  usuario (2026-12-14)
- «Rodar como una bola» desaparece; ninguna gracia nueva gira. — fuente:
  usuario (2026-12-14)
- 4 gracias, elegidas por el usuario en el paso 1 entre opciones
  propuestas, y él elige la suave. — fuente: usuario (2026-12-14)
- El texto del lector se cambia solo si el boceto lo pide; entonces se
  actualizan `pet.json` y `pandaSemantics` en las dos ARB, lo único de
  `lib/` que se toca. — fuente: usuario (2026-12-14)
- Sin `architect` ni `specs/`: el diseño es el boceto aprobado. — fuente:
  usuario (2026-12-14, «igual que 016»)

## Handoff
Sin `architect` ni `specs/`. Siguiente paso: `crear-mascota` en modo
rehacer con `HU-01-pandita-de-perfil.md`; luego rama y PR con la clave de
la HU y revisión `code-review-ponytail --post`.
