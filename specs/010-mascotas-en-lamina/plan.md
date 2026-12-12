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

## HU-03 — Tema «Pingüinito» desde su lámina (NOISY-52)

### Resumen
- **El arte** lo crea la skill `crear-mascota` (decisión confirmada):
  `tool/pets/penguin/`, `test/tool/pets/penguin/penguin_sheet_test.dart`
  (validez, determinismo, assets al día y contraste ≥ 3:1 sobre las montañas
  del zorro) y `assets/pets/penguin/` (`pet.json`, `sheet.png`). Boceto sobre
  las montañas del zorro, aprobado antes de dibujar. Este diseño no lo repite.
- **El motor** es genérico y no sabe que es un pingüino:
  - Dominio (Dart puro): `PetSheetPlayer` elige fila y fotograma por tiempo,
    con entradas, salidas, reflejo y movimiento reducido.
  - Datos: `PetSheetRepository` lee el manifiesto y la lámina de los assets,
    comprueba el tamaño por la cabecera y la decodifica **a escala, una vez
    por sesión**, compartida por la vista y la vista previa.
  - UI (`lib/ui/pet/`): `SheetPetViewModel extends PetViewModel<PetSheetRow>`
    (cerebro, tristeza, sueño, cielo, tamaño, toque, temblor, «z» y
    movimiento reducido salen de la base) y `SheetPetView`,
    `SheetPetPainter`, `SheetPetPreviewPainter`.
- **Registro**: `BallThemeId.penguin` (tras `kitten`), una `PetEntry` en
  `Pets` tras el gato, `assets/pets/penguin/` en `pubspec.yaml`, y dos textos
  ES/EN en los ARB. Pantalla, selector y ajustes no cambian.
- **Un cambio pequeño en lo común**: el cerebro aprende sus gracias cuando
  la lámina termina de cargar (`PetBrain.teach`). Las otras cinco mascotas
  no cambian de comportamiento (mismo orden de `Random`).

### El problema que decide la forma: las gracias llegan tarde
`PetBrain` necesita sus gracias al construirse y `PetEntry.create` es
síncrono (lo llama `PetModels.of` al mostrar el tema), pero el manifiesto se
lee de los assets, que es asíncrono. Opciones:
- **Elegida — el cerebro aprende sus gracias después.** El ViewModel se crea
  al momento, como los demás, y arranca la carga. Hasta que llega la lámina
  el cerebro pasea sin gracias (el toque no hace nada y el temporizador se
  reprograma); también así se queda si la lámina falla: activo, triste y
  dormido funcionan igual y solo se ve el paisaje (criterio de la HU).
  Cambio en `lib/domain/pet/pet_brain.dart` (~10 líneas):
  - `gentleTrick` pasa a `T?`; el `assert` admite `tricks` vacío
    (`tricks.isEmpty == (gentleTrick == null)`, y si hay, al menos 2).
  - `void teach(List<T> tricks, T gentleTrick)`: las fija (mismo `assert`,
    `gentleTrick` dentro de `tricks`) y olvida `_lastTrick`.
  - Sin gracias: `tap` devuelve `false`, y al vencer el temporizador se
    vuelve a programar en vez de empezar una. Con gracias, el código y el
    consumo de `Random` son los de hoy.
  - `PetViewModel`: `required T? gentleTrick` y
    `@protected void teachTricks(List<T> tricks, T gentleTrick)`, que llama
    a `teach`.
- Rechazado: leer los manifiestos en `main()` antes de `runApp` y pasarlos a
  las mascotas (cambia `PetModelFactory`, y con él los constructores de las
  cinco mascotas, o deja un estado global que cada test tendría que
  precargar); declarar los nombres de las gracias en la `PetEntry` (duplica
  el manifiesto: la HU pide que baste con la lámina); «huecos» de gracia
  fijos (`0..3`) que se mapean a filas (con 2 o 3 gracias rompe «nunca dos
  veces seguidas»).

### Dominio: `lib/domain/pet_sheet/pet_sheet_player.dart`
`PetSheetPlayer` (una clase, Dart puro, sin `dart:ui`). Se crea con el
`PetSheetManifest` ya válido.

```dart
typedef PetSheetFrame = ({PetSheetRow row, int frame, bool mirrored});

class PetSheetPlayer {
  new(this._manifest);
  PetSheetFrame get current;
  /// En una fila de entrada o salida: el ViewModel no avanza por la pista
  /// ni acepta toques mientras tanto.
  bool get settling;
  /// En reposo en la postura de [activity], sin transición (al mostrarse).
  void settle(PetActivity activity);
  void advance(double dt, {required PetActivity activity, PetSheetRow? trick,
      required double trickProgress, required int facing,
      required bool reducedMotion});
}
```

**Posturas y transiciones.** Tres posturas de reposo: *de pie* (paseo y
gracias), *triste* y *dormido*. La postura que se quiere sale de
`activity`: `walking`/`trick` → de pie, `sad` → triste, `sleeping` →
dormido. Si la actual no es la querida, se pasa por una fila `once`:

| De → a | Fila | Sentido |
|---|---|---|
| de pie → triste | `sad-enter` | adelante |
| triste → de pie | `sad-exit` si existe; si no, `sad-enter` | adelante / atrás |
| de pie → dormido | `sleep-enter` | adelante |
| dormido → de pie | `sleep-enter` | atrás |
| triste ↔ dormido | por *de pie*: la salida de una y la entrada de la otra | encadenadas |

- **Cambio a mitad de transición** (p. ej. se apaga el micro mientras se
  despierta): la fila en curso se invierte **desde el fotograma en el que
  está** (`elapsed = total − elapsed`), sin salto. Al acabar una
  transición, si la postura querida sigue siendo otra, empieza la
  siguiente.
- **Gracia cortada por el aviso**: el cerebro ya está en `sad` y sin
  gracia; la postura actual es *de pie*, así que empieza `sad-enter` desde
  su fotograma 0 (criterio: «pasa directamente a `sad-enter`»). El corte
  del fotograma de la gracia al primero de `sad-enter` es el único salto
  admitido, como dice la HU.
