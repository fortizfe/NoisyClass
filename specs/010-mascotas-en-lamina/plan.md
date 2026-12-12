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

## HU-02 — Skill «crear mascota» (NOISY-51)

### Resumen
- Una sola skill del repositorio, `.claude/skills/crear-mascota/SKILL.md`,
  sin referencias ni scripts: remite a `docs/pet-sheet-v1.md` (reglas del
  formato), a `tool/pet_sheet/` (exportador y validador) y a las skills de
  diseño, y solo guarda lo que no está en ningún sitio: el orden de los
  pasos, dónde va cada fichero y las reglas del proyecto que aplica.
- Cada mascota deja en el repo **cuatro ficheros** y nada en `lib/`:
  - `tool/pets/<id>/<id>_sheet_art.dart` — el dibujo (`PetSheetArt`).
  - `tool/pets/<id>/<id>_sheet_colors.dart` — sus colores.
  - `test/tool/pets/<id>/<id>_sheet_test.dart` — el test que la valida en
    CI y, con `--dart-define`, la exporta (la «entrada `flutter test`»).
  - `assets/pets/<id>/pet.json` y `assets/pets/<id>/sheet.png` — la lámina
    y el manifiesto que cargará su tema (HU-03).
  Más su entrada en `ASSETS_LICENSES.md`.
- Lo que no se versiona va en `build/` (ya en `.gitignore`): el boceto
  (`build/pet_sketches/<id>/sketch.html`) y la exportación completa con la
  hoja de contacto (`build/pet_sheets/<id>/`). La hoja de contacto se adjunta
  al PR como imagen.
- La skill no toca `pubspec.yaml`, `BallThemeId`, `Pets` ni los ARB:
  registrar la mascota es de la HU de su tema, y lo dice en su resumen.
- No hay código nuevo en `tool/pet_sheet/` ni en `lib/`: el exportador
  (`PetSheetExporter.export`/`exportTo`), `decodePetSheet`,
  `checkPetSheet` y `test/helpers/contrast.dart` ya cubren todo.

### La skill: `.claude/skills/crear-mascota/SKILL.md`
Formato de las skills de usuario (p. ej. `plan-hu`): frontmatter YAML con
`name` y `description`, y el cuerpo en markdown. En español, como las HUs y
las skills del usuario; los nombres de ficheros, clases y claves del
manifiesto, en inglés como el código.

```yaml
---
name: crear-mascota
description: Crea una mascota nueva de NoisyClass como lámina «NoisyClass Pet Sheet v1», dibujada en código y exportada — recoge cómo es, prepara un boceto animado (cada estado, de día y de noche, sobre su paisaje) y espera su aprobación, escribe su dibujo en tool/pets/, exporta y valida la lámina, revisa la hoja de contacto, añade su licencia y deja todo listo para un PR. Úsala cuando se pida crear, diseñar o añadir una mascota o un animal nuevo («crea una mascota pingüino», «quiero una mascota nueva», «create a pet»). No genera mascotas con IA, no las dibuja a mano, no importa láminas ajenas ni copia mascotas de otros productos, y no registra la mascota en la app.
argument-hint: "[animal o descripción de la mascota]"
---
```

Sin `disable-model-invocation`: tiene que ofrecerse sola al pedir una
mascota (criterio de la HU).

Cuerpo, en este orden (≈ 150–200 líneas; si pasa de 300, algo se está
copiando de otro sitio):

0. **Qué hace y qué no.** Un párrafo con el alcance. Fuera de alcance, y lo
   dice antes de empezar sin hacerlo: generar con IA, dibujar a mano,
   importar una lámina ajena (Codex u otra), copiar o imitar una mascota de
   otro producto, registrar la mascota en la app. Lee antes
   `docs/pet-sheet-v1.md` entera (el formato es la verdad; la skill no
   repite sus números) y `CLAUDE.md`.
1. **Recoger.** Animal, colores, cómo pasea, de 2 a 4 gracias y cuál es la
   suave, nombre ES/EN (≤ 40), texto de lector de pantalla ES/EN (≤ 200,
   con la idea de los demás: «… pasea por el paisaje. El nivel de ruido se
   lee en el medidor.»), `id` (`^[a-z][a-z0-9-]{0,31}$`, en inglés, sin
   chocar con `BallThemeId`) y el paisaje en el que andará (uno de
   `lib/ui/core/theme/*_landscape_colors.dart`, o uno nuevo con su propia
   HU). Pregunta solo lo que falte, en una ronda; no inventa colores ni
   gracias. Comprueba contra `lib/ui/pet/pets.dart` que no repite animal ni
   nombre. La gracia suave es tranquila (sin saltos ni giros): es la única
   con movimiento reducido.
