# Elefantito de perfil — Plan de desarrollo
Jira: Epic [NOISY-72](https://fortizfe.atlassian.net/browse/NOISY-72) en el proyecto `NOISY` (sincronizado el 2026-12-13)

## Objetivo
Rehacer la lámina del Elefantito para que se vea bien de lado, como se hizo
con el Zorrito (plan 014) y el Conejito (plan 015), usando la skill
`crear-mascota` en modo rehacer y su sección «Perspectiva lateral».

- **Usuarios:** docentes en el aula y el grupo que mira la pantalla.
  — fuente: usuario (planes 001–015)
- **Problema:** «rehacer el elefante mejorando la perspectiva». La lámina
  actual (plan 011, HU-05) tiene los fallos que tenían el zorro y el
  conejo: cara de tres cuartos con dos ojos sobre un cuerpo de perfil, una
  oreja que es un óvalo plano visto de frente y tapa media cabeza, cuatro
  patas iguales en fila y la cabeza apoyada en el cuerpo sin cuello.
  — fuente: usuario (2026-12-13) y hoja de contacto de
  `assets/pets/elephant/` (exportada el 2026-12-13)
- **Éxito:** un Elefantito en perfil puro y coherente en todas las filas,
  aprobado por el usuario en su boceto, y su lámina válida. — fuente:
  usuario (2026-12-13)

## Contexto del proyecto
- Formato de lámina: `docs/pet-sheet-v1.md`; validador en
  `lib/domain/pet_sheet/`; exportador en `tool/pet_sheet/`.
- Muñeco 3D compartido (plan 015): `tool/pet_sheet/rig/` (`RigPoint`,
  `RigHead`, `RigView`, `RigPainter`), con el que se dibujan el Zorrito y
  el Conejito.
- El Elefantito ya sale de su lámina (plan 011, HU-05,
  [NOISY-59](https://fortizfe.atlassian.net/browse/NOISY-59)): dibujo en
  `tool/pets/elephant/`, lámina en `assets/pets/elephant/`, test en
  `test/tool/pets/elephant/`. Pasea por la sabana
  (`lib/ui/elephant/widgets/savanna_scenery.dart`). La app lee la lámina
  (`lib/ui/pet/pets.dart`), así que cambiarla no toca `lib/`.
- Filas actuales (`assets/pets/elephant/pet.json`): `walk`, `idle`,
  `sad-enter`, `sad`, `sleep-enter`, `sleep`, `trick-trunk-wave` (la
  suave), `trick-ear-flap`, `trick-rear-up` y `trick-trumpet`. Ninguna
  gira.

## HUs
| HU | Título | Prioridad | Clientes | Depende de | Jira |
|----|--------|-----------|----------|------------|------|
| [HU-01](HU-01-elefantito-de-perfil.md) | El Elefantito se ve bien de lado | P2 | todos | — | [NOISY-73](https://fortizfe.atlassian.net/browse/NOISY-73) |

«Todos» = web, macOS, Windows, Linux, Android e iOS.

## Orden de ejecución
1. HU-01.

## Buenas prácticas del plan — fuente: usuario (2026-12-13, «todo igual»)
- **Tests:** Test-First con la skill `test-first`: «de perfil, un solo
  ojo» primero y en rojo sobre la lámina actual (que muestra dos).
- **Arquitectura:** `flutter-architecture` (una clase por fichero),
  reutilizando el muñeco 3D de `tool/pet_sheet/rig/`. SOLID, KISS y YAGNI.
  Nada nuevo en `lib/`.
- **Accesibilidad:** silueta ≥ 3:1 sobre su paisaje (día, noche al dormir y
  noche) y ≤ 3 destellos por segundo.
- **Privacidad:** sin red ni disco; la lámina sigue siendo un asset.
- **Calidad:** `dart format`, `flutter analyze` sin avisos, cobertura
  ≥ 80 % y CI en verde (test, integration y build × 6). Un PR con revisión
  `code-review-ponytail --post`.
- **Licencias:** el arte nuevo, en `ASSETS_LICENSES.md`.

## Fuera de alcance
- Cambiar los colores, el paseo, las gracias, los nombres o el texto del
  lector de pantalla del Elefantito: se mantienen (decisión del usuario).
- Rediseñar la sabana.
- Rehacer otras mascotas en perfil (panda, gato, pingüino): cada una, su
  HU.
- Cambiar el formato de lámina, el validador, el motor de la app o la
  skill `crear-mascota` (salvo que el boceto destape algo que la skill no
  cubra; entonces se pregunta).

## Decisiones confirmadas
- Plan nuevo (016), una sola HU y un solo PR; P2, 3 puntos; labels `P2`,
  `sp-3`, `temas`, `animación`, `láminas`, `elefantito`. — fuente: usuario
  (2026-12-13); label `elefantito` como en NOISY-59
- Perfil puro, como el Zorrito y el Conejito. — fuente: usuario
  (2026-12-13)
- Se mantienen colores, paseo, las cuatro gracias y el texto del lector;
  solo cambia el dibujo. — fuente: usuario (2026-12-13)
- Test en rojo primero: «de perfil, un solo ojo»; los de ancho mínimo y
  tono lejano, en verde desde el principio porque ninguna gracia gira.
  — fuente: usuario (2026-12-13, aprobó el desglose)
- Mismas buenas prácticas que el plan 015, sin `architect` ni `specs/`
  porque no toca `lib/`. — fuente: usuario (2026-12-13)
- En Jira, la Historia se enlaza con NOISY-59 («relates to»). — fuente:
  usuario (2026-12-13)

## Handoff
Sin `architect` ni `specs/`: la HU no toca `lib/` y su diseño será el
boceto que apruebe el usuario con `crear-mascota` (modo rehacer). Siguiente
paso: `crear-mascota` con `HU-01-elefantito-de-perfil.md`; luego rama y PR
con la clave de la HU y revisión `code-review-ponytail --post`.