- **Gracia → paseo**: sin fila de transición; la gracia acaba de pie (regla
  del formato) y sigue `walk` desde su fotograma 0. Igual al empezar una
  gracia: de `walk` al fotograma 0 de la gracia (de pie).

**Fotograma por tiempo.**
- Filas `loop` (`walk`, `walk-left`, `sad`, `sleep`): un reloj de fila en ms
  que se pone a 0 cada vez que cambia la fila mostrada; fotograma =
  el de `elapsed % total` recorriendo `durations` acumuladas (≤ 12, búsqueda
  lineal; sin tabla precalculada).
- Filas `once` de transición: el de `elapsed` (adelante) o `total − elapsed`
  (atrás), limitado al último fotograma; al pasar de `total` termina.
- **Gracias**: no llevan reloj propio, el fotograma sale de
  `trickProgress × total` del cerebro (así gracia y cerebro acaban a la vez,
  sin deriva). Limitado al último fotograma.
- **Mapa de gracias**: el tipo de gracia de `PetViewModel`/`PetBrain` es la
  propia `PetSheetRow` (`T = PetSheetRow`, identidad por instancia del
  manifiesto). `tricks` = filas con `PetSheetFormat.isTrick(state)` en el
  orden del manifiesto; `gentleTrick` = la de `gentle: true`;
  `trickSeconds(row)` = suma de `durations` / 1000.

**Reflejo.** Mirando a la izquierda (`facing == −1`): si existe `walk-left`,
el paseo usa esa fila sin reflejar; **todas las demás filas** (y `walk` si
no hay `walk-left`) se reflejan, como hacen las cinco mascotas al dibujarse
con `scale(facing, 1)`. Mirando a la derecha, nada se refleja.

**Movimiento reducido** (sistema o app): sin transiciones (si había una, se
abandona y queda en reposo en la postura querida). De pie y paseando:
primer fotograma de `idle`, quieto (el ViewModel ya avanza despacio con
`petReducedWalkSpeed`). Triste: primer fotograma de `sad`; dormido: primer
fotograma de `sleep` (por el formato son el final de sus entradas). La
gracia (solo la suave, la elige el cerebro) se reproduce con sus
duraciones: es la «gracia suave» de la HU.

`ponytail:` `idle` solo se usa por su primer fotograma: el cerebro nunca se
queda quieto con movimiento normal. Techo: un área tan estrecha que la
mascota no tiene pista «camina en el sitio». Mejora: con pista 0, `idle` en
bucle en vez de `walk` (una condición en el reproductor).

### Datos: `lib/data/repositories/pet_sheet_repository.dart`
`PetSheetRepository extends ChangeNotifier` (como `SettingsRepository`):
fuente de verdad de una lámina empaquetada.

```dart
typedef PetSheet = ({PetSheetManifest manifest, ui.Image image,
    int cellWidth, int cellHeight}); // celda decodificada, en px

class PetSheetRepository extends ChangeNotifier {
  new({required this.folder, AssetBundle? bundle}); // rootBundle por defecto
  final String folder;                 // 'assets/pets/penguin/'
  PetSheet? get sheet;                 // null mientras carga o si falló
  bool get failed;
  Future<void> load();                 // idempotente: una sola carga
  static const int maxTextureSide = 4096;
  static ({int width, int height}) decodedCell(PetSheetManifest manifest);
}
```

`load()` (la primera llamada; las siguientes devuelven el mismo `Future`):
1. `bundle.loadString('${folder}pet.json')` → `PetSheetManifest.parse`. Con
   problemas → fallo (se informan todos en el mensaje).
2. `bundle.load('$folder${manifest.image}')` →
   `ui.ImmutableBuffer.fromUint8List` →
   `ui.instantiateImageCodecWithSize(buffer, getTargetSize: …)`. En
   `getTargetSize(w, h)` (antes de decodificar) se compara `w × h` con
   `manifest.imageWidth × imageHeight`; si no cuadra, lanza (fallo sin
   decodificar nada). Si cuadra, devuelve
   `columns × decodedCell.width` por `rows × decodedCell.height`.
   (`instantiateImageCodecWithSize` en vez de `ImageDescriptor`, que usa la
   herramienta, porque es la API de tamaño destino documentada también en
   web; comprobarlo en el smoke test web.)
3. `codec.getNextFrame()` → `image`; se liberan codec y buffer. Guarda
   `sheet`, `notifyListeners()`.
4. Cualquier excepción: `failed = true`, `notifyListeners()` y
   `FlutterError.reportError(FlutterErrorDetails(library: 'pet sheets',
   context: ErrorDescription('while loading $folder'), …))`, igual que
   `SettingsRepository._report`: se ve en depuración y nunca cierra la app.

**Escala de decodificación** (`decodedCell`, función pura y probada con
números): `s = min(1, 4096 / imageWidth, 4096 / imageHeight)`;
`cellWidth = ⌊manifest.cellWidth × s⌋`, `cellHeight = ⌊cellHeight × s⌋`.
Las celdas quedan en píxeles enteros (el recorte de cada fotograma no cae
entre píxeles) y el margen de seguridad del formato (8 px, ≥ 7 px tras
escalar) evita que el filtrado mezcle celdas vecinas.
- Pingüino previsto (≤ 12 columnas × 10–11 filas de 384 × 416): ≈ 4092 ×
  3690–4059 px, **≈ 60–66 MB** decodificada, bajo el límite de textura de
  4096 px (GPUs modestas, WebGL en móvil). A tamaño completo serían 4608 ×
  4576 px ≈ 84 MB y pasaría del límite.
- No depende de la ventana: se decodifica una vez y no se repite al
  redimensionar ni al cruzar el punto de corte.