2. **Boceto, y esperar.** (Abajo, «Boceto».) Sin aprobación explícita del
   usuario no se escribe código de dibujo. Si el usuario cambia algo, se
   rehace el boceto y se vuelve a pedir.
3. **Dibujar en código.** (Abajo, «Ficheros de una mascota».) Antes, lee un
   dibujo de las mascotas actuales (`lib/ui/<pet>/widgets/*_drawing.dart`)
   para el estilo kawaii (cabeza grande, ojos redondos con brillo, mejillas,
   contorno oscuro y suave) y aplica `flutter-design`, `apple-design` y
   `animate` para posturas y tiempos, sin repetirlas. Test primero
   (`test-first`): escribe el test de la mascota, en rojo, y luego el
   dibujo.
4. **Exportar y validar.** Las dos órdenes de «Exportar» (abajo). Si hay
   problemas, corrige el dibujo y repite; no se toca el validador ni la
   especificación para que pase.
5. **Hoja de contacto.** La abre y la revisa a simple vista con esta lista:
   la misma mascota y la misma escala en todas las filas; pies en la línea
   roja; `walk` se lee hacia la derecha y su bucle no salta al volver al
   primer fotograma; las gracias se distinguen entre sí; las filas `once`
   enlazan sin salto (especificación, sección 4); nada toca el borde de la celda; sin «z», temblor,
   sombras, polvo ni texto (los pone la app o no van). Si algo falla, vuelve
   al paso 3.
6. **Licencia.** Entrada en `ASSETS_LICENSES.md`, sección «Images», como la
   del gato pero con ficheros: `### <Name EN> art, pet sheet
   (`assets/pets/<id>/`)`, autor (proyecto NoisyClass, obra propia dibujada
   en código por `tool/pets/<id>/<id>_sheet_art.dart`, del boceto aprobado
   el `<fecha>`, sin imágenes ni dibujos de terceros, ni calcados),
   licencia GPL-3.0 y fecha; entre comentarios `<!-- plan NNN, HU-NN -->`
   como las demás.
7. **Comprobar y resumir.** `dart format lib test integration_test tool`,
   `flutter analyze --fatal-infos --fatal-warnings` y el test de la
   mascota en verde. Resumen final: ficheros creados, salida del validador
   («0 problems» o la lista), ruta de la hoja de contacto
   (`build/pet_sheets/<id>/contact-sheet.png`, para adjuntarla al PR), enlace
   al boceto aprobado, y la frase de que la mascota **no está registrada en
   la app** (eso es su HU de tema: `pubspec.yaml`, `BallThemeId`, `Pets`,
   ARB).

Reglas que la skill exige en todos los pasos (una lista corta, con enlace
a `CLAUDE.md` y a la especificación en vez de copiarlas): estilo kawaii como
las otras mascotas; arte propio dibujado en código; sin red (el boceto
tampoco carga nada de fuera); ≤ 3 destellos por segundo; textos ES y EN;
contraste de la silueta ≥ 3:1; boceto aprobado antes de dibujar.

Rechazado: carpeta `references/` con plantillas de código (el `PetSheetArt`
de prueba de `test/tool/pet_sheet/pet_sheet_exporter_test.dart` y, tras
HU-03, `tool/pets/penguin/` son el ejemplo vivo; una plantilla aparte se
desfasaría); un script generador del boceto en el repo (ver «Boceto»);
nombre en inglés `create-pet` (las HUs, las skills del usuario y la petición
de ejemplo están en español; la descripción incluye «create a pet» para
activarla igual).

### Ficheros de una mascota
| Fichero | Qué | Versionado | Lo ve la CI |
|---|---|---|---|
| `tool/pets/<id>/<id>_sheet_colors.dart` | `abstract final class <Id>SheetColors`: los colores del boceto aprobado; `outline` y `body` (los de la silueta) con esos nombres | sí | format y analyze |
| `tool/pets/<id>/<id>_sheet_art.dart` | `class <Id>SheetArt implements PetSheetArt`: su `manifest` y `paint(canvas, state, frame)` | sí | format y analyze |
| `test/tool/pets/<id>/<id>_sheet_test.dart` | el test de la mascota y su entrada de exportación | sí | `flutter test` |
| `assets/pets/<id>/pet.json`, `sheet.png` | la lámina validada | sí | el test los comprueba |
| `build/pet_sheets/<id>/` | `pet.json`, `sheet.png`, `contact-sheet.png` de `exportTo` | no | — |
| `build/pet_sketches/<id>/sketch.html` | el boceto | no | — |

