# HU-01 — El Gatito, rehecho desde cero de perfil
Plan: [README](README.md) · Jira: [NOISY-77](https://fortizfe.atlassian.net/browse/NOISY-77) · Prioridad: P2 · Puntos: 3 · Labels: temas, animación, láminas, gatito
Clientes: web, macOS, Windows, Linux, Android, iOS

## Contexto y valor
El Gatito pasa casi todo el tiempo de lado, y su lámina actual (plan 011,
HU-07) mezcla un cuerpo de perfil con una cara de tres cuartos y dos ojos;
además, su gracia «perseguirse la cola» gira el cuerpo y se aplasta en una
raya, algo que la skill ya no admite. Esta HU lo rehace desde cero con
`crear-mascota` en modo rehacer, en perfil puro y con el muñeco 3D que ya
usan el Zorrito, el Conejito, el Elefantito y el Pandita: colores, paseo,
gracias y texto del lector nuevos, conservando su nombre, su `id` y sus
tejados.

## Historias
- Como alumno quiero ver un Gatito que se lea bien de lado mientras
  pasea, hace sus gracias, se pone triste y duerme.
- Como docente quiero que mi tema «Gatito» siga eligiéndose igual
  (nombre y tejados) aunque el gato sea nuevo.
- Como alumno con movimiento reducido quiero ver al Gatito quieto y, como
  mucho, su gracia suave.

## Criterios de aceptación

### Recoger cómo es y boceto
- **Dado** esta HU, **cuando** empieza, **entonces** el Gatito se rehace
  con `crear-mascota` en modo rehacer: conserva animal, `id` (`kitten`),
  nombres ES/EN y tejados; el usuario decide en el paso 1 colores,
  paseo, 4 gracias (ninguna gira) y cuál es la suave, y el texto del
  lector ES/EN.
- **Dado** el boceto, **cuando** se enseña, **entonces** muestra la lámina
  actual («Ahora»), cada fila nueva sobre los tejados de día y de noche (las
  de dormir también en la noche al dormir), la silueta de pie y las vistas
  del muñeco; y el usuario lo aprueba antes de escribir código de dibujo.
- **Dado** el boceto aprobado, **cuando** se dibuja, **entonces** el arte
  va en `tool/pets/kitten/` sobre el muñeco de `tool/pet_sheet/rig/`
  (borrando los ficheros que no use), la lámina en `assets/pets/kitten/` y
  el test en `test/tool/pets/kitten/`.

### Perspectiva lateral
- **Dado** el Gatito de pie en `idle`, **cuando** lo veo, **entonces**
  está en perfil puro mirando a la derecha: un ojo (test, en rojo primero
  con la lámina actual, que muestra dos), el hocico con sus bigotes como
  parte del contorno de la cabeza, la oreja lejana detrás y desplazada, la
  cabeza unida al cuerpo, la cola nace de la grupa y las patas van por
  pares con las lejanas desplazadas y un tono más oscuras.
- **Dado** cualquier fila, **cuando** se exporta, **entonces** ningún
  fotograma mide menos de 100 px de ancho (test).
- **Dado** cualquier fotograma, **cuando** lo veo, **entonces** el tono
  lejano pinta solo las partes del lado que no da al espectador: alguna en
  `idle` y nunca las cercanas enteras (test).
- **Dado** las gracias, **cuando** se reproducen, **entonces** ninguna
  gira el cuerpo ni lo aplasta en horizontal; `trick-chase-tail` ya no
  existe.
- **Dado** la hoja de contacto, **cuando** se revisa, **entonces** cumple
  la lista de la skill, incluida la perspectiva lateral.

### Forma de la lámina
- **Dado** la lámina, **cuando** se lee su `pet.json`, **entonces** tiene
  los estados obligatorios y las 4 gracias elegidas en el orden aprobado,
  una sola suave (la elegida) y los nombres ES/EN de siempre (test, en
  rojo primero).
- **Dado** el texto del lector aprobado, **cuando** cambia respecto al
  actual, **entonces** se actualiza en `pet.json` y en `kittenSemantics` de
  `lib/l10n/app_es.arb` y `app_en.arb`; si no cambia, nada en `lib/` se
  toca.

### Lo que no cambia
- **Dado** la app, **cuando** se fusiona la HU, **entonces** el tema
  Gatito, su `BallThemeId.kitten`, su nombre y sus tejados son los de antes,
  y el docente que lo tenía elegido sigue viéndolo sin hacer nada.
- **Dado** las demás mascotas, **cuando** se fusiona la HU, **entonces** se
  dibujan y comportan igual y sus tests siguen en verde.

### Validez, accesibilidad y licencia
- **Dado** su lámina, **cuando** se exporta, **entonces** pasa el
  validador, es determinista y es la versionada (test).
- **Dado** el Gatito sobre los tejados de día, en la noche al dormir y de
  noche, **cuando** lo veo, **entonces** su silueta destaca a ≥ 3:1 (test,
  con los detalles grandes de los tejados que ya comprueba hoy).
- **Dado** cualquier fila, **cuando** se mueve, **entonces** nunca hay más
  de 3 destellos por segundo.
- **Dado** el movimiento reducido, **cuando** está activo, **entonces** la
  imagen fija es el primer fotograma de `idle` y la única gracia es la
  suave elegida.
- **Dado** `ASSETS_LICENSES.md`, **cuando** se completa la HU, **entonces**
  la entrada del Gatito se reescribe en su sitio con la lámina nueva y
  dice que sustituye a la del plan 011, HU-07.

## Dependencias
Bloqueada por: — · Bloquea a: —

## Decisiones confirmadas
- Rehacer con `crear-mascota` en modo rehacer, con el muñeco 3D
  compartido. — fuente: usuario (2026-12-14)
- Desde cero: colores, paseo, 4 gracias, suave y texto del lector nuevos;
  se conservan `id`, nombres y bosque. — fuente: usuario (2026-12-14)
- Perfil puro. — fuente: usuario (2026-12-14)
- Sin «perseguirse la cola» y sin gracias que giren. — fuente: usuario
  (2026-12-14)
- El ARB solo se toca si el texto del lector cambia. — fuente: usuario
  (2026-12-14)
- Una sola HU y un solo PR; P2, 3 puntos; sin `architect` ni `specs/`.
  — fuente: usuario (2026-12-14, «igual que 017»)

## Buenas prácticas exigidas
- Tests: Test-First (`test-first`). Un solo ojo de perfil y la forma
  nueva, primero y en rojo con la lámina actual; ancho mínimo y tono
  lejano; siguen los de validez, determinismo, lámina al día y contraste.
- Diseño: `flutter-architecture` (una clase por fichero, también en
  `tool/pets/kitten/`), `flutter-design`, `apple-design`, `animate`. SOLID,
  KISS y YAGNI; reutilizar `tool/pet_sheet/rig/`.
- Accesibilidad: contraste ≥ 3:1 de la silueta; ≤ 3 destellos/s;
  movimiento reducido con la gracia suave.
- Seguridad y privacidad: sin red ni disco; la lámina va como asset.
- Licencias: `ASSETS_LICENSES.md` actualizado en su sitio.
- Documentación: sin cambios en la documentación de usuario.
- Jira: rama y título del PR con la clave de esta HU.

## Definition of Done
- [ ] Boceto aprobado por el usuario antes de dibujar
- [ ] Lámina rehecha con `crear-mascota` (modo rehacer); pasa el validador
- [ ] Todos los criterios Given/When/Then pasan con tests automatizados
- [ ] Hoja de contacto en el PR, junto a la anterior
- [ ] `ASSETS_LICENSES.md` actualizado (y las ARB, si cambió el texto)
- [ ] `dart format`, `flutter analyze` y CI en verde
- [ ] Revisión `code-review-ponytail --post` en el PR; tarjeta de Jira en «Listo» tras el merge

## Fuera de alcance
- Rediseñar los tejados.
- Cambiar `id`, nombres o paisaje.
- Rehacer otras mascotas (cada una, su HU).
- Cambiar el formato de lámina, el validador o el motor de la app.

## Handoff
Sin `architect` ni `specs/`. Siguiente paso: `crear-mascota` en modo
rehacer con esta HU. El boceto debe resolver cómo se ve de perfil el
Gatito: un solo ojo, el hocico corto con bigotes, las orejas puntiagudas
en profundidad, la cola que nace de la grupa y las patas finas por pares.