- `ponytail:` **memoria y nitidez**. La lámina decodificada vive toda la
  sesión desde que se elige el tema o se abre el selector (la HU pide
  decodificar una vez). Techo: ~66 MB por mascota de lámina; con varias
  mascotas de lámina abiertas en una sesión, se suman. Mejora: liberar la
  imagen al ocultar el tema (contar vistas como `PetViewModel.show/hide`) o
  decodificar al tamaño de la pantalla (`display.size × maxPetSize`). Y la
  celda de 416 px se amplía en pantallas densas (un móvil a tamaño grande
  pide ~1200 px): se ve suave, nunca pixelada. Mejora: celda de 512 (el
  máximo del formato) en mascotas futuras.

Sin disco ni red: solo `AssetBundle` (assets empaquetados); ningún nombre
contiene `File(` ni `fetch(` (grep de la CI). Sin validar píxeles en la app
(recorrer 60 MB en cada arranque): la validez de los píxeles la garantiza el
test de la lámina en CI; la app comprueba manifiesto y tamaño (nota de
HU-01).

Dónde vive la instancia: una por mascota de lámina, `static final` privada
en `Pets` (`PetSheetRepository(folder: 'assets/pets/penguin/')`). Es la
caché de un asset inmutable, como `rootBundle`: la comparten el ViewModel y
la vista previa del selector (que no recibe el ViewModel), y así se
decodifica una sola vez. Rechazado: un `Provider` (la vista previa es un
`CustomPainter` creado sin contexto, `preview({night})`); un `PetSheetLoader`
servicio aparte más el repositorio (dos clases para una llamada a
`AssetBundle`).

### ViewModel: `lib/ui/pet/view_models/sheet_pet_view_model.dart`
`SheetPetViewModel extends PetViewModel<PetSheetRow>`, constructor con los
cuatro de siempre más `required PetSheetRepository sheet`; pasa
`tricks: const [], gentleTrick: null` a la base. Escucha `sheet` y llama a
`sheet.load()`; cuando hay lámina (o si ya la había):
`teachTricks(trucos del manifiesto, la suave)`, crea su `PetSheetPlayer` y
lo asienta en la actividad actual (`settle`), sin animación.

| Gancho de `PetViewModel` | En la mascota de lámina |
|---|---|
| `aspectRatio` | `cellWidth / groundLine` del manifiesto (la caja de la mascota va de lo alto de la celda a la línea de suelo); antes de cargar, `defaultCellWidth / defaultCellHeight` (no se dibuja nada). |
| `maxLift` | `0`: todo, también el «saltito con giro», está dentro de la celda (regla del formato). |
| `trickSeconds(row)` | suma de `durations` / 1000. |
| `gait(dt)` | `0` mientras `player.settling` (no se desliza por la pista mientras se levanta o se despierta), si no `1`: velocidad media igual a las demás. |
| `blendPosture` | nada (las posturas están en la lámina). |
| `resetPosture` | `player?.settle(PetActivity.walking)`: de pie al momento, como las demás al mostrarse. |
| `tap(at)` | `false` si `player == null` o `player.settling`; si no, la base. |
| `advance(dt)` | `super.advance(dt)` y luego `player?.advance(dt, activity:, trick:, trickProgress:, facing:, reducedMotion:)`. El painter pinta después, en la fase de pintado del mismo fotograma. |

Lo que lee el painter, un registro (no una clase):

```dart
typedef SheetPetPose = ({ui.Image image, Rect source, Rect target,
    bool mirrored, int facing, double shake, double? snorePhase});
SheetPetPose? get pose; // null mientras carga o si falló: solo paisaje
```
- `source`: la celda `(frame, fila)` de la imagen decodificada,
  `Rect.fromLTWH(frame × cw, filaIndex × ch, cw, ch)` con `cw`, `ch` de
  `PetSheet`.
- `target`: `Rect.fromLTWH(petRect.left, petRect.top, petRect.width,
  petRect.height × cellHeight / groundLine)`: la línea de suelo cae en
  `petRect.bottom` (el suelo del área) y la franja de la celda bajo el suelo
  (transparente por el formato) queda fuera y la recorta el `ClipRRect` de
  `PetView`. Así se cumple «la misma regla de tamaño» (`petHeight`) y «cabe
  y sigue dentro» con los tests comunes.
- `shake` y `snorePhase` de la base (temblor y «z», quietas con movimiento
  reducido).

`ponytail:` la altura de la mascota es la de la celda hasta el suelo: si un
arte deja mucho aire arriba (para el saltito), se ve más pequeño que las
demás al mismo «Tamaño de la mascota». La skill dibuja la figura de pie
ocupando la celda como el gato (nota para el arte, abajo).

### Vistas: `lib/ui/pet/widgets/`
- `sheet_pet_view.dart` — `SheetPetView` (`StatelessWidget`): `viewModel`,
  `landscape` (`PetLandscape`) y `label`
  (`String Function(AppLocalizations)`); devuelve `PetView(viewModel,
  painter: SheetPetPainter(viewModel), landscape, label: label(l10n))`. Es
  la «vista propia» que exige `pets_test.dart` (`runtimeType` ≠ `PetView`).
- `sheet_pet_painter.dart` — `SheetPetPainter` (`repaint:
  viewModel.frame`, como `KittenPainter`). Con `pose == null` no pinta
  nada. Si no: `translate(shake, 0)`; si `mirrored`, reflejo sobre el
  centro de `target` (`translate`, `scale(−1, 1)`); `drawImageRect(image,
  source, target, Paint()..filterQuality = FilterQuality.medium)` —
  bilineal con mipmaps: suaviza al reducir y al ampliar sin el coste de
  `high` (bicúbico) en cada fotograma; las celdas en píxeles enteros y el
  margen evitan parpadeos entre fotogramas. Un `drawImageRect` por
  fotograma; `drawAtlas` no hace falta para un solo sprite.
  Las «z»: método privado `_paintSnore` con la forma y el movimiento de las
  del gato (dos «z», medio ciclo de desfase, se desvanecen), en
  coordenadas relativas a `petRect` (inicio en `0,8 × ancho` del lado al
  que mira, `0,55 × alto`; tamaño y trazo proporcionales a la altura), sin
  reflejar (una «z» reflejada se lee mal). Color: token nuevo
  `SheetPetColors.snore` (`lib/ui/core/theme/sheet_pet_colors.dart`, el
  mismo gris `0xFF8E8E93` que las cinco). No hay un dibujo de «z» común que
  reutilizar: cada mascota tiene el suyo privado; extraerlo ahora tocaría
  las cinco (fuera de alcance).
  `ponytail:` la «z» sale en un punto fijo de la caja. Techo: una mascota
  que duerma con la cabeza en otro sitio. Mejora: un campo opcional en el
  manifiesto (v1 ignora los desconocidos) con el ancla de las «z».
