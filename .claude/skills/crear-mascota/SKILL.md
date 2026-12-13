---
name: crear-mascota
description: Crea una mascota nueva de NoisyClass como lámina «NoisyClass Pet Sheet v1», dibujada en código y exportada — recoge cómo es, prepara un boceto animado (cada estado, de día y de noche, sobre su paisaje) y espera su aprobación, escribe su dibujo en tool/pets/, exporta y valida la lámina, revisa la hoja de contacto, añade su licencia y deja todo listo para un PR. Úsala cuando se pida crear, diseñar o añadir una mascota o un animal nuevo («crea una mascota pingüino», «quiero una mascota nueva», «create a pet»), y también para rehacer en lámina una mascota que hoy se dibuja en código, en modo sustituir («sustituye el conejo», «pasa el panda a lámina»), o para rediseñar una mascota que ya sale de su lámina, en modo rehacer («rehaz el Zorrito», «diseña un zorrito nuevo», «mejora la perspectiva del gato»). Cuida la perspectiva lateral (perfil coherente). No genera mascotas con IA, no las dibuja a mano, no importa láminas ajenas ni copia mascotas de otros productos, y no registra la mascota en la app.
argument-hint: "[animal o descripción de la mascota]"
---

# Crear una mascota de NoisyClass en lámina

Creas una mascota nueva para NoisyClass como **lámina** (una imagen con
todos los fotogramas y su `pet.json`), dibujada en código y exportada con
las herramientas del repositorio. El resultado queda listo para un PR, con
el mismo cuidado que las mascotas actuales (zorro, conejo, elefante, panda y
gato): kawaii, accesible y sin sorpresas para quien revisa.

## Dos modos
- **Mascota nueva** (por defecto): un animal que aún no está en la app.
- **Sustituir una mascota existente**: rehacer en lámina una mascota de
  `lib/ui/pet/pets.dart` que hoy se dibuja en código (su entrada no usa
  `SheetPetViewModel`). Se conserva su identidad (animal, `id`, nombres
  ES/EN y paisaje) y se rediseña todo lo demás. Entras en este modo cuando
  te piden rehacer, sustituir o pasar a lámina una mascota que ya existe, y
  lo dices al empezar: «Modo sustituir: <Nombre>».

- **Rehacer una lámina**: rediseñar una mascota que ya sale de su lámina
  (su entrada de `Pets` usa `SheetPetViewModel` y su dibujo está en
  `tool/pets/<id>/`). Se conserva lo mismo que al sustituir (animal, `id`,
  nombres ES/EN y paisaje) y se rediseña todo lo demás, reescribiendo su
  dibujo en `tool/pets/<id>/` y su lámina en `assets/pets/<id>/`. Entras en
  este modo cuando te piden rehacer, rediseñar o mejorar una mascota que ya
  sale de su lámina, y lo dices al empezar: «Modo rehacer: <Nombre>», con lo
  que no convence de la actual (p. ej. la perspectiva lateral).

Desde el plan 011 (HU-07) todas las mascotas salen de su lámina, así que lo
normal es rehacer; sustituir queda para una mascota que alguien vuelva a
dibujar en código.

Cada paso indica lo que cambia en modo sustituir y en modo rehacer. Lo que
no se indica es igual en todos.

## Antes de empezar

- Lee entera la especificación del formato:
  [`docs/pet-sheet-v1.md`](../../../docs/pet-sheet-v1.md). Es la verdad
  sobre estados, filas, celda, línea de suelo, margen y reglas de dibujo.
  Esta skill **no repite sus números**: si dudas, vuelve a ella.
- Lee `CLAUDE.md` (perfil del proyecto, reglas de red, privacidad y
  licencias).
- Herramientas que ya existen y no se tocan: `tool/pet_sheet/`
  (`PetSheetArt`, `PetSheetExporter.export` y `exportTo`,
  `checkPetSheet`, `decodePetSheet`), `PetSheetValidator`
  (`lib/domain/pet_sheet/`) y `test/helpers/contrast.dart`.

