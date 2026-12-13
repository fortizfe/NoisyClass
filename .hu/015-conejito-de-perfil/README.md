# Conejito de perfil — Plan de desarrollo
Jira: Epic [NOISY-70](https://fortizfe.atlassian.net/browse/NOISY-70) en el proyecto `NOISY` (sincronizado el 2026-12-13)

## Objetivo
Rehacer la lámina del Conejito para que se vea bien de lado, como se hizo
con el Zorrito en el plan 014, usando la skill `crear-mascota` en modo
rehacer y su sección «Perspectiva lateral».

- **Usuarios:** docentes en el aula y el grupo que mira la pantalla.
  — fuente: usuario (planes 001–014)
- **Problema:** «rehacer el conejito mejorando la perspectiva». La lámina
  actual (plan 011, HU-04) tiene los mismos fallos que tenía el zorro: cara
  de tres cuartos con dos ojos sobre un cuerpo de perfil, orejas simétricas
  como de frente, una cabeza redonda apoyada en el cuerpo sin cuello, y un
  *binky* que se aplasta en una raya al girar (fotogramas 3 y 6).
  — fuente: usuario (2026-12-13) y hoja de contacto de
  `assets/pets/bunny/` (exportada el 2026-12-13)
- **Éxito:** un Conejito en perfil puro y coherente en todas las filas, con
  el *binky* girando por vistas reales, aprobado por el usuario en su
  boceto, y su lámina válida. — fuente: usuario (2026-12-13)

## Contexto del proyecto
- Formato de lámina: `docs/pet-sheet-v1.md`; validador en
  `lib/domain/pet_sheet/`; exportador en `tool/pet_sheet/`.
- El Conejito ya sale de su lámina (plan 011, HU-04,
  [NOISY-58](https://fortizfe.atlassian.net/browse/NOISY-58)): dibujo en
  `tool/pets/bunny/`, lámina en `assets/pets/bunny/`, test en
  `test/tool/pets/bunny/`. Pasea por el prado
  (`lib/ui/bunny/widgets/meadow_scenery.dart`). La app lee la lámina
  (`lib/ui/pet/pets.dart`), así que cambiarla no toca `lib/`.
- Filas actuales (`assets/pets/bunny/pet.json`): `walk` (a saltitos),
  `idle`, `sad-enter`, `sad`, `sleep-enter`, `sleep`, `trick-wave` (la
  suave), `trick-binky`, `trick-face-wash` y `trick-ears-nose`.
- Referencia: el Zorrito del plan 014
  (`tool/pets/fox/`, [NOISY-69](https://fortizfe.atlassian.net/browse/NOISY-69)),
  el primero rehecho en perfil puro.

## HUs
| HU | Título | Prioridad | Clientes | Depende de | Jira |
|----|--------|-----------|----------|------------|------|
| [HU-01](HU-01-conejito-de-perfil.md) | El Conejito se ve bien de lado | P2 | todos | — | [NOISY-71](https://fortizfe.atlassian.net/browse/NOISY-71) |

«Todos» = web, macOS, Windows, Linux, Android e iOS.

## Orden de ejecución
1. HU-01.

## Buenas prácticas del plan — fuente: usuario (2026-12-13, «todo igual»)
- **Tests:** Test-First con la skill `test-first`: las reglas nuevas
  (ningún fotograma aplastado; las partes lejanas siempre del lado que no
  da al espectador) primero y en rojo sobre la lámina actual.
- **Arquitectura:** `flutter-architecture` (una clase por fichero). SOLID,
  KISS y YAGNI. Nada nuevo en `lib/`.
- **Accesibilidad:** silueta ≥ 3:1 sobre su paisaje (día, noche al dormir y
  noche) y ≤ 3 destellos por segundo.
- **Privacidad:** sin red ni disco; la lámina sigue siendo un asset.
- **Calidad:** `dart format`, `flutter analyze` sin avisos, cobertura
  ≥ 80 % y CI en verde (test, integration y build × 6). Un PR con revisión
  `code-review-ponytail --post`.
- **Licencias:** el arte nuevo, en `ASSETS_LICENSES.md`.

## Fuera de alcance
- Cambiar los colores, el paseo, las gracias, los nombres o el texto del
  lector de pantalla del Conejito: se mantienen (decisión del usuario).
- Rediseñar el prado.
- Rehacer otras mascotas en perfil (elefante, panda, gato, pingüino): cada
  una, su HU.
- Cambiar el formato de lámina, el validador, el motor de la app o la
  skill `crear-mascota` (salvo que el boceto destape algo que la skill no
  cubra; entonces se pregunta).

## Decisiones confirmadas
- Plan nuevo (015), una sola HU y un solo PR; P2, 3 puntos; labels `P2`,
  `sp-3`, `temas`, `animación`, `láminas`, `conejito`. — fuente: usuario
  (2026-12-13); label `conejito` como en NOISY-58
- Perfil puro, como el Zorrito. — fuente: usuario (2026-12-13)
- Se mantienen colores, paseo, las cuatro gracias y el texto del lector;
  solo cambia el dibujo. — fuente: usuario (2026-12-13)
- Mismas buenas prácticas que el plan 014, sin `architect` ni `specs/`
  porque no toca `lib/`. — fuente: usuario (2026-12-13)
- En Jira, la Historia se enlaza con NOISY-58 («relates to»). — fuente:
  usuario (2026-12-13)

## Handoff
Sin `architect` ni `specs/`: la HU no toca `lib/` y su diseño será el
boceto que apruebe el usuario con `crear-mascota` (modo rehacer). Siguiente
paso: `crear-mascota` con `HU-01-conejito-de-perfil.md`; luego rama y PR
con la clave de la HU y revisión `code-review-ponytail --post`.
