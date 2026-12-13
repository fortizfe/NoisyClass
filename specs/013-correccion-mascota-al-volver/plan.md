# Plan 013 — Corrección: la mascota se pinta al volver: diseño técnico

HUs: `.hu/013-correccion-mascota-al-volver/` · Jira: épica NOISY-66.
Tareas: `tasks.md`. Causa investigada y reproducida: README del plan,
sección «Causa». Sin `design.md`: nada visible cambia (ni tokens, ni
estados, ni movimiento, ni accesibilidad).

## HU-01 — La mascota se vuelve a pintar al elegirla de nuevo (NOISY-67)

### Resumen
`PetSheetRepository` lee `pet.json` **una sola vez** en su vida y guarda el
manifest; `release()` sigue liberando solo la imagen. Al volver a cargar,
la lámina trae una imagen nueva y **el mismo** `PetSheetManifest` (y las
mismas `PetSheetRow`), así que el `PetSheetPlayer` que conserva
`SheetPetViewModel` sigue encontrando su fila con `indexOf`. Un solo
fichero de `lib/` cambia; `SheetPetViewModel`, `PetModels`, `Pets` y
`MainScreen` no.

### Respuestas al Handoff de la HU
| Pregunta | Decisión |
|---|---|
| Cómo conserva el repositorio el manifest sin cambiar su API pública | **Un campo privado perezoso con el futuro de la lectura**: `late final Future<PetSheetManifest> _manifest = _readManifest();`. `_readManifest()` es el bloque de hoy que lee y valida `pet.json` (y lanza `FormatException` con los `issues`), movido tal cual fuera de `_decodeNow()`; `_decodeNow()` empieza con `final manifest = await _manifest;` y sigue igual (imagen, tamaño, `_live`). El inicializador de un `late final` se evalúa una vez, en el primer acceso, venga de `load()` o de `loadPreview()`: los dos caminos pasan por `_decodeNow()` y comparten el mismo futuro, también si se piden a la vez (un `PetSheetManifest? _manifest` con `??=` tras un `await` podría leerlo dos veces y quedarse con el segundo). API pública intacta: `sheet`, `preview`, `failed`, `load`, `loadPreview`, `release`, `liveSheets`, `mostLiveSheets`, `resetCounts`. |
| Dónde vive el test de widget A → B → A y con qué láminas | **Fichero nuevo `test/ui/main/main_screen_pet_return_test.dart`**, sobre la `MainScreen` real con `pumpApp(pets: …)`: dos `SheetPetViewModel` dados por el test para `BallThemeId.fox` (A) y `BallThemeId.bunny` (B), cada uno sobre **su propio** `PetSheetRepository` de la lámina sintética (`SamplePetSheet.repository()`, dos instancias: dos bundles en memoria, nada de los assets reales ni de los repositorios estáticos de `Pets`). Se cambia de tema con `settings.update(… themeId …)`, como `main_screen_alert_test.dart`. Así pasa por lo que falla de verdad: `AnimatedSwitcher` → la vista de A se desmonta → `hide()` → `release()`; volver → `show()` → `load()`. Fichero propio y no dentro de `main_screen_test.dart` (ya grande) ni de `main_screen_alert_test.dart` (es del aviso). |

### Decisión 1 — El arreglo, en el repositorio
```dart
// lib/data/repositories/pet_sheet_repository.dart (solo esto cambia)

/// Its manifest, read and checked once in its life, by whichever comes
/// first, [load] or [loadPreview]: a sheet loaded again after [release]
/// brings a new image and the same manifest, so whoever keeps its rows
/// (the pet's player) still finds them (plan 013).
late final Future<PetSheetManifest> _manifest = _readManifest();

Future<PetSheetManifest> _readManifest() async {
  final parsed = PetSheetManifest.parse(
    await _bundle.loadString('${folder}pet.json', cache: false),
  );
  return parsed.manifest ?? (throw FormatException(parsed.issues.join('; ')));
}

Future<PetSheet> _decodeNow() async {
  final manifest = await _manifest;
  // … igual que hoy: imagen, tamaño contra el manifest, _live / _most.
}
```
- Actualizar el comentario de la clase: «`release` frees the image; the
  manifest is read once and kept».