### Qué no hace (dilo antes de empezar y no lo hagas)
- Generar la mascota con IA o a partir de imágenes generadas.
- Dibujarla a mano o calcar un dibujo.
- Importar una lámina ajena (de Codex o de cualquier otro sitio).
- Copiar o imitar una mascota, personaje o marca de otro producto.
- Registrar la mascota en la app (`pubspec.yaml`, `BallThemeId`, `Pets`,
  ARB): eso lo hace la HU del tema de la mascota.
- En modo sustituir, cambiar la entrada de `Pets` o borrar el dibujo en
  código de `lib/`: también es de la HU de la mascota.

Si te piden algo de esta lista, explica que queda fuera de la skill y
ofrece el camino que sí cubre: una mascota propia dibujada en código.

## Reglas en todos los pasos
- Estilo kawaii como las otras mascotas: cabeza grande, ojos redondos con
  brillo, mejillas, formas redondeadas y contorno oscuro y suave.
- Arte propio dibujado en código; nada de imágenes, fuentes ni dibujos de
  terceros.
- Sin red: ni el código ni el boceto cargan nada de fuera.
- Nunca más de 3 destellos por segundo: ninguna zona grande alterna claro y
  oscuro más rápido (parpadear los ojos no cuenta).
- Textos en ES y EN.
- Silueta con contraste ≥ 3:1 sobre su paisaje, de día, de noche y en la
  noche al dormir.
- Boceto aprobado por el usuario **antes** de escribir código de dibujo.
- Test-First (`test-first`): el test de la mascota primero, en rojo.
- Perspectiva lateral coherente (sección siguiente).

## Perspectiva lateral
La mascota se ve **de perfil mirando a la derecha** en casi todas las
filas, y es donde más se nota un dibujo flojo. Antes del boceto, elige una
vista y mantenla en todo el cuerpo:
- **Perfil puro**: un ojo visible, el hocico o pico sale del contorno de la
  cabeza como una sola forma, una mejilla.
- **Tres cuartos**: el ojo lejano asoma más pequeño **detrás** del puente
  del hocico (tapado en parte, no flotando al lado), y el cuerpo también se
  gira: se ve algo del pecho. Una cara de frente sobre un cuerpo de perfil
  no vale.

Y en las dos:
- **Cabeza unida al cuerpo**: un cuello o la cabeza solapando el pecho; no
  un círculo apoyado sobre un óvalo. El hocico es parte del contorno de la
  cabeza (un solo trazado), no un óvalo pegado.
- **Orejas en profundidad**: la lejana detrás y desplazada hacia atrás,
  asomando por detrás de la cercana; nunca dos orejas simétricas como de
  frente.
- **Patas por pares, cerca y lejos**: el par delantero bajo el pecho y el
  trasero bajo la grupa, con un **hueco claro entre los dos pares**. La
  pata lejana va **pegada a su compañera cercana** y solo asoma un poco
  por un lado (unos 12–16 px), un tono más oscura y tapada en parte por el
  cuerpo; no la separes para que «se vea entera»: las cuatro acaban en
  fila india. Muslo o codo que nazca del cuerpo. Nunca cuatro palitos
  iguales en fila. Todas apoyadas en la línea de suelo (dentro de su
  tolerancia).
- **Al andar**: cada pata dobla la rodilla al levantarse y se ve en el
  aire en al menos dos fotogramas (si no, el paso va a tirones); el orden
  de las patas, el del animal (p. ej. el elefante: trasera cercana,
  delantera cercana, trasera lejana, delantera lejana). En un bucle
  siempre queda algún pie en el suelo.
- **Orden de dibujo**: lado lejano (oreja, patas, cola si va detrás) →
  cuerpo → cabeza → lado cercano.
- **Giros**: no aplastes la figura en horizontal (queda una raya de
  cartón). Si una gracia gira, pasa por posturas dibujadas (perfil, tres
  cuartos, de frente o de espaldas, el otro perfil), o elige una gracia que
  no gire.
