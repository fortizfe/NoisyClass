# Plan 008 — Pandita kawaii y bosque de bambú: diseño técnico

HUs: `.hu/008-panda/` · Jira: épica NOISY-43.

Bocetos (pendientes de aprobar): tableros «Plan 008 HU-01: Pandita» y
«Plan 008 HU-02: bosque de bambú» de
https://claude.ai/artifact/MGbhP8C5fgx6b8Sj5gohHr. Si el usuario cambia algo
del boceto, se cambia aquí antes de programar.

## HU-01 — Tema Pandita (NOISY-44)

### Lo común que se reutiliza (sin copiar)
- Registro: un valor `panda(isPet: true)` en `BallThemeId`, tras `elephant`
  (se guarda por nombre; nada se renombra), y una entrada en `Pets` tras el
  elefante. La pantalla principal, el selector, los ajustes, `PetModels` y
  `pumpApp` no se tocan: leen el registro.
- `PetViewModel` (cerebro, tristeza, sueño, cielo vivo, tamaño, toque,
  sacudida, parpadeo, lágrima, «z», respiración, `wave`) y `PetView` sin
  cambios.
- `test/ui/pet/pets_test.dart` cubre al panda sin escribir nada nuevo
  (selector, guardar, filas de mascota, dentro del área, toques, triste,
  dormido, movimiento reducido, accesibilidad).
- `PetStride` (`lib/domain/pet/pet_stride.dart`, nuevo, Dart puro): el reloj
  propio de los pasos y su peso fundido que hoy vive dentro de
  `ElephantViewModel` (`_strideTime`, `_walkWeight`, `_stepping`). Se saca
  tal cual: `advance(dt, stepping:)`, `blend(share, stepping:,
  reducedMotion:)`, `reset()`, `time`, `weight`, `phase(period)`. El
  elefante pasa a usarlo sin cambiar su comportamiento (sus tests siguen en
  verde sin tocarlos) y el panda lo usa para su contoneo.
  - ponytail: el conejo tiene el mismo patrón para sus saltos
    (`_hopTime`, `_hopWeight`); no se toca en este plan. Techo: tres
    copias si llega una quinta mascota con paso propio. Mejora: que
    `BunnyViewModel` use `PetStride` cuando se toque el conejo.

### Contoneo torpe (decisión del Handoff)
- Es el mismo mecanismo que el paso pesado del elefante: un reloj de pasos
  que solo corre mientras pasea y un peso que se funde al parar o seguir
  (`PetStride`). Cambian los valores y dónde se aplica:
  - `sway` = peso × `pandaSway` × sin(paso): todo el panda (cuerpo y cabeza)
    gira sobre el punto medio de sus pies en el suelo; las patas no se
    despegan (`pandaStepHeight` pequeño, pasitos arrastrados).
  - `bob` = peso × subida suave dos veces por paso (`pandaBob`).
  - Torpeza: `gait(dt)` = 1 + peso × `pandaLurch` × cos(2·paso), devuelto
    como **media exacta** sobre `dt` (integral cerrada, como los saltos del
    conejo). Media en un paso completo = 1: de media va como el zorro (test).
- Movimiento reducido: peso 0 (sin contoneo ni acelerones), avanza a
  `petReducedWalkSpeed` como las demás.

### Voltereta y panza arriba (decisión del Handoff)
- **Poses propias, no girar el dibujo de pie.** Girar el panda de pie 90° o
  360° haría que su alto pasara a ser su ancho y saldría de su rect (o
  obligaría a subir `maxLift` y a encoger al panda). En su lugar el dibujo
  tiene cinco colocaciones de sus piezas (cabeza, orejas, manchas, cuerpo,
  banda de los hombros, cuatro patas), todas dentro de la misma caja del
  boceto: **de pie**, **sentado** (triste, comer, saludar), **bola**
  (voltereta), **de espaldas** (panza arriba) y **ovillo** (dormido). Cada
  pieza es un círculo, elipse o rectángulo redondeado con centro, tamaño y
  ángulo; el dibujo interpola entre colocaciones con los pesos de la pose
  (como la trompa del elefante interpola sus formas): de pie → sentado
  (`sit`) → bola (`tuck`) → espaldas (`back`) → ovillo (`curl`).
- **Voltereta**: `tuck` va a 1 (se hace bola: un círculo de radio 54 con
  centro a 56 del suelo, orejas y patas dentro del círculo), la bola gira
  `rollAngle` = 2π × curva suave del tramo 0,15–0,85 del progreso, y se
  desplaza `rollShift` = `pandaRollShift` × sin(π·progreso) en el sentido
  en que mira, y vuelve. Un círculo girado sobre su centro no cambia de
  silueta, y `pandaRollShift` (14 u.) es menor que el margen de la caja
  (200/2 − 56): nunca sale del rect. No avanza por la pista: `PetBrain`
  no mueve al panda durante una gracia y no se toca.
