# Plan 010 — Mascotas en lámina: diseño técnico

HUs: `.hu/010-mascotas-en-lamina/` · Jira: épica NOISY-49.

Especificación del formato (entregable de HU-01): `docs/pet-sheet-v1.md`.

## HU-01 — Formato «NoisyClass Pet Sheet v1» (NOISY-50)

### Resumen
- Las reglas del formato (manifiesto, filas, validación de píxeles) van en
  Dart puro en `lib/domain/pet_sheet/`: las usará el motor de HU-03. Sin
  `dart:io`, sin `dart:ui`, sin `File(`.
- El exportador y la lectura/escritura de ficheros van en `tool/pet_sheet/`
  y se ejecutan con `flutter test` (dibujar con `dart:ui` necesita el motor
  de Flutter). No forman parte de la app.
- PNG con `dart:ui` (`Picture.toImage` + `toByteData(format: png)`): sin
  dependencias nuevas. WebP: se acepta al leer (lo decodifica `dart:ui`),
  pero el exportador no lo escribe.
- El Gatito se exporta conduciendo su `KittenViewModel` real en un test y
  guardando sus `KittenPose`: `lib/` no cambia.
- Tolerancia de suelo `max(2, ⌈1 % alto de celda⌉)` = 5 px y margen
  `max(2, ⌈2 % lado menor⌉)` = 8 px con la celda 384 × 416.

### Especificación: `docs/pet-sheet-v1.md`
Carpeta nueva `docs/` con un solo fichero: es un documento versionado y
duradero al que remiten la skill (HU-02), el motor (HU-03) y el README; no
es diseño de un plan, así que no va en `specs/`. En inglés, como el README y
los nombres del manifiesto (confirmado por el usuario). El código es la verdad:
si discrepan, es un fallo.

Decisiones del formato que no estaban cerradas en la HU (todas en la
especificación):
- **Filas**: una por entrada de `rows`, en ese orden, de arriba abajo;
  columnas = la fila más larga. Así el tamaño de la imagen sale del
  manifiesto y no hay un campo `columns` que pueda contradecirlo.
- **Fotogramas**: `durations` (lista de ms) da a la vez el número de
  fotogramas y su duración: no hay un `frames` que pueda no cuadrar.
  1–12 fotogramas por fila (Codex usa 8; las gracias del gato duran
  1,6–2,4 s y a 8 fotogramas quedan a 300 ms).
- **`mode`** se declara (lo pide la HU) pero cada estado tiene uno fijo
  (`walk`, `walk-left`, `idle`, `sad`, `sleep`: `loop`; el resto `once`) y
  el validador exige ese. Un `mode` libre no tendría uso en el motor.
- **`gentle`** en la fila de la gracia suave.
- **Despertar** = `sleep-enter` al revés (no hay `sleep-exit`: la HU no lo
  pide; añadirlo como opcional si una mascota lo necesita).
- **Estados desconocidos** son error (casi siempre una errata); **campos
  desconocidos** se ignoran.
- **Suelo en las filas `once`** (gracias, `sad-enter`, `sad-exit`,
  `sleep-enter`): el primer y el último fotograma tocan el suelo (empiezan
  y acaban de pie); los de en medio pueden despegar (el «saltito con giro»
  del pingüino, el gato al acurrucarse) pero nunca bajar de la línea. Las
  filas en bucle, siempre apoyadas.
