# Pingüinito de perfil — Plan de desarrollo
Jira: Epic [NOISY-83](https://fortizfe.atlassian.net/browse/NOISY-83) en el proyecto `NOISY` (sincronizado el 2026-12-16)

## Objetivo
Rehacer desde cero al Pingüinito en perfil puro, como se hizo con el Zorrito
(plan 014), el Conejito (plan 015), el Elefantito (plan 016), el Pandita
(plan 017) y el Gatito (plan 018), usando la skill `crear-mascota` en modo
rehacer y su sección «Perspectiva lateral».

- **Usuarios:** docentes en el aula y el grupo que mira la pantalla.
  — fuente: usuario (planes 001–018)
- **Problema:** «reconstruye el animal pingüinito desde cero con la skill y
  la perspectiva lateral». Su lámina actual (plan 010, HU-03) es anterior a
  la sección «Perspectiva lateral» y al muñeco 3D de `tool/pet_sheet/rig/`,
  y su gracia `trick-hop-spin` gira el cuerpo, algo que la skill ya no
  admite. — fuente: usuario (2026-12-16), `assets/pets/penguin/pet.json`,
  `ASSETS_LICENSES.md` («hops with a turn»)
- **Éxito:** un Pingüinito nuevo, en perfil puro y coherente en todas las
  filas, aprobado por el usuario en su boceto, y su lámina válida.
  — fuente: usuario (2026-12-16)

## Contexto del proyecto
- Formato de lámina: `docs/pet-sheet-v1.md`; validador en
  `lib/domain/pet_sheet/`; exportador en `tool/pet_sheet/`.
- Muñeco 3D compartido: `tool/pet_sheet/rig/` (`RigPoint`, `RigHead`,
  `RigView`, `RigPainter`, `RigCurve`, `RigLeg`), con el que se dibujan las
  demás mascotas.
- El Pingüinito sale de su lámina desde el plan 010, HU-03
  ([NOISY-52](https://fortizfe.atlassian.net/browse/NOISY-52)): dibujo en
  `tool/pets/penguin/`, lámina en `assets/pets/penguin/`, test en
  `test/tool/pets/penguin/`. Pasea por la banquisa polar
  (`lib/ui/penguin/widgets/ice_floe_scenery.dart`). La app lee la lámina
  (`lib/ui/pet/pets.dart`), salvo el texto del lector, que sale de
  `penguinSemantics` en `lib/l10n/app_{es,en}.arb`.
- Filas actuales: `walk`, `idle`, `sad-enter`, `sad`, `sleep-enter`,
  `sleep`, `trick-belly-slide`, `trick-flap`, `trick-wave` (la suave) y
  `trick-hop-spin` (gira).

## HUs
| HU | Título | Prioridad | Clientes | Depende de | Jira |
|----|--------|-----------|----------|------------|------|
| [HU-01](HU-01-pinguinito-de-perfil.md) | El Pingüinito, rehecho desde cero de perfil | P2 | todos | — | [NOISY-84](https://fortizfe.atlassian.net/browse/NOISY-84) |

«Todos» = web, macOS, Windows, Linux, Android e iOS.

## Orden de ejecución
1. HU-01.

## Buenas prácticas del plan — fuente: usuario (2026-12-16, «igual que 018»)
- **Tests:** Test-First con la skill `test-first`: «de perfil, un solo
  ojo» y la forma nueva (gracias y suave elegidas) primero y en rojo sobre
  la lámina actual; ancho mínimo y tono lejano.
- **Arquitectura:** `flutter-architecture` (una clase por fichero),
  reutilizando el muñeco 3D de `tool/pet_sheet/rig/`. SOLID, KISS y YAGNI.
  Nada en `lib/`.
- **Accesibilidad:** silueta ≥ 3:1 sobre su paisaje (día, noche al dormir y
  noche), ≤ 3 destellos por segundo y movimiento reducido con la gracia
  suave.
- **Privacidad:** sin red ni disco; la lámina sigue siendo un asset.
- **Calidad:** `dart format`, `flutter analyze` sin avisos, cobertura
  ≥ 80 % y CI en verde. Un PR con revisión `code-review-ponytail --post`.
- **Licencias:** el arte nuevo, en `ASSETS_LICENSES.md`.

## Fuera de alcance
- Rediseñar la banquisa polar.
- Cambiar el `id`, los nombres ES/EN o el paisaje del Pingüinito (el modo
  rehacer los conserva).
- Cambiar el texto del lector de pantalla (y por tanto las ARB).
- Rehacer otras mascotas.
- Cambiar el formato de lámina, el validador, el motor de la app o la
  skill `crear-mascota` (salvo que el boceto destape algo que la skill no
  cubra; entonces se pregunta).

## Decisiones confirmadas
- Plan nuevo (021), una sola HU y un solo PR; P2, 3 puntos; labels `P2`,
  `sp-3`, `temas`, `animación`, `láminas`, `pingüino`; en Jira la Historia
  se enlaza con NOISY-52 («relates to»). — fuente: usuario (2026-12-16)
- Desde cero: se conservan `id` (`penguin`), nombres ES/EN y banquisa.
  — fuente: usuario (2026-12-16) y skill `crear-mascota` (modo rehacer)
- Colores: los de ahora (`PenguinSheetColors`: lomo pizarra muy claro
  `#BCCBE6`, contorno azul noche `#1E2640`, panza blanca, pico y patas
  naranjas, mejillas rosas). — fuente: usuario (2026-12-16)
- Perfil puro. — fuente: usuario (2026-12-16, «perspectiva lateral»;
  aprobó el plan)
- Paseo: anadeando, pasitos cortos, el cuerpo se balancea y las aletas se
  abren un poco a cada paso. — fuente: usuario (2026-12-16)
- 4 gracias, en este orden: `trick-wave` (saludar con la aleta, la
  suave), `trick-belly-slide` (tobogán de panza, sin girar),
  `trick-flap` (aletear con un saltito) y `trick-fish` (saca un pececito,
  lo lanza y se lo traga; el pez es parte de la figura).
  `trick-hop-spin` desaparece; ninguna gracia gira. — fuente: usuario
  (2026-12-16)
- El texto del lector no cambia: `pet.json` conserva sus `semantics` y
  `penguinSemantics` de las ARB no se toca. — fuente: usuario (2026-12-16)
- Sin `architect` ni `specs/`: el diseño es el boceto aprobado. — fuente:
  usuario (2026-12-16, «igual que 018»)

## Handoff
Sin `architect` ni `specs/`. Siguiente paso: `crear-mascota` en modo
rehacer con `HU-01-pinguinito-de-perfil.md`; luego rama y PR con la clave
de la HU y revisión `code-review-ponytail --post`.
