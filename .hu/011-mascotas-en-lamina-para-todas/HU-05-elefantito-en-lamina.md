# HU-05 — Elefantito rediseñado en lámina
Plan: [README](README.md) · Jira: [NOISY-59](https://fortizfe.atlassian.net/browse/NOISY-59) · Prioridad: P2 · Puntos: 5 · Labels: temas, animación, láminas, elefantito
Clientes: web, macOS, Windows, Linux, Android, iOS

## Contexto y valor
El Elefantito (plan 004) se dibuja en código dentro de la app. Esta HU
lo rehace con la skill `crear-mascota` en modo sustituir (HU-02): un diseño
nuevo, aprobado en un boceto, que la app reproduce desde su lámina con el
motor del Pingüinito. El docente sigue teniendo su «Elefantito» en
la sabana con charca, más cuidado, y el proyecto se queda con un motor de mascotas
menos.

## Historias
- Como docente quiero que el tema «Elefantito» siga ahí con su nombre y su
  paisaje tras el cambio, para no tener que volver a elegirlo.
- Como alumno quiero ver al Elefantito rediseñado paseando, haciendo gracias,
  poniéndose triste con el ruido y durmiendo, como hasta ahora.
- Como desarrollador quiero que el Elefantito salga de su lámina y que su
  código de dibujo desaparezca de `lib/`, para mantener un único motor.

## Criterios de aceptación

### Boceto y creación con la skill
- **Dado** esta HU, **cuando** empieza, **entonces** el Elefantito se rehace
  con `crear-mascota` en modo sustituir: el usuario aprueba su boceto nuevo
  (cada estado, de día y de noche, sobre la sabana con charca, con la mascota actual
  al lado) antes de dibujarlo, y su lámina pasa el validador.
- **Dado** el boceto aprobado, **cuando** se dibuja, **entonces** el arte va
  en `tool/pets/elephant/`, la lámina y su `pet.json` en
  `assets/pets/elephant/` y su test en `test/tool/pets/elephant/`.

### En la app
- **Dado** el selector, **cuando** lo abro, **entonces** «Elefantito» (ES) /
  «Little elephant» (EN) sigue en «Mascotas», en el mismo lugar, con su vista
  previa nueva salida de la lámina (de día o de noche según el modo).
- **Dado** un docente que tenía guardado el tema Elefantito, **cuando**
  actualiza la app, **entonces** sigue con el Elefantito, ahora desde su lámina
  (el `BallThemeId.elephant` no cambia).
- **Dado** el tema Elefantito, **cuando** está activo, **entonces** pasea
  sobre la sabana con charca (`savanna_scenery`, sin cambios), con el cielo vivo común.
- **Dado** la app escuchando, **cuando** pasa el tiempo, hay aviso o el
  micro se apaga, **entonces** el Elefantito pasea, hace sus gracias (cada
  20–40 s o al tocarlo, sin repetir), se pone triste con el aviso (y sale
  tras 1 s bajo el umbral) y duerme con las «z» de la app, como el
  Pingüinito.
- **Dado** el tema Elefantito, **cuando** abro ajustes, **entonces** siguen
  «Tamaño de la mascota» y «Fondo animado», compartidos.
- **Dado** que la lámina no se puede cargar, **cuando** se elige el tema,
  **entonces** se ve el paisaje sin mascota, como el pingüino.

### Limpieza
- **Dado** esta HU fusionada, **cuando** se busca en `lib/`, **entonces** no
  quedan el dibujo, el painter, el preview painter, la vista, el ViewModel
  ni la pose del Elefantito (`lib/ui/elephant/`, salvo `savanna_scenery`), ni
  sus gracias en `lib/domain/elephant/`, ni sus tests.
- **Dado** `ASSETS_LICENSES.md`, **cuando** se completa la HU, **entonces**
  la entrada del Elefantito describe el arte de su lámina y no la del dibujo
  anterior.

### Movimiento reducido, accesibilidad y rendimiento
- **Dado** el movimiento reducido (del sistema o de la app), **cuando** el
  Elefantito está feliz, **entonces** avanza despacio con su imagen fija y su
  única gracia es la suave; triste y dormido quedan en un fotograma fijo.
- **Dado** un lector de pantalla, **cuando** llega al área, **entonces** la
  trata como decorativa, con la etiqueta ES/EN del manifiesto.
- **Dado** el Elefantito sobre la sabana con charca en claro, en oscuro y en la noche
  al dormir, **cuando** lo veo, **entonces** su silueta destaca a ≥ 3:1
  (test sobre su lámina).
- **Dado** cualquier animación, **cuando** se mueve, **entonces** nunca hay
  más de 3 destellos por segundo.
- **Dado** el Elefantito en cualquier estado, **cuando** mido en profile,
  **entonces** se mantienen 60 fps en un Android de gama media y en Chrome.
- **Dado** las demás mascotas, **cuando** se fusiona la HU, **entonces** se
  comportan igual y sus tests siguen en verde.

## Dependencias
Bloqueada por: HU-04. · Bloquea a: HU-06.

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
    (`NOISYCLASS_PET=elephant`).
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
- [ ] Tema guardado conservado (`BallThemeId.elephant`)
- [ ] Todos los criterios Given/When/Then pasan con tests automatizados
- [ ] Capturas en el PR (claro y oscuro; feliz, cada gracia, triste y dormido), hoja de contacto y medida de fps
- [ ] `ASSETS_LICENSES.md` actualizado
- [ ] Revisión de `reviewer-agent`; CI en verde; tarjeta de Jira en «Listo» tras el merge

## Fuera de alcance
- Rediseñar la sabana con charca.
- Sonidos propios.
- Las demás mascotas (sus propias HUs).

## Handoff
`architect-agent` debe decidir:
- Qué se queda en `lib/ui/elephant/` (solo el paisaje) y si el paisaje se
  mueve de carpeta al quedarse sola.
- Cómo pasa su entrada de `Pets` a `SheetPetViewModel` sin tocar el
  selector ni los ajustes.