- **Panza arriba**: `back` va a 1 en el tramo 0,1–0,85 y vuelve; de
  espaldas el cuerpo es una elipse tumbada, la cabeza a un lado y las
  cuatro patas hacia arriba patalean (`kick` = sin(2π·`pandaKicks`·
  progreso) × `back`). Todo dentro de la caja.
- **Cortes sin saltos**: si un aviso corta la gracia, `tuck`, `back`,
  `sit` y el tallo se funden a su nuevo destino con `petPoseBlend`; el
  ángulo de la bola no vuelve atrás: se funde hacia la siguiente vuelta
  completa (múltiplo de 2π por delante), así que la bola acaba de rodar
  hacia delante mientras se deshace.
- `maxLift` = 0: ninguna pose sale por arriba de la caja (las orejas, la
  pata del saludo y el tallo están dentro). `aspectRatio` =
  `PandaDrawing.aspectRatio`.

### El panda
- Dominio: `PandaTrick` (`lib/domain/panda/panda_trick.dart`): `eatBamboo`,
  `roll`, `bellyUp`, `pawWave`; la suave es `pawWave`.
- `PandaViewModel` (`lib/ui/panda/view_models/`): extiende `PetViewModel`
  con `PetStride`. Posturas fundidas con `petPoseBlend`: `sit` (triste,
  comer, saludar), `tuck` (voltereta), `back` (panza arriba), `curl`
  (dormido), `earDroop` (triste), `stalk` (comer: el tallo aparece y, si se
  corta, desaparece), `spin` (ángulo de la bola, ver arriba). Duraciones:
  `pandaEatBamboo`, `pandaRoll`, `pandaBellyUp`, `petWave`.
- `PandaPose` (`lib/ui/panda/view_models/`): `rect`, `facing`, `sway`,
  `bob`, `legLift` (4), `sit`, `tuck`, `rollAngle`, `rollShift`, `back`,
  `kick`, `curl`, `earDroop`, `stalk`, `chew` (fase del mordisco, 0–1;
  null sin comer), `pawRaise` (de `wave`), `activity`, `eyeOpen`, `smile`
  (comer, voltereta, panza arriba y saludo: ojos felices cerrados),
  `tears`, `tearPhase`, `snorePhase`, `breath`, `shake`.
- `PandaDrawing` (`lib/ui/panda/widgets/`): el boceto en sus unidades,
  200 de ancho, de y 60 (lo más alto: orejas, pata del saludo, tallo) a y 236
  (suelo); `aspectRatio` = 200 / 176. Orden: patas, cuerpo con la banda de
  los hombros (recortada al cuerpo), orejas, cabeza, manchas de los ojos,
  ojos (con dos brillos), nariz, boca, mejillas, tallo y brazos delante.
  Ojos felices (comer, rodar, panza arriba, saludar) y cerrados (dormido)
  se dibujan en el blanco del brillo sobre la mancha. Las «z» nunca se
  reflejan. El tallo es del panda (no del paisaje).
- `PandaPainter`, `PandaPreviewPainter` (paisaje + panda feliz de pie, de
  día o de noche) y `PandaView` (`PetView` con su painter, su paisaje y su
  etiqueta), calcados de los del elefante.
- `PandaView.landscape = MountainScenery.landscape` en esta HU (las
  montañas del zorro); la HU-02 lo cambia por el bosque. La miniatura lo usa
  también.
- Textos (ES/EN): `themePanda` «Pandita» / «Little panda»;
  `pandaSemantics` «Animación decorativa: un pandita que pasea feliz y
  llora cuando hay demasiado ruido. El nivel se lee en el medidor.» /
  equivalente EN.

### Colores (`PandaArtColors`, `lib/ui/core/theme/panda_art_colors.dart`)
Del boceto; calculados contra las montañas del zorro y el bosque (día,
noche al dormir 0,8 y noche): silueta ≥ 3,5:1 en todos.

| Token | Color | Uso |
|---|---|---|
| `fur` | #F8F3EC | blanco roto |
| `patch` | #4A4145 | gris carbón cálido: manchas, orejas, patas, banda |
| `outline` | #2B2427 | contorno de todo y nariz/boca |
| `eye` | #1A1517 | pupila |
| `eyeShine` | #FFFFFF | brillo (9,8:1 sobre `patch`); ojos felices y cerrados |
| `blush` | #BFFF9AA8 | mejillas |
| `bamboo` / `bambooNode` / `bambooLeaf` | #8CC46A / #5E9A4A / #A6D98A | su tallo |
| `tear` | #8FD3FF | lágrimas |
| `snore` | #8E8E93 | «z» |

