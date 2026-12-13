# Zorrito de perfil — Plan de desarrollo
Jira: Epic [NOISY-68](https://fortizfe.atlassian.net/browse/NOISY-68) en el proyecto `NOISY` (sincronizado el 2026-12-13)

## Objetivo
Rehacer la lámina del Zorrito para que se vea bien de lado, que es como pasa
casi todo el tiempo, y dejar la skill `crear-mascota` preparada para
rediseñar mascotas que ya salen de su lámina cuidando la perspectiva
lateral.

- **Usuarios:** docentes en el aula y el grupo que mira la pantalla.
  — fuente: usuario (planes 001–013)
- **Problema:** «El diseño actual del zorro no me convence. Tiene mala
  perspectiva en las posiciones laterales.» Cara de tres cuartos sobre un
  cuerpo de perfil, cuatro patas en fila, orejas simétricas, cabeza sin
  cuello y giros que aplastan la figura hasta dejarla en una raya.
  — fuente: usuario (2026-12-13) y hoja de contacto de la lámina actual
  (`assets/pets/fox/`, plan 011, HU-03)
- **Éxito:** un Zorrito en perfil coherente en todas las filas, con los
  giros pasando por vistas reales, aprobado por el usuario en su boceto, y
  su lámina válida. — fuente: usuario (2026-12-13)

## Contexto del proyecto
- Formato de lámina: `docs/pet-sheet-v1.md`; validador en
  `lib/domain/pet_sheet/`; exportador en `tool/pet_sheet/`.
- El Zorrito ya sale de su lámina (plan 011, HU-03,
  [NOISY-57](https://fortizfe.atlassian.net/browse/NOISY-57)): dibujo en
  `tool/pets/fox/`, lámina en `assets/pets/fox/`, test en
  `test/tool/pets/fox/`. La app la lee con `PetSheetRepository`
  (`lib/ui/pet/pets.dart`), así que cambiar la lámina no toca `lib/`.
- Skill del proyecto: `.claude/skills/crear-mascota/SKILL.md` (modos
  «mascota nueva» y «sustituir»; este último solo cubre mascotas dibujadas
  en código).

## HUs
| HU | Título | Prioridad | Clientes | Depende de | Jira |
|----|--------|-----------|----------|------------|------|
| [HU-01](HU-01-zorrito-de-perfil.md) | El Zorrito se ve bien de lado | P2 | todos | — | [NOISY-69](https://fortizfe.atlassian.net/browse/NOISY-69) |

«Todos» = web, macOS, Windows, Linux, Android e iOS.

## Orden de ejecución
1. HU-01.

## Buenas prácticas del plan — fuente: usuario (2026-12-13, «todo igual»)
- **Tests:** Test-First con la skill `test-first`: la regla nueva (ningún
  fotograma aplastado) primero y en rojo sobre la lámina actual.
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
  lector de pantalla del Zorrito: se mantienen (decisión del usuario).
- Rediseñar las montañas.
- Rehacer otras mascotas con la nueva perspectiva: cada una, su HU, con el
  modo rehacer.
- Cambiar el formato de lámina, el validador o el motor de la app.

## Decisiones confirmadas
- Plan nuevo, una sola HU y un solo PR que incluye la mejora de la skill.
  — fuente: usuario (2026-12-13)
- P2, 3 puntos; labels `P2`, `sp-3`, `temas`, `animación`, `láminas`,
  `zorrito`. — fuente: usuario (2026-12-13); label `zorrito` como en
  NOISY-57
- Mismas buenas prácticas que los planes anteriores. — fuente: usuario
  (2026-12-13)
- En Jira, la Historia se enlaza con NOISY-57 («relates to»). — fuente:
  usuario (2026-12-13)

## Handoff
Sin `architect` ni `specs/`: la HU no toca `lib/` y su diseño es el boceto
aprobado con `crear-mascota`. El trabajo ya está hecho; sigue el PR con la
clave de la HU y la revisión `code-review-ponytail --post`.