- `sheet_pet_preview_painter.dart` — `SheetPetPreviewPainter({required
  PetSheetRepository sheet, required PetLandscape landscape, double night =
  0})`, `super(repaint: sheet)`: paisaje (`LandscapePainter`, como
  `KittenPreviewPainter`) y, si hay lámina, el primer fotograma de `idle`
  centrado con la misma caja (0,8 del alto, suelo abajo); mientras carga,
  solo el paisaje (y se repinta solo al llegar). `shouldRepaint`: otra
  `night` u otra lámina. La `preview` de la entrada llama a `sheet.load()`
  (idempotente) al crear el painter, así el selector arranca la carga si el
  tema aún no se ha mostrado.

### Registro y textos
- `lib/domain/models/ball_theme_id.dart`: `penguin(isPet: true)` tras
  `kitten` (y el comentario).
- `lib/ui/pet/pets.dart`: `static final PetSheetRepository _penguinSheet` y
  la entrada tras el gato (`// Plan 010, HU-03`), con closures:
  `create: ({listening, alert, settings, random}) =>
  SheetPetViewModel(…, sheet: _penguinSheet)`;
  `view: ({viewModel, key}) => SheetPetView(viewModel, landscape:
  MountainScenery.landscape, label: (l10n) => l10n.penguinSemantics)`;
  `preview: ({night = 0}) => SheetPetPreviewPainter(sheet: _penguinSheet
  ..load(), landscape: MountainScenery.landscape, night: night)`.
  HU-04 solo cambia `landscape` en las dos closures. `ponytail:` closures en
  línea para una sola mascota de lámina; con la segunda, una función
  `sheetPet(id:, label:, semantics:, folder:, landscape:)` en el mismo
  fichero.
- `pubspec.yaml`: `- assets/pets/penguin/` (con comentario de licencia como
  los sonidos). Ojo: `contact-sheet.png` nunca se copia ahí (lo dice la
  skill).
- ARB (`app_es.arb`, `app_en.arb`): `themePenguin` «Pingüinito» / «Little
  penguin» y `penguinSemantics`.
- **De dónde sale cada texto**: los dos, de los ARB, **con el texto exacto
  del manifiesto** (un test los compara). Por qué: la etiqueta del selector
  y la del lector de pantalla se piden de forma síncrona
  (`PetEntry.label(l10n)`, `build` de la vista), antes de que el manifiesto
  haya cargado y también si falla; los ARB siguen el idioma de la app
  (`AppLanguage`, con EN de reserva) como el resto, y `pets_test.dart`
  comprueba los nombres con `AppLocalizationsEs/En`. El manifiesto sigue
  siendo el origen (lo escribe la skill); el test evita que se separen.
  Rechazado: leer `semantics` del manifiesto en la vista (la etiqueta
  cambiaría al terminar la carga y faltaría si falla).

### Notas para el arte (skill, paso 1 y 3)
- `id` `penguin`; nombres «Pingüinito» / «Little penguin»; gracias
  `trick-belly-slide`, `trick-flap`, `trick-wave` (`gentle`),
  `trick-hop-spin` (los fija el manifiesto). Celda 384 ×
  416, `groundLine` 392, colores en `tool/pets/penguin/`.
- La figura de pie ocupa la caja como el gato (de ~8 px bajo el margen
  superior al suelo, dejando sitio al saltito dentro de la celda): así su
  tamaño en pantalla casa con las demás.
- `walk` mira a la derecha y su ciclo avanza lo que la app lo mueve:
  ~0,6 alturas de mascota por segundo (`MotionTokens.petWalkSpeed`); con
  un ciclo de ~0,9 s, ~0,54 alturas por zancada completa, para que los pies
  no patinen. Sin `walk-left` (se refleja).
- Lo demás ya lo exige el formato: entradas que acaban en el primer
  fotograma de `sad`/`sleep`, gracias de pie a de pie, lágrimas pegadas,
  sin «z» ni temblor, ≤ 3 destellos/s.

### Tests (Test-First)
- **Reproductor** `test/domain/pet_sheet/pet_sheet_player_test.dart`
  (unit, manifiesto sintético en código, duraciones desiguales): fotograma
  por tiempo en `loop` (y que vuelve a 0) y en `once` (limitado al último);
  gracia por `trickProgress`; `walk` reflejado mirando a la izquierda y sin
  reflejar con `walk-left`; el resto de filas reflejadas a la izquierda;
  de pie → `sad-enter` → `sad`; salida con `sad-exit` y, sin ella,
  `sad-enter` al revés; dormir y despertar con `sleep-enter` adelante y
  atrás; gracia cortada → `sad-enter` desde 0; inversión a mitad desde el
  fotograma en curso; triste → dormido pasando por de pie; `settling`
  verdadero solo en transiciones; movimiento reducido: `idle` 0 al pasear,
  `sad` 0, `sleep` 0, sin transiciones (y abandona la que había), la gracia
  suave se reproduce; `settle`.
- **Cerebro** `test/domain/pet/pet_brain_test.dart` (ampliar): sin gracias
  pasea, `tap` → `false` y a los 40 s no ha hecho ninguna; tras `teach`,
  gracias sin repetir y la suave con movimiento reducido; los tests de
  siempre, igual (mismo `Random`).