- **Silueta**: rellena de un solo color, la postura de pie se reconoce como
  el animal de perfil (cabeza, hocico, orejas, lomo, cola, cuatro patas).

## Pasos

### 1. Recoger cómo es
Necesitas, y preguntas solo lo que falte (una ronda, con opciones
concretas; no inventes gracias ni el carácter de la mascota):
- Animal y colores (cuerpo, contorno, detalles). Si los describen con
  palabras, propón tú los hex; si para llegar al contraste de la silueta
  hay que aclarar u oscurecer alguno, dilo en el boceto con el porqué.
- Cómo pasea (p. ej. a saltitos, balanceándose).
- De 2 a 4 gracias, y cuál es la **suave**: tranquila, sin saltos ni
  giros, porque es la única con movimiento reducido.
- Nombre en ES y EN (para el selector) y texto del lector de pantalla en
  ES y EN, con la idea de las demás: «Un … pasea por el paisaje. El nivel
  de ruido se lee en el medidor.» Si no lo dan, propónlo así y que lo
  confirmen.
- `id` en inglés (el patrón está en la especificación), que no choque con
  ningún valor de `BallThemeId`.
- El paisaje en el que andará: uno de `lib/ui/core/theme/*_landscape_colors.dart`
  (las montañas del zorro si aún no tiene el suyo).

Comprueba en `lib/ui/pet/pets.dart` que no repites animal ni nombre.

**En modo sustituir**, no preguntes lo que se conserva y fíjalo así:
- Animal: el de la mascota.
- `id`: el nombre de su valor de `BallThemeId` (p. ej. `fox`), para que el
  tema que cada docente tiene guardado siga funcionando.
- Nombres ES/EN: los de su clave `theme<Id>` en `lib/l10n/app_es.arb` y
  `app_en.arb`.
- Paisaje: el que pinta hoy su vista (`lib/ui/<id>/widgets/*_scenery.dart`)
  con sus `*_landscape_colors.dart`.

Pregunta solo los colores, el paseo, las gracias (y cuál es la suave) y el
texto del lector de pantalla. Da como punto de partida lo que tiene hoy (sus
colores en `lib/ui/core/theme/`, sus gracias en `lib/domain/<id>/` y su
etiqueta en el ARB), pero el usuario puede cambiarlo todo. La comprobación
de duplicados no cuenta la propia mascota que se sustituye, pero sí todas
las demás.

**En modo rehacer**, igual que al sustituir, pero el paisaje es el de su
entrada en `Pets` y el punto de partida sale de su lámina: los colores de
`tool/pets/<id>/<id>_sheet_colors.dart`, las filas y gracias de
`assets/pets/<id>/pet.json` y su texto del lector. Pregunta también qué
no convence de la actual y propón la vista (perfil puro o tres cuartos,
sección «Perspectiva lateral»).

### 2. Boceto, y esperar la aprobación
Escribe un HTML autocontenido en `build/pet_sketches/<id>/sketch.html`
(SVG o `<canvas>`, CSS y JS en línea, nada externo). Lo escribes tú, a mano
o con un script de usar y tirar fuera del repo. Debe mostrar:
- Cabecera con nombres ES/EN, `id` y las muestras de color con su hex. Para
  la silueta (contorno y cuerpo), su peor contraste sobre el paisaje
  (fórmula WCAG en el propio JS) de día, en la noche al dormir y de noche.
- **Cada fila prevista de la lámina** (los estados de la especificación,
  con la gracia suave marcada), animada con sus fotogramas y duraciones
  previstos, y debajo su tira de fotogramas quietos. Es el borrador de
  `rows` del manifiesto.
- Cada fila sobre el paisaje en el que andará (simplificado, con sus
  colores reales), de día y de noche; las filas de dormir también sobre la
  noche al dormir. La mascota apoyada en la línea de suelo y al tamaño de
  las otras mascotas en el área (la celda se escala a la altura de la
  mascota, «Tamaño de la mascota»).
- El paseo cruzando de izquierda a derecha y vuelta, reflejado como hará la
  app; la imagen fija del movimiento reducido (primer fotograma de `idle`);
  y las «z» y el temblor del aviso aparte, rotulados «los pone la app».
