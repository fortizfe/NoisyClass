# HU-01 — El Conejito se ve bien de lado
Plan: [README](README.md) · Jira: [NOISY-71](https://fortizfe.atlassian.net/browse/NOISY-71) · Prioridad: P2 · Puntos: 3 · Labels: temas, animación, láminas, conejito
Clientes: web, macOS, Windows, Linux, Android, iOS

## Contexto y valor
El Conejito pasa casi todo el tiempo de lado, y su lámina actual (plan 011,
HU-04) se ve mal así: mezcla una cara de tres cuartos con dos ojos con un
cuerpo de perfil, tiene las orejas simétricas como de frente, la cabeza es
un círculo apoyado en el cuerpo sin cuello, y en el *binky* se aplasta en
una raya al girar. Esta HU lo rehace en perfil puro con `crear-mascota` en
modo rehacer, como el Zorrito del plan 014, para que las dos mascotas se
vean igual de bien de lado.

## Historias
- Como alumno quiero ver un Conejito que se lea bien de lado mientras
  salta, hace sus gracias, se pone triste y duerme.
- Como docente quiero que mi tema «Conejito» siga igual (nombre, prado y
  comportamiento) y solo cambie su dibujo.

## Criterios de aceptación

### Boceto y creación con la skill
- **Dado** esta HU, **cuando** empieza, **entonces** el Conejito se rehace
  con `crear-mascota` en modo rehacer: conserva animal, `id` (`bunny`),
  nombres ES/EN y prado; el boceto muestra la lámina actual («Ahora»), la
  silueta de pie y las vistas del giro; y el usuario lo aprueba antes de
  escribir código de dibujo.
- **Dado** el boceto aprobado, **cuando** se dibuja, **entonces** el arte
  va en `tool/pets/bunny/`, la lámina en `assets/pets/bunny/` y el test en
  `test/tool/pets/bunny/`.

### Perspectiva lateral
- **Dado** el Conejito de pie en `idle`, **cuando** lo veo, **entonces**
  está en perfil puro mirando a la derecha: un ojo, el hocico como parte
  del contorno de la cabeza, la oreja lejana detrás y desplazada respecto a
  la cercana, la cabeza unida al cuerpo, y las patas lejanas desplazadas y
  un tono más oscuras.
- **Dado** `trick-binky`, **cuando** gira, **entonces** pasa por vistas
  dibujadas (tres cuartos, de frente o de espaldas, el otro perfil) y
  ningún fotograma de ninguna fila mide menos de 100 px de ancho (test, en
  rojo primero con la lámina actual).
- **Dado** cualquier fotograma en que mira a la izquierda o en tres
  cuartos, **cuando** lo veo, **entonces** las partes de tono oscuro
  (`bodyShade`) son las del lado que no da al espectador (test).
- **Dado** la hoja de contacto, **cuando** se revisa, **entonces** cumple
  la lista de la skill, incluida la perspectiva lateral.

### Lo que no cambia
- **Dado** la app, **cuando** se fusiona la HU, **entonces** el tema
  Conejito, su `BallThemeId.bunny`, sus nombres, su texto del lector, sus
  colores (como mucho, un tono más oscuro para lo lejano), su paseo a
  saltitos, sus cuatro gracias con «saludar» como la suave, triste y
  dormido, y su comportamiento son los de antes; nada en `lib/` cambia.
- **Dado** las demás mascotas, **cuando** se fusiona la HU, **entonces** se
  comportan igual y sus tests siguen en verde.

### Validez, accesibilidad y licencia
- **Dado** su lámina, **cuando** se exporta, **entonces** pasa el
  validador, es determinista y es la versionada (test).
- **Dado** el Conejito sobre el prado de día, en la noche al dormir y de
  noche, **cuando** lo veo, **entonces** su silueta destaca a ≥ 3:1
  (test, con los detalles grandes del prado que ya comprueba hoy).
- **Dado** cualquier fila, **cuando** se mueve, **entonces** nunca hay más
  de 3 destellos por segundo.
- **Dado** el movimiento reducido, **cuando** está activo, **entonces** la
  imagen fija es el primer fotograma de `idle` y la única gracia es
  «saludar», como hoy.
- **Dado** `ASSETS_LICENSES.md`, **cuando** se completa la HU, **entonces**
  la entrada del Conejito se reescribe en su sitio con la lámina nueva y
  dice que sustituye a la del plan 011, HU-04.

## Dependencias
Bloqueada por: — · Bloquea a: —

## Decisiones confirmadas
- Rehacer con `crear-mascota` en modo rehacer. — fuente: usuario
  (2026-12-13)
- Perfil puro, como el Zorrito. — fuente: usuario (2026-12-13)
- Mismos colores, paseo a saltitos, cuatro gracias (con el *binky* girando
  por vistas reales) y texto del lector. — fuente: usuario (2026-12-13)
- Una sola HU y un solo PR; P2, 3 puntos. — fuente: usuario (2026-12-13)
- Sin `architect` ni `specs/`: no toca `lib/`. — fuente: usuario
  (2026-12-13, «todo igual»)

## Buenas prácticas exigidas
- Tests: Test-First (`test-first`). El ancho mínimo por fotograma y el tono
  de lo lejano, primero y en rojo con la lámina actual; siguen los de forma,
  validez, determinismo, lámina al día y contraste.
- Diseño: `flutter-architecture` (una clase por fichero, también en
  `tool/pets/bunny/`), `flutter-design`, `apple-design`, `animate`. SOLID,
  KISS y YAGNI. Nada en `lib/`.
- Accesibilidad: contraste ≥ 3:1 de la silueta; ≤ 3 destellos/s;
  movimiento reducido sin cambios.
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
- Colores, paseo, gracias, nombres o texto del lector nuevos.
- Rediseñar el prado.
- Rehacer otras mascotas (cada una, su HU).
- Cambiar el formato de lámina, el validador o el motor de la app.

## Handoff
Sin `architect` ni `specs/`. Siguiente paso: `crear-mascota` en modo
rehacer con esta HU. El boceto debe resolver cómo se ve de perfil el
Conejito (hocico, orejas largas en profundidad, patas traseras grandes) y
las vistas del *binky*.