- **Repositorio** `test/data/repositories/pet_sheet_repository_test.dart`:
  un `AssetBundle` en memoria (subclase de `CachingAssetBundle` con
  `load` sobre un mapa) con una lámina sintética pequeña exportada en el
  test (`PetSheetExporter.export` con un `PetSheetArt` de círculos 64 × 64,
  como en `pet_sheet_exporter_test.dart`; nada binario en el repo):
  carga → `sheet` con el manifiesto y una imagen del tamaño esperado,
  notifica una vez; dos `load()` leen el bundle una vez; `decodedCell` con
  números (escala 1 bajo 4096; 12 × 10 de 384 × 416 → 341 × 369; 12 × 12 →
  315 × 341; celdas enteras); fallos → `sheet == null`, `failed`, un error
  informado (capturado con `FlutterError.onError`) y ninguna excepción hacia
  fuera: manifiesto inválido, JSON roto, imagen que falta, imagen que no es
  PNG/WebP, tamaño que no cuadra (detectado antes de decodificar). Test
  plano (`test`, no `testWidgets`): la decodificación de `dart:ui` es
  asíncrona de verdad.
- **ViewModel** `test/ui/pet/sheet_pet_view_model_test.dart` (unit, el
  arnés de `kitten_view_model_test.dart` con el repositorio sobre la lámina
  sintética): antes de cargar, `pose == null`, pasea y `tap` → `false`;
  tras `await sheet.load()`, las gracias son las del manifiesto y duran la
  suma de sus duraciones; tocar → gracia y su fila; a la izquierda,
  `mirrored`; aviso → `sad-enter` → `sad`; al acabar, `petRect.left` no se
  mueve mientras sale (`gait` 0) y luego pasea; micro apagado → dormido con
  `snorePhase`; `target.bottom` = suelo + franja bajo el suelo a escala, y
  la línea de suelo en el suelo del área; `aspectRatio` =
  `cellWidth / groundLine`, `maxLift` 0; movimiento reducido → `idle` 0;
  lámina fallida → `pose` siempre `null`, triste y dormido funcionan.
- **Vista y painters** `test/ui/pet/sheet_pet_view_test.dart` (widget):
  mientras carga, el painter de la mascota no pinta nada
  (`paints..drawImageRect` no aparece) y el paisaje sí; con la lámina
  cargada (`tester.runAsync(sheet.load)`), un `drawImageRect` con
  `FilterQuality.medium` y, mirando a la izquierda, reflejado; dormido, la
  «z»; `Semantics` con el label dado y nada más (decorativa). Vista previa:
  solo paisaje sin lámina, con lámina el primer fotograma de `idle`; se
  repinta al cargar.
- **Comunes del registro** `test/ui/pet/pets_test.dart`: cubre al pingüino
  sin tests nuevos (orden, nombre único ES/EN, vista previa de día y de
  noche, ViewModel, pantalla). Un cambio de una línea en el `setUp` de «its
  view model»: `if (model is SheetPetViewModel) await model.sheet.load();`
  (las gracias llegan con la lámina), y
  `TestWidgetsFlutterBinding.ensureInitialized()` al principio de `main`
  (el `rootBundle` real en un `test` plano). Carga la lámina real una vez
  por isolate (caché estática).
- **Entrada del pingüino** `test/ui/pet/penguin_entry_test.dart`:
  `assets/pets/penguin/pet.json` por `rootBundle` se lee sin problemas; los
  ARB `themePenguin`/`penguinSemantics` ES y EN son iguales a `name` y
  `semantics` del manifiesto; el pingüino va justo tras el gato en `Pets`;
  la carga real termina con `sheet` y celdas ≤ 4096 / columnas.
- **La lámina y su contraste**: `test/tool/pets/penguin/penguin_sheet_test.dart`
  (lo escribe la skill): válida, determinista, assets al día, y silueta
  (`outline`, `body` de `PenguinSheetColors`) ≥ 3:1 contra los colores de
  `MountainScenery` de día, en la noche al dormir y de noche (decisión
  confirmada). HU-04 lo amplía a la banquisa.
- **Integración** `integration_test/penguin_theme_test.dart`: copia de
  `kitten_theme_test.dart` con `BallThemeId.penguin` y
  `SheetPetPainter`; tras abrir la pantalla, espera (bombeando, máx. 5 s) a
  `pose != null`; aviso → triste mientras suena → feliz tras 1 s de calma;
  toque → gracia; micro apagado → dormido y noche. Corre en el job
  `integration` (todo `integration_test/`).
- **Capturas y rendimiento**: los tests existentes con
  `--dart-define=NOISYCLASS_PET=penguin` (`pet_screenshots_test.dart`,
  `pet_performance_test.dart`): capturas claro/oscuro de feliz, cada
  gracia, triste y dormido, y percentiles de fotograma en profile (Android
  de gama media y Chrome) en el PR. Si las capturas salen sin pingüino, el
  test espera a la lámina como el de integración (cambio de pocas líneas,
  genérico: espera a `sheet` si el modelo es `SheetPetViewModel`).
- **Las otras cinco**: sus tests, sin cambios, en verde (el cambio del
  cerebro no altera su `Random`).

### Rendimiento y memoria
- Por fotograma: un `drawImageRect` en su `RepaintBoundary` (el de
  `PetView`), y el reproductor recorre ≤ 12 duraciones. Ni widgets
  reconstruidos ni asignaciones grandes; el paisaje no se repinta (capas de
  `PetView`).
- La decodificación va en el hilo de E/S del motor, no en el de UI: el
  primer fotograma del tema no se bloquea (se ve el paisaje).
- Memoria: ~60–66 MB de textura para el pingüino, una vez por sesión
  (`ponytail:` arriba). Tamaño del PNG en el paquete: lo da la skill; se
  anota en el PR (afecta a la descarga web).

### Documentación
- README: «The "Little penguin" theme (plan 010, HU-03)» (qué hace; que es
  una mascota de lámina; sobre las montañas hasta HU-04) y, en «Adding a
  pet», el camino de lámina: assets + `pubspec.yaml` + `BallThemeId` +
  entrada con `SheetPetViewModel` + ARB.
- `docs/pet-sheet-v1.md`: sección corta «How the app plays a sheet»
  (escala de decodificación ≤ 4096 px por lado, todas las filas reflejadas
  a la izquierda salvo `walk-left`, transiciones encadenadas por de pie e
  invertidas a mitad, movimiento reducido, «z» en un punto fijo, solo
  `idle[0]`).
