# HU-08 — Temas caras, números y ojos
Plan: [README](README.md) · Jira: [NOISY-9](https://fortizfe.atlassian.net/browse/NOISY-9) · Prioridad: P2 · Puntos: 5 · Labels: animación, temas
Clientes: web, macOS, Windows, Linux, Android, iOS

## Contexto y valor
La variedad de temas mantiene el interés de los niños a lo largo del curso y
permite adaptar la app a edades distintas.

## Historias
- Como docente quiero elegir entre los temas "Bolas de colores", "Caras",
  "Números" y "Ojos", para variar la experiencia.

## Criterios de aceptación
- **Dado** el selector de tema (en ajustes de HU-06 o en un acceso directo),
  **cuando** lo abro, **entonces** veo cada tema con nombre (ES/EN) y una vista
  previa, y el activo marcado de forma no solo cromática.
- **Dado** el tema "Caras", **cuando** está activo, **entonces** las bolas son caras
  con expresiones variadas (arte propio) que ruedan al moverse.
- **Dado** el tema "Números", **cuando** está activo, **entonces** las bolas llevan los
  números del 1 al 10, legibles (contraste AA entre número y bola).
- **Dado** el tema "Ojos", **cuando** está activo, **entonces** las bolas son ojos con
  iris de varios colores que ruedan al moverse.
- **Dado** cualquier tema, **cuando** hay ruido o salta un aviso, **entonces** se
  comporta como en HU-02 y HU-03 (impulso, cambio de aspecto adaptado al tema,
  salto y temblor) y respeta el movimiento reducido.
- **Dado** que cambio de tema, **cuando** lo elijo, **entonces** la transición es
  breve y sin destellos y el tema queda guardado (HU-06).
- **Dado** el número de bolas en automático, **cuando** cambio de tema, **entonces** el
  máximo se recalcula según el tamaño de la bola de ese tema.
- **Dado** el máximo de bolas en cualquier tema, **cuando** se anima, **entonces** se
  mantienen 60 fps.
- **Dado** un lector de pantalla, **cuando** enfoco el selector, **entonces** se
  anuncian el nombre del tema y si está seleccionado.

## Dependencias
Bloqueada por: HU-02 (y usa el selector de HU-06 si ya existe) · Bloquea a: HU-09

## Decisiones confirmadas
- Temas v1: bolas de colores (HU-02), caras/emojis, números (1–10), ojos y burbujas (HU-09). — fuente: usuario (2026-11-29)
- Arte propio, nada copiado de bouncyballs.org. — fuente: usuario

## Buenas prácticas exigidas
- Tests: Test-First (`test-first`). Selección y guardado del tema (unit). Render de cada tema y selector con widget tests, más golden tests si el architect lo decide.
- Diseño: `flutter-architecture`. Un tema nuevo se añade sin tocar la física (abierto/cerrado), con SOLID, KISS, YAGNI y una clase por fichero. `flutter-design` y `apple-design` para el arte y el selector.
- Accesibilidad: contraste AA en los números, selección no solo por color, movimiento reducido y sin destellos.
- Licencias: arte propio o con licencia compatible, registrada.
- Rendimiento: 60 fps por tema.

## Definition of Done
- [ ] Todos los criterios Given/When/Then pasan con tests automatizados
- [ ] Arte validado por el usuario y licencias registradas
- [ ] Buenas prácticas cumplidas y revisadas en el PR; CI en verde

## Fuera de alcance
- Tema de burbujas: va en HU-09.
- Temas de pago o descargables: fuera de v1 (sin monetización).

## Handoff
`architect-agent` debe decidir:
- Cómo se modela un tema (aspecto, gravedad, rotación, tamaño).
- El arte de cada tema, a validar con el usuario.
