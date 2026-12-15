# HU-01 — Tema «Cervatillo» desde su lámina
Plan: [README](README.md) · Jira: [NOISY-79](https://fortizfe.atlassian.net/browse/NOISY-79) · Puntos: 5 · Prioridad: P2 · Labels: temas, animación, láminas, cervatillo
Clientes: web, macOS, Windows, Linux, Android, iOS

## Contexto y valor
Una mascota nueva con motivo de temporada: un cervatillo kawaii con
cuernitos, gorro de Papá Noel y acebo, creado con la skill `crear-mascota`
y reproducido por el motor de láminas (plan 010, HU-03). El docente gana un
personaje nuevo para mantener el interés del grupo; el motor ya existe, así
que basta con la lámina y el registro.

## Historias
- Como docente quiero elegir el tema «Cervatillo», para cambiar de personaje
  y mantener el interés del grupo.
- Como alumno quiero ver al cervatillo trotando y haciendo gracias cuando
  hay calma, para tener un motivo para mantener el ruido bajo.

## Criterios de aceptación

### Boceto y creación con la skill
- **Dado** esta HU, **cuando** empieza, **entonces** el cervatillo se crea
  con la skill `crear-mascota`: el usuario aprueba su boceto (cada fila, de
  día y de noche, sobre las montañas del zorro, con su postura de pie y su
  silueta) antes de escribir código de dibujo, y su lámina pasa el validador.

### Aspecto
- **Dado** el cervatillo, **cuando** lo veo, **entonces** es un cervatillo
  kawaii de perfil mirando a la derecha (perspectiva lateral coherente de la
  skill): pelaje canela con motas blancas en el lomo, barriga, hocico y cola
  crema, mejillas rosas, cuernitos color madera clara, contorno marrón
  oscuro, gorro de Papá Noel rojo con borla blanca y un cascabelito en la
  punta, y una ramita de acebo (hojas verdes y bayas rojas) en un cuernito.
- **Dado** la lámina, **cuando** la reviso en su hoja de contacto,
  **entonces** el gorro, la borla y el acebo están en todas las filas, con
  el mismo trazo y dentro de la celda.

### Comportamiento (igual que las otras mascotas de lámina)
- **Dado** que la app escucha y no hay aviso, **cuando** pasa el tiempo,
  **entonces** el cervatillo pasea de lado a lado con un trote ligero y
  elástico, mira hacia donde va y se da la vuelta en los bordes, con la
  misma velocidad media que las otras mascotas.
- **Dado** el cervatillo feliz, **cuando** pasan entre 20 y 40 s (al azar)
  o lo toco, **entonces** hace una gracia al azar, sin repetirla dos veces
  seguidas: brinco de cervatillo (las cuatro patas a la vez, en su sitio),
  sacudirse la nieve (de la cabeza a la cola), atrapar un copo con la lengua
  o mover la cabeza para que se balancee el cascabelito de la borla. Al
  terminar, sigue paseando.
- **Dado** el aviso, **cuando** salta, **entonces** entra en tristeza y
  llora; si estaba a media gracia, la corta. Tras 1 s bajo el umbral vuelve
  a pasear. Con el aviso desactivado nunca se pone triste.
- **Dado** el micro apagado, la app en pausa o un error de micrófono,
  **cuando** el tema está activo, **entonces** se acurruca y duerme, con las
  «z» que dibuja la app. Tocarlo no hace nada; al volver a escuchar, se
  despierta.
- **Dado** una lámina que no se puede cargar, **cuando** se elige el tema,
  **entonces** se ve el paisaje sin mascota, se registra el error en
  depuración y la app no se cierra (comportamiento del motor, cubierto por
  sus tests).

### Selección, ajustes y paisaje
- **Dado** el selector, **cuando** lo abro, **entonces** «Cervatillo» (ES) /
  «Little fawn» (EN) aparece en «Mascotas», tras «Pingüinito», con su vista
  previa (de día o de noche según el modo). Se elige y se guarda como los
  demás; en una instalación nueva el tema sigue siendo el Zorrito.
- **Dado** el tema Cervatillo, **cuando** abro ajustes, **entonces**
  aparecen «Tamaño de la mascota» y «Fondo animado», compartidos con las
  otras mascotas.
- **Dado** el tema Cervatillo, **cuando** está activo, **entonces** pasea
  sobre las montañas del zorro, con el cielo vivo común, hasta que exista
  el bosque nevado (HU-02).
- **Dado** el área compacta (< 840) o expandida, **cuando** cambia de
  tamaño, **entonces** el cervatillo cabe y sigue dentro, apoyado en la
  línea de suelo, con la regla de tamaño de las otras mascotas.

### Movimiento reducido, accesibilidad y rendimiento
- **Dado** el movimiento reducido (del sistema o de la app), **cuando** el
  cervatillo está feliz, **entonces** avanza despacio mostrando la imagen
  fija (primer fotograma de `idle`) y su única gracia es atrapar un copo.
  Triste y dormido, sus filas quedan en un fotograma fijo.
- **Dado** un lector de pantalla, **cuando** llega al área, **entonces** la
  trata como decorativa con la etiqueta «Un cervatillo con gorro de Papá
  Noel pasea por el bosque nevado. El nivel de ruido se lee en el medidor.»
  / «A little fawn in a Santa hat walks through the snowy forest. The noise
  level is shown on the meter.»
- **Dado** el cervatillo sobre su paisaje en claro, en oscuro y en la noche
  al dormir, **cuando** lo veo, **entonces** su silueta destaca a ≥ 3:1
  (comprobado en el test de su lámina).
- **Dado** cualquier fila, **cuando** se anima, **entonces** nunca hay más
  de 3 destellos por segundo.
- **Dado** el cervatillo en cualquier estado, **cuando** mido en profile,
  **entonces** se mantienen 60 fps en un Android de gama media y en Chrome.
- **Dado** las otras seis mascotas, **cuando** se añade el cervatillo,
  **entonces** se comportan igual y sus tests siguen en verde.

## Dependencias
Bloqueada por: nada. · Bloquea a: HU-02 (el paisaje es del tema Cervatillo).

## Decisiones confirmadas
- Cervatillo kawaii canela con motas, barriga, hocico y cola crema, mejillas
  rosas, cuernitos madera clara y contorno marrón oscuro. — fuente: usuario
  (2026-12-15)
- Gorro de Papá Noel con un cascabelito en la borla y acebo en un cuernito;
  sin collar ni bufanda. — fuente: usuario (2026-12-15)
- Trote ligero; gracias: brinco, sacudirse la nieve, atrapar un copo (la
  suave) y mover la cabeza con el cascabelito (sin sonido). — fuente:
  usuario (2026-12-15)
- «Cervatillo» / «Little fawn», `id` `fawn`, tras el Pingüinito; siempre
  disponible. — fuente: usuario (2026-12-15)
- Texto del lector de pantalla ES/EN del criterio de accesibilidad. —
  fuente: usuario (2026-12-15)
- Hasta HU-02, las montañas del zorro. — fuente: usuario (2026-12-15)
- Registro como el Pingüinito: `BallThemeId.fawn` (`isPet: true`),
  `_sheetPet` en `Pets`, assets en `pubspec.yaml`, `themeFawn` y
  `fawnSemantics` en los ARB. — fuente: `lib/ui/pet/pets.dart`,
  `lib/domain/models/ball_theme_id.dart`
- P2; tamaño y «Fondo animado» compartidos; el Zorrito por defecto; sin
  sonidos propios. — fuente: usuario (2026-12-15, «todo igual»)

## Buenas prácticas exigidas
- Tests: Test-First (`test-first`). Primero, en rojo, el test de la lámina
  (`test/tool/pets/fawn/fawn_sheet_test.dart`: forma, válida, determinista,
  al día y contraste de la silueta) y el del registro; los tests comunes de
  mascotas cubren selector, ajustes y vista.
- Diseño: `flutter-architecture`; sin código de mascota en `lib/` más allá
  del registro (el motor de láminas ya existe). Colores de la lámina en
  `tool/pets/fawn/`. SOLID, KISS y YAGNI.
- Accesibilidad: WCAG 2.1 AA, movimiento reducido, ≤ 3 destellos/s.
- Seguridad y privacidad: sin red ni disco; la lámina va como asset.
- Errores: los del motor (fallo de carga registrado en depuración).
- Licencias: el arte del cervatillo, en `ASSETS_LICENSES.md`.
- Documentación: README (temas) y `specs/019-cervatillo-navideno/`.

## Definition of Done
- [ ] Boceto del cervatillo aprobado por el usuario antes de dibujarlo
- [ ] Lámina creada con la skill; pasa el validador; hoja de contacto revisada
- [ ] Todos los criterios Given/When/Then pasan con tests automatizados
- [ ] Los tests de las otras seis mascotas siguen en verde
- [ ] Gates en verde (format, analyze, cobertura ≥ 80 %, CI)
- [ ] Capturas en el PR (claro y oscuro; feliz, cada gracia, triste y dormido) y hoja de contacto
- [ ] Arte en `ASSETS_LICENSES.md`; textos ES/EN
- [ ] Review `code-review-ponytail --post` en el PR

## Fuera de alcance
- El bosque nevado navideño (HU-02).
- Disponibilidad por temporada; sonido de cascabel; nariz roja.
- Otras variantes (sin gorro, otros colores): solo si se piden.

## Handoff
`architect`: la HU sigue el camino del Pingüinito (plan 010, HU-03) sin
tocar el motor. Debe fijar la celda y la línea de suelo (por defecto de la
especificación salvo que los cuernos y el gorro pidan más alto), cómo se
dibujan gorro, borla y acebo con el muñeco de `tool/pet_sheet/rig/`, y qué
fotogramas y duraciones lleva cada fila.