- Skill `crear-mascota`: una línea que nombra `tool/pets/penguin/` como
  ejemplo (nota de HU-02).
- `ASSETS_LICENSES.md`: la entrada del pingüino (la escribe la skill).

### Cambio tras la revisión del PR #40 (usuario, 2026-12-12)
Flutter web descodifica la imagen entera antes de pedir el tamaño
reducido (`instantiateImageCodecWithSize`), así que una lámina de
4608 × 4160 no se libraba del límite de textura en web. El usuario eligió
**tope en el formato**: `PetSheetFormat.maxImageSide` = 4096 (el lector
rechaza un manifiesto cuya lámina pase de 4096 px por lado), celda por
defecto **312 × 338** (1,625 × la de Codex: la lámina más grande, 12 × 12,
cabe), `groundLine` 318 en el gato y el pingüino. El repositorio ya no
escala ni guarda tamaños de celda: descodifica la lámina a su tamaño. El
pingüino se dibuja en 384 × 416 y se escala a 312/384 (lámina
3744 × 3380, ~0,93 MB). Lo de «escala ≤ 4096» y «4608 × 4160» que sigue
en este plan queda sustituido por esto.

### Decisiones confirmadas (usuario, 2026-12-12)
- **El cerebro aprende sus gracias tarde** (`PetBrain.teach`), como propone
  este plan; descartado precargar los manifiestos en `main()`.
- **Memoria frente a nitidez**: se decodifica a ≤ 4096 px por lado
  (~60–66 MB) y se mantiene la sesión.
- **Reflejo**: a la izquierda se reflejan todas las filas (salvo
  `walk-left`), como las mascotas dibujadas en código; se añade a
  `docs/pet-sheet-v1.md`.
- **Boceto del pingüino** aprobado el 2026-12-12 con el lomo pizarra muy
  claro `#BCCBE6` (opción B: el lomo cumple ≥ 3:1 por sí solo); gracias
  `trick-belly-slide`, `trick-flap`, `trick-wave` (suave) y
  `trick-hop-spin`.

## HU-04 — Banquisa polar (NOISY-53)

### Resumen
- Una `LandscapeScenery` más, como los tejados del gato (plan 009, HU-02)
  y el bambú del panda (plan 008, HU-02): `IceFloeScenery` con su paleta.
  **No cambian** `LandscapePalette`, `LandscapePainter`, las capas
  (`LandscapeLayer`), `PetView`, `SheetPetView`, `SheetPetPainter` ni
  `SheetPetPreviewPainter`: el cielo (sol y luna con cara, nubes,
  estrellas), el día y la noche por modo, la noche al dormir (tope
  `FoxLandscapeColors.sleepNight`), el fundido y el cielo quieto con
  movimiento reducido ya los da el pintor común.
- **Registro**: en `lib/ui/pet/pets.dart` la entrada del pingüino cambia
  `MountainScenery.landscape` por `IceFloeScenery.landscape` en `view` y en
  `preview` (y su comentario). Nada más del motor de láminas.
- **Decisión del Handoff (agua e icebergs)**: sí necesitan colores propios
  fuera de `LandscapePalette`, pero solo cuatro: el mar, sus brillos, la
  cara en sombra de los icebergs y el borde del hielo. Van en
  `IceFloePalette extends LandscapeDetails`. La cara iluminada de los
  icebergs y la nieve de las montañas usan `snow` (es el mismo hielo). Todo
  está quieto: ni olas, ni brillos que se muevan, ni reflejos.
- **El arte del pingüino no cambia** (aprobado en HU-03). Los colores de la
  banquisa están elegidos para que su silueta llegue a ≥ 3:1 en reposo y,
  además, **durante todo el fundido** (calculado abajo), cosa que el gato no
  consigue.

### Ficheros
Nuevos (uno por clase):
- `lib/ui/core/theme/ice_floe_palette.dart` — `IceFloePalette extends
  LandscapeDetails` (`sea`, `glint`, `icebergShade`, `iceEdge`), con
  `lerpTo` como `RooftopsPalette` (devuelve `this` en 0 y `other` en 1).
- `lib/ui/core/theme/penguin_landscape_colors.dart` —
  `abstract final class PenguinLandscapeColors` con `day` y `night`
  (`LandscapePalette`, tabla abajo). Comentario como el del gato: decorativo,
  lo que se lee encima va sobre cristal (probado), tope de la noche al
  dormir el del zorro.
- `lib/ui/penguin/widgets/ice_floe_scenery.dart` — `IceFloeScenery extends
  LandscapeScenery` con `static const PetLandscape landscape =
  PetLandscape(scenery: IceFloeScenery(), day: PenguinLandscapeColors.day,
  night: PenguinLandscapeColors.night)`. Carpeta nueva `lib/ui/penguin/`:
  cada paisaje vive en la carpeta de su mascota (`kitten/`, `panda/`,
  `fox/`…); `lib/ui/pet/widgets/` es la maquinaria común.
- `test/ui/core/theme/penguin_landscape_colors_test.dart`.
- `test/ui/penguin/ice_floe_scenery_test.dart`.

Cambiados:
- `lib/ui/pet/pets.dart` (dos `landscape:` y el comentario de la entrada).
- `test/tool/pets/penguin/penguin_sheet_test.dart`: el test de contraste
  pasa a la banquisa (abajo).
- `tool/pets/penguin/penguin_sheet_colors.dart`: solo el comentario
  («sobre la banquisa» en vez de «sobre las montañas del zorro»); ningún
  color cambia, la lámina no se vuelve a exportar.
- `test/ui/pet/penguin_entry_test.dart`: el paisaje de la vista, de la
  vista previa y de la pantalla principal.
- `ASSETS_LICENSES.md`, `README.md`.

### La escena (`IceFloeScenery`)
Coordenadas de la escena (`LandscapeLayout`: ancha 800 × 450, alta
360 × 640). La mascota apoya siempre en el borde inferior del área, así que
el témpano es la franja de abajo, como el muro del gato y el prado del
zorro: no se toca `PetViewModel` ni `PetView`.

