# HU-03 — Zorrito rediseñado en lámina
Plan: [README](README.md) · Jira: [NOISY-57](https://fortizfe.atlassian.net/browse/NOISY-57) · Prioridad: P2 · Puntos: 5 · Labels: temas, animación, láminas, zorrito
Clientes: web, macOS, Windows, Linux, Android, iOS

## Contexto y valor
El Zorrito (planes 001, HU-13, y 002) se dibuja en código dentro de la app. Esta HU
lo rehace con la skill `crear-mascota` en modo sustituir (HU-02): un diseño
nuevo, aprobado en un boceto, que la app reproduce desde su lámina con el
motor del Pingüinito. El docente sigue teniendo su «Zorrito» en
las montañas, más cuidado, y el proyecto se queda con un motor de mascotas
menos.

## Historias
- Como docente quiero que el tema «Zorrito» siga ahí con su nombre y su
  paisaje tras el cambio, para no tener que volver a elegirlo.
- Como alumno quiero ver al Zorrito rediseñado paseando, haciendo gracias,
  poniéndose triste con el ruido y durmiendo, como hasta ahora.
- Como desarrollador quiero que el Zorrito salga de su lámina y que su
  código de dibujo desaparezca de `lib/`, para mantener un único motor.

## Criterios de aceptación

### Boceto y creación con la skill
- **Dado** esta HU, **cuando** empieza, **entonces** el Zorrito se rehace
  con `crear-mascota` en modo sustituir: el usuario aprueba su boceto nuevo
  (cada estado, de día y de noche, sobre las montañas, con la mascota actual
  al lado) antes de dibujarlo, y su lámina pasa el validador.
- **Dado** el boceto aprobado, **cuando** se dibuja, **entonces** el arte va
  en `tool/pets/fox/`, la lámina y su `pet.json` en
  `assets/pets/fox/` y su test en `test/tool/pets/fox/`.

### En la app
- **Dado** el selector, **cuando** lo abro, **entonces** «Zorrito» (ES) /
  «Little fox» (EN) sigue en «Mascotas», en el mismo lugar, con su vista
  previa nueva salida de la lámina (de día o de noche según el modo).
- **Dado** un docente que tenía guardado el tema Zorrito, **cuando**
  actualiza la app, **entonces** sigue con el Zorrito, ahora desde su lámina
  (el `BallThemeId.fox` no cambia).
- **Dado** el tema Zorrito, **cuando** está activo, **entonces** pasea
  sobre las montañas (`mountain_scenery`, sin cambios), con el cielo vivo común.
- **Dado** la app escuchando, **cuando** pasa el tiempo, hay aviso o el
  micro se apaga, **entonces** el Zorrito pasea, hace sus gracias (cada
  20–40 s o al tocarlo, sin repetir), se pone triste con el aviso (y sale
  tras 1 s bajo el umbral) y duerme con las «z» de la app, como el
  Pingüinito.
- **Dado** el tema Zorrito, **cuando** abro ajustes, **entonces** siguen
  «Tamaño de la mascota» y «Fondo animado», compartidos.
- **Dado** que la lámina no se puede cargar, **cuando** se elige el tema,
  **entonces** se ve el paisaje sin mascota, como el pingüino.
- **Dado** una instalación nueva, **cuando** se abre la app, **entonces** el tema sigue siendo el Zorrito, ahora desde su lámina.
- **Dado** el pingüino, que hasta ahora paseaba sobre las montañas del zorro en sus vistas previas y tests, **cuando** se borra el código del zorro, **entonces** nada del pingüino ni de su banquisa depende de él.

### Limpieza
- **Dado** esta HU fusionada, **cuando** se busca en `lib/`, **entonces** no
  quedan el dibujo, el painter, el preview painter, la vista, el ViewModel
  ni la pose del Zorrito (`lib/ui/fox/`, salvo `mountain_scenery`), ni
  sus gracias en `lib/domain/fox/`, ni sus tests.
- **Dado** `ASSETS_LICENSES.md`, **cuando** se completa la HU, **entonces**
  la entrada del Zorrito describe el arte de su lámina y no la del dibujo
  anterior.

### Movimiento reducido, accesibilidad y rendimiento
- **Dado** el movimiento reducido (del sistema o de la app), **cuando** el
  Zorrito está feliz, **entonces** avanza despacio con su imagen fija y su
  única gracia es la suave; triste y dormido quedan en un fotograma fijo.
- **Dado** un lector de pantalla, **cuando** llega al área, **entonces** la
  trata como decorativa, con la etiqueta ES/EN del manifiesto.
- **Dado** el Zorrito sobre las montañas en claro, en oscuro y en la noche
  al dormir, **cuando** lo veo, **entonces** su silueta destaca a ≥ 3:1
  (test sobre su lámina).
- **Dado** cualquier animación, **cuando** se mueve, **entonces** nunca hay
  más de 3 destellos por segundo.
- **Dado** el Zorrito en cualquier estado, **cuando** mido en profile,
  **entonces** se mantienen 60 fps en un Android de gama media y en Chrome.
- **Dado** las demás mascotas, **cuando** se fusiona la HU, **entonces** se
  comportan igual y sus tests siguen en verde.

## Dependencias
Bloqueada por: HU-01 (flujo de Jira) y HU-02 (modo sustituir). · Bloquea a: HU-04.

## Decisiones confirmadas
- Rediseño libre con la skill; se mantienen el animal, el id, los nombres
  ES/EN y el paisaje. — fuente: usuario (2026-12-12)
- Se borra su código de dibujo y pasa a `SheetPetViewModel`/`SheetPetView`.
  — fuente: usuario (2026-12-12)
- Colores, paseo, gracias (y la suave) y texto del lector de pantalla se
  deciden en el boceto. — fuente: usuario (2026-12-12, rediseño libre)
- El Zorrito sigue siendo el tema por defecto. — fuente: usuario (2026-12-12)
- Buenas prácticas iguales que el plan 010; sin sonidos propios. — fuente:
  usuario (2026-12-12)

## Buenas prácticas exigidas
- Tests: Test-First (`test-first`).
  - El test de su lámina (forma, válida, determinista, versionada al día y
    contraste), primero y en rojo.
  - Los tests comunes del registro cubren selector, ajustes y vista; se
    borran los tests propios del dibujo en código.
  - La integración aviso → triste → feliz con el micro falso
    (`NOISYCLASS_PET=fox`).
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
- [ ] Tema guardado conservado (`BallThemeId.fox`)
- [ ] Todos los criterios Given/When/Then pasan con tests automatizados
- [ ] Capturas en el PR (claro y oscuro; feliz, cada gracia, triste y dormido), hoja de contacto y medida de fps
- [ ] `ASSETS_LICENSES.md` actualizado
- [ ] Revisión de `reviewer-agent`; CI en verde; tarjeta de Jira en «Listo» tras el merge

## Fuera de alcance
- Rediseñar las montañas.
- Sonidos propios.
- Las demás mascotas (sus propias HUs).

## Handoff
`architect-agent` debe decidir:
- Qué se queda en `lib/ui/fox/` (solo el paisaje) y si el paisaje se
  mueve de carpeta al quedarse sola.
- Cómo pasa su entrada de `Pets` a `SheetPetViewModel` sin tocar el
  selector ni los ajustes.
- Qué colores del zorro que hoy usan otros (p. ej. `FoxLandscapeColors.sleepNight` en los tests de contraste de la skill) se quedan, porque son del paisaje y no del dibujo.
