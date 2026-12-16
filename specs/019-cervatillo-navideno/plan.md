# Plan 019 — Cervatillo navideño: diseño técnico

HUs: [`.hu/019-cervatillo-navideno/`](../../.hu/019-cervatillo-navideno/README.md)
· Epic [NOISY-78](https://fortizfe.atlassian.net/browse/NOISY-78).

## HU-01 — Tema «Cervatillo» desde su lámina ([NOISY-79](https://fortizfe.atlassian.net/browse/NOISY-79))

Rama `hu-019-01-cervatillo-NOISY-79` · PR «feat(pets): the little fawn in a
Santa hat, drawn from its sheet (plan 019 HU-01, NOISY-79)».

### Enfoque
El camino del Pingüinito (plan 010, HU-03) **sin tocar el motor**: el
motor de láminas (`SheetPetViewModel`, `SheetPetView`,
`SheetPetPreviewPainter`, `PetSheetRepository`) ya reproduce cualquier
lámina válida. La HU es una lámina nueva, hecha con la skill
`crear-mascota` (modo mascota nueva), y su registro en la app. Nada de
código de la mascota en `lib/` fuera del registro.

### Ficheros
| Fichero | Cambio |
|---|---|
| `test/tool/pets/fawn/fawn_sheet_test.dart` | nuevo; patrón de `kitten_sheet_test.dart` (forma, válida, determinista, al día, contraste sobre `FoxLandscapeColors`, y recuento de manchas con `test/helpers/sheet_blob_count.dart` si aplica) |
| `tool/pets/fawn/fawn_sheet_colors.dart` | nuevo; `FawnSheetColors` (`outline`, `body`, motas, crema, mejillas, cuernos, gorro, borla, cascabel, acebo y bayas) |
| `tool/pets/fawn/fawn_sheet_art.dart` | nuevo; `FawnSheetArt implements PetSheetArt` |
| `tool/pets/fawn/fawn_sheet_pose.dart` | nuevo si hace falta una clase de postura (como el gato) |
| `assets/pets/fawn/pet.json`, `sheet.png` | lámina validada |
| `lib/domain/models/ball_theme_id.dart` | `fawn(isPet: true)` tras `penguin`; comentario |
| `lib/ui/pet/pets.dart` | `_sheetPet(id: BallThemeId.fawn, …, sheet: _fawnSheet, landscape: MountainScenery.landscape)` tras el pingüino, y su `PetSheetRepository(folder: 'assets/pets/fawn/')` |
| `pubspec.yaml` | `- assets/pets/fawn/` |
| `lib/l10n/app_es.arb`, `app_en.arb` | `themeFawn` y `fawnSemantics` (con `@` descripciones en EN), los textos del manifiesto; regenerar l10n |
| `test/ui/pet/fawn_entry_test.dart` | nuevo; como `penguin_entry_test.dart`: manifiesto válido con `id` `fawn`, ARB = manifiesto ES/EN, tras el pingüino, lámina ≤ 4096 |
| `test/domain/models/app_settings_test.dart`, `test/ui/settings/theme_picker_test.dart`, `test/ui/settings/settings_panel_test.dart` | añadir `fawn` / «Little fawn» a las listas esperadas |
| `ASSETS_LICENSES.md` | entrada «Little fawn art, pet sheet» (plan 019, HU-01) |
| `README.md` | sección «The "Little fawn" theme (plan 019, HU-01)» tras la del pingüino |

### La lámina
- **Boceto aprobado por el usuario el 2026-12-15** (v3:
  [artefacto](https://claude.ai/artifact/JXNwRk1VX9o8qg7WM1wkvg),
  `build/pet_sketches/fawn/`): cara alegre en reposo (orejas tiesas hacia
  atrás, sonrisa ancha, barbilla alzada), ojo sin pestaña, gorro y
  cuernitos grandes; canela claro `#F0B57A` y contorno `#26140A` para el
  contraste en todo el fundido; brinco de 23 px. El dibujo en Dart sigue
  `build/pet_sketches/fawn/rig.js`.
- Celda 312 × 338 y línea de suelo 318 (por defecto, como el gato y el
  pingüino). Los cuernitos y el gorro van dentro de la celda: la cabeza se
  dimensiona para que el brinco y la cabeza alzada de «atrapar un copo» no
  toquen el margen (7 px).
- **Perfil puro** mirando a la derecha (sección «Perspectiva lateral» de la
  skill): un ojo, hocico en el contorno de la cabeza, oreja y cuernito
  lejanos detrás, patas por pares (lejanas pegadas a las cercanas, un tono
  más oscuras). Dibujo con el muñeco de `tool/pet_sheet/rig/`.
- Gorro rojo con borla blanca y un cascabelito dorado en la punta; se
  apoya entre los cuernitos y cae hacia atrás. Acebo (dos hojas y tres
  bayas) en el cuernito cercano. En todas las filas.
- Filas previstas (borrador; las fija el boceto aprobado):

| Fila | Modo | Fotogramas | Notas |
|---|---|---|---|
| `walk` | loop | 8 × 120 ms | trote: diagonales a la vez (delantera cercana + trasera lejana), rodilla doblada en el aire ≥ 2 fotogramas, la borla se mece |
| `idle` | loop | 3850 + 150 ms | de pie; parpadeo |
| `sad-enter` | once | 4 × 120 ms | baja la cabeza y se encoge |
| `sad` | loop | 8 | sentado, orejas caídas, llora (la lágrima va en la lámina, como el gato) |
| `sleep-enter` | once | 6 | se tumba, patas recogidas |
| `sleep` | loop | 8 | respira, ojos cerrados |
| `trick-catch-snowflake` | once, **gentle** | 12 × 167 ms | alza la cabeza, saca la lengua y atrapa un copo que baja; sin saltos ni giros |
| `trick-pronk` | once | 12 | brinco con las cuatro patas a la vez, en su sitio |
| `trick-shake-snow` | once | 12 | se sacude de la cabeza a la cola |
| `trick-jingle` | once | 12 | cabecea arriba y abajo; la borla y el cascabelito se balancean |

- Sin `sad-exit`: el motor reproduce `sad-enter` al revés, como el gato.
- **Objetos y efectos** (especificación, sección 4): el copo que atrapa
  es un objeto de la gracia (como el ovillo del gato): dentro de la celda,
  con el mismo trazo. En «sacudirse la nieve» no puede haber copos sueltos
  (son efectos): la nieve es una capa sobre el lomo y la cabeza que forma
  parte de la figura y desaparece al sacudirse. El boceto lo muestra así.
- Colores en `tool/pets/fawn/` (la regla de tokens es del código de la
  app). Contraste de silueta ≥ 3:1 con `max(contrast(outline, c),
  contrast(body, c))` sobre cada color de `FoxLandscapeColors` en
  `t ∈ {0, sleepNight, 1}` (HU-02 lo pasará al bosque nevado).

### Registro
- `BallThemeId.fawn` tras `penguin` (se guarda por nombre, nunca se
  renombra). `Pets.all`: tras el pingüino, con `MountainScenery.landscape`
  hasta HU-02.
- Textos (decididos por el usuario, 2026-12-15): `themeFawn` «Cervatillo» /
  «Little fawn»; `fawnSemantics` «Un cervatillo con gorro de Papá Noel
  pasea por el bosque nevado. El nivel de ruido se lee en el medidor.» /
  «A little fawn in a Santa hat walks through the snowy forest. The noise
  level is shown on the meter.» El mismo texto en `pet.json` (lo comprueba
  `fawn_entry_test.dart`). Hasta HU-02 dice «bosque nevado» aunque ande por
  las montañas: es el texto aprobado y evita cambiarlo dos veces.

### Tests (test-first)
1. `fawn_sheet_test.dart` en rojo (no existe `FawnSheetArt`), luego verde
   con el dibujo.
2. `fawn_entry_test.dart` y las listas de `app_settings_test`,
   `theme_picker_test` y `settings_panel_test` en rojo; verde con el
   registro.
3. Los tests comunes (`test/ui/pet/pets_test.dart`) recorren `Pets.all` y
   cubren vista, selector, ajustes, movimiento reducido y Semantics del
   cervatillo sin escribirlos de nuevo.
4. Capturas con `integration_test/pet_screenshots_test.dart` y
   `NOISYCLASS_PET=fawn` para el PR.

### Ponytail
- Sin `integration_test/fawn_theme_test.dart`: el flujo aviso → triste →
  feliz de una mascota de lámina ya lo prueba `penguin_theme_test.dart` con
  el mismo motor. `ponytail:` techo: si el motor cambia de forma específica
  por mascota; entonces, uno por mascota.
- Sin medida de fps propia: la lámina tiene el mismo tamaño de celda y
  filas que el gato, que ya se midió; se mide si la lámina crece.
- Sin colores de la mascota en `lib/ui/core/theme/`: la app solo lee la
  lámina.

### Alternativas descartadas
- Dibujar el cervatillo en código en `lib/` (como antes del plan 010): el
  motor de láminas existe para no hacerlo.
- Celda más alta por los cuernos y el gorro: la celda por defecto basta y
  mantiene la escala de las otras mascotas.
- Cuatro HUs de gracias o variantes sin gorro: fuera de alcance.