De atrás adelante, **capa a capa en todas las copias** (`starts`), como los
tejados, para que una copia nunca tape a su vecina:

1. **Montañas lejanas** (`far`): una cresta de picos con
   `LandscapeScenery.tiled` (picos = puntos finales de las curvas, así
   salen puntiagudos; valles = controles), que empieza y acaba a la misma
   altura 1 unidad fuera de los lados. **Nieve** (`snow`) en cada pico:
   triángulo con el borde de abajo en zigzag, pintado con
   `clipPath` sobre la cresta, así nunca sobresale de la ladera sea cual sea
   su pendiente. Pálidas y pequeñas.
2. **Montañas cercanas** (`mid`): otra cresta igual, más grande (picos más
   anchos, nieve más honda) y más oscura que la lejana: «más grandes y
   nítidas las de delante» por tamaño y contraste, sin color de sombra
   (pregunta 2).
3. **Mar** (`sea`): un rectángulo desde el horizonte hasta abajo en cada
   copia (`start − 1` a `start + ancho + 1`); tapa el pie de las montañas,
   así la orilla lejana es una recta.
4. **Brillos del mar** (`glint`): unas rayitas horizontales de punta redonda
   (trazo ~3), en sitios fijos, entre el horizonte y el témpano, lejos de
   los icebergs. Quietas.
5. **Icebergs**: una forma facetada (puntos normalizados del boceto)
   escalada por iceberg (`x`, línea de flotación, ancho, alto); cara
   iluminada en `snow` y la faceta derecha en `icebergShade`. Dentro de la
   escena (nunca cruzan los lados) y con la base en el agua.
6. **Témpano**: una cresta suave (`LandscapeScenery.tiled`) pintada en
   `iceEdge` y la misma desplazada `_edge` (~6) hacia abajo en `meadow`:
   queda una franja de borde lejano, como `wallEdge` del muro. Unas grietas
   cortas (`iceEdge`, trazo ~2,5) en sitios fijos (pregunta 3).

Ninguna forma cruza los lados de la escena salvo las crestas y bandas, que
empiezan y acaban a la misma altura: se repite sin costuras y sin pintar
vecinas (lección del bambú). El sol se pinta encima (pintor común).

Números de partida (los definitivos, del boceto aprobado, como en los
otros paisajes):

| | ancha 800 × 450 | alta 360 × 640 |
|---|---|---|
| picos lejanos | y 175–230, 4–5 picos | y 360–420, 2–3 picos |
| picos cercanos | y 215–265, 3–4 picos | y 410–450, 2 picos |
| horizonte (mar) | y 300 | y 480 |
| icebergs | 3: grande (x ~560, flotación ~345, 120 × 70), pequeño (x ~150, ~330, 60 × 34), diminuto (x ~330, ~318, 30 × 16) | 2: (x ~250, ~530, 90 × 54), (x ~80, ~505, 34 × 20) |
| témpano (borde) | y 372–388 | y 572–588 |

Datos como en los tejados: `typedef _Floe = ({...})` con `far`, `farCaps`,
`near`, `nearCaps`, `horizon`, `glints`, `icebergs`, `floe`, `cracks`;
`const _Floe _wide` y `_tall`. Sin clases nuevas aparte de la escena.

### Paleta (`PenguinLandscapeColors`)
Cielo, sol, luna, nubes y estrellas: **los del zorro** (test, como el gato).
Sin flores: `flower` = `flowerCentre` = `meadow` (como el gato y el panda).

| | día | noche |
|---|---|---|
| `far` (montañas lejanas) | #D7DEF3 | #41427A |
| `snow` (nieve, cara iluminada de los icebergs) | #FFFFFF | #A9B3D6 |
| `mid` (montañas cercanas) | #A9C0E4 | #2B3866 |
| `meadow` (témpano) | #EEF4FB | #56658F |
| `sea` | #8CC0E6 | #1B2C55 |
| `glint` | #DDF0FC | #4A6596 |
| `icebergShade` | #C4D8EF | #6E7BA6 |
| `iceEdge` (borde del témpano, grietas) | #CADDF1 | #3A4872 |

Calculado (WCAG, como `test/helpers/contrast.dart`; pingüino: contorno
`#1E2640`, L 0,020; lomo `#BCCBE6`, L 0,591):
- **Silueta ≥ 3:1** (el mayor de contorno y lomo). El contorno llega a 3:1
  sobre todo color con L ≥ 0,161 y el lomo sobre todo color con L ≤ 0,164:
  los dos rangos se solapan, así que ningún color puede caer en medio. Por
  eso pasa también en el fundido, no solo en reposo.

  | | día | noche al dormir (0,8) | noche |
  |---|---|---|---|
  | `far` | 11,11 (contorno) | 3,54 (lomo) | 5,61 (lomo) |
  | `snow` | 14,93 (c) | 8,45 (c) | 7,19 (c) |
  | `mid` | 8,07 (c) | 4,58 (l) | 6,89 (l) |
  | `meadow` | 13,49 (c) | 3,88 (c) | 3,51 (l) |
  | `sea` | 7,68 (c) | 5,47 (l) | 8,34 (l) |
  | `glint` | 12,76 (c) | 3,76 (c) | 3,57 (l) |
  | `icebergShade` | 10,25 (c) | 4,56 (c) | 3,59 (c) |
  | `iceEdge` | 10,75 (c) | 3,49 (l) | 5,46 (l) |

  Peor caso con el cielo común: 3,32 (`skyBottom`, noche al dormir) y 3,45
  (nubes, noche). En todo el fundido (0–1, cada 1 %): mínimo 3,02 (nubes
  del cielo común, ~94 %) y 3,02 en la escena (`mid`, ~59 %). De día el
  lomo y la barriga casi se funden con el hielo (lomo/témpano 1,48:1): la
  silueta la lleva el contorno (13,49:1), como se previó (pregunta 1).
