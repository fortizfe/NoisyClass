# HU-01 — El Zorrito se ve bien de lado
Plan: [README](README.md) · Jira: [NOISY-69](https://fortizfe.atlassian.net/browse/NOISY-69) · Prioridad: P2 · Puntos: 3 · Labels: temas, animación, láminas, zorrito
Clientes: web, macOS, Windows, Linux, Android, iOS

## Contexto y valor
El Zorrito pasa casi todo el tiempo de lado, y su lámina actual (plan 011,
HU-03) se ve mal así: mezcla una cara de tres cuartos con un cuerpo de
perfil, pone las cuatro patas en fila, tiene las orejas simétricas, no tiene
cuello, y al girar se aplasta en una raya. Esta HU lo rehace en perfil puro
con la skill `crear-mascota`, que antes se amplía para poder rediseñar una
mascota que ya sale de su lámina y para exigir una perspectiva lateral
coherente a cualquier mascota.

## Historias
- Como alumno quiero ver un Zorrito que se lea bien de lado mientras
  pasea, hace sus gracias, se pone triste y duerme.
- Como docente quiero que mi tema «Zorrito» siga igual (nombre, paisaje,
  comportamiento) y solo cambie su dibujo.
- Como desarrollador quiero que `crear-mascota` sepa rehacer una mascota
  que ya está en lámina y que compruebe la perspectiva lateral, para que
  las siguientes mascotas no repitan estos fallos.

## Criterios de aceptación

### La skill `crear-mascota`
- **Dado** una mascota que ya sale de su lámina, **cuando** se pide
  rehacerla, **entonces** la skill entra en modo «rehacer»: conserva animal,
  `id`, nombres ES/EN y paisaje; parte de sus colores, filas y textos;
  muestra la lámina actual («Ahora») en el boceto; reescribe
  `tool/pets/<id>/` y `assets/pets/<id>/`; y reescribe su entrada de
  `ASSETS_LICENSES.md` sin duplicarla.
- **Dado** cualquier mascota, **cuando** se diseña, **entonces** la skill
  exige una vista coherente en perfil (sección «Perspectiva lateral»): la
  misma vista en cabeza y cuerpo, cabeza unida al cuerpo, orejas y patas en
  profundidad, giros por vistas dibujadas y nunca aplastados, y la silueta
  de pie reconocible. El boceto muestra la silueta y las vistas del giro, y
  la hoja de contacto se revisa con esos puntos.

### El Zorrito
- **Dado** esta HU, **cuando** empieza, **entonces** el Zorrito se rehace
  con `crear-mascota` en modo rehacer, y el usuario aprueba su boceto antes
  de dibujarlo.
- **Dado** el Zorrito de pie en `idle`, **cuando** lo veo, **entonces** se
  ve en perfil puro mirando a la derecha: un ojo, el hocico como parte del
  contorno de la cabeza, la oreja lejana detrás de la cercana, cuello,
  patas lejanas desplazadas y más oscuras, y muslo trasero en gota.
- **Dado** `trick-spin` y `trick-chase-tail`, **cuando** gira, **entonces**
  pasa por tres cuartos, de frente, el otro perfil y de espaldas, y ningún
  fotograma mide menos de 100 px de ancho (test).
- **Dado** su lámina, **cuando** se exporta, **entonces** pasa el validador,
  es determinista y es la versionada en `assets/pets/fox/` (test).
- **Dado** el Zorrito sobre las montañas de día, en la noche al dormir y de
  noche, **cuando** lo veo, **entonces** su silueta destaca a ≥ 3:1 (test).
- **Dado** la app, **cuando** se fusiona la HU, **entonces** el tema
  Zorrito, su `BallThemeId.fox`, sus nombres, su texto del lector, sus filas
  (paseo, gracias con «saludar» como la suave, triste y dormido) y su
  comportamiento no cambian; solo cambia `sheet.png`.
- **Dado** cualquier fila, **cuando** se mueve, **entonces** nunca hay más
  de 3 destellos por segundo.
- **Dado** las demás mascotas, **cuando** se fusiona la HU, **entonces** se
  comportan igual y sus tests siguen en verde.

### Licencia
- **Dado** `ASSETS_LICENSES.md`, **cuando** se completa la HU, **entonces**
  la entrada del Zorrito describe la lámina nueva, con la fecha del boceto,
  y dice que sustituye a la del plan 011, HU-03.

## Dependencias
Bloqueada por: — · Bloquea a: —

## Decisiones confirmadas
- Modo «rehacer» nuevo en la skill, en lugar de forzar el modo sustituir.
  — fuente: usuario (2026-12-13, «modificando la skill si es necesario»)
- Vista de perfil puro. — fuente: usuario (2026-12-13)
- Mismos colores, el mismo trote y las mismas cuatro gracias, con los giros
  dibujados en vistas reales; el texto del lector, sin cambios. — fuente:
  usuario (2026-12-13)
- Boceto aprobado el 2026-12-13 tras tres ajustes: sin el pico bajo la
  cabeza, la boca dentro del hocico y las orejas más separadas. — fuente:
  usuario (2026-12-13)
- Dibujo como muñeco 3D sencillo (esferas y cápsulas giradas y
  proyectadas). — fuente: boceto aprobado
  (`build/pet_sketches/fox/sketch.html`)
- Tono nuevo `socksShade` para los calcetines de las patas lejanas. —
  fuente: boceto aprobado
- Una sola HU y un solo PR; P2, 3 puntos. — fuente: usuario (2026-12-13)

## Buenas prácticas exigidas
- Tests: Test-First (`test-first`). La regla nueva (ancho mínimo de cada
  fotograma) primero y en rojo con la lámina actual; los tests existentes
  de la lámina (forma, válida, determinista, al día y contraste) siguen.
- Diseño: `flutter-architecture` (una clase por fichero, también en
  `tool/pets/fox/`), `flutter-design`, `apple-design`, `animate`. SOLID,
  KISS y YAGNI. Nada en `lib/`.
- Accesibilidad: contraste ≥ 3:1 de la silueta; ≤ 3 destellos/s.
- Seguridad y privacidad: sin red ni disco; la lámina va como asset.
- Licencias: `ASSETS_LICENSES.md` actualizado.
- Documentación: la skill `crear-mascota`; sin cambios en la documentación
  de usuario.
- Jira: rama y título del PR con la clave de esta HU.

## Definition of Done
- [ ] Skill `crear-mascota` con el modo rehacer y la sección «Perspectiva lateral»
- [ ] Boceto aprobado por el usuario antes de dibujar
- [ ] Lámina rehecha con `crear-mascota`; pasa el validador
- [ ] Todos los criterios Given/When/Then pasan con tests automatizados
- [ ] Hoja de contacto en el PR
- [ ] `ASSETS_LICENSES.md` actualizado
- [ ] `dart format`, `flutter analyze` y CI en verde
- [ ] Revisión `code-review-ponytail --post` en el PR; tarjeta de Jira en «Listo» tras el merge

## Fuera de alcance
- Colores, paseo, gracias, nombres y texto del lector nuevos.
- Rediseñar las montañas.
- Rehacer otras mascotas (cada una, su HU).
- Cambiar el formato de lámina, el validador o el motor de la app.

## Handoff
Sin `architect` ni `specs/`: no toca `lib/` y el diseño es el boceto
aprobado. Sigue el PR.