- Respeta `prefers-reduced-motion` (todo quieto en su primer fotograma).
- **En modo sustituir**, la mascota actual al lado, rotulada «Ahora», para
  comparar. Sácala sin añadir nada al repositorio: un test de usar y tirar
  en `build/pet_sketches/<id>/current_test.dart` que pinta su
  `<Id>PreviewPainter` (de día y de noche, si los distingue) en un
  `PictureRecorder` a 2× y guarda el PNG con `toByteData(format: png)` en
  `build/pet_sketches/<id>/current.png`. Ejecútalo con
  `flutter test build/pet_sketches/<id>/current_test.dart` e incrusta el PNG
  en el HTML como `data:` en base64 (nada externo).
- **En modo rehacer**, también «Ahora» al lado, pero sale de su lámina:
  exporta la actual con su test y `--dart-define=PET_SHEET_OUT=build/pet_sheets/<id>-current`
  e incrusta esa `contact-sheet.png` (o las celdas de `idle` y `walk`
  recortadas) en base64.
- La postura de pie en grande, junto a su silueta rellena de un color, y
  las vistas que use un giro si lo hay, para revisar la perspectiva lateral.

Enséñalo donde el usuario pueda verlo: en el lienzo de bocetos del
proyecto si la sesión puede publicar un artefacto; si no, da la ruta del
fichero para abrirlo en el navegador. **Para aquí** y pide la aprobación
explícita. Si cambia algo, rehaz el boceto y vuelve a pedirla. Sin
aprobación no se escribe nada en `tool/`, `test/`, `assets/` ni
`ASSETS_LICENSES.md`.

### 3. Dibujar en código
Lee antes uno de los dibujos de lámina actuales
(`tool/pets/<pet>/<pet>_sheet_art.dart`, p. ej. el zorro, el conejo o el
elefante) para el estilo, y aplica `flutter-design`, `apple-design` y
`animate` a posturas y tiempos. Para la perspectiva lateral, reutiliza el
muñeco 3D de `tool/pet_sheet/rig/` (`RigPoint`, `RigHead`, `RigView`,
`RigPainter`): esferas y cápsulas giradas y proyectadas, con un contorno
por grupo y las partes de lejos a cerca; en el boceto, la misma idea en
JS (`build/pet_sketches/fox/rig.js` y siguientes, si existen). Ficheros de una mascota (nada en `lib/`):

| Fichero | Qué |
|---|---|
| `test/tool/pets/<id>/<id>_sheet_test.dart` | su test; primero, en rojo |
| `tool/pets/<id>/<id>_sheet_colors.dart` | `abstract final class <Id>SheetColors`: los colores del boceto, con `outline` y `body` para la silueta |
| `tool/pets/<id>/<id>_sheet_art.dart` | `class <Id>SheetArt implements PetSheetArt`: su `manifest` y `paint(canvas, state, frame)` |
| `assets/pets/<id>/pet.json`, `sheet.png` | la lámina validada (paso 4) |

- Una clase por fichero. Las posturas son funciones privadas o registros;
  si hace falta una clase de postura, va en `tool/pets/<id>/<id>_sheet_pose.dart`.
- **Posturas deterministas**: `paint` depende solo de `(state, frame)`, sin
  `Random`, relojes ni estado. Cada postura sale de `t = frame / frames`.
  En las filas en bucle, `t` recorre un periodo completo sin repetir el
  primer fotograma, para que el bucle cierre sin salto. Las filas que se
  reproducen una vez enlazan los estados sin salto (la especificación,
  sección 4): las gracias y `sad-enter` y `sleep-enter` empiezan en la
  postura de pie de `idle`; las gracias acaban en ella, `sad-enter` en el
  primer fotograma de `sad` y `sleep-enter` en el primero de `sleep`;
  `sad-exit`, si la hay, va del primer fotograma de `sad` a la postura de
  pie. El primer y el último fotograma, siempre en el suelo.
