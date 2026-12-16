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

---

## HU-02 — Bosque nevado navideño (NOISY-80)

**Boceto aprobado por el usuario el 2026-12-16**, con las tres propuestas
(copos redondos, halo quieto de noche en luces, estrella y ventana,
chimenea nevada sin humo): https://claude.ai/artifact/MVvv3a2LafrnZaDdBVgLWF
(`build/landscape_sketches/snowy_forest/`, dibujo en `scene.js`). Ajustes
del boceto sobre los números de abajo: `woodDark` de noche `#4A3850` (con
`#3A2A3E` el texto secundario del cristal se quedaba en 4,46:1 en la noche
al dormir); copos de radio 7–11; halos de radio 1,5 × la luz y 0,72 × el
ancho de la ventana, `#FFD680` al 35 %. Las coordenadas definitivas de la
escena y de los copos son las de `scene.js`.

### Resumen
- Una `LandscapeScenery` más, como la banquisa del pingüino (plan 010,
  HU-04): `SnowyForestScenery` con su paleta `FawnLandscapeColors` y sus
  detalles `SnowyForestPalette extends LandscapeDetails`. El cielo común
  (sol y luna con cara, nubes, estrellas, noche al dormir con el tope
  `FoxLandscapeColors.sleepNight`, fundido, cielo quieto sin animación) lo
  da el pintor común sin cambios.
- **Lo nuevo es la nieve que cae**, y es lo único que toca la maquinaria
  común. Va en **una capa propia** (`LandscapeLayer.snow`, entre `hills` y
  `orb`) que solo existe en los paisajes que nievan:
  - `PetSky` (dominio, Dart puro) gana `snowShift`: la parte (0–1) de una
    caída, que avanza a `snowRate` caídas por segundo **solo si está
    animado**, como `cloudShift`. Sin «Fondo animado» o con movimiento
    reducido no se mueve: los copos se quedan quietos.
  - `PetLandscape` gana un campo opcional `snowfall` (`Snowfall?`, `null`
    en las otras seis mascotas).
  - `Snowfall` (`lib/ui/pet/widgets/snowfall.dart`, común: cualquier
    paisaje podría nevar) pinta los copos a partir de `snowShift`, en las
    coordenadas del área (como las nubes: nunca se cortan, tamaño en
    unidades del cielo) y en `palette.snow`.
  - `LandscapePainter` pinta la capa `snow` con `landscape.snowfall` (si
    hay) y `sky?.snowShift ?? 0`.
  - `PetView` añade la capa `snow` (repinta con `skyFrame`, como el cielo)
    **solo si** `landscape.snowfall != null`: las otras mascotas siguen con
    sus tres capas y no repintan nada más.
  - `PetViewModel` pasa `snowRate: 1 / MotionTokens.snowFallSeconds` a
    `PetSky.advance`.
- **Registro**: la entrada del cervatillo en `lib/ui/pet/pets.dart` cambia
  `MountainScenery.landscape` por `SnowyForestScenery.landscape` (y su
  comentario). Nada más del motor de láminas.
- **La lámina del cervatillo no cambia** (aprobada en HU-01): su contorno
  `#26140A` (L 0,008) llega a 3:1 sobre todo color con L ≥ 0,124 y su
  cuerpo `#F0B57A` (L 0,530) sobre todo color con L ≤ 0,143. Los rangos se
  solapan: **la silueta pasa sobre cualquier color**, también en todo el
  fundido. El test lo comprueba igualmente sobre cada color del bosque.

### La nieve que cae (`Snowfall`)
- Pocos copos grandes: ~10 en la escena ancha y ~7 en la alta (lista fija
  de copos como las nubes: `x` e `y` de partida como partes del área,
  radio en unidades del cielo, `speed` entero 1 o 2 y `phase` del vaivén).
  Copos redondos (círculos), radio 5–9 unidades; la forma exacta, del
  boceto.
