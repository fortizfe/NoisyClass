# Corrección: la mascota no se pinta al volver a ella — Plan de desarrollo
Jira: Epic [NOISY-66](https://fortizfe.atlassian.net/browse/NOISY-66) en el proyecto `NOISY` (sincronizado el 2026-12-13)

## Objetivo
Arreglar un fallo que afecta a todas las mascotas. Se elige una mascota,
luego otra y después la primera otra vez: la primera ya no se pinta y solo
se ve su paisaje. El docente tiene que poder cambiar de mascota cuantas
veces quiera y verla siempre.

- **Usuarios:** docentes en el aula y el grupo que mira la pantalla.
  — fuente: usuario (planes 001–012)
- **Fallo:** «Cuando selecciono un animal, luego otro y vuelvo a
  seleccionar el primer animal de nuevo, no se pinta. Pasa con todos los
  animales.» — fuente: usuario (2026-12-13)
- **Éxito:** al elegir A → B → A (o cualquier secuencia), A se pinta y
  sigue paseando, con sus gracias, triste y dormida como siempre. La memoria
  de las láminas no cambia: como mucho dos decodificadas a la vez.
  — fuente: usuario (2026-12-13)

## Causa (investigada y reproducida el 2026-12-13)
1. Al salir de pantalla, la mascota libera su lámina
   (`PetSheetRepository.release`, plan 011 HU-04,
   [NOISY-58](https://fortizfe.atlassian.net/browse/NOISY-58)). Su
   `SheetPetViewModel` sigue vivo (`PetModels` lo guarda) con su
   `PetSheetPlayer`.
2. Al volver, `load()` decodifica otra vez la imagen y **vuelve a leer
   `pet.json`** (`_decodeNow`): el manifest y sus `PetSheetRow` son objetos
   nuevos.
3. `SheetPetViewModel._onSheet` no rehace el player (ya existe), así que el
   player sigue con las filas del manifest viejo.
4. `SheetPetViewModel.pose` busca la fila con `manifest.rows.indexOf(row)`.
   `PetSheetRow` no define `==`, así que devuelve −1 y la celda que se
   recorta queda por encima de la lámina: no se pinta nada.

Reproducido con el test `shown again` de
`test/ui/pet/sheet_pet_view_model_test.dart` reforzado: tras volver a cargar,
la celda que se recorta es `Rect.fromLTRB(0, -64, 64, 0)`. El test actual
pasa porque solo comprueba que `pose` no es nulo.

## Contexto del proyecto
- `lib/data/repositories/pet_sheet_repository.dart`: carga, vista previa y
  liberación de cada lámina (plan 011 HU-04).
- `lib/ui/pet/view_models/sheet_pet_view_model.dart`: player, trucos y
  `pose`.
- `lib/ui/pet/pet_models.dart`: un view model por mascota, creado la primera
  vez y conservado.
- `lib/ui/main/widgets/main_screen.dart`: `AnimatedSwitcher` con una vista
  por tema (`ValueKey(theme)`).
- Tests: `test/ui/pet/sheet_pet_view_model_test.dart`,
  `test/data/repositories/pet_sheet_repository_memory_test.dart`, y la
  lámina sintética de `test/helpers/sample_pet_sheet.dart`.

## HUs
| HU | Título | Prioridad | Clientes | Depende de | Jira |
|----|--------|-----------|----------|------------|------|
| [HU-01](HU-01-la-mascota-se-pinta-al-volver.md) | La mascota se vuelve a pintar al elegirla de nuevo | P1 | todos | — | [NOISY-67](https://fortizfe.atlassian.net/browse/NOISY-67) |

«Todos» = web, macOS, Windows, Linux, Android e iOS.

## Orden de ejecución
1. HU-01. Va antes que lo pendiente (P1).

## Buenas prácticas del plan — fuente: usuario (2026-12-13, «todo igual»)
- **Tests:** Test-First / TDD con la skill `test-first`. Primero los tests de
  regresión en rojo (unit y widget), luego el arreglo.
- **Arquitectura:** skill `flutter-architecture` (regla de dependencias, una
  clase por fichero). SOLID, KISS y YAGNI: el arreglo más pequeño que
  corrige la causa.
- **Calidad:** `dart format`, `flutter analyze` sin avisos
  (very_good_analysis), cobertura ≥ 80 % y CI en verde (test, integration y
  build × 6). Un PR con revisión de `reviewer-agent`.
- **Privacidad:** sin red ni disco; las láminas siguen siendo assets.
- **Documentación:** sin cambios en la documentación de usuario; `specs/`
  solo si `architect-agent` lo ve necesario.

## Fuera de alcance
- Cambiar cómo se gestiona la memoria de las láminas: se mantiene como
  está (como mucho dos decodificadas a la vez).
- Dar igualdad por contenido (`==`/`hashCode`) a `PetSheetRow`: descartado
  en favor de conservar el manifest.
- Rehacer el player y los trucos en cada carga: descartado por la misma razón.
- Otros fallos de las mascotas no relacionados: cada uno, su HU.

## Decisiones confirmadas
- Plan nuevo de corrección, separado de los planes 011 y 012. — fuente:
  usuario (2026-12-13)
- Arreglo: `PetSheetRepository` lee `pet.json` una sola vez y conserva el
  manifest durante toda su vida; `release()` libera solo la imagen. —
  fuente: usuario (2026-12-13)
- Tests de regresión unit + widget (sin integration_test nuevo). — fuente:
  usuario (2026-12-13)
- Una sola HU, P1, 1 punto; labels `P1`, `sp-1`, `láminas`, `temas`, `bug`.
  — fuente: usuario (2026-12-13)
- Mismas buenas prácticas que los planes anteriores. — fuente: usuario
  (2026-12-13)
- En Jira, la Historia se enlaza con NOISY-58 («relates to»), donde entró
  el fallo. — fuente: usuario (2026-12-13)

## Handoff
`architect-agent`, con HU-01.
