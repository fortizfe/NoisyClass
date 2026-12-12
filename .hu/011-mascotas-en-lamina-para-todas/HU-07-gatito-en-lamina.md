# HU-07 — Gatito rediseñado en lámina
Plan: [README](README.md) · Jira: [NOISY-61](https://fortizfe.atlassian.net/browse/NOISY-61) · Prioridad: P2 · Puntos: 5 · Labels: temas, animación, láminas, gatito
Clientes: web, macOS, Windows, Linux, Android, iOS

## Contexto y valor
El Gatito (plan 009) se dibuja en código dentro de la app. Esta HU
lo rehace con la skill `crear-mascota` en modo sustituir (HU-02): un diseño
nuevo, aprobado en un boceto, que la app reproduce desde su lámina con el
motor del Pingüinito. El docente sigue teniendo su «Gatito» en
los tejados de ciudad, más cuidado, y el proyecto se queda con un motor de mascotas
menos.

## Historias
- Como docente quiero que el tema «Gatito» siga ahí con su nombre y su
  paisaje tras el cambio, para no tener que volver a elegirlo.
- Como alumno quiero ver al Gatito rediseñado paseando, haciendo gracias,
  poniéndose triste con el ruido y durmiendo, como hasta ahora.
- Como desarrollador quiero que el Gatito salga de su lámina y que su
  código de dibujo desaparezca de `lib/`, para mantener un único motor.

## Criterios de aceptación

### Boceto y creación con la skill
- **Dado** esta HU, **cuando** empieza, **entonces** el Gatito se rehace
  con `crear-mascota` en modo sustituir: el usuario aprueba su boceto nuevo
  (cada estado, de día y de noche, sobre los tejados de ciudad, con la mascota actual
  al lado) antes de dibujarlo, y su lámina pasa el validador.
- **Dado** el boceto aprobado, **cuando** se dibuja, **entonces** el arte va
  en `tool/pets/kitten/`, la lámina y su `pet.json` en
  `assets/pets/kitten/` y su test en `test/tool/pets/kitten/`.

### En la app
- **Dado** el selector, **cuando** lo abro, **entonces** «Gatito» (ES) /
  «Kitten» (EN) sigue en «Mascotas», en el mismo lugar, con su vista
  previa nueva salida de la lámina (de día o de noche según el modo).
- **Dado** un docente que tenía guardado el tema Gatito, **cuando**
  actualiza la app, **entonces** sigue con el Gatito, ahora desde su lámina
  (el `BallThemeId.kitten` no cambia).
- **Dado** el tema Gatito, **cuando** está activo, **entonces** pasea
  sobre los tejados de ciudad (`rooftops_scenery`, sin cambios), con el cielo vivo común.
- **Dado** la app escuchando, **cuando** pasa el tiempo, hay aviso o el
  micro se apaga, **entonces** el Gatito pasea, hace sus gracias (cada
  20–40 s o al tocarlo, sin repetir), se pone triste con el aviso (y sale
  tras 1 s bajo el umbral) y duerme con las «z» de la app, como el
  Pingüinito.
- **Dado** el tema Gatito, **cuando** abro ajustes, **entonces** siguen
  «Tamaño de la mascota» y «Fondo animado», compartidos.
- **Dado** que la lámina no se puede cargar, **cuando** se elige el tema,
  **entonces** se ve el paisaje sin mascota, como el pingüino.
- **Dado** los tests del formato (plan 010, HU-01) que usan la lámina de referencia del Gatito (`test/ui/kitten/kitten_sheet_art.dart`, que lee su dibujo en código), **cuando** se borra ese dibujo, **entonces** los tests usan la nueva lámina del gato (o la del pingüino) y siguen en verde.
- **Dado** esta HU fusionada, **cuando** se busca en `lib/`, **entonces** no queda ningún `*_drawing.dart`, `*_painter.dart` de mascota ni ViewModel propio de mascota: todas salen de su lámina.

### Limpieza
- **Dado** esta HU fusionada, **cuando** se busca en `lib/`, **entonces** no
  quedan el dibujo, el painter, el preview painter, la vista, el ViewModel
  ni la pose del Gatito (`lib/ui/kitten/`, salvo `rooftops_scenery`), ni
  sus gracias en `lib/domain/kitten/`, ni sus tests.
- **Dado** `ASSETS_LICENSES.md`, **cuando** se completa la HU, **entonces**
  la entrada del Gatito describe el arte de su lámina y no la del dibujo
  anterior.

### Movimiento reducido, accesibilidad y rendimiento
- **Dado** el movimiento reducido (del sistema o de la app), **cuando** el
  Gatito está feliz, **entonces** avanza despacio con su imagen fija y su
  única gracia es la suave; triste y dormido quedan en un fotograma fijo.
- **Dado** un lector de pantalla, **cuando** llega al área, **entonces** la
  trata como decorativa, con la etiqueta ES/EN del manifiesto.
- **Dado** el Gatito sobre los tejados de ciudad en claro, en oscuro y en la noche
  al dormir, **cuando** lo veo, **entonces** su silueta destaca a ≥ 3:1
  (test sobre su lámina).
- **Dado** cualquier animación, **cuando** se mueve, **entonces** nunca hay
  más de 3 destellos por segundo.
- **Dado** el Gatito en cualquier estado, **cuando** mido en profile,
  **entonces** se mantienen 60 fps en un Android de gama media y en Chrome.
- **Dado** las demás mascotas, **cuando** se fusiona la HU, **entonces** se
  comportan igual y sus tests siguen en verde.

## Dependencias
Bloqueada por: HU-06. · Bloquea a: —.

## Decisiones confirmadas
- Rediseño libre con la skill; se mantienen el animal, el id, los nombres
  ES/EN y el paisaje. — fuente: usuario (2026-12-12)
- Se borra su código de dibujo y pasa a `SheetPetViewModel`/`SheetPetView`.
  — fuente: usuario (2026-12-12)
- Colores, paseo, gracias (y la suave) y texto del lector de pantalla se
  deciden en el boceto. — fuente: usuario (2026-12-12, rediseño libre)

- Buenas prácticas iguales que el plan 010; sin sonidos propios. — fuente:
  usuario (2026-12-12)

## Buenas prácticas exigidas
- Tests: Test-First (`test-first`).
  - El test de su lámina (forma, válida, determinista, versionada al día y
    contraste), primero y en rojo.
  - Los tests comunes del registro cubren selector, ajustes y vista; se
    borran los tests propios del dibujo en código.
  - La integración aviso → triste → feliz con el micro falso
    (`NOISYCLASS_PET=kitten`).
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
- [ ] Tema guardado conservado (`BallThemeId.kitten`)
- [ ] Todos los criterios Given/When/Then pasan con tests automatizados
- [ ] Capturas en el PR (claro y oscuro; feliz, cada gracia, triste y dormido), hoja de contacto y medida de fps
- [ ] `ASSETS_LICENSES.md` actualizado
- [ ] Revisión de `reviewer-agent`; CI en verde; tarjeta de Jira en «Listo» tras el merge

## Fuera de alcance
- Rediseñar los tejados de ciudad.
- Sonidos propios.
- Las demás mascotas (sus propias HUs).

## Handoff
`architect-agent` debe decidir:
- Qué se queda en `lib/ui/kitten/` (solo el paisaje) y si el paisaje se
  mueve de carpeta al quedarse sola.
- Cómo pasa su entrada de `Pets` a `SheetPetViewModel` sin tocar el
  selector ni los ajustes.
- Qué sustituye a la lámina de referencia del Gatito en los tests del formato.
