# HU-02 — Modo «sustituir una mascota existente» en `crear-mascota`
Plan: [README](README.md) · Jira: [NOISY-56](https://fortizfe.atlassian.net/browse/NOISY-56) · Prioridad: P2 · Puntos: 2 · Labels: láminas, skill, temas
Clientes: repositorio (Claude Code, `.claude/skills/crear-mascota`)

## Contexto y valor
Hoy `crear-mascota` solo crea mascotas nuevas, y su paso 1 rechaza repetir un
animal o un nombre que ya estén en `Pets`. Para rehacer el zorro, el conejo,
el elefante, el panda y el gato con la skill, esta necesita un modo que
parta de una mascota que ya existe, conserve su identidad y lo demás lo
rediseñe.

## Historias
- Como desarrollador quiero pedir «rehaz el Zorrito con la skill» y que la
  skill sepa que es una sustitución, para no tener que esquivar sus
  comprobaciones de animal y nombre repetidos.
- Como docente quiero que la mascota rediseñada siga siendo «mi» Zorrito
  (mismo nombre, mismo paisaje y tema guardado), para no notar nada raro
  salvo que es más bonita.

## Criterios de aceptación
- **Dado** una petición para rehacer, sustituir o pasar a lámina una
  mascota que ya está en `Pets` y no tiene lámina, **cuando** se usa la
  skill, **entonces** entra en modo sustituir y lo dice al empezar.
- **Dado** el modo sustituir, **cuando** recoge cómo es (paso 1),
  **entonces** fija sin preguntar el animal, el `id` (igual al nombre de su
  `BallThemeId`), los nombres ES/EN del ARB y el paisaje actual. Pregunta
  solo los colores, el paseo, las gracias (y cuál es la suave) y el texto
  del lector de pantalla, y ofrece los actuales como punto de partida sin
  obligar a mantenerlos.
- **Dado** el modo sustituir, **cuando** comprueba duplicados, **entonces**
  no rechaza el animal ni el nombre de la mascota que se sustituye, pero sí
  los de cualquier otra.
- **Dado** el boceto del modo sustituir, **cuando** se muestra, **entonces**
  enseña, además de lo de siempre, la mascota actual a su lado (captura del
  dibujo en código o una tira de sus posturas) para comparar, y sigue
  pidiendo la aprobación explícita.
- **Dado** el modo sustituir, **cuando** termina, **entonces** el resumen
  recuerda que registrar la lámina en la app y borrar el código viejo
  (drawing, painter, preview, vista, ViewModel y gracias de
  `lib/domain/<pet>/`) lo hace la HU de la mascota, no la skill.
- **Dado** una mascota que ya tiene lámina (el pingüino), **cuando** se pide
  sustituirla, **entonces** la skill lo rechaza y explica que esta versión
  solo cubre las mascotas en código.
- **Dado** el modo de mascota nueva, **cuando** se usa, **entonces** se
  comporta igual que hoy.
- **Dado** la entrada de licencia del modo sustituir, **cuando** se escribe,
  **entonces** dice que sustituye el arte en código anterior y la entrada
  antigua de esa mascota en `ASSETS_LICENSES.md` se actualiza, no se
  duplica.

## Dependencias
Bloqueada por: — · Bloquea a: HU-03 a HU-07.

## Decisiones confirmadas
- Solo se añade el modo sustituir; registrar en la app y borrar el código
  viejo quedan fuera de la skill. — fuente: usuario (2026-12-12)
- Se mantienen el animal, el id, los nombres ES/EN y el paisaje; el resto
  se rediseña libremente. — fuente: usuario (2026-12-12)

## Buenas prácticas exigidas
- Tests: la skill no tiene tests automáticos; se valida usándola en HU-03
  (el zorro). Las comprobaciones de la lámina siguen en el test de cada
  mascota.
- Diseño: KISS. El modo sustituir es una variante de los pasos 1, 2 y 6, no
  una skill nueva. La especificación del formato no cambia.
- Seguridad y privacidad: igual que la skill (sin red ni arte de terceros).
- Documentación: `SKILL.md` de `crear-mascota` y la línea de `CLAUDE.md`
  sobre pet sheets.

## Definition of Done
- [ ] `crear-mascota` con el modo sustituir descrito y su descripción (frontmatter) actualizada para que se dispare con «rehaz/sustituye/pasa a lámina»
- [ ] El modo de mascota nueva sin cambios
- [ ] Revisión de `reviewer-agent`; CI en verde

## Fuera de alcance
- Que la skill registre la mascota en la app o borre código.
- Sustituir mascotas que ya están en lámina.
- Rediseñar paisajes.

## Handoff
`architect-agent` debe decidir cómo se captura la mascota actual para el
boceto (captura de un golden, tira de posturas o vista previa) sin añadir
herramientas que luego se borran.
