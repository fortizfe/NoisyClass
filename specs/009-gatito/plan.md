# Plan 009 — Gatito kawaii y tejados de ciudad: diseño técnico

HUs: `.hu/009-gatito/` · Jira: épica NOISY-46.

Bocetos: tablero «Plan 009 HU-01: Gatito» de
https://claude.ai/artifact/MGbhP8C5fgx6b8Sj5gohHr (aprobado por el usuario
el 2026-12-11). El de HU-02 se añadirá al mismo lienzo.

## HU-01 — Tema Gatito (NOISY-47)

### Lo común que se reutiliza (sin copiar)
- Registro: `kitten(isPet: true)` en `BallThemeId`, tras `panda` (se guarda
  por nombre; nada se renombra), y una entrada en `Pets` tras el panda. La
  pantalla principal, el selector, los ajustes, `PetModels` y `pumpApp` no
  se tocan: leen el registro.
- `PetViewModel` (cerebro, tristeza, sueño, cielo vivo, tamaño, toque,
  sacudida, parpadeo, lágrima, «z», respiración, `wave`, `rise`) y `PetView`
  sin cambios. `test/ui/pet/pets_test.dart` cubre al gato sin escribir nada.
- `PetStride` para el pasito ligero (reloj de pasos y peso fundido), como el
  elefante y el panda. `gait` = 1: paso regular, igual de rápido que el zorro.
- Paisaje: las montañas del zorro (`MountainScenery.landscape`) hasta HU-02.

### Ficheros nuevos
- `lib/domain/kitten/kitten_trick.dart`: `chaseYarn`, `washFace` (la suave),
  `stretch`, `chaseTail`.
- `lib/ui/core/theme/kitten_art_colors.dart`: colores del boceto. Ajuste:
  el contorno pasa de `#5A3420` a `#4B2A19` para que la silueta llegue a 3:1
  sobre las nubes de la noche al dormir (como el elefante en el plan 004).
- `lib/ui/kitten/view_models/kitten_pose.dart` y `kitten_view_model.dart`.
- `lib/ui/kitten/widgets/kitten_drawing.dart`, `kitten_painter.dart`,
  `kitten_preview_painter.dart`, `kitten_view.dart`.
- ARB `themeKitten` («Gatito» / «Kitten») y `kittenSemantics`.

### Posturas (como el panda: colocaciones de las mismas piezas)
El dibujo usa las unidades del boceto: 200 de ancho, de y 60 (punta de las
orejas) al suelo (y 236); `aspectRatio` = 200/176 y `maxLift` = 0. Piezas:
cuerpo, barriga, cabeza (centro, escala, ángulo), cuatro patas y la cola
(curva de dos tramos, 5 puntos). Colocaciones: **de pie**, **sentado**
(triste, lavarse la cara), **desperezo** y **ovillo** (dormido); además la
cola tiene la forma **triste** (caída) y la de **perseguirse la cola**
(curvada hacia la cara, delante del cuerpo). Un pose mezcla con pesos
(`sit`, `stretch`, `curl`, `chase`), normalizados si suman más de 1.

- **Pasito ligero**: `bob` (dos rebotes por zancada, `kittenBob`) y cada par
  de patas se levanta `kittenStepHeight` por turnos. La cola alta se
  balancea (`tailSwing`, giro sobre su base) todo el rato salvo dormido o con
  movimiento reducido; más rápido persiguiendo el ovillo.
- **Perseguir el ovillo**: el ovillo aparece (`yarn` 0–1) junto a la pata del
  lado al que mira, la pata delantera le da `kittenBats` toques (`bat`) y en
  cada toque rueda hacia fuera y vuelve (`yarnShift` ≤ `kittenYarnRoll`,
  girando `yarnSpin`). Siempre dentro de la caja (test).
- **Lavarse la cara**: sentado, la pata va a la cara (`wash`) y se frota
  `kittenRubs` veces (`rub`); la lengua asoma a ratos. Con movimiento
  reducido el frotado es más corto.
