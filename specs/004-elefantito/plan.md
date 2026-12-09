# Plan 004 — Elefantito kawaii y N mascotas: diseño técnico

HUs: `.hu/004-elefantito/` · Jira: épica NOISY-24.

## HU-01 — Selector de temas en dos grupos (NOISY-25)

- `ThemePicker` (`lib/ui/settings/widgets/theme_picker.dart`) sigue con el
  título «Tema» y ahora pinta dos `ThemeGroup`: primero «Mascotas»
  (`settingsThemePets`) y después «Bolas» (`settingsThemeBalls`).
- `ThemeGroup` (`lib/ui/settings/widgets/theme_group.dart`, nuevo): el título
  en `titleSmall`, con `Semantics(header: true)` y sin foco, y debajo sus
  tarjetas, dos por fila. El `Wrap` con `LayoutBuilder` pasa del selector al
  grupo, sin cambios.
- Las tarjetas de mascota siguen escritas a mano en el selector (zorro y
  conejo). La HU-02 las sacará del registro de mascotas, de modo que el
  selector no se toque con cada mascota nueva.
- Sin cambios de datos ni de ajustes guardados.

Tests: `theme_picker_test.dart` (grupos, encabezados, orden ES/EN, Tab de la
última mascota a la primera bola, 200 % en compacto y expandido, guías de
accesibilidad en claro y oscuro) y `settings_panel_test.dart` (orden de Tab
completo).

## HU-02 — Tema Elefantito y registro de mascotas (NOISY-26)

### Registro de mascotas (primer paso, sin cambiar el comportamiento)
- `BallThemeId` (dominio) marca cada mascota con `isPet: true` en su valor;
  los valores se guardan por nombre y no cambian.
- `PetEntry<V extends PetViewModel<Object>>` (`lib/ui/pet/pet_entry.dart`):
  id, nombre (`AppLocalizations`), factoría del view model (el constructor
  de la mascota encaja), vista y miniatura (también por tear-off). La única
  conversión de tipo está dentro de `PetEntry.view`.
- `Pets` (`lib/ui/pet/pets.dart`): la lista ordenada; vive en `ui/` porque
  junta vistas y view models. Un test comprueba que sigue el orden de las
  mascotas de `BallThemeId`.
- `PetModels` (`lib/ui/pet/pet_models.dart`, junto al registro): crea el view
  model de cada mascota la primera vez que se muestra y los libera todos;
  sustituye a un `Provider` por mascota en `dependencies.dart`.
- La pantalla principal muestra `Pets.of(tema).view(...)`; el grupo
  «Mascotas» del selector recorre `Pets.all`; `pumpApp` admite `pets:` (y
  conserva `fox:`/`bunny:` como atajos); los tests de integración leen
  `PetModels`.
- `test/ui/pet/pets_test.dart`: los tests comunes (nombre ES/EN, miniatura,
  toque → gracia, triste, dormido, dentro del área, movimiento reducido,
  vista propia en la pantalla) se repiten para cada entrada del registro.

### El elefantito
- Dominio: `ElephantTrick` (`spray`, `earFlap`, `rearUp`, `trunkWave`; la
  suave es `trunkWave`).
- `ElephantViewModel`: paso constante (`gait` = 1, igual de rápido que el
  zorro), con su propio reloj de pasos (`elephantStride`) y un peso que se
  funde al parar o seguir, como el conejo: balanceo, trompa, subida del
  cuerpo y pies que se levantan, sin despegarse del suelo. Postura fundida
  con `petPoseBlend`: sentado y trompa colgando (triste), tumbado y trompa
  enroscada (dormido), trompa arriba (rociar, a dos patas, saludo); las
  orejas y el ponerse a dos patas siguen a su gracia fundidos, de modo que
  un aviso que la corta no da saltos. `maxLift` = `elephantRearRise`.
- `ElephantDrawing`: el boceto en sus unidades (200 × 170, del mechón al
  suelo). La trompa interpola cuatro formas del boceto (abajo, arriba,
  colgando, enroscada). Las «z» nunca se reflejan.
- Colores en `ElephantArtColors`. El contorno es #2F3A52, más oscuro que
  el #5B6A84 del boceto, para que la silueta llegue a 3:1 sobre las nubes
  de la noche al dormir en modo claro (test de contraste).
- `ElephantView.landscape`: las montañas del zorro en la HU-02 (su sabana
  llega en la HU-03); la
  miniatura lo usa también.
- Textos `themeElephant` y `elephantSemantics` (ES/EN).


## HU-03 — Sabana con charca (NOISY-27)
- Boceto aprobado por el usuario (2026-12-09), tablero «Plan 004 HU-03:
  sabana con charca» del lienzo de bocetos.
- `LandscapeDetails` (`lib/ui/core/theme/`): los colores que solo tiene un
  paisaje, con `lerpTo`. `LandscapePalette.details` pasa a ser de este tipo
  (antes `MeadowPalette`), para N paisajes: `MeadowPalette` y
  `SavannaPalette` lo extienden. Solo se funden el día y la noche de un
  mismo paisaje, así que `lerpTo` convierte el otro a su propia clase (si
  algún día se mezclaran dos paisajes, fallaría a la vista). Cada escena lee
  los suyos.
- `SavannaPalette`: tronco, copa y su sombra, matorral y su sombra, matas
  secas, orilla, agua y ondas.
- `ElephantLandscapeColors.day/night`: los del boceto, con el cielo del
  zorro; sin nieve ni flores (sus campos llevan el color de la colina y del
  suelo).
- `SavannaScenery` (`lib/ui/elephant/widgets/`): colinas lejanas con
  acacias, colinas doradas con matorrales, suelo con la charca y matas, en
  sus escenas ancha (800 × 450) y alta (360 × 640), repetidas sin costuras
  como las demás. El agua está quieta: no hay animación nueva.
- `ElephantView.landscape = SavannaScenery.landscape` (la miniatura
  también).
- Sin cambios en el cielo, las capas ni el pintor común.

