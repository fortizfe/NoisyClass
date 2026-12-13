# HU-01 — El Elefantito se ve bien de lado
Plan: [README](README.md) · Jira: [NOISY-73](https://fortizfe.atlassian.net/browse/NOISY-73) · Prioridad: P2 · Puntos: 3 · Labels: temas, animación, láminas, elefantito
Clientes: web, macOS, Windows, Linux, Android, iOS

## Contexto y valor
El Elefantito pasa casi todo el tiempo de lado, y su lámina actual (plan
011, HU-05) se ve mal así: mezcla una cara de tres cuartos con dos ojos con
un cuerpo de perfil, su oreja es un óvalo plano visto de frente que tapa
media cabeza, tiene cuatro patas iguales en fila y la cabeza apoyada en el
cuerpo sin cuello. Esta HU lo rehace en perfil puro con `crear-mascota` en
modo rehacer, con el muñeco 3D que ya usan el Zorrito y el Conejito, para
que las tres mascotas se vean igual de bien de lado.

## Historias
- Como alumno quiero ver un Elefantito que se lea bien de lado mientras
  pasea, hace sus gracias, se pone triste y duerme.
- Como docente quiero que mi tema «Elefantito» siga igual (nombre, sabana y
  comportamiento) y solo cambie su dibujo.

## Criterios de aceptación

### Boceto y creación con la skill
- **Dado** esta HU, **cuando** empieza, **entonces** el Elefantito se
  rehace con `crear-mascota` en modo rehacer: conserva animal, `id`
  (`elephant`), nombres ES/EN y sabana; el boceto muestra la lámina actual
  («Ahora»), la silueta de pie y las vistas del muñeco; y el usuario lo
  aprueba antes de escribir código de dibujo.
- **Dado** el boceto aprobado, **cuando** se dibuja, **entonces** el arte
  va en `tool/pets/elephant/` sobre el muñeco de `tool/pet_sheet/rig/`, la
  lámina en `assets/pets/elephant/` y el test en
  `test/tool/pets/elephant/`.

### Perspectiva lateral
- **Dado** el Elefantito de pie en `idle`, **cuando** lo veo, **entonces**
  está en perfil puro mirando a la derecha: un ojo (test, en rojo primero
  con la lámina actual, que muestra dos), la trompa como parte del
  contorno de la cabeza, la oreja cercana como un abanico al lado de la
  cabeza sin taparle la cara y la lejana asomando detrás, la cabeza unida
  al cuerpo, y las patas lejanas desplazadas y un tono más oscuras.
- **Dado** cualquier fila, **cuando** se exporta, **entonces** ningún
  fotograma mide menos de 100 px de ancho (test).
- **Dado** cualquier fotograma, **cuando** lo veo, **entonces** el tono
  oscuro (`bodyShade`) pinta solo las partes del lado que no da al
  espectador: alguna en `idle` y nunca las cercanas enteras (test).
- **Dado** la hoja de contacto, **cuando** se revisa, **entonces** cumple
  la lista de la skill, incluida la perspectiva lateral.

### Lo que no cambia
- **Dado** la app, **cuando** se fusiona la HU, **entonces** el tema
  Elefantito, su `BallThemeId.elephant`, sus nombres, su texto del lector,
  sus colores, su paseo, sus cuatro gracias con «mover la trompa» como la
  suave, triste y dormido, y su comportamiento son los de antes; nada en
  `lib/` cambia.
- **Dado** las demás mascotas, **cuando** se fusiona la HU, **entonces** se
  dibujan y comportan igual y sus tests siguen en verde.

### Validez, accesibilidad y licencia
- **Dado** su lámina, **cuando** se exporta, **entonces** pasa el
  validador, es determinista y es la versionada (test).
- **Dado** el Elefantito sobre la sabana de día, en la noche al dormir y de
  noche, **cuando** lo veo, **entonces** su silueta destaca a ≥ 3:1 (test,
  con los detalles grandes de la sabana que ya comprueba hoy).
- **Dado** cualquier fila, **cuando** se mueve, **entonces** nunca hay más
  de 3 destellos por segundo.
- **Dado** el movimiento reducido, **cuando** está activo, **entonces** la
  imagen fija es el primer fotograma de `idle` y la única gracia es «mover
  la trompa», como hoy.
- **Dado** `ASSETS_LICENSES.md`, **cuando** se completa la HU, **entonces**
  la entrada del Elefantito se reescribe en su sitio con la lámina nueva y
  dice que sustituye a la del plan 011, HU-05.

## Dependencias
Bloqueada por: — · Bloquea a: —

## Decisiones confirmadas
- Rehacer con `crear-mascota` en modo rehacer, con el muñeco 3D
  compartido. — fuente: usuario (2026-12-13)
- Perfil puro, como el Zorrito y el Conejito. — fuente: usuario
  (2026-12-13)
- Mismos colores, paseo, cuatro gracias y texto del lector. — fuente:
  usuario (2026-12-13)
- Test en rojo primero: un solo ojo de perfil. — fuente: usuario
  (2026-12-13)
- Una sola HU y un solo PR; P2, 3 puntos. — fuente: usuario (2026-12-13)
- Sin `architect` ni `specs/`: no toca `lib/`. — fuente: usuario
  (2026-12-13, «todo igual»)

## Buenas prácticas exigidas
- Tests: Test-First (`test-first`). Un solo ojo de perfil, primero y en
  rojo con la lámina actual; ancho mínimo y tono lejano; siguen los de
  forma, validez, determinismo, lámina al día y contraste.
- Diseño: `flutter-architecture` (una clase por fichero, también en
  `tool/pets/elephant/`), `flutter-design`, `apple-design`, `animate`.
  SOLID, KISS y YAGNI; reutilizar `tool/pet_sheet/rig/`. Nada en `lib/`.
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
- Rediseñar la sabana.
- Rehacer otras mascotas (cada una, su HU).
- Cambiar el formato de lámina, el validador o el motor de la app.

## Handoff
Sin `architect` ni `specs/`. Siguiente paso: `crear-mascota` en modo
rehacer con esta HU. El boceto debe resolver cómo se ve de perfil el
Elefantito: la trompa saliendo de la cabeza, la oreja grande en
profundidad y las patas gruesas por pares.