- Un objeto que la mascota saca y usa en una gracia (como el ovillo del
  gato o una flor) cuenta como parte de la figura: dentro de la celda, con
  el mismo trazo y sin salirse del margen. No son objetos los efectos
  sueltos (polvo, chispas, líneas de velocidad), que no van.
- Celda por defecto de la especificación (312 × 338) y línea de suelo en
  318, como el gato y el pingüino, salvo que la mascota necesite otra cosa.
  La lámina entera no pasa de 4096 px por lado (el validador la rechaza).
- Sus colores van en `tool/pets/<id>/`, no en `lib/ui/core/theme/`: la
  regla de tokens es del código de la app, y la app no dibuja la mascota,
  solo lee su lámina.
- Ejemplo de `PetSheetArt`: el de `test/tool/pet_sheet/pet_sheet_exporter_test.dart`
  y `tool/pets/penguin/`, el pingüino (plan 010, HU-03).
- **En modo rehacer**, los ficheros ya existen: reescribe los de
  `tool/pets/<id>/` (borra los que el nuevo dibujo no use) y cambia primero
  el test para lo que pide el nuevo diseño (nuevas gracias, suave, textos),
  en rojo. La lámina de `assets/pets/<id>/` se sobrescribe en el paso 4.

El test (patrón de `test/tool/pets/kitten/kitten_sheet_test.dart`, con
`const String _out = String.fromEnvironment('PET_SHEET_OUT');`) comprueba:
1. **Forma**: los estados obligatorios y las gracias pedidas, en ese orden;
   una sola suave, la pedida; los nombres ES/EN pedidos.
2. **Válida**: si `_out` no está vacío, primero `PetSheetExporter.exportTo(art, _out)`
   (para que la hoja de contacto muestre lo que falle); luego
   `PetSheetExporter.export(art).issues` vacío, y también tras
   `PetSheetValidator.check(art.manifest, await decodePetSheet(sheetPng))`.
3. **Determinista**: dos `export` dan los mismos píxeles.
4. **Lo versionado está al día**: `assets/pets/<id>/pet.json` es igual,
   carácter a carácter, a `export.manifestJson`, y
   `checkPetSheet('assets/pets/<id>/pet.json')` no da problemas.
5. **Contraste de la silueta**: para `t` en
   `[0, FoxLandscapeColors.sleepNight, 1]`, sobre
   `LandscapePalette.lerp(day, night, t)` de su paisaje, cada color que
   pinta el paisaje cumple `max(contrast(outline, c), contrast(body, c)) ≥ 3`.
   Los colores: `skyTop`, `skyBottom`, `orb`, `cloud`, `far`, `snow`,
   `mid` y `meadow` de la `LandscapePalette`, más los detalles grandes del
   paisaje si tiene (los que su `*_landscape_colors_test.dart` comprueba
   para su mascota, como los tejados del gato).

### 4. Exportar y validar
```bash
# Exporta a build/ (lámina, manifiesto y hoja de contacto) y valida:
flutter test test/tool/pets/<id>/<id>_sheet_test.dart \
  --dart-define=PET_SHEET_OUT=build/pet_sheets/<id>
# Tras revisar la hoja de contacto (paso 5), lo que va en el repo:
mkdir -p assets/pets/<id>
cp build/pet_sheets/<id>/pet.json build/pet_sheets/<id>/sheet.png assets/pets/<id>/
# Y otra vez sin --dart-define, como la CI: todo en verde.
flutter test test/tool/pets/<id>/<id>_sheet_test.dart
```
Si hay problemas, corrige el dibujo y repite. Nunca se cambia el
validador ni la especificación para que una mascota pase.

### 5. Revisar la hoja de contacto
Abre `build/pet_sheets/<id>/contact-sheet.png` y míralo con esta lista:
- La misma mascota y la misma escala en todas las filas.
- Los pies sobre la línea roja (solo despegan en medio de las filas que se
  reproducen una vez, si la postura lo pide).
- Las gracias empiezan y acaban de pie; `sad-enter` acaba como empieza
  `sad`, y `sleep-enter` como empieza `sleep`.
