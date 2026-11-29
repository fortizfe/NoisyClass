# HU-09 — Tema burbujas
Plan: [README](README.md) · Jira: [NOISY-10](https://fortizfe.atlassian.net/browse/NOISY-10) · Prioridad: P3 · Puntos: 3 · Labels: animación, temas
Clientes: web, macOS, Windows, Linux, Android, iOS

## Contexto y valor
Un tema "al revés": las burbujas flotan hacia arriba y se pueden reventar.
Aporta variedad y un momento de juego tranquilo.

## Historias
- Como usuario quiero un tema de burbujas que suben con el ruido y que puedo
  reventar tocándolas.

## Criterios de aceptación
- **Dado** el tema "Burbujas", **cuando** está activo, **entonces** la gravedad va
  hacia arriba: en silencio las burbujas reposan en el techo y con ruido reciben un
  impulso hacia abajo proporcional al nivel × sensibilidad, sobre un fondo
  acuático propio.
- **Dado** una burbuja, **cuando** la toco o hago clic, **entonces** se revienta con
  una animación breve y reaparece otra desde fuera de la pantalla, así que el número
  total no cambia.
- **Dado** el movimiento reducido, **cuando** reviento una burbuja, **entonces** la
  animación es un fundido simple.
- **Dado** que salta un aviso, **cuando** el tema es burbujas, **entonces** se aplica
  la reacción de HU-03 adaptada (cambio de aspecto y "salto" hacia abajo).
- **Dado** el máximo de burbujas, **cuando** se anima, **entonces** se mantienen
  60 fps.
- **Dado** el selector de temas, **cuando** lo abro, **entonces** aparece "Burbujas" /
  "Bubbles" con su vista previa.

## Dependencias
Bloqueada por: HU-08 (modelo de temas) y HU-07 (toques) · Bloquea a: —

## Decisiones confirmadas
- El tema burbujas entra en v1 y las burbujas se revientan al tocarlas. — fuente: usuario (2026-11-29)
- Referencia: en bouncyballs.org la gravedad va hacia arriba, hay fondo submarino y las burbujas reaparecen al reventarlas. — fuente: código de bouncyballs.org

## Buenas prácticas exigidas
- Tests: Test-First (`test-first`): gravedad invertida y reaparición en unit tests, y reventar con widget tests.
- Diseño: `flutter-architecture`; el tema se añade sin tocar la física (modelo de HU-08), con SOLID, KISS, YAGNI y una clase por fichero.
- Accesibilidad: movimiento reducido y sin destellos al reventar.
- Licencias: arte y fondo propios o con licencia compatible.
- Rendimiento: 60 fps.

## Definition of Done
- [ ] Todos los criterios Given/When/Then pasan con tests automatizados
- [ ] Arte validado por el usuario
- [ ] Buenas prácticas cumplidas y revisadas en el PR; CI en verde

## Fuera de alcance
- Sonido al reventar: no se ha pedido.

## Handoff
`architect-agent` debe adaptar el modelo de temas a la gravedad invertida y
diseñar el arte, que valida el usuario.