- Posición en el instante `s = snowShift`: `y = (y0 + speed · s) mod 1`,
  llevada de `−r` a `alto + r` (sale por abajo entero y entra por arriba
  entero, sin verse el salto); `x = x0 · ancho + A · sin(2π (speed · s +
  phase))` con vaivén `A` ~12 unidades. Con `speed` entero, `s = 0` y
  `s = 1` dan las mismas posiciones: el bucle no salta.
- Velocidad: `MotionTokens.snowFallSeconds` = 14 s para atravesar el área
  con `speed` 1 (7 s con 2): despacio y sin depender del ancho del área (las
  nubes sí dependen; por eso no se reutiliza `cloudShift`).
- Delante de los abetos, la casita y el árbol, detrás de la mascota (que va
  encima del paisaje) y del sol (`orb` encima). No tapa el medidor ni los
  avisos: están fuera del área o encima, sobre cristal.
- Sin destellos: copos pequeños y lentos sobre el cielo; lo comprueba un
  test con `FlashMeter` (≤ 3 destellos por segundo).

### La escena (`SnowyForestScenery`)
Coordenadas de la escena (`LandscapeLayout`: ancha 800 × 450, alta
360 × 640). De atrás adelante, **capa a capa en todas las copias**:
1. **Loma lejana** (`far`) con `LandscapeScenery.tiled`, y sobre ella una
   fila de **abetos lejanos** (`far`, pequeños, 3 pisos triangulares) con
   nieve (`snow`) en la punta y en el borde de cada piso.
2. **Abetos cercanos** (`mid`), más grandes y oscuros, con su nieve, sobre
   otra loma (`mid`): «más grandes y nítidos los de delante» por tamaño y
   contraste.
3. **Suelo nevado** (`meadow`) con su borde lejano (`snowShade`, una franja
   como `iceEdge` del témpano), en la franja de abajo de lado a lado: el
   cervatillo apoya en la nieve.
4. **Casita de madera** apoyada en el borde del suelo: paredes (`wood`),
   tablones, puerta y canto del tejado (`woodDark`), tejado cubierto de
   nieve (`snow`), una ventana (`window`: cristal pálido de día, luz cálida
   de noche) y una chimenea quieta (sin humo).
5. **Árbol de Navidad** (`christmasTree`, 3–4 pisos, tronco `trunk`) con
   bolas (`ornament`), luces (`lights`: apagadas y mates de día, cálidas de
   noche) y una estrella arriba (`star`); de noche un halo suave (`glow`,
   transparente de día) en las luces y la ventana. **Fijo: nada parpadea.**
6. **Regalos** bajo el árbol: dos o tres cajas (`giftA`, `giftB`) con cinta
   y lazo (`ribbon`).

Casita, árbol y regalos van **una vez por copia y dentro de ella** (nunca
cruzan los lados): se repiten a lo ancho sin costuras. Las lomas y el
suelo empiezan y acaban a la misma altura 1 unidad fuera de los lados.

Números de partida (los definitivos, del boceto aprobado):

| | ancha 800 × 450 | alta 360 × 640 |
|---|---|---|
| loma lejana y sus abetos | base y ~300, abetos 50–70 de alto | base y ~500, 50–60 |
| abetos cercanos | base y ~350, 90–120 de alto | base y ~550, 80–100 |
| borde del suelo | y ~372–388 | y ~572–588 |
| casita | x ~140, 120 × 100 | x ~80, 90 × 80 |
| árbol de Navidad | x ~560, ~150 de alto | x ~260, ~120 |
| regalos | 3, a los pies del árbol | 2 |

Datos como en la banquisa: `typedef _Forest = ({...})` y `const _Forest
_wide` y `_tall`. Sin más clases que la escena.

### Paleta (`FawnLandscapeColors`, `SnowyForestPalette`)
Cielo, sol, luna, nubes y estrellas: **los del zorro** (test, como el
pingüino). Sin flores: `flower` = `flowerCentre` = `meadow`. Colores de
partida; el boceto los fija y los tests deciden:

