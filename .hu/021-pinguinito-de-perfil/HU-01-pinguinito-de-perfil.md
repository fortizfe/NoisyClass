# HU-01 — El Pingüinito, rehecho desde cero de perfil
Plan: [README](README.md) · Jira: [NOISY-84](https://fortizfe.atlassian.net/browse/NOISY-84) · Prioridad: P2 · Puntos: 3 · Labels: temas, animación, láminas, pingüino
Clientes: web, macOS, Windows, Linux, Android, iOS

## Contexto y valor
El Pingüinito pasa casi todo el tiempo de lado, y su lámina actual (plan
010, HU-03) es anterior a la sección «Perspectiva lateral» de
`crear-mascota` y al muñeco 3D; además, su gracia «saltito con giro» gira
el cuerpo, algo que la skill ya no admite. Esta HU lo rehace desde cero con
`crear-mascota` en modo rehacer, en perfil puro y con el muñeco 3D que ya
usan las demás mascotas: paseo, gracias y dibujo nuevos, conservando sus
colores, su nombre, su `id`, su banquisa y su texto del lector.

## Historias
- Como alumno quiero ver un Pingüinito que se lea bien de lado mientras
  anadea, hace sus gracias, se pone triste y duerme.
- Como docente quiero que mi tema «Pingüinito» siga eligiéndose igual
  (nombre y banquisa) aunque el pingüino sea nuevo.
- Como alumno con movimiento reducido quiero ver al Pingüinito quieto y,
  como mucho, su gracia suave.

## Criterios de aceptación

### Boceto
- **Dado** el boceto, **cuando** se enseña, **entonces** muestra la lámina
  actual («Ahora»), cada fila nueva sobre la banquisa de día y de noche (las
  de dormir también en la noche al dormir), la silueta de pie y las vistas
  del muñeco; y el usuario lo aprueba antes de escribir código de dibujo.
- **Dado** el boceto aprobado, **cuando** se dibuja, **entonces** el arte
  va en `tool/pets/penguin/` sobre el muñeco de `tool/pet_sheet/rig/`
  (borrando los ficheros que no use), la lámina en `assets/pets/penguin/`
  y el test en `test/tool/pets/penguin/`.

### Perspectiva lateral
- **Dado** el Pingüinito de pie en `idle`, **cuando** lo veo, **entonces**
  está en perfil puro mirando a la derecha: un ojo (test, en rojo primero
  con la lámina actual), el pico como parte del contorno de la cabeza, la
  cabeza unida al cuerpo sin cuello marcado, la aleta lejana detrás del
  cuerpo y la pata lejana pegada a la cercana, asomando un poco y un tono
  más oscura.
- **Dado** cualquier fila, **cuando** se exporta, **entonces** ningún
  fotograma mide menos de 100 px de ancho (test).
- **Dado** cualquier fotograma, **cuando** lo veo, **entonces** el tono
  lejano pinta solo las partes del lado que no da al espectador: alguna en
  `idle` y nunca una parte cercana entera (test).
- **Dado** `walk`, **cuando** se reproduce, **entonces** anadea: pasitos
  cortos alternando las patas, cada una en el aire en al menos dos
  fotogramas, el cuerpo se balancea y las aletas se abren un poco; siempre
  queda un pie en el suelo y el bucle no salta.
- **Dado** las gracias, **cuando** se reproducen, **entonces** ninguna
  gira el cuerpo ni lo aplasta en horizontal; `trick-hop-spin` ya no
  existe.
- **Dado** la hoja de contacto, **cuando** se revisa, **entonces** cumple
  la lista de la skill, incluida la perspectiva lateral.

### Forma de la lámina
- **Dado** la lámina, **cuando** se lee su `pet.json`, **entonces** tiene
  los estados obligatorios y las gracias `trick-wave`, `trick-belly-slide`,
  `trick-flap` y `trick-fish`, en ese orden; una sola suave,
  `trick-wave`; y los nombres ES/EN y el texto del lector de siempre
  (test, en rojo primero).
- **Dado** `trick-fish`, **cuando** se reproduce, **entonces** el pececito
  sale, sube y lo traga dentro de la celda, con el mismo trazo que la
  figura, y la gracia empieza y acaba en la postura de pie.
- **Dado** `trick-belly-slide`, **cuando** se reproduce, **entonces** se
  tumba de perfil sobre la panza, se desliza un poco hacia delante sin
  salirse del margen y vuelve a ponerse de pie en el sitio.

### Lo que no cambia
- **Dado** la app, **cuando** se fusiona la HU, **entonces** el tema
  Pingüinito, su `BallThemeId.penguin`, su nombre, su texto del lector y
  su banquisa son los de antes, nada en `lib/` cambia, y el docente que lo
  tenía elegido sigue viéndolo sin hacer nada.
- **Dado** las demás mascotas, **cuando** se fusiona la HU, **entonces** se
  dibujan y comportan igual y sus tests siguen en verde.

### Validez, accesibilidad y licencia
- **Dado** su lámina, **cuando** se exporta, **entonces** pasa el
  validador, es determinista y es la versionada (test).
- **Dado** el Pingüinito sobre la banquisa de día, en la noche al dormir y
  de noche, **cuando** lo veo, **entonces** su silueta destaca a ≥ 3:1
  (test, con los detalles de la banquisa que ya comprueba hoy).
- **Dado** cualquier fila, **cuando** se mueve, **entonces** nunca hay más
  de 3 destellos por segundo.
- **Dado** el movimiento reducido, **cuando** está activo, **entonces** la
  imagen fija es el primer fotograma de `idle` y la única gracia es
  saludar.
- **Dado** `ASSETS_LICENSES.md`, **cuando** se completa la HU, **entonces**
  la entrada del Pingüinito se reescribe en su sitio con la lámina nueva y
  dice que sustituye a la del plan 010, HU-03.

## Dependencias
Bloqueada por: — · Bloquea a: —

## Decisiones confirmadas
- Rehacer con `crear-mascota` en modo rehacer, con el muñeco 3D
  compartido. — fuente: usuario (2026-12-16)
- Se conservan `id`, nombres, banquisa, colores y texto del lector; paseo,
  gracias y dibujo nuevos. — fuente: usuario (2026-12-16)
- Perfil puro. — fuente: usuario (2026-12-16)
- Paseo anadeando. — fuente: usuario (2026-12-16)
- Gracias `trick-wave` (suave), `trick-belly-slide`, `trick-flap`,
  `trick-fish`, en ese orden; sin «saltito con giro» ni gracias que giren.
  — fuente: usuario (2026-12-16)
- Una sola HU y un solo PR; P2, 3 puntos; sin `architect` ni `specs/`.
  — fuente: usuario (2026-12-16, «igual que 018»)

## Buenas prácticas exigidas
- Tests: Test-First (`test-first`). Un solo ojo de perfil y la forma
  nueva, primero y en rojo con la lámina actual; ancho mínimo y tono
  lejano; siguen los de validez, determinismo, lámina al día y contraste.
- Diseño: `flutter-architecture` (una clase por fichero, también en
  `tool/pets/penguin/`), `flutter-design`, `apple-design`, `animate`.
  SOLID, KISS y YAGNI; reutilizar `tool/pet_sheet/rig/`.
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
- [ ] `ASSETS_LICENSES.md` actualizado
- [ ] `dart format`, `flutter analyze` y CI en verde
- [ ] Revisión `code-review-ponytail --post` en el PR; tarjeta de Jira en «Listo» tras el merge

## Fuera de alcance
- Rediseñar la banquisa.
- Cambiar `id`, nombres, colores, texto del lector o paisaje.
- Rehacer otras mascotas (cada una, su HU).
- Cambiar el formato de lámina, el validador o el motor de la app.

## Handoff
Sin `architect` ni `specs/`. Siguiente paso: `crear-mascota` en modo
rehacer con esta HU. El boceto debe resolver cómo se ve de perfil el
Pingüinito: un solo ojo, el pico saliendo del contorno, la cabeza fundida
con el cuerpo, la aleta lejana detrás, las dos patas cortas (la lejana
asomando) y el anadeo.