- Contraste en test de tokens: `max(contrast(outline, c), contrast(fur, c))
  ≥ 3` para cada color del paisaje en 0, `sleepNight` y 1 (como el
  elefante); `contrast(eyeShine, patch) ≥ 3` (el brillo destaca sobre la
  mancha). El blanco del panda sobre las nubes blancas de día se lee por el
  contorno (cubierto por el mismo test).

### Tokens de movimiento (`MotionTokens`, bloque «Plan 008»)
`pandaStride` 1400 ms, `pandaSway` 0,09 rad, `pandaBob` 2 u.,
`pandaStepHeight` 4 u., `pandaLurch` 0,3; `pandaEatBamboo` 2600 ms,
`pandaBites` 4; `pandaRoll` 1400 ms, `pandaRollShift` 14 u.;
`pandaBellyUp` 2400 ms, `pandaKicks` 4. El saludo usa `petWave`.
Ninguna cambia brillo: sin destellos.

### Pruebas (Test-First)
- Unit: `test/domain/pet/pet_stride_test.dart` (el reloj solo corre
  paseando; el peso se funde; reset; con movimiento reducido, 0);
  `elephant_view_model_test.dart` sin cambios y en verde tras el refactor.
- Unit: `test/ui/panda/panda_view_model_test.dart`: empieza de pie;
  tamaño; contoneo (sway alterna, pies en el suelo); media del paso = 1
  (igual que el zorro); movimiento reducido sin contoneo; triste (sentado,
  orejas bajas, lágrimas; 1 s bajo el umbral → feliz); con aviso apagado
  nunca triste; dormido (ovillo, «z»); cada gracia (comer: tallo y mordisco;
  voltereta: bola y vuelta completa; panza arriba: espaldas y pataleo;
  saludo); con movimiento reducido solo el saludo; un aviso a media gracia la
  corta y el tallo desaparece; sin saltos de un fotograma a otro (incluido el
  ángulo de la bola al cortarse); la sacudida; al volver a pantalla, feliz.
- Widget/píxeles: `test/ui/panda/panda_drawing_test.dart`: blanco en la
  frente, gris en una mancha, el brillo del ojo sobre la mancha, el suelo bajo
  las patas; voltereta y panza arriba en un panda pegado a cada borde, con
  `sway`/`rollShift` máximos: nada pintado fuera del rect; todas las poses en
  ambos sentidos sin errores; dentro del rect movido por la sacudida;
  la miniatura pinta paisaje y panda.
- Tokens: `test/ui/core/theme/panda_art_colors_test.dart` (colores del
  boceto, brillo sobre la mancha 3:1, silueta 3:1 sobre las montañas del
  zorro).
- Widget: `test/ui/panda/panda_view_test.dart` (en las montañas, panda ↔
  otra mascota, lector de pantalla ES/EN, dentro del área compacto y
  expandido, guías a11y claro/oscuro, movimiento reducido);
  `theme_picker_test.dart` («Pandita» tras «Elefantito»);
  `settings_panel_test.dart` (filas de mascota); `app_settings_test.dart`
  (se guarda y se lee `panda`; el Zorrito sigue por defecto).
- Integración: `integration_test/panda_theme_test.dart` (aviso → triste →
  feliz con el micro falso), y capturas y fps con `NOISYCLASS_PET=panda`.

### Ajustes durante la implementación
- Con el contoneo solo se mecen el cuerpo y la cabeza; las patas siguen
  rectas (girarlas hundía los pies lejanos ~4 unidades bajo el suelo).
- En la bola, orejas y patas un poco hacia dentro, para quedar dentro del
  círculo de radio 54 al rodar.
- Tumbado y en ovillo, la banda de los hombros va junto a la cabeza para que
  no quede tapada.