| | día | noche |
|---|---|---|
| `far` (loma y abetos lejanos) | #9CC3B4 | #3E4C78 |
| `mid` (abetos cercanos) | #5E9C80 | #2C4A5A |
| `snow` (nieve de abetos y tejado, copos) | #FFFFFF | #B4BEDF |
| `meadow` (suelo nevado) | #F4F8FC | #6B7AA3 |
| `snowShade` (borde del suelo) | #D6E3F0 | #4A5880 |
| `trunk` | #8A5A3B | #4A3448 |
| `christmasTree` | #2F8A57 | #1F4F4A |
| `ornament` | #D9473F | #8E3A4A |
| `star` | #F2C14E | #FFD66B |
| `lights` | #E8D9B0 | #FFD27A |
| `glow` | transparente | #66FFD27A |
| `giftA` / `giftB` / `ribbon` | #D9473F / #4F86C6 / #F2C14E | #7E3A52 / #354E7E / #B89A5A |
| `wood` / `woodDark` | #B5774A / #7A4A2E | #5C4057 / #3A2A3E |
| `window` | #CFE6F5 | #FFD27A |

`SnowyForestPalette` lleva `snowShade`, `trunk`, `christmasTree`,
`ornament`, `star`, `lights`, `glow`, `giftA`, `giftB`, `ribbon`, `wood`,
`woodDark` y `window`, con `lerpTo` como `IceFloePalette`. El cristal del
aviso, de los avisos del micro y del panel (texto 4,5:1, icono rojo 3:1)
se comprueba sobre **cada** color, de día, de noche y en la noche al
dormir del 5 al 100 %. Si un color (las bolas rojas, la luz de la ventana)
no llega, se ajusta en el boceto.

### Ficheros
Nuevos (uno por clase):
- `lib/ui/pet/widgets/snowfall.dart` — `Snowfall` (copos ancha y alta,
  `paint(canvas, size, color, shift)`).
- `lib/ui/core/theme/snowy_forest_palette.dart` — `SnowyForestPalette`.
- `lib/ui/core/theme/fawn_landscape_colors.dart` — `FawnLandscapeColors`
  (`day`, `night`).
- `lib/ui/fawn/widgets/snowy_forest_scenery.dart` — `SnowyForestScenery`
  con `static const PetLandscape landscape = PetLandscape(scenery: …,
  day: …, night: …, snowfall: Snowfall())`. Carpeta nueva `lib/ui/fawn/`,
  como `penguin/`.
- Tests: `test/ui/pet/snowfall_test.dart`,
  `test/ui/core/theme/fawn_landscape_colors_test.dart`,
  `test/ui/fawn/snowy_forest_scenery_test.dart`,
  `test/ui/fawn/fawn_view_test.dart`.

Cambiados:
- `lib/domain/pet/pet_sky.dart` (`snowShift`, parámetro `snowRate`) y
  `test/domain/pet/pet_sky_test.dart`.
- `lib/ui/core/theme/motion_tokens.dart` (`snowFallSeconds`).
- `lib/ui/pet/view_models/pet_view_model.dart` (pasa `snowRate`).
- `lib/ui/pet/widgets/landscape_layer.dart` (`snow`),
  `landscape_painter.dart` (pinta la capa), `pet_landscape.dart`
  (`snowfall`), `pet_view.dart` (la capa solo si nieva), y sus tests.
- `lib/ui/pet/pets.dart` (paisaje del cervatillo y su comentario).
- `test/tool/pets/fawn/fawn_sheet_test.dart` (contraste sobre el bosque,
  todos los colores, todo el fundido) y el comentario de
  `tool/pets/fawn/fawn_sheet_colors.dart` (la lámina no se reexporta).
- `ASSETS_LICENSES.md` («Snowy Christmas forest of the fawn (no files:
  drawn at run time)»), `README.md` (el bosque; quitar «on the fox's
  mountains until its snowy forest»).

### Tests (test-first)
- `pet_sky_test`: `snowShift` avanza a `snowRate` y da la vuelta sin
  salto; quieto sin animación; `settle` no lo mueve; avanza para todas las
  mascotas (barato) aunque solo el bosque lo pinte.
