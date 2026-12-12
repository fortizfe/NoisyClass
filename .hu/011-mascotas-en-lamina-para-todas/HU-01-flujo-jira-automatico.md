# HU-01 — Las tarjetas de Jira se mueven solas durante el ciclo de una HU
Plan: [README](README.md) · Jira: [NOISY-55](https://fortizfe.atlassian.net/browse/NOISY-55) · Prioridad: P2 · Puntos: 3 · Labels: jira, skill
Clientes: skills y agentes globales de Claude Code (`~/.claude/`) y el perfil de NoisyClass

## Contexto y valor
Hoy las tarjetas de NOISY se mueven a mano, y las skills tienen prohibido
transicionarlas. El tablero no refleja en qué está cada HU hasta que alguien
lo actualiza. Con esta HU, cada paso del ciclo (planificar, diseñar, abrir el
PR, fusionarlo) mueve su tarjeta y la del Epic. Además, el flujo gana un
estado «En revisión» para ver qué está esperando review.

## Historias
- Como desarrollador quiero que la tarjeta de una HU pase sola a «En curso»
  cuando empieza su diseño, para no tener que acordarme de moverla.
- Como desarrollador quiero ver en «En revisión» las HUs con el PR abierto,
  para saber qué espera review.
- Como desarrollador quiero que la HU y su Epic pasen a «Listo» cuando se
  fusiona su PR, para que el tablero cuente la verdad.
- Como desarrollador de otros proyectos quiero que nada cambie si mi
  proyecto no declara su flujo de Jira, para no mover tarjetas sin querer.

## Criterios de aceptación

### Configuración
- **Dado** el workflow de NOISY, **cuando** empieza esta HU, **entonces** el
  usuario ha creado en Jira el estado «En revisión» (categoría «en curso»)
  entre «En curso» y «Listo», con transiciones desde «En curso» y hacia
  «Listo». La HU comprueba con `listJiraStatuses` que existe; si no existe,
  para y se lo pide al usuario.
- **Dado** el `Project profile` de `CLAUDE.md`, **cuando** se completa la
  HU, **entonces** declara el sitio, la clave `NOISY`, los tipos (Epic,
  Historia), las convenciones de labels y el `Jira workflow`: los cuatro
  estados en orden y qué paso lleva a cada uno.
- **Dado** un proyecto sin `Jira workflow` en su perfil, **cuando** se usan
  las skills o los agentes, **entonces** no transicionan nada (como hoy).

### Transiciones
- **Dado** un plan o una HU que se sincroniza con Jira, **cuando** se crean
  las tarjetas, **entonces** quedan en «Por hacer», y su clave se escribe en
  el README y en cada HU.
- **Dado** una HU con clave en «Por hacer», **cuando** `architect-agent`
  empieza a diseñarla, **entonces** la Historia pasa a «En curso», y el Epic
  también si estaba en «Por hacer».
- **Dado** una HU en «En curso», **cuando** se abre su PR (rama y título con
  la clave `NOISY-NN`), **entonces** quien lo abre pasa la Historia a «En
  revisión».
- **Dado** un PR de una HU cuya Historia sigue «En curso», **cuando**
  `reviewer-agent` empieza a revisarlo, **entonces** la pasa a «En
  revisión».
- **Dado** que la review pide cambios, **cuando** se suben, **entonces** la
  Historia se queda en «En revisión».
- **Dado** una HU cuyo PR está fusionado, **cuando** se ejecuta «cerrar HU»
  (lo pide el usuario, o la lanza `architect-agent` al empezar la siguiente
  HU del plan), **entonces** se busca su PR por la rama (que acaba en
  `-NOISY-NN`, nunca por texto), se comprueba con `gh` que está fusionado y
  la Historia pasa a «Listo». Si era la última HU del Epic que no estaba en
  «Listo», el Epic también pasa.
- **Dado** «cerrar HU» con el PR abierto, cerrado sin fusionar, sin PR o con varios,
  **cuando** se ejecuta, **entonces** no transiciona nada y lo dice.

### Casos borde
- **Dado** una tarjeta que ya está en el estado de destino o más adelante,
  **cuando** toca moverla, **entonces** no se hace nada (nunca retrocede).
- **Dado** que la transición no existe desde el estado actual o Jira
  responde con error, **cuando** se intenta mover, **entonces** no se
  reintenta en bucle: se avisa al usuario con la clave, el estado actual y
  el de destino, y el trabajo de la HU sigue.
- **Dado** una HU sin clave de Jira, **cuando** toca moverla, **entonces**
  se avisa y no se busca la tarjeta por texto.
- **Dado** el destino de cada transición, **cuando** se elige, **entonces**
  se busca por el estado al que lleva (`listJiraIssueTransitions`), no por
  el nombre de la transición.

### Skills y agentes
- **Dado** `plan-hu`, `user-story` y `product-owner-agent`, **cuando** se
  completa la HU, **entonces** su regla «nunca transiciones» queda así:
  «salvo lo que declare el `Jira workflow` del proyecto».
- **Dado** `user-story`, **cuando** se completa la HU, **entonces** tiene
  una sección «Jira workflow» con las transiciones, los casos borde y la
  acción «cerrar HU», que las demás skills y agentes enlazan en vez de
  repetirla.
- **Dado** `architect-agent`, los agentes que abren PRs y `reviewer-agent`,
  **cuando** se completa la HU, **entonces** cada uno aplica su transición.
  `reviewer-agent` sigue sin editar código, aprobar ni fusionar: solo mueve
  la tarjeta.

## Dependencias
Bloqueada por: — (el estado «En revisión» lo crea antes el usuario en
Jira). · Bloquea a: HU-03 (desde ella, el plan usa el flujo automático).

## Decisiones confirmadas
- Estados «Por hacer → En curso → En revisión → Listo»; «En revisión» es
  nuevo y lo crea el usuario (el MCP no cambia workflows). — fuente: usuario
  (2026-12-12)
- «En revisión» al abrir el PR; si no, al empezar `reviewer-agent`. Sin
  vuelta a «En curso». — fuente: usuario (2026-12-12)
- «Listo» con «cerrar HU», que comprueba el merge con `gh`. Sin GitHub
  Action. — fuente: usuario (2026-12-12)
- Va en las skills y los agentes globales, activado por el perfil del
  proyecto. — fuente: usuario (2026-12-12)
- Clave en la HU, en la rama y en el título del PR. — fuente: usuario
  (2026-12-12)

## Buenas prácticas exigidas
- Tests: las skills no tienen tests automáticos. Se prueba el flujo de punta
  a punta con la propia HU-01 en NOISY (sus estados quedan en el changelog
  de Jira) y se comprueba que en un proyecto sin `Jira workflow` no se mueve
  nada.
- Diseño: KISS y YAGNI. Una sola definición de las reglas (en `user-story`)
  que los demás enlazan.
- Seguridad: sin secretos nuevos; usa el MCP de Atlassian y `gh` ya
  autenticados. Nunca acciones destructivas en Jira.
- Errores: cada fallo de transición se comunica al usuario y no bloquea la HU.
- Documentación: `CLAUDE.md` (perfil) y las skills y agentes afectados.

## Definition of Done
- [ ] «En revisión» existe en el workflow de NOISY
- [ ] `Jira workflow` declarado en el `Project profile` de `CLAUDE.md`
- [ ] Skills y agentes actualizados; la regla «nunca transiciones» solo cede ante el perfil
- [ ] La propia Historia de HU-01 recorre Por hacer → En curso → En revisión → Listo sola
- [ ] Comprobado que un proyecto sin `Jira workflow` no mueve tarjetas
- [ ] Revisión de `reviewer-agent`

## Fuera de alcance
- GitHub Actions o webhooks que muevan tarjetas.
- Volver a «En curso» cuando la review pide cambios.
- Sprints, asignaciones, story points automáticos o registro de horas.

## Handoff
`architect-agent` debe decidir:
- El formato exacto del bloque `Jira workflow` del perfil y qué fichero de
  cada skill o agente cambia (los cambios en `~/.claude/` no van en el PR
  del repo: cómo se revisan y se versionan).
- Qué agentes abren PRs hoy (implementadores, `/ship`) y dónde se engancha
  la transición a «En revisión».