- **Desperezarse**: postura de desperezo (patas delanteras estiradas, lomo
  arqueado, cabeza baja) y bostezo (`yawn`).
- **Perseguirse la cola**: postura `chase` y `turn` = `kittenChaseTurns`
  vueltas; el dibujo escala su ancho por cos(`turn`) sobre el centro de la
  caja, así que nunca sale de ella. Cortado por un aviso, la vuelta sigue
  hacia delante hasta la siguiente vuelta entera (como la voltereta del
  panda), nunca hacia atrás.
- **Triste**: sentado, orejas aplastadas (`earDroop`), cola caída, cejas y
  lágrimas. **Dormido**: ovillo con la cola delante, ojos cerrados y «z».

### Tests (Test-First)
- `kitten_view_model_test.dart`: arranca feliz; tamaño; pasito (rebote y
  patas, nunca despega); igual de rápido que el zorro; movimiento reducido
  sin rebote ni cola; triste; aviso desactivado; dormido; cada gracia;
  cortes por aviso; ninguna pose sale de la caja (cada gracia entera y
  cortada); sin saltos de un fotograma a otro; sacudida; al entrar en
  pantalla, feliz.
- `kitten_drawing_test.dart`: píxeles del boceto (pelo, raya, ojo, crema),
  ovillo, dormido más bajo, cada pose dentro de la caja en ambos sentidos,
  la vista previa, `still`.
- `kitten_art_colors_test.dart`: colores; silueta ≥ 3:1 sobre las montañas
  del zorro de día, en la noche al dormir y de noche; brillo del ojo.
- `kitten_view_test.dart` (widget) y `kitten_theme_test.dart` (integración).
- Se actualizan las listas de temas de `app_settings_test`,
  `settings_panel_test`, `theme_picker_test` y `main_screen_alert_test`.

### Ajustes hechos al programar
- Las puntas de las orejas bajan de y 60 a y 65 (de pie): con el rebote del
  paso (3 u.) la cabeza sube y las orejas salían de la caja.
- Las patas delanteras del desperezo son horizontales por proporción (70 ×
  15, sin girar), con la almohadilla en su extremo: girar una pata de 70 de
  largo barría por debajo del suelo durante la transición.
- Sentado, la cola no se balancea (está en el suelo); de pie y en las
  gracias, sí.

## HU-02 — Tejados de ciudad (NOISY-48)

Boceto: tablero «Plan 009 HU-02: tejados de ciudad» (aprobado el
2026-12-11).

- **El muro como suelo**: la mascota siempre apoya en el borde inferior del
  área, así que lo alto del muro es la franja de abajo de la escena (la
  `meadow` de la paleta), con su borde lejano y las juntas de las piedras.
  No hace falta tocar `PetViewModel` ni `PetView`.
- **Capas** (`RooftopsScenery`, una `LandscapeScenery` más): ciudad lejana
  (`far`, con ventanitas), casas con fachada, tejado (`mid`), chimenea y
  ventanas, tejados cercanos con filas de tejas y sus chimeneas, y el muro.
  Se pintan capa a capa en todas las copias, como el bambú, y nada pasa de
  los lados de la escena: se repite sin costuras.
- **Ventanas encendidas**: `RooftopsPalette.litWindow` es el cristal de día
  y luz cálida de noche, así que se encienden con el mismo fundido que la
  noche (también al dormir) y nunca parpadean. Siempre son las mismas
  (fijadas por casa en los datos de la escena).
- **Contraste**: los colores de noche del boceto se oscurecieron para que la
  silueta del gato llegue a 3:1 también en la noche al dormir (peor caso:
  lo alto del muro, 3,2:1). Durante el fundido hacia esa noche (unos
  segundos) hay un momento en que ni el pelo ni el contorno llegan a 3:1
  (mínimo 2,76:1): todo color que pasa de claro a oscuro cruza las
  luminancias 0,16–0,20, donde no basta ninguno de los dos. Pasa igual en
  los paisajes de todas las mascotas; se comprueba en los estados de reposo
  (revisión del PR #37).
