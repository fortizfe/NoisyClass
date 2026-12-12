# HU-04 — Conejito rediseñado en lámina
Plan: [README](README.md) · Jira: [NOISY-58](https://fortizfe.atlassian.net/browse/NOISY-58) · Prioridad: P2 · Puntos: 5 · Labels: temas, animación, láminas, conejito
Clientes: web, macOS, Windows, Linux, Android, iOS

## Contexto y valor
El Conejito (plan 003) se dibuja en código dentro de la app. Esta HU
lo rehace con la skill `crear-mascota` en modo sustituir (HU-02): un diseño
nuevo, aprobado en un boceto, que la app reproduce desde su lámina con el
motor del Pingüinito. El docente sigue teniendo su «Conejito» en
el prado con zanahorias, más cuidado, y el proyecto se queda con un motor de mascotas
menos.

## Historias
- Como docente quiero que el tema «Conejito» siga ahí con su nombre y su
  paisaje tras el cambio, para no tener que volver a elegirlo.
- Como alumno quiero ver al Conejito rediseñado paseando, haciendo gracias,
  poniéndose triste con el ruido y durmiendo, como hasta ahora.
- Como desarrollador quiero que el Conejito salga de su lámina y que su
  código de dibujo desaparezca de `lib/`, para mantener un único motor.

## Criterios de aceptación

### Boceto y creación con la skill
- **Dado** esta HU, **cuando** empieza, **entonces** el Conejito se rehace
  con `crear-mascota` en modo sustituir: el usuario aprueba su boceto nuevo
  (cada estado, de día y de noche, sobre el prado con zanahorias, con la mascota actual
  al lado) antes de dibujarlo, y su lámina pasa el validador.
- **Dado** el boceto aprobado, **cuando** se dibuja, **entonces** el arte va
  en `tool/pets/bunny/`, la lámina y su `pet.json` en
  `assets/pets/bunny/` y su test en `test/tool/pets/bunny/`.

### En la app
- **Dado** el selector, **cuando** lo abro, **entonces** «Conejito» (ES) /
  «Little bunny» (EN) sigue en «Mascotas», en el mismo lugar, con su vista
  previa nueva salida de la lámina (de día o de noche según el modo).
- **Dado** un docente que tenía guardado el tema Conejito, **cuando**
  actualiza la app, **entonces** sigue con el Conejito, ahora desde su lámina
  (el `BallThemeId.bunny` no cambia).
- **Dado** el tema Conejito, **cuando** está activo, **entonces** pasea
  sobre el prado con zanahorias (`meadow_scenery`, sin cambios), con el cielo vivo común.
- **Dado** la app escuchando, **cuando** pasa el tiempo, hay aviso o el
  micro se apaga, **entonces** el Conejito pasea, hace sus gracias (cada
  20–40 s o al tocarlo, sin repetir), se pone triste con el aviso (y sale
  tras 1 s bajo el umbral) y duerme con las «z» de la app, como el
  Pingüinito.
- **Dado** el tema Conejito, **cuando** abro ajustes, **entonces** siguen
  «Tamaño de la mascota» y «Fondo animado», compartidos.
- **Dado** que la lámina no se puede cargar, **cuando** se elige el tema,
  **entonces** se ve el paisaje sin mascota, como el pingüino.
- **Dado** que hoy el conejo pasea a saltos (`lib/domain/bunny/bunny_hops.dart`), **cuando** pasa a lámina, **entonces** su forma de pasear la decide el boceto y la lógica de saltos de `lib/domain/bunny/` se borra.

### Limpieza
- **Dado** esta HU fusionada, **cuando** se busca en `lib/`, **entonces** no
  quedan el dibujo, el painter, el preview painter, la vista, el ViewModel
  ni la pose del Conejito (`lib/ui/bunny/`, salvo `meadow_scenery`), ni
  sus gracias en `lib/domain/bunny/`, ni sus tests.
- **Dado** `ASSETS_LICENSES.md`, **cuando** se completa la HU, **entonces**
  la entrada del Conejito describe el arte de su lámina y no la del dibujo
  anterior.

### Memoria de las láminas (tarea añadida tras la revisión del PR #44)
Cada lámina de 3744 × 3380 ocupa unos 50 MB al decodificarse y hoy no se
libera nunca (caché estática en `Pets`). Con el zorro por defecto y el
pingüino, abrir el selector ya deja unos 100 MB; con las seis mascotas en
lámina serían unos 300 MB.
- **Dado** el selector de temas abierto, **cuando** muestra las vistas
  previas de las mascotas en lámina, **entonces** cada vista previa usa solo
  la imagen de la mascota quieta (el primer fotograma de `idle`, a su
  tamaño de tarjeta), sin guardar la lámina entera: para recortarla se
  decodifica una lámina cada vez y se libera enseguida, así que nunca hay
  más de dos decodificadas a la vez (la de la mascota en pantalla y la que
  se recorta), como pide la Definition of Done. Ajustado tras la revisión
  del PR #45.
- **Dado** el selector cerrado, **cuando** la mascota elegida es de lámina,
  **entonces** solo su lámina queda decodificada en memoria; las demás se
  liberan (o no se llegan a cargar).
- **Dado** que cambio de tema a otra mascota de lámina, **cuando** se carga
  la nueva, **entonces** la anterior se libera y nunca hay más de dos
  láminas enteras decodificadas a la vez.
- **Dado** el cambio, **cuando** se mide, **entonces** un test lo comprueba
  (láminas cargadas tras abrir y cerrar el selector, y tras cambiar de
  tema) y el PR da la memoria antes y después.

### Movimiento reducido, accesibilidad y rendimiento
- **Dado** el movimiento reducido (del sistema o de la app), **cuando** el
  Conejito está feliz, **entonces** avanza despacio con su imagen fija y su
  única gracia es la suave; triste y dormido quedan en un fotograma fijo.
- **Dado** un lector de pantalla, **cuando** llega al área, **entonces** la
  trata como decorativa, con la etiqueta ES/EN del manifiesto.
- **Dado** el Conejito sobre el prado con zanahorias en claro, en oscuro y en la noche
  al dormir, **cuando** lo veo, **entonces** su silueta destaca a ≥ 3:1
  (test sobre su lámina).
- **Dado** cualquier animación, **cuando** se mueve, **entonces** nunca hay
  más de 3 destellos por segundo.
- **Dado** el Conejito en cualquier estado, **cuando** mido en profile,
  **entonces** se mantienen 60 fps en un Android de gama media y en Chrome.
- **Dado** las demás mascotas, **cuando** se fusiona la HU, **entonces** se
  comportan igual y sus tests siguen en verde.

## Dependencias
Bloqueada por: HU-03 (cambios en `pets.dart` y tests comunes). · Bloquea a: HU-05.

## Decisiones confirmadas
- Rediseño libre con la skill; se mantienen el animal, el id, los nombres
  ES/EN y el paisaje. — fuente: usuario (2026-12-12)
- Se borra su código de dibujo y pasa a `SheetPetViewModel`/`SheetPetView`.
  — fuente: usuario (2026-12-12)
- Colores, paseo, gracias (y la suave) y texto del lector de pantalla se
  deciden en el boceto. — fuente: usuario (2026-12-12, rediseño libre)

- La memoria de las láminas (vistas previas con la imagen quieta y liberar
  las láminas que no son del tema elegido) se resuelve en esta HU, antes de
  la tercera lámina. — fuente: usuario (2026-12-12, tras la revisión del
  PR #44)
- Buenas prácticas iguales que el plan 010; sin sonidos propios. — fuente:
  usuario (2026-12-12)

## Buenas prácticas exigidas
- Tests: Test-First (`test-first`).
  - El test de su lámina (forma, válida, determinista, versionada al día y
    contraste), primero y en rojo.
  - Los tests comunes del registro cubren selector, ajustes y vista; se
    borran los tests propios del dibujo en código.
  - La integración aviso → triste → feliz con el micro falso
    (`NOISYCLASS_PET=bunny`).
- Diseño: `flutter-architecture`, `flutter-design`, `apple-design`,
  `animate`. SOLID, KISS y YAGNI; sin nada propio de la mascota en `lib/`
  salvo su paisaje.
- Accesibilidad: WCAG 2.1 AA, movimiento reducido, ≤ 3 destellos/s.
- Seguridad y privacidad: sin red ni disco; la lámina va como asset.
- Licencias: el arte nuevo, en `ASSETS_LICENSES.md`.
- Rendimiento: 60 fps en profile.
- Documentación: README (mascotas) y `specs/`.
- Jira: rama y título del PR con la clave de esta HU.

## Definition of Done
- [ ] Boceto aprobado por el usuario antes de dibujar
- [ ] Lámina creada con `crear-mascota` (modo sustituir); pasa el validador
- [ ] Registrado con `SheetPetViewModel`; código de dibujo y gracias borrados de `lib/`
- [ ] Tema guardado conservado (`BallThemeId.bunny`)
- [ ] Todos los criterios Given/When/Then pasan con tests automatizados
- [ ] Capturas en el PR (claro y oscuro; feliz, cada gracia, triste y dormido), hoja de contacto y medida de fps
- [ ] `ASSETS_LICENSES.md` actualizado
- [ ] Memoria de las láminas: vistas previas sin la lámina entera, como mucho dos láminas decodificadas, con su test y la medida en el PR
- [ ] Revisión de `reviewer-agent`; CI en verde; tarjeta de Jira en «Listo» tras el merge

## Fuera de alcance
- Rediseñar el prado con zanahorias.
- Sonidos propios.
- Las demás mascotas (sus propias HUs).

## Handoff
`architect-agent` debe decidir:
- Qué se queda en `lib/ui/bunny/` (solo el paisaje) y si el paisaje se
  mueve de carpeta al quedarse sola.
- Cómo pasa su entrada de `Pets` a `SheetPetViewModel` sin tocar el
  selector ni los ajustes.
- Cómo se obtiene la imagen quieta de la vista previa (recortar la celda de
  `idle` al cargar o en el exportador) y quién libera las láminas
  (`PetSheetRepository`, el registro o `AppDependencies`), según la vía
  de mejora anotada en `lib/ui/pet/pets.dart`.