- **Cristal del aviso, de los avisos del micro y del panel de ajustes**
  (los tres son `GlassSurface`: `glass` sobre la escena; el mismo test que
  los otros paisajes cubre los tres), peor color de la escena:
  - Claro, día: texto principal 18,56, secundario 5,22, icono rojo 4,76
    (sobre `sea`).
  - Claro, noche al dormir 0,8 (peor punto del fundido 5–100 %):
    principal 15,07, secundario 4,57, rojo 3,86 (sobre `sea`; el cielo
    común da lo mismo, 4,57 en `skyTop`).
  - Oscuro, noche: principal 9,34, secundario 4,84, rojo 3,31 (sobre la
    luna, común a todas); en la escena 11,30 / 5,63 / 4,00 (`snow`).
- De noche la luna es lo más claro (L 0,88; la nieve 0,46).

Los números se recalculan en los tests: si el boceto cambia un color, el
test decide.

### Rendimiento, movimiento y accesibilidad
- Nada de la escena se mueve: la capa `hills` solo se repinta al cambiar la
  noche (capas de `PetView`); un `clipPath` por capa de montañas y unas
  decenas de caminos, como los tejados. Sin `FlashMeter` nuevo: no hay nada
  nuevo que destelle (el mar y el hielo están quietos).
- Decorativo: ninguna `Semantics` nueva (la etiqueta del pingüino es la de
  `SheetPetView`).
- Nada tapa al pingüino: el paisaje está debajo de `PetView`.

### Tests (Test-First)
- `test/ui/core/theme/penguin_landscape_colors_test.dart` (como el del
  gato): colores del boceto aprobado; sin flores (`flower`,
  `flowerCentre` = `meadow`); el mismo cielo que el zorro; `lerp` de
  `IceFloePalette` a medias y `same` en 0 y 1; de noche la luna es lo más
  claro; cristal AA (texto principal y secundario 4,5:1, rojo 3:1) sobre
  cada color, de día, de noche y en la noche al dormir del 5 al 100 %.
- `test/tool/pets/penguin/penguin_sheet_test.dart`: el test de contraste
  pasa a `PenguinLandscapeColors` con **todos** los colores (detalles
  incluidos) y en **todo el fundido** (`t` de 0 a 1 cada 0,05, más
  `sleepNight`), no solo en reposo. El título deja de decir «fox
  mountains».
- `test/ui/penguin/ice_floe_scenery_test.dart` (píxeles con
  `test/helpers/landscape_pixels.dart`, `layers: {hills}`): ancha y alta,
  día y noche: montaña lejana, su nieve, montaña cercana, su nieve, mar,
  un brillo, un iceberg (cara iluminada y sombra), borde del témpano,
  témpano y una grieta; **el témpano ocupa la franja de abajo de lado a
  lado** (fila y 440 en la ancha, 630 en la alta, en varios x: `meadow` o
  `iceEdge`), así el pingüino apoya en hielo; la nieve no sobresale de la
  ladera (un píxel justo fuera de un pico es cielo/transparente); muy ancha
  (2400 × 450) y vertical de dos copias (600 × 640) sin costuras
  (`alike`, 8/255); noche al dormir en el tema claro (`meadow` y `sea` a
  `sleepNight`); repinta solo con otro paisaje; a medias del fundido, cada
  color a medias.
- `test/ui/pet/penguin_entry_test.dart`: la vista (`SheetPetView`) y la
  vista previa (`SheetPetPreviewPainter`) del registro usan
  `IceFloeScenery.landscape`; y un `testWidgets` por modo (claro → `day`,
  oscuro → `night`) con la pantalla principal en el tema pingüino: los
  tres `LandscapePainter` con la banquisa y su paleta (como
  `kitten_view_test.dart`).
- Sin cambios y en verde: `pets_test.dart` (vista previa de día y noche,
  pantalla principal), `sheet_pet_view_test.dart` (usa las montañas como
  paisaje cualquiera), `theme_picker_test.dart`, los de las otras cinco.
- Integración (`qa-agent`): capturas con `pet_screenshots_test.dart` y fps
  con `pet_performance_test.dart` (`NOISYCLASS_PET=penguin`): claro y
  oscuro; feliz, triste y dormido; Android de gama media y Chrome.

### Documentación y licencias
- `ASSETS_LICENSES.md`: «Polar ice floe of the penguin (no files: drawn at
  run time)», como los tejados (autor, `ice_floe_scenery.dart` con
  `PenguinLandscapeColors`, boceto y fecha, formas simples, GPL-3.0).
- `README.md`: en «The "Little penguin" theme», que pasea por su banquisa
  (quitar «on the mountains until HU-04»).
- Este plan: fecha de aprobación del boceto y ajustes al programar.

### Rechazado
- Campos de mar e iceberg en `LandscapePalette`: los otros cinco paisajes
  cargarían colores que no usan.
- Un color propio para la cara iluminada de los icebergs: es `snow`.
- Mar con olas o brillos que se mueven, reflejos de los icebergs, auroras:
  fuera de alcance (y riesgo de destellos).
- Nieve con forma calculada por pendiente: el `clipPath` sobre la cresta lo
  resuelve con un triángulo.
- Sacar la nieve del zorro a `LandscapeScenery`: la del zorro es redonda y
  esta puntiaguda; no hay nada que compartir.
- La escena en `lib/ui/pet/widgets/`: esa carpeta es lo común.

### Decisiones confirmadas (usuario, 2026-12-12)
Boceto aprobado el 2026-12-12 («Apruebo el boceto con las decisiones
recomendadas»): https://claude.ai/artifact/DoEiCYmRD2B4qezF7kZGWV
(`build/landscape_sketches/ice_floe/sketch.html`). Coordenadas de partida
del boceto: las de la tabla de arriba (picos, horizonte, icebergs,
témpano), con la mascota de pie al fondo del área.
1. **Témpano pálido de día** (#EEF4FB): se queda; lo separa el contorno.
2. **Sin ladera en sombra** en las montañas cercanas (sin `mountainShade`).
3. **Grietas quietas** en el témpano: 3 en la ancha y 2 en la alta.