- `walk` se lee hacia la derecha y su bucle no salta al volver al primer
  fotograma.
- Las gracias se distinguen entre sí.
- Nada toca el borde de la celda.
- Sin «z», temblor, sombras, polvo, destellos ni texto.
- Perspectiva lateral (sección «Perspectiva lateral»): la misma vista en
  cabeza y cuerpo, orejas y patas en profundidad (por pares, con hueco
  entre el par trasero y el delantero, no en fila india), el paso en
  `walk` sin tirones, y ningún fotograma aplastado en una raya.

Si algo falla, vuelve al paso 3.

### 6. Licencia
**En modo sustituir**, la mascota ya tiene una entrada de arte («… art,
theme "…" (no files: drawn at run time)»). Sustitúyela en su sitio, sin
duplicarla, por la de la plantilla de abajo, y añade al final de `Author:`
«It replaces the earlier code-drawn art of plan NNN, HU-NN.», con el plan y
la HU de su comentario `<!-- … -->` (el zorro solo tiene `HU-13`: es el plan
001). Ese comentario se cambia por `<!-- plan NNN, HU-NN -->` de la HU que
sustituye a la mascota, y su cierre, por `<!-- /plan NNN -->` si lo tiene.
La entrada de su paisaje no se toca.

**En modo rehacer**, su entrada «… art, pet sheet» ya existe: reescríbela
en su sitio con la plantilla de abajo (fecha y descripción nuevas) y
termina `Author:` con «It replaces the earlier sheet of plan NNN, HU-NN.»,
con el plan y la HU de su comentario, que pasa a ser el de la HU que la
rehace. Una sola entrada por mascota.

Añade su entrada en `ASSETS_LICENSES.md`, sección «Images», entre
comentarios `<!-- plan NNN, HU-NN -->` como las demás:

```markdown
### <Name EN> art, pet sheet (`assets/pets/<id>/`)
- Author: NoisyClass project (own work), drawn in code by
  [`tool/pets/<id>/<id>_sheet_art.dart`](tool/pets/<id>/<id>_sheet_art.dart)
  with the colours of `<Id>SheetColors`, from the sketch the user approved
  on <fecha>: <descripción breve>. No image, font, icon set or third-party
  drawing is used or traced.
- Licence: GPL-3.0 (same licence as the repository, see [`LICENSE`](LICENSE)).
- Created: <fecha>.
```

### 7. Comprobar y resumir
- `dart format lib test integration_test tool`
- `flutter analyze --fatal-infos --fatal-warnings`
- El test de la mascota en verde.

Termina con un resumen:
- los ficheros creados;
- la salida del validador (sin problemas, o la lista);
- la ruta de la hoja de contacto, para adjuntarla al PR;
- dónde está el boceto aprobado y su fecha;
- y que la mascota **no está registrada en la app**: eso lo hace la HU de
  su tema (declarar `assets/pets/<id>/` en `pubspec.yaml`, `BallThemeId`,
  `Pets` y los textos ARB).
- **En modo sustituir**, en lugar de lo anterior: la app sigue mostrando la
  mascota dibujada en código hasta que la HU de la mascota declare
  `assets/pets/<id>/` en `pubspec.yaml`, pase su entrada de `Pets` a
  `SheetPetViewModel` (como el pingüino) y borre su dibujo, painter,
  preview, vista, ViewModel y gracias de `lib/` con sus tests. Su
  `BallThemeId`, su nombre (`theme<Id>`) y su paisaje se quedan. Si el
  texto del lector de pantalla ha cambiado, la HU también actualiza
  `<id>Semantics` en `app_es.arb` y `app_en.arb`, porque la app lo lee de
  ahí y no del `pet.json` (como `l10n.penguinSemantics`).
- **En modo rehacer**: la app ya lee `assets/pets/<id>/`, así que muestra
  la mascota nueva en cuanto se fusiona el PR, sin tocar `lib/`. Solo si ha
  cambiado el texto del lector de pantalla hay que actualizar
  `<id>Semantics` en los ARB.