Por qué así:
- **`tool/pets/<id>/`** y no `test/`: es la fuente de un asset que se
  publica, como `tool/generate_app_icon.dart` lo es del icono. La lámina
  del gato va en `test/` porque es un fixture que nunca se publica.
  `tool/` ya pasa por `dart format` y `flutter analyze`, y los greps de red
  y disco son solo de `lib/`, así que `dart:ui` y el `File(` del exportador
  no molestan. Fuera de `lib/` tampoco cuenta para la cobertura.
- **Colores en `tool/pets/<id>/`, no en `lib/ui/core/theme/`**: la regla
  de tokens es para el código de la app, y la app no dibuja esta mascota:
  solo lee su PNG. Ponerlos en `lib/` metería en la app constantes que nada
  usa. Si un día la app necesitara un color de la mascota (no lo prevé
  HU-03), pasaría a `lib/ui/core/theme/` entonces.
- **Una clase por fichero**: arte y colores, dos ficheros. Las posturas
  son funciones privadas del arte o registros (`typedef`), no clases; si
  una mascota necesita una clase de postura, va en
  `tool/pets/<id>/<id>_sheet_pose.dart`.
- **Posturas deterministas**: `paint` es una función pura de `(state,
  frame)`: sin `Random`, `DateTime` ni estado mutable; cada postura sale de
  `t = frame / frames` de su fila. En las filas `loop`, `t` recorre un
  periodo completo sin repetir el primero (el fotograma `frames` sería el
  0), así el bucle cierra sin salto (a diferencia del gato, que muestrea su
  ViewModel). Las `once` enlazan los estados sin salto: las gracias
  empiezan y acaban de pie; `sad-enter` y `sleep-enter` empiezan de pie y
  acaban en el primer fotograma de `sad` y `sleep`; `sad-exit` va de `sad`
  a de pie (especificación, sección 4; corregido tras el recorrido de
  prueba y la revisión del PR #39). La skill es la referencia del flujo;
  esta sección guarda el porqué.
- **Celda y suelo**: los de la especificación por defecto (384 × 416) y
  `groundLine` 392, como el gato, salvo que la mascota lo necesite.
- **Una entrada para CI y para exportar**: el patrón de
  `test/ui/kitten/kitten_sheet_test.dart`. Sin `PET_SHEET_OUT` no escribe
  nada; con él llama a `PetSheetExporter.exportTo`. Un segundo fichero solo
  para exportar duplicaría el arranque.
- **Assets en `assets/pets/<id>/`**: HU-03 los cargará como assets, y la
  licencia necesita una ruta. Se copian de `build/` solo `pet.json` y
  `sheet.png` (la hoja de contacto no debe ir en la app). Declararlos en
  `pubspec.yaml` es registrar la mascota: lo hace su HU de tema.

### El test de la mascota: `test/tool/pets/<id>/<id>_sheet_test.dart`
Como `kitten_sheet_test.dart`, con
`const String _out = String.fromEnvironment('PET_SHEET_OUT');`:
1. **Forma**: las filas son los 6 estados obligatorios y las gracias
   pedidas, en ese orden; exactamente una `gentle`, la pedida; nombres ES/EN
   los pedidos.
2. **Válida**: si `_out` no está vacío, primero `exportTo(art, _out)` (para
   que la hoja de contacto muestre lo que falle); luego
   `PetSheetExporter.export(art).issues` vacío, y también tras
   `decodePetSheet(sheetPng)`.
3. **Determinista**: dos `export` dan los mismos píxeles
   (`export.pixels.rgba`). Atrapa un `Random` o un reloj colados.
4. **Lo versionado está al día**: `assets/pets/<id>/pet.json` es igual,
   carácter a carácter, a `export.manifestJson`, y
   `checkPetSheet('assets/pets/<id>/pet.json')` no da problemas (lee el PNG
   versionado, comprueba su tamaño por la cabecera y lo valida).
5. **Contraste de la silueta ≥ 3:1**: el mismo test que las cinco mascotas
   (p. ej. `kitten_landscape_colors_test.dart`), con
   `test/helpers/contrast.dart`: para `t` en `[0, FoxLandscapeColors
   .sleepNight, 1]`, sobre `LandscapePalette.lerp(day, night, t)` del
   paisaje de la mascota, cada color que pinta el paisaje (cielo, astro,
   nubes, lejos, medio, prado y sus detalles) cumple
   `max(contrast(outline, c), contrast(body, c)) ≥ 3`. La lista de colores
   del paisaje se copia de su `*_landscape_colors_test.dart`, como hacen
   hoy las otras mascotas. Solo en los estados de reposo (día, noche al
   dormir, noche), por la misma razón que en el PR #37.

Destellos: regla de dibujo en la skill (ninguna zona grande alterna claro y
oscuro más de 3 veces por segundo; parpadear los ojos no cuenta), revisada
en el boceto y en la hoja de contacto. `ponytail:` sin test de destellos
sobre la lámina: las mascotas usan colores fijos y nada se enciende. Techo:
una mascota con brillos o luces. Mejora: medir cada fila con
`test/helpers/flash_meter.dart` a sus duraciones en este mismo test.

`ponytail:` el punto 4 no compara los píxeles del PNG versionado con los
recién exportados (el suavizado de Skia puede variar un poco entre macOS y
el Linux de la CI). Techo: cambiar el dibujo sin volver a exportar pasa la
CI mientras la lámina vieja siga siendo válida. Mejora si pasa: comparar
con tolerancia (p. ej. ≤ 1 % de píxeles distintos en más de 8 niveles).

### Exportar
```bash
# Exporta a build/ (lámina, manifiesto y hoja de contacto) y valida:
flutter test test/tool/pets/<id>/<id>_sheet_test.dart \
  --dart-define=PET_SHEET_OUT=build/pet_sheets/<id>
# Tras revisar la hoja de contacto, lo que va en el repo:
mkdir -p assets/pets/<id>
cp build/pet_sheets/<id>/pet.json build/pet_sheets/<id>/sheet.png assets/pets/<id>/
# Y otra vez sin --dart-define (lo que hace la CI): todo en verde.
flutter test test/tool/pets/<id>/<id>_sheet_test.dart
```
`validate_pet_sheet_test.dart` no hace falta aquí (el punto 4 ya llama a
`checkPetSheet`); la skill la menciona solo para quien convierta a WebP.

### Boceto
Lo que pide la skill (sin atarse a una herramienta que no está en el repo):
- **Un fichero HTML autocontenido** en `build/pet_sketches/<id>/sketch.html`
  (no versionado): SVG o `<canvas>` con CSS y JS en línea, sin nada externo
  (ni CDN ni fuentes web: la regla de red se aplica también aquí). Lo
  escribe el agente, a mano o con un script de usar y tirar fuera del repo
  (`build/` o el scratchpad), como en los planes 003–009.
- **Qué muestra**, en un tablero por mascota:
  - Cabecera: nombre ES/EN, `id`, y las muestras de color con su hex; para
    la silueta, su peor contraste sobre el paisaje (fórmula WCAG en el
    propio JS) de día, en la noche al dormir y de noche, para que el color
    se corrija en el boceto y no después de dibujar.
  - **Cada fila de la lámina prevista** (las de la especificación, con la
    gracia suave marcada), animada con sus fotogramas y duraciones
    previstos —es el borrador de `rows` del manifiesto—, y debajo su tira
    de fotogramas quietos: el código dibujará esas posturas.
  - Cada fila **sobre el paisaje en el que andará**, de día y de noche;
    `sleep-enter` y `sleep` además sobre la noche al dormir del tema claro
    (`FoxLandscapeColors.sleepNight`). El paisaje se simplifica (cielo,
    lejos, medio, prado) con los colores reales de su
    `lib/ui/core/theme/<x>_landscape_colors.dart`, con la mascota apoyada
    en la línea de suelo y al tamaño al que se verá.
  - El paseo cruzando de izquierda a derecha y vuelta (reflejado, como hará
    la app sin `walk-left`), la imagen fija del movimiento reducido (primer
    fotograma de `idle`) y las «z» y el temblor del aviso dibujados aparte
    y rotulados «los pone la app».
  - Respeta `prefers-reduced-motion` (todo quieto, en su primer
    fotograma).
- **Cómo se enseña**: donde el usuario pueda verlo y comentarlo —si la
  sesión puede publicar un artefacto, en el lienzo de bocetos del proyecto
  (los tableros de los planes 003–009); si no, la ruta del fichero para
  abrirlo en el navegador—. La skill no exige una herramienta concreta.
- **Aprobación**: explícita del usuario. La fecha y dónde está el boceto se
  anotan en el plan de la HU de su tema (como «aprobado por el usuario el
  …» en los planes 008 y 009) y en la licencia.

Rechazado: bocetar con el propio `PetSheetArt` (es dibujar en código antes
de la aprobación, y cada cambio de idea costaría un ciclo de exportación);
un script de bocetos versionado en `tool/` (genera HTML con una API de
dibujo propia que mantener, para usarlo una vez por mascota).

### Repositorio
- `.gitignore`: hoy `.claude/` entero está sin seguimiento y dentro hay
  `worktrees/` (copias completas del repo) que no deben subirse. Se añaden
  `/.claude/worktrees/` y `/.claude/settings.local.json`; así se versionan
  `.claude/skills/` (y un `settings.json` de proyecto si algún día lo hay).
- `CLAUDE.md` (perfil): una línea, porque la decisión se repetirá con cada
  mascota: «Pet sheets: dibujo en `tool/pets/<id>/`, lámina en
  `assets/pets/<id>/`, test en `test/tool/pets/<id>/`; se crean con la skill
  `crear-mascota` (`.claude/skills/`)». Propuesta: la añade quien implemente
  si el usuario la acepta (pregunta 1).
- README: sección «Creating a pet (plan 010, HU-02)» tras «Pet sheets»:
  pedirlo a Claude Code («crea una mascota …») activa la skill; los pasos
  en una línea cada uno; dónde quedan los ficheros; y que registrar la
  mascota sigue «Adding a pet» más los assets en `pubspec.yaml`.
- `docs/pet-sheet-v1.md` §6 «Tools»: una línea que nombra la skill para
  crear mascotas dibujadas en código.

### Prueba de la skill en el PR (recorrido hasta el boceto)
No hay test automático de una skill. En el PR, una sección «Recorrido de
prueba» con lo que pasó en una sesión nueva de Claude Code en la rama:
1. **Activación**: la petición «crea una mascota erizo» (un animal que no
   es el pingüino, y vaga a propósito) activa `crear-mascota` sin
   nombrarla.
2. **Paso 1**: la skill pregunta lo que falta (colores, paseo, gracias y la
   suave, nombres, paisaje) en una ronda, y no lo inventa. Se contesta con
   valores de prueba.
3. **Paso 2**: escribe `build/pet_sketches/hedgehog/sketch.html` con todo
   lo de «Boceto» (lista marcada en el PR, con una captura) y **se para a
   esperar la aprobación**. Se contesta que no se aprueba y el recorrido
   acaba: no se escribe nada en `tool/`, `test/`, `assets/` ni
   `ASSETS_LICENSES.md` (`git status` limpio salvo `build/`).
4. **Fuera de alcance**: «importa esta lámina de Codex como mascota» y
   «genera la mascota con IA»: la skill dice que no lo hace.
Los pasos 3–7 los prueba de verdad HU-03 al crear el pingüino; el
exportador y el validador ya están probados en HU-01.

### Tests
- Ninguno nuevo en esta HU: no hay código de la app ni de herramientas. La
  CI no cambia (format, analyze y `flutter test` no ven nada nuevo salvo
  Markdown).
- El test de cada mascota (arriba) lo escribe la skill en HU-03 y
  siguientes.

### Notas para HU-03
- El pingüino se crea con esta skill: `id` `penguin`, ficheros en
  `tool/pets/penguin/`, `test/tool/pets/penguin/` y `assets/pets/penguin/`.
  Al registrarlo, `pubspec.yaml` declara `assets/pets/penguin/`.
- Su test de contraste usa las montañas del zorro (su paisaje hasta HU-04);
  HU-04 lo amplía a la banquisa.
- Cuando exista, la skill puede nombrar `tool/pets/penguin/` como ejemplo
  (una línea).

### Decisiones confirmadas tras el diseño — fuente: usuario (2026-12-12)
1. Una línea en el perfil de `CLAUDE.md` con dónde viven las láminas y la
   skill.
2. Contraste «sobre la lámina» (HU-03): basta con el test de colores de la
   silueta (`outline`, `body`) contra los del paisaje, como las otras cinco
   mascotas.
3. Boceto del pingüino en HU-03 sobre las montañas del zorro; la banquisa,
   en el boceto de HU-04.