- **Errores**: un `pet.json` roto deja el futuro con error; cada `load()` /
  `loadPreview()` lo vuelve a lanzar dentro de `_guarded` → `failed`,
  `FlutterError.reportError` y aviso a los oyentes, como hoy. Hoy `load()`
  tampoco reintenta tras fallar (`_loading` se queda puesto), así que no se
  pierde ningún reintento. Una imagen que falla no toca el manifest.
- **Memoria**: el manifest son unos pocos objetos Dart (filas y
  duraciones); la imagen (~50 MB) sigue liberándose igual. Los contadores
  `liveSheets` / `mostLiveSheets` no cambian.

### Rechazadas (una línea cada una)
- `==`/`hashCode` en `PetSheetRow`: descartado por el usuario; arreglaría
  `indexOf` pero deja dos manifests vivos y el player apuntando al viejo.
- Rehacer el player (y los trucos) en cada carga: descartado por el
  usuario; perdería la postura y el truco en curso, y toca el view model.
- `PetSheetManifest? _manifest` con `??=`: carrera si `load` y
  `loadPreview` leen a la vez (el `??=` asigna tras el `await`).
- Leer el manifest en el constructor: lo leería para mascotas que nunca se
  muestran y obliga a gestionar un error fuera de `_guarded`.
- Integration test nuevo: el widget test sobre `MainScreen` ya recorre el
  camino entero (`AnimatedSwitcher`, show/hide, release/load); decisión del
  usuario.

### Estrategia de tests (Test-First: todos en rojo antes del arreglo)
**Unit — `test/data/repositories/pet_sheet_repository_memory_test.dart`**
(junto a «released, the sheet is gone; asked again, it loads again»):
1. *Released and loaded again: a new image, the same manifest*:
   `load()` → guardar `sheet`; `release()`; `load()` →
   `identical(after.manifest, before.manifest)` es `true` e
   `identical(after.image, before.image)` es `false`; `liveSheets == 1`.
   Rojo hoy (manifest nuevo).
2. *The manifest read for the preview is the one the sheet keeps*:
   `loadPreview()` → `load()` → `identical(sheet.manifest,
   preview.manifest)`. Rojo hoy.
3. *Asked for its sheet and its preview at once: one manifest*:
   `Future.wait([load(), loadPreview()])` → los dos manifests
   `identical`; `mostLiveSheets <= 2`. Protege contra la carrera.
4. Los de memoria del plan 011 de este fichero siguen sin tocar y en verde.

(`MemoryAssetBundle.loads` cuenta solo `load`, no `loadString`: no se usa
para contar lecturas de `pet.json`; basta `identical`. Sin cambios en el
fake.)

**Unit — `test/ui/pet/sheet_pet_view_model_test.dart`**
5. Reforzar «… shown again, it loads it again and plays on»: antes de
   ocultar, guardar `pose.source`; tras `show()` + `load()`, comprobar
   `pose.source.top >= 0`, que la celda queda dentro de la imagen
   (`(Offset.zero & Size(image.width, image.height))` contiene
   `pose.source`) y que la fila recortada es la de antes
   (`pose.source.top == antes.top`, el player no ha cambiado de estado:
   sin `advance` entre medias). Rojo hoy (`Rect.fromLTRB(0, -64, 64, 0)`).
   El `tap` del final ya comprueba que los trucos siguen; añadir tras él un
   `advance` corto y la misma comprobación de «dentro de la imagen» (fila
   de truco).
6. Nuevo, en el mismo grupo: *hidden and shown again while its sheet
   loads* — `show()`, `load()` sin esperar, `hide()`, `show()`, esperar →
   `pose` dentro de la imagen. Cubre el criterio de cambios rápidos.
7. Nuevo: *shown again while sad and while asleep* — tras volver, con el
   micrófono apagado (`listening.toggleMicrophone()` + `advance`) la fila
   recortada es la de `sleep`/`sleep-enter` del manifest
   (`manifest.rows[source.top ~/ 64].state` empieza por `sleep`), y con un
   aviso activo la de `sad`/`sad-enter`. Reusar los helpers del fichero
   para provocar el aviso; si no los hay, solo el de dormir (el de triste lo
   cubre el widget test, criterio 4 de la HU).