- `snowfall_test` (píxeles): un copo en `palette.snow` donde toca en
  `s = 0`; en `s = 0,5` se ha movido; `s = 0` y `s = 1` pintan lo mismo
  (bucle sin saltos); en el instante del salto el copo está fuera del área;
  ancha y alta; nunca cortado en el borde del área; sin destellos
  (`FlashMeter`, 3 s a 60 fps, ≤ 3/s).
- `landscape_painter`/`pet_view`: la capa `snow` solo se pinta con
  `snowfall`; el cervatillo tiene cuatro capas y la nieve repinta con
  `skyFrame`; las otras mascotas siguen con tres.
- `fawn_landscape_colors_test` (como el del pingüino): colores del boceto,
  sin flores, el cielo del zorro, `lerp` de los detalles, de noche la luna
  es lo más claro, silueta del cervatillo 3:1 en todo el fundido, cristal
  AA.
- `snowy_forest_scenery_test` (píxeles, `layers: {hills}`): ancha y alta,
  día y noche: loma lejana, abeto lejano y su nieve, abeto cercano y su
  nieve, suelo de lado a lado abajo, borde del suelo, casita (pared,
  tejado nevado, ventana de día y de noche), árbol (verde, una bola, la
  estrella, una luz de día y de noche), un regalo y su cinta; muy ancha
  (2400 × 450) y vertical de dos copias sin costuras; noche al dormir en
  el tema claro; repinta solo con otro paisaje; a medias del fundido.
- `fawn_view_test` (como `penguin_view_test`): claro → día, oscuro →
  noche, el cervatillo sobre su bosque con la nieve; con movimiento
  reducido los copos no se mueven.
- `fawn_sheet_test`: el contraste pasa a `FawnLandscapeColors` con todos
  los colores (detalles incluidos), `t` de 0 a 1 cada 0,01.
- Integración: capturas (`pet_screenshots_test.dart`) y fps
  (`pet_performance_test.dart`, `flutter drive --profile -d macos`,
  `NOISYCLASS_PET=fawn`) para el PR.

### Rendimiento, movimiento y accesibilidad
- Capas: el bosque (`hills`) solo repinta al cambiar la noche; la nieve en
  su capa con el cielo (~10 círculos por fotograma). Las demás mascotas no
  pagan nada nuevo.
- Movimiento reducido o sin «Fondo animado»: copos, nubes y caras quietos
  (lo hace `PetSky`).
- Decorativo: ninguna `Semantics` nueva. El texto del lector («…pasea por
  el bosque nevado…») ya es el aprobado en HU-01 y ahora es verdad.

### Ponytail
- Sin clase abstracta de «tiempo atmosférico»: un `Snowfall` concreto y
  opcional en `PetLandscape`. `ponytail:` techo: si llega lluvia u hojas,
  entonces una interfaz con dos implementaciones.
- Copos redondos, sin forma de estrella de seis puntas, salvo que el boceto
  lo pida.
- Medida de fps en macOS (profile); Android de gama media y Chrome solo si
  hay dispositivo a mano, si no se anota en el PR.

### Alternativas descartadas
- Nieve con `cloudShift`: su velocidad depende del ancho del área (una
  pizarra ancha nevaría a cámara lenta).
- Nieve en la capa `sky`: quedaría detrás de los abetos y la casita, solo
  en el cielo.
- Nieve dentro de `hills`: repintaría el bosque entero en cada fotograma.
- Copos en coordenadas de la escena: se escalarían y cortarían con ella;
  en las del área siempre están enteros, como las nubes.
- Colores de árbol, casita y regalos en `LandscapePalette`: los demás
  paisajes cargarían colores que no usan.
- Luces que parpadean, humo animado, nieve que se acumula: fuera de
  alcance (HU).

### Rama y PR
- Rama: `hu-019-02-bosque-nevado-NOISY-80`
- PR: `feat(pets): the fawn's snowy Christmas forest, with falling snow
  (plan 019 HU-02, NOISY-80)`
