# Plan 011 — Mascotas en lámina para todas: diseño técnico

HUs: `.hu/011-mascotas-en-lamina-para-todas/` · Jira: épica NOISY-54.

## HU-01 — Flujo de Jira automático (NOISY-55)

### Resumen
- Las reglas se definen una vez, en la sección *Jira workflow* de la skill
  global `user-story` (`~/.claude/skills/user-story/SKILL.md`): una tabla
  paso → quién → estado de la Historia y del Epic, la acción *Close HU* y
  cómo se mueve una tarjeta (estado de destino por `to.name`, nunca
  retroceder, sin bucles de reintento, avisar y seguir).
- Se activa solo con un bloque `Jira workflow` en el `Project profile` del
  proyecto. En NoisyClass: los cuatro estados, quién mueve a cada uno, y las
  convenciones de rama (`hu-<plan>-<hu>-<slug>-NOISY-NN`) y de título del PR
  (`… (plan NNN HU-NN, NOISY-NN)`).
- Quién aplica cada paso:
  - `plan-hu`, `user-story` y `product-owner-agent`: al sincronizar, las
    tarjetas quedan en el primer estado. La regla «nunca transiciones» cede
    solo ante el `Jira workflow`.
  - `architect-agent` (precarga `user-story`): al empezar una HU, lanza
    *Close HU* sobre las HUs anteriores del plan y pasa la suya (y el Epic) a
    «En curso».
  - Quien abre el PR: hoy es la sesión principal (no hay agente que abra PRs).
    Lo sabe por el `CLAUDE.md` del proyecto, que siempre está en contexto.
  - `reviewer-agent` (precarga `user-story`): si la Historia sigue «En
    curso», la pasa a «En revisión». Es su único cambio fuera de la review.
- *Close HU* busca el PR por la rama, no por texto: `gh pr list --state
  all --json number,state,headRefName` filtrado a las ramas que acaban en
  `-NOISY-NN`. Con `--search NOISY-56` salía el #32 de NOISY-36, porque
  GitHub separa la clave en palabras (review del #42). Solo cuenta un único
  PR `MERGED`; si no hay ninguno, hay varios o no está fusionado, no se mueve
  nada.

### Ficheros
| Fichero | Cambio |
|---|---|
| `~/.claude/skills/user-story/SKILL.md` | sección *Jira workflow*; descripción con «cierra la HU» |
| `~/.claude/skills/plan-hu/SKILL.md` | paso 5 (primer estado; excepción del perfil) y handoff |
| `~/.claude/agents/product-owner-agent.md` | excepción del perfil |
| `~/.claude/agents/architect-agent.md` | sección *Jira workflow*; precarga `user-story` |
| `~/.claude/agents/reviewer-agent.md` | paso a «En revisión»; precarga `user-story` |
| `CLAUDE.md` (repo) | `Jira` y `Jira workflow` en el `Project profile` |

Los ficheros de `~/.claude/` no están versionados ni van en el PR. Su diff
completo va en la descripción del PR para revisarlo, y la copia anterior queda
en `~/.claude/backup-pre-jira-workflow-2026-12-12/`.

### Descartado
- GitHub Action al fusionar: pide un secreto de Jira en el repo y el usuario
  lo descartó.
- Una skill nueva `jira-workflow`: otra skill más que cargar, cuando
  `user-story` ya es la dueña del sync con Jira.
- Mover tarjetas desde los implementadores (`flutter-agent`, …): no abren PRs.

### Pruebas
Las skills no tienen tests automáticos. La prueba de punta a punta es la propia
NOISY-55: Por hacer → En curso (al empezar) → En revisión (al abrir el PR) →
Listo (*Close HU* tras el merge), visible en su historial de Jira. Los
proyectos sin `Jira workflow` no cambian: todas las reglas nuevas empiezan
con esa condición.

## HU-03 a HU-07 — Cada mascota, desde su lámina (NOISY-57 a NOISY-61)

### Resumen
- Cada mascota se rehace con `crear-mascota` en modo sustituir (HU-02): un
  boceto aprobado por el usuario y, a partir de él, su dibujo en
  `tool/pets/<id>/` (`<Id>SheetArt`, su pose, sus colores, ojos y boca), su
  lámina en `assets/pets/<id>/` y su test en `test/tool/pets/<id>/`.
- En la app, su entrada de `lib/ui/pet/pets.dart` pasa a `_sheetPet(...)`
  (`SheetPetViewModel`, `SheetPetView`, `SheetPetPreviewPainter`) con un
  `PetSheetRepository` estático y su mismo paisaje. Se conservan el
  `BallThemeId`, los nombres y el lugar en «Mascotas». Se borran su vista,
  ViewModel, pose, painters, dibujo, gracias, colores y motion tokens de
  `lib/`, con sus tests.
- La lámina versionada se compara por píxeles (`test/helpers/sheet_drift.dart`)
  y no byte a byte, porque el suavizado de bordes cambia entre macOS y Linux
  (CI del #44).
- `test/ui/pet/<id>_entry_test.dart` comprueba que los textos de la app
  (`theme<Id>`, `<id>Semantics`) son los del manifiesto, el orden de la
  mascota y que su lámina carga dentro de 4096 px.

### Memoria de las láminas (HU-04)
Una lámina de 3744 × 3380 ocupa 48 MiB decodificada.
- `PetSheetRepository.load()` guarda la lámina entera solo mientras la
  mascota está en pantalla. `PetViewModel.onShown`/`onHidden` llaman a
  `load`/`release` cuando se monta su primera vista o se va la última. Si se
  libera mientras carga, solo se marca para tirarla al llegar, y si se pide
  otra vez antes, se reaprovecha la decodificación en curso.
- `loadPreview()` guarda solo la primera celda de `idle` para el selector
  (0,4 MiB). Se recorta de la lámina si ya está cargada; si no, se decodifica
  la lámina entera en una cola estática, de una en una, y se libera antes de
  dar paso a la siguiente.
- Máximo: dos láminas a la vez, la de la mascota en pantalla y la que se
  recorta. `liveSheets`/`mostLiveSheets` lo cuentan, y
  `integration_test/pet_sheet_memory_test.dart` lo comprueba (CI de Linux
  del #45: la cola daba paso al decodificar, no al liberar).

### Pruebas
Por mascota: su test de lámina (forma, validador, determinismo, lámina al día
y contraste ≥ 3:1 sobre su paisaje), su `entry_test`, su test de
integración (`integration_test/<id>_theme_test.dart`), capturas y medida de
rendimiento en perfil. El contraste de la silueta solo lo comprueba el test
de la lámina (review del #46).