- **`image`**: solo nombre de fichero (`.png`/`.webp`), sin `/`, `\` ni
  `..`: el manifiesto no es de fiar.
- **Límites** para no confiar en el manifiesto: celda 64–512 por lado,
  duraciones 1–10 000 ms, textos con longitud máxima. Se comprueban antes de
  reservar o recorrer memoria.

### Tolerancia del suelo y margen de seguridad
- Un píxel es **de la figura** si su alfa ≥ 128: el suavizado de los bordes
  no cuenta para el suelo ni para «fotograma vacío».
- **Tolerancia**: `max(2, ⌈alto × 1 %⌉)` → 5 px a 416. `bottom` = última
  fila con píxel de la figura. Bajo el suelo si `bottom ≥ groundLine`;
  despegado (donde debe tocar) si `bottom < groundLine − tolerancia`. Medido
  en el gato: sentado deja 0,5 unidades de boceto (≈ 0,9 px a la escala de
  la lámina); 5 px cubre redondeos sin dejar pasar una figura flotando.
- **Margen**: `max(2, ⌈lado menor × 2 %⌉)` → 8 px a 384 × 416. Ningún píxel
  con alfa > 0 en esa franja (2 px bastarían para que el escalado bilineal
  no mezcle celdas vecinas; 8 dejan ver un recorte a simple vista en la hoja
  de contacto).
- `groundLine` debe estar entre el margen y `alto − margen`.
- Las fórmulas viven en un solo sitio: `PetSheetFormat`.

### Dominio: `lib/domain/pet_sheet/` (Dart puro, lo usa HU-03)
Una clase por fichero:
- `pet_sheet_format.dart` — `abstract final class PetSheetFormat`: versión,
  estados obligatorios y opcionales, patrón de `trick-*`, modo de cada
  estado, límites, `figureAlpha` = 128, `groundTolerance(cellHeight)`,
  `safetyMargin(width, height)`.
- `pet_sheet_mode.dart` — `enum PetSheetMode { loop, once }`.
- `pet_sheet_row.dart` — `PetSheetRow` (`state`, `durations`, `mode`,
  `gentle`; `frames` = `durations.length`), `@immutable`.
- `pet_sheet_manifest.dart` — `PetSheetManifest` (`id`, `names` y
  `semantics` ES/EN, `image`, `cellWidth`, `cellHeight`, `groundLine`,
  `author`, `license`, `rows`; derivados `columns`, `imageWidth`,
  `imageHeight`, `rowOf(state)`). `static ({PetSheetManifest? manifest,
  List<PetSheetIssue> issues}) parse(String source)` (con `jsonDecode`;
  devuelve todos los problemas del manifiesto, no solo el primero) y
  `Map<String, Object?> toJson()` (lo escribe el exportador).
- `pet_sheet_problem.dart` — `enum PetSheetProblem`: `notJson`,
  `missingField`, `badValue`, `missingState`, `unknownState`,
  `duplicateState`, `wrongMode`, `trickCount`, `gentleCount`, `imageSize`,
  `emptyFrame`, `strayPixels` (celda sobrante), `hiddenColour`,
  `belowGround`, `offGround`, `touchesEdge`. Los tests comprueban el motivo
  por este valor, no por el texto.
- `pet_sheet_issue.dart` — `PetSheetIssue` (`problem`, `detail`, `state?`,
  `row?`, `frame?`; `toString` legible: «row 3 (sad), frame 2: below the
  ground line (bottom 395 ≥ 392)»). Mensajes en inglés (herramienta de
  desarrollo, como los nombres del manifiesto).
- `pet_sheet_pixels.dart` — `PetSheetPixels` (`width`, `height`, `rgba`
  `Uint8List` con alfa directo; el constructor comprueba la longitud).
  Lo produce quien decodifica (herramienta, test, y en HU-03 la app).
- `pet_sheet_validator.dart` — `abstract final class PetSheetValidator`
  con `static List<PetSheetIssue> check(PetSheetManifest, PetSheetPixels)`:
  tamaño (y si no cuadra, no sigue), y por celda en una pasada: vacío,
  sobrante con color, color escondido, suelo, margen. Cada problema con
  estado, fila y fotograma.

Rechazado: un parser aparte (`PetSheetManifestParser`): el `parse` estático
del propio modelo basta. Un `PetSheetValidation` resultado con clase: un
`List<PetSheetIssue>` (vacío = válida) dice lo mismo.

Ojo con el grep de la CI sobre `lib/`: ningún nombre puede contener
`File(` (p. ej. nada de `PetSheetFile(`) ni `fetch(`.

### Exportador: `tool/pet_sheet/`
No hace falta en la app, así que fuera de `lib/` (lo confirma la HU). Lo
importan los tests con ruta relativa (`../../tool/pet_sheet/...`), como ya
hacen con `../../fakes/`. `tool/` ya pasa por `dart format` y
`flutter analyze` en la CI.
- `pet_sheet_art.dart` — `abstract interface class PetSheetArt`:
  `PetSheetManifest get manifest` y
  `void paint(Canvas canvas, String state, int frame)`: el lienzo llega
  trasladado al origen de la celda y recortado a ella. Es todo lo que una
  mascota dibujada en código debe dar (el contrato que usará la skill de
  HU-02 para mascotas nuevas fuera de `lib/`).
- `pet_sheet_exporter.dart` — `abstract final class PetSheetExporter`:
  - `static Future<PetSheetExport> export(PetSheetArt art)`: dibuja cada
    fotograma en su celda (`save`, `translate`, `clipRect`, `paint`,
    `restore`) con `PictureRecorder`; `toImage`; lee los píxeles con
    `toByteData(format: rawStraightRgba)` y los pasa por
    `PetSheetValidator`; codifica el PNG con
    `toByteData(format: ImageByteFormat.png)`; dibuja la hoja de contacto.
    `PetSheetExport` es un `typedef` de registro (`sheetPng`,
    `contactSheetPng`, `manifestJson`, `pixels`, `issues`), no una clase.
  - `static Future<List<PetSheetIssue>> exportTo(PetSheetArt art,
    String directory)`: escribe `pet.json`, `sheet.png` y
    `contact-sheet.png` (con `dart:io`) y devuelve los problemas. Escribe
    aunque haya problemas: la hoja de contacto sirve para verlos.
- `pet_sheet_contact_sheet.dart` — `abstract final class
  PetSheetContactSheet` con `static Future<Uint8List> render(...)`:
  fotogramas a la mitad de tamaño sobre un damero claro (se ve lo
  transparente), con el borde de cada celda, la línea de suelo y, a la
  izquierda de cada fila, el estado, su modo y «gentle». Etiquetas con
  Roboto cargada con `FontLoader` desde `assets/fonts/Roboto-Medium.ttf`
  (en `flutter test` la fuente por defecto pinta cuadros).
- `decode_pet_sheet.dart` — función `decodePetSheet(Uint8List bytes)` →
  `PetSheetPixels` con `ui.instantiateImageCodec` (PNG y WebP) y
  `rawStraightRgba`.
- `validate_pet_sheet_test.dart` — entrada de línea de órdenes para validar
  cualquier carpeta (también un WebP convertido a mano):
  `flutter test tool/pet_sheet/validate_pet_sheet_test.dart
  --dart-define=PET_SHEET=ruta/pet.json`. Imprime cada problema y falla si
  hay alguno. Sin `PET_SHEET`, se salta (`skip`).

**Cómo se ejecuta**: `flutter test <fichero>` con un test-herramienta, como
pide la HU («lo más simple»). `dart run` no sirve (no hay `dart:ui`) y
`flutter run -d flutter-tester` es más frágil y no está documentado para
esto. `flutter test` acepta rutas fuera de `test/` (comprobado al implementar
con `tool/pet_sheet/validate_pet_sheet_test.dart`); la CI solo ejecuta
`test/`, así que lo de `tool/` nunca escribe en CI. Si al implementar
`flutter test tool/...` fallara, las entradas pasan a `test/tool/` con
`@Tags(['tool'])` y se excluyen con `--exclude-tags` (no cambia nada más).

### PNG y WebP: decisión
- **PNG con `dart:ui`** (elegido): `toByteData(format: png)` es del motor,
  sin paquetes, sin pérdidas, y produce exactamente lo que la app
  decodificará. Coste: hay que ejecutarlo bajo `flutter test` (resuelto
  arriba).
- **Paquete `image` como dev_dependency** (rechazado): daría PNG en Dart
  puro (y leer el PNG crudo), pero no dibuja con `Canvas`: igual
  necesitaríamos `dart:ui` para el dibujo del gato. Una dependencia de más
  para lo que el motor ya hace. Tampoco codifica WebP.
- **WebP**: ni `dart:ui` ni `image` lo codifican; sí lo decodifican
  `dart:ui` y todos los navegadores. El formato lo acepta (decisión del
  usuario) y el validador y el motor lo leen, porque trabajan con píxeles
  decodificados. Quien quiera WebP convierte el PNG del exportador con
  `cwebp -lossless -exact` (fuera del repo, opcional) y lo valida con
  `validate_pet_sheet_test.dart`. Añadir un codificador WebP no se justifica
  hasta que el tamaño de los assets importe (ver HU-03).
- `ponytail:` **color escondido**. `instantiateImageCodec` entrega los
  píxeles premultiplicados, así que el color bajo alfa 0 de un fichero se
  pierde al decodificarlo: en la app no puede verse nunca, y el exportador
  no lo escribe (Skia pinta premultiplicado). La regla se comprueba sobre
  los píxeles que recibe el validador (probada con píxeles sintéticos).
  Techo: un WebP o PNG hecho fuera del exportador con color escondido
  pasaría la herramienta. Mejora si alguna vez otro consumidor lee las
  láminas: un lector de PNG crudo en `tool/` (zlib de `dart:io`, ~80
  líneas).

### Cómo da su postura una mascota dibujada en código: el Gatito
`lib/` no cambia. En `test/ui/kitten/`:
- `kitten_sheet_art.dart` — `KittenSheetArt implements PetSheetArt`.
  `static Future<KittenSheetArt> record()` monta el mismo arnés que
  `kitten_view_model_test.dart` (micro falso, reloj falso, `AlertViewModel`,
  `SettingsRepository` con aviso rápido, `Random` fijo), conduce el
  `KittenViewModel` real con `advance(dt)` y guarda sus `KittenPose` por
  estado y fotograma:
  - `walk`: 8 fotogramas en una zancada (`kittenStride`, 900 ms → 112 ms),
    mirando a la derecha (si el gato va hacia la izquierda, se espera a que
    se dé la vuelta).
  - `idle`: con movimiento reducido (sin rebote ni cola): ojos abiertos
    (3850 ms) y parpadeo (`petBlink`, 150 ms). El primero es la imagen fija.
  - `sad-enter`: 4 × 120 ms desde que salta el aviso (`petPoseBlend`);
    `sad`: 8 fotogramas en un ciclo de lágrima (`petTear`).
  - `sleep-enter`: 6 × 120 ms al parar la escucha; `sleep`: 8 en un ciclo
    de respiración (`petBreath`).
  - Las cuatro gracias, cada una forzada con `tap` como en sus tests:
    `trick-chase-yarn`, `trick-wash-face` (suave), `trick-stretch`,
    `trick-chase-tail`, 12 fotogramas repartidos en su duración.
  - Sin `walk-left` ni `sad-exit`: la lámina de referencia prueba también
    los opcionales que faltan.
  `paint` dibuja con `KittenDrawing.paint` una copia de la pose con `rect`
  = la caja del gato en la celda (ancho 352, suelo del boceto en
  `groundLine` 392), `shake` 0 y `snorePhase` null: la app dibuja el
  temblor y las «z». La copia (27 campos) es una función privada del
  fichero: añadir `copyWith` a `KittenPose` sería tocar `lib/` solo para
  un test.
- `ponytail:` los bucles del gato no cierran perfectos (la cola tiene otro
  periodo que la zancada, `kittenTailWag` 1800 ms frente a 900 ms). Es una
  lámina de referencia que nunca va en la app y el validador no mira las
  costuras. Si un día se quiere enseñar, se dibujan las poses a mano en un
  `PetSheetArt` propio en vez de muestrear el ViewModel.

Rechazado: construir cada `KittenPose` a mano por estado (duplica la
matemática de `KittenViewModel`: rebote, cola, gracias); añadir a
`lib/ui/kitten/` un método «pose por estado y fotograma» (cambia la app
para servir a una herramienta).

Las mascotas nuevas (HU-02) no tienen ViewModel: su código de dibujo fuera
de `lib/` implementa `PetSheetArt` directamente, con poses deterministas por
fotograma.

### Tests (Test-First)
- `test/domain/pet_sheet/pet_sheet_manifest_test.dart`: el manifiesto
  mínimo válido; `toJson` → `parse` da lo mismo; cada campo obligatorio que
  falta (`missingField` con su nombre); valores absurdos (celda 0, negativa
  o 100 000; duración 0; 13 fotogramas; textos vacíos o enormes; `image`
  con `/` o `..` o `.gif`; `groundLine` en el margen); 1 y 5 gracias; 0 y
  2 suaves; estado repetido, desconocido o con el modo cambiado; falta cada
  estado obligatorio; JSON roto o que no es un objeto; `version` ≠ 1.
  Varios problemas a la vez se dicen todos.
- `test/domain/pet_sheet/pet_sheet_validator_test.dart`: láminas
  sintéticas en Dart puro (un helper rellena rectángulos en un `Uint8List`
  con celdas pequeñas, 64 × 64): válida → `[]`; tamaño equivocado; celda
  sobrante con un píxel; color escondido; fotograma vacío; figura bajo el
  suelo; flotando en `idle`; gracia que salta en medio (válida) y que
  empieza flotando (no); tocando el borde; cada problema con su estado,
  fila y fotograma; `PetSheetPixels` con longitud que no cuadra. Sin
  ficheros binarios de prueba en el repo.
- `test/tool/pet_sheet/pet_sheet_exporter_test.dart`: un `PetSheetArt` de
  prueba (círculos sobre el suelo, celda 64 × 64): el PNG decodificado mide
  lo que dice el manifiesto y pasa el validador; el `pet.json` vuelve a dar
  el mismo manifiesto; un arte que se sale de la celda queda recortado y da
  `touchesEdge`; la hoja de contacto tiene el tamaño esperado; `exportTo`
  escribe los tres ficheros en un directorio temporal.
- `test/ui/kitten/kitten_sheet_test.dart`: la lámina del Gatito pasa el
  validador (en los píxeles exportados y tras decodificar su PNG), con los
  6 estados obligatorios y las 4 gracias, `trick-wash-face` la suave. No
  escribe nada salvo con `--dart-define=PET_SHEET_OUT=build/pet_sheets/kitten`
  (para la hoja de contacto del PR; `build/` está en `.gitignore`).
- «La app no cambia»: no se toca `lib/ui/` ni `lib/domain/kitten/`; los
  tests de las cinco mascotas y `pets_test.dart` siguen en verde.
- Cobertura: `lib/domain/pet_sheet/` cerca del 100 % (Dart puro). `tool/`
  no cuenta para la puerta (solo `lib/`).

### Documentación
- `docs/pet-sheet-v1.md` (borrador escrito con este plan; se ajusta si los
  números cambian al implementar).
- README: sección «Pet sheets (plan 010)»: qué es, enlace a la
  especificación, cómo exportar y validar (las dos órdenes de
  `flutter test`).
- Sin entrada en `ASSETS_LICENSES.md`: la lámina del gato no se guarda.

### Notas para HU-02 y HU-03 (no se hacen ahora)
- HU-02: la skill escribe la mascota como un `PetSheetArt` fuera de
  `lib/` y una entrada `flutter test` que llama a `PetSheetExporter.exportTo`.
- HU-03: la app usa `PetSheetManifest.parse` y decodifica con `dart:ui`.
  Memoria: con la celda por defecto, 12 columnas × 12 filas = 4608 × 4992
  px ≈ 92 MB decodificada, y pasa de 4096 px (límite de textura de GPUs
  modestas y de WebGL en móvil). El motor debería decodificar a escala
  (`targetWidth`) según el tamaño máximo de la mascota en pantalla. Validar
  los píxeles en la app cuesta un recorrido de toda la imagen: basta con
  el test de la lámina y, en la app, el manifiesto y el tamaño.
- Destellos (≤ 3/s): regla de dibujo; si hace falta comprobarlo sobre una
  lámina, `test/helpers/flash_meter.dart` ya existe (HU-03).

### Decisiones confirmadas tras el diseño — fuente: usuario (2026-12-12)
1. `docs/pet-sheet-v1.md` en inglés, como el README y las claves del
   manifiesto.
2. Suelo en las gracias: primer y último fotograma en el suelo; los de en
   medio pueden despegar, nunca bajar de la línea.
4. Al implementar, el Gatito real se despega ~8 px a mitad de acurrucarse
   (`sleep-enter`, fotogramas 1 y 2; tolerancia 5 px): la misma regla de
   las gracias se aplica a todas las filas `once` (entradas y salidas). Las
   filas en bucle, siempre apoyadas.
3. Máximo de 12 fotogramas por fila; HU-03 decodifica la lámina a escala.