- La cabeza se desvanece al hacerse bola, que se lee como un solo cuerpo.
- Si el aviso o el micro apagado cortan la voltereta, la bola termina la
  vuelta hacia delante (como mucho π × share por fotograma) sin desplegarse:
  primero se hace bola del todo (`tuck` ≥ 0,9 para seguir girando), sigue
  hecha bola hasta quedar a 0,2 rad de la vuelta entera y solo entonces se
  sienta, se ovilla o se pone de pie; la bola no respira. Desplegarse girada
  la sacaba hasta 1361 px de su caja (review del PR #34);
  `panda_view_model_test` pinta cada fotograma de cada gracia, entera y
  cortada en varios momentos, y comprueba que nada sale de la caja.

### Rechazado
- Girar el dibujo de pie para la voltereta o la panza arriba: sale del rect.
- Que la voltereta avance por la pista: tocaría `PetBrain`, común a todos.
- Copiar el reloj de pasos del elefante en el panda: se extrae `PetStride`.
- Un `maxLift` > 0 «por si acaso»: encogería al panda sin motivo.

## HU-02 — Bosque de bambú (NOISY-45)

- `LandscapePalette` no cambia: el cielo, el sol, las nubes y las estrellas
  son los del zorro; colinas lejanas → `far`, colinas → `mid`, suelo →
  `meadow` (sin nieve ni flores: `snow` = `far`, `flower`/`flowerCentre` =
  `meadow`, como la sabana).
- **Sí necesita colores propios** fuera de `LandscapePalette` (decisión del
  Handoff): las cañas en tres capas, nudos, hojas, rocas y matas. Van en
  `BambooPalette extends LandscapeDetails`
  (`lib/ui/core/theme/bamboo_palette.dart`), con `lerpTo` como
  `SavannaPalette`: `caneFar`, `caneMid`, `caneNear`, `node`, `leaf`,
  `rock`, `rockShade`, `bush`. Las cañas del fondo no llevan nudos ni hojas
  de otro color (pálidas, sin detalle); las de en medio y delante, sí.
- `PandaLandscapeColors.day/night` (`lib/ui/core/theme/`):

| | día | noche |
|---|---|---|
| `far` | #D3E8C6 | #32466A |
| `mid` | #AFD99A | #2F5B5E |
| `meadow` | #C4E3A4 | #2E4F3F |
| `caneFar` | #D6EBC4 | #3C566E |
| `caneMid` | #9ECB7F | #345D53 |
| `caneNear` | #6EAD56 | #2E5945 |
| `node` | #4E8C45 | #23453A |
| `leaf` | #84BF66 | #3A6A50 |
| `rock` / `rockShade` | #CFC9C0 / #ADA69C | #565B70 / #45495B |
| `bush` | #8DC271 | #345D48 |

  Calculado: silueta del panda ≥ 3:1 en todos (día, noche al dormir 0,8,
  noche); de noche la luna es lo más claro; el cristal del aviso y de los
  avisos del micro cumple AA (texto 4,5:1, icono rojo 3:1) en día, noche y la
  noche al dormir del 5 al 100 %.
- `BambooScenery extends LandscapeScenery` (`lib/ui/panda/widgets/`), con
  sus escenas ancha (800 × 450) y alta (360 × 640), del boceto: colinas
  lejanas con cañas finas y pálidas, colinas con grupos de cañas con nudos y
  hojas y matas, suelo con rocas y matas, y cañas grandes delante en los
  bordes (x 16 y 40 y x 780 en la ancha), que llegan arriba del todo. Todas
  las capas se pintan por capa en cada `start` (sin costuras) y quedan
  detrás del panda (el paisaje está debajo de `PetView`), así que no lo
  tapan. Los grupos de cañas medias evitan la esquina del sol, que se pinta
  encima de todos modos. El bambú está quieto: no hay animación nueva.
- `PandaView.landscape = BambooScenery.landscape` (la miniatura también).
- Sin cambios en el cielo, las capas ni el pintor común.

Pruebas: `test/ui/core/theme/panda_landscape_colors_test.dart` (colores del
boceto, mismo cielo que el zorro, `lerp` de las cañas, la luna lo más claro,
silueta 3:1, cristal AA) y `test/ui/panda/bamboo_scenery_test.dart`
(píxeles ancho y alto, día y noche: una caña de delante, una del fondo, una
roca y las colinas; muy ancho sin costuras; noche al dormir; repinta solo
con otro paisaje; fundido a medias), con `test/helpers/landscape_pixels.dart`.
`panda_view_test.dart` y `theme_picker_test.dart` pasan a ver el bosque.

### Ajustes durante la implementación (HU-02)
- Las colinas empiezan y acaban a la misma altura para repetirse sin
  costura: en el boceto el suelo ancho acababa en 390 (empieza en 392) y en
  la escena alta las colinas lejanas en 436 (440), las medias en 494 (500)
  y el suelo en 568 (570); se igualan al inicio.
- Las hojas de las cañas de delante salen por los lados de la escena (la
  de x 780 llega a 826): cada copia pinta también las cañas de delante de
  sus vecinas (una copia más a cada lado), así todas las copias son iguales
  (test con el área muy ancha y con una vertical de dos copias).
- Las hojas de las cañas medias y de delante son proporcionales al ancho de
  la caña; las de la izquierda, el reflejo de las de la derecha (el boceto
  las tenía un 5 % más cortas).
- En los tests de costura se tolera hasta 8/255 en el borde antialiasado de
  una caña inclinada (redondea distinto en cada copia); una costura o un
  hueco se van mucho más lejos.

Rechazado: ampliar `LandscapePalette` con campos de bambú (los demás paisajes
cargarían colores que no usan); cañas delante del panda (lo taparían).