**Widget — `test/ui/main/main_screen_pet_return_test.dart` (nuevo)**
- Montaje: `pumpApp(tester, const MainScreen(), …, pets: {fox: a, bunny:
  b})`, con `a`/`b` = `SheetPetViewModel(…, random: math.Random(1), sheet:
  …)` sobre dos `SamplePetSheet.repository()` creados dentro de
  `tester.runAsync` (exportar la lámina sintética usa el motor). El test
  dispone `a` y `b` y los repositorios (`addTearDown`).
- Esperar una lámina: el `load()` lo arranca la vista dentro de la zona
  falsa; esperar con un bucle acotado
  `for (var i = 0; i < 200 && repo.sheet == null; i++) { await
  tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds:
  5))); await tester.pump(); }` en un helper local `untilLoaded`. Para
  cambiar de tema: `settings.update(copyWith(themeId: …))` y `pump` más
  allá de `MotionTokens.themeSwapOut + themeSwapIn` (la vista saliente se
  desmonta y libera su lámina).
- «Pinta su pose»: helper `expectDrawn(model)`: `model.pose` no es nulo y
  su `source` está dentro de `Offset.zero & Size(image.width,
  image.height)`; y hay un `CustomPaint` cuyo `painter` es un
  `SheetPetPainter` de ese view model en el árbol.
- Casos:
  1. A → B → A, en `compactSize` y `expandedSize` (bucle): A se pinta.
     Rojo hoy.
  2. A → B → A → B → A: las dos se pintan cada vez que vuelven.
  3. Vuelta a A y toque en su `petRect.center` (`tester.tapAt` sobre el
     área de juego o `a.tap` directo si la geometría lo complica): hace un
     truco y la pose sigue dentro de la lámina.
  4. Vuelta a A con aviso activo (como `shout` de
     `main_screen_alert_test.dart`, con `FakeClock`) y con el micrófono
     apagado: se pinta (pose dentro de la lámina).
  5. Vuelta a A con `disableAnimations: true`: se pinta.
  6. Vuelta a A en compacto y después `tester.view.physicalSize` a
     expandido (cruza 840): se pinta; la etiqueta semántica de la mascota
     (`find.bySemanticsLabel` con la de `foxSemantics` en EN) sigue ahí.
- Memoria: al final de 1 y 2, `PetSheetRepository.mostLiveSheets <= 2`
  (con `resetCounts` en `setUp`).

**Lo que no se testea de nuevo**: los 60 fps (el arreglo quita trabajo: no
se vuelve a parsear el JSON; se comprueba a mano en profile en la prueba
manual del DoD); la lámina que falla (ya cubierta en
`pet_sheet_repository_test.dart` y `sheet_pet_view_model_test.dart`; el
camino del error no cambia, solo se mueve de función).

### Ficheros
| Fichero | Cambio |
|---|---|
| `lib/data/repositories/pet_sheet_repository.dart` | `_manifest` (`late final` perezoso) + `_readManifest()`; `_decodeNow()` lo espera; comentario de la clase. |
| `test/data/repositories/pet_sheet_repository_memory_test.dart` | Tests 1–3. |
| `test/ui/pet/sheet_pet_view_model_test.dart` | Test 5 reforzado, 6 y 7 nuevos. |
| `test/ui/main/main_screen_pet_return_test.dart` | Nuevo: widget A → B → A. |

Sin cambios en ARB, tokens, `pubspec.yaml`, plataformas, CI ni
`ASSETS_LICENSES.md`. Sin red ni disco (las láminas siguen siendo assets).

### ponytail
- El manifest vive lo que vive su repositorio (los repositorios de `Pets`
  son estáticos: toda la vida de la app). Techo: unos KB por mascota de
  lámina, despreciable frente a una imagen. Sin camino de mejora necesario.
- Sigue en pie la nota de `Pets` (repositorios estáticos junto al
  registro; techo de dos láminas enteras); este plan no la paga ni la
  empeora.
