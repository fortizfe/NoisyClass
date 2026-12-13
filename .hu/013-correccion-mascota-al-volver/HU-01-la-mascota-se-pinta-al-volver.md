# HU-01 — La mascota se vuelve a pintar al elegirla de nuevo
Plan: [README](README.md) · Jira: [NOISY-67](https://fortizfe.atlassian.net/browse/NOISY-67) · Prioridad: P1 · Puntos: 1 · Labels: láminas, temas, bug
Clientes: web, macOS, Windows, Linux, Android, iOS

## Contexto y valor
Hoy, si el docente elige una mascota, luego otra y vuelve a la primera, la
primera no se pinta: solo se ve su paisaje. Pasa con todas las mascotas,
porque desde el plan 011 todas salen de su lámina. El docente cambia de
mascota según la clase o lo que pidan los niños, y la app debe mostrarla
siempre.

La causa está en el [README](README.md#causa-investigada-y-reproducida-el-2026-12-13):
al volver a cargar la lámina se lee otra vez `pet.json`, y el player de la
mascota se queda con las filas del manifest anterior.

## Historias
- Como docente quiero volver a una mascota que ya elegí y verla en
  pantalla, para cambiar de mascota sin miedo a perderla. — P1, todos.
- Como alumno quiero ver a la mascota pasear, hacer gracias, ponerse triste
  y dormir igual la segunda vez que la primera. — P1, todos.

## Criterios de aceptación

### El fallo (regresión)
- **Dado** la mascota A en pantalla, **cuando** elijo la mascota B y luego
  vuelvo a A, **entonces** A se pinta: la celda que recorta de su lámina
  está dentro de la imagen y es la de la fila que toca (no una fila −1).
- **Dado** cualquier secuencia de cambios entre mascotas (A → B → A → B →
  A…), **cuando** vuelvo a una ya vista, **entonces** se pinta siempre.
- **Dado** que vuelvo a A, **cuando** la toco, **entonces** hace una de sus
  gracias, con su fila de la lámina (los trucos siguen funcionando).
- **Dado** que vuelvo a A con un aviso activo o con el micrófono apagado,
  **cuando** se pinta, **entonces** se pone triste o duerme, con sus filas.
- **Dado** que vuelvo a A mientras su lámina aún se estaba liberando o
  cargando (cambios rápidos), **cuando** termina de cargar, **entonces** se
  pinta igual.

### La lámina y su memoria (sin cambios)
- **Dado** una lámina liberada, **cuando** se vuelve a cargar, **entonces**
  la imagen se decodifica de nuevo, pero el manifest es el mismo objeto que
  la primera vez (no se vuelve a leer `pet.json`).
- **Dado** cambios entre mascotas con el selector abierto o cerrado,
  **cuando** se mide, **entonces** nunca hay más de dos láminas enteras
  decodificadas a la vez (los tests de memoria del plan 011 siguen en
  verde).
- **Dado** la vista previa de una mascota en el selector, **cuando** su
  lámina se libera y se vuelve a cargar, **entonces** la vista previa se
  sigue viendo.
- **Dado** una lámina que no se puede cargar, **cuando** se elige su tema,
  **entonces** se ve el paisaje sin mascota, como hasta ahora.

### Layouts, accesibilidad y rendimiento
- **Dado** el layout compacto (< 840) o el expandido (≥ 840), **cuando**
  vuelvo a una mascota, **entonces** se pinta en los dos, también si la
  ventana cruza el punto de corte después.
- **Dado** un lector de pantalla, **cuando** llega al área de la mascota
  tras volver a ella, **entonces** la lee con su etiqueta, como antes.
- **Dado** el movimiento reducido (del sistema o de la app), **cuando**
  vuelvo a una mascota, **entonces** se pinta con su comportamiento de
  movimiento reducido.
- **Dado** el cambio, **cuando** se mide en profile, **entonces** se
  mantienen 60 fps.

## Dependencias
Bloqueada por: — · Bloquea a: —. Origen del fallo: plan 011 HU-04
([NOISY-58](https://fortizfe.atlassian.net/browse/NOISY-58)), enlazada en Jira como «relates to».

## Decisiones confirmadas
- Arreglo: `PetSheetRepository` lee `pet.json` una sola vez y conserva el
  manifest toda su vida; `release()` libera solo la imagen. `SheetPetViewModel`
  no cambia. — fuente: usuario (2026-12-13)
- Tests de regresión unit + widget; sin integration_test nuevo. — fuente:
  usuario (2026-12-13)
- P1, 1 punto; labels `P1`, `sp-1`, `láminas`, `temas`, `bug`. — fuente:
  usuario (2026-12-13)
- Mismas buenas prácticas que los planes anteriores. — fuente: usuario
  (2026-12-13)

## Buenas prácticas exigidas
- Tests: Test-First (`test-first`), primero en rojo:
  - Unit, `test/ui/pet/sheet_pet_view_model_test.dart`: reforzar el test
    «shown again» para que, tras liberar y volver a cargar, compruebe que
    `pose.source.top >= 0` y que se recorta la misma fila que antes de
    liberar. Hoy falla (`Rect.fromLTRB(0, -64, 64, 0)`).
  - Unit, `test/data/repositories/pet_sheet_repository_memory_test.dart`:
    tras `release()` + `load()`, el manifest es `identical` al de la primera
    carga y la imagen es nueva.
  - Widget: en la pantalla principal, elegir A → B → A y comprobar que A
    pinta su pose (no solo el paisaje).
- Diseño: `flutter-architecture`. SOLID, KISS y YAGNI: el arreglo más
  pequeño que corrige la causa, en el repositorio.
- Accesibilidad: WCAG 2.1 AA, sin cambios respecto a hoy.
- Seguridad y privacidad: sin red ni disco; las láminas siguen siendo assets.
- Errores y observabilidad: una lámina que falla se sigue informando con
  `FlutterError.reportError`, como hoy.
- Documentación: sin cambios de usuario; `specs/` solo si
  `architect-agent` lo ve necesario.
- Jira: rama y título del PR con la clave de esta HU.

## Definition of Done
- [ ] Tests de regresión escritos primero y vistos en rojo
- [ ] Todos los criterios Given/When/Then pasan con tests automatizados
- [ ] Los tests de memoria de las láminas (plan 011) siguen en verde
- [ ] Probado a mano A → B → A en la app (al menos web y macOS), con capturas o vídeo en el PR
- [ ] `dart format`, `flutter analyze`, cobertura ≥ 80 % y CI en verde (test, integration y build × 6)
- [ ] Revisión de `reviewer-agent`; tarjeta de Jira en «Listo» tras el merge

## Fuera de alcance
- Cambiar la gestión de memoria de las láminas.
- Igualdad por contenido en `PetSheetRow`, o rehacer el player en cada carga.
- Otros fallos de las mascotas (cada uno, su HU).

## Handoff
`architect-agent` debe decidir:
- Cómo conserva `PetSheetRepository` el manifest (campo propio, leído en la
  primera carga o en la primera vista previa) sin cambiar su API pública.
- Dónde vive el test de widget A → B → A (pantalla principal o `PetModels` +
  `AnimatedSwitcher`) y con qué láminas (la sintética de los tests).
