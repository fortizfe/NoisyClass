# HU-10 — Modo aula: pantalla completa y siempre encendida
Plan: [README](README.md) · Jira: [NOISY-11](https://fortizfe.atlassian.net/browse/NOISY-11) · Prioridad: P2 · Puntos: 3 · Labels: plataforma
Clientes: web, macOS, Windows, Linux, Android, iOS

## Contexto y valor
En el aula la app se proyecta durante una clase entera. Tiene que ocupar toda
la pantalla y no apagarse ni bloquearse a mitad de la actividad.

## Historias
- Como docente quiero poner la app a pantalla completa, para que el grupo solo
  vea NoisyClass.
- Como docente quiero que la pantalla no se apague mientras escucha, para no
  tener que tocarla durante la clase.

## Criterios de aceptación
- **Dado** web o escritorio, **cuando** pulso el botón de pantalla completa (o
  F11/atajo de la plataforma), **entonces** la app ocupa toda la pantalla. **Cuando**
  pulso Esc o el botón otra vez, sale.
- **Dado** Android o iOS, **cuando** activo pantalla completa, **entonces** se ocultan
  las barras del sistema (modo inmersivo) y un gesto del sistema las muestra sin
  salir de la app.
- **Dado** que la app está escuchando, **cuando** pasa el tiempo de bloqueo del
  sistema, **entonces** la pantalla no se apaga ni se bloquea (en web, si el
  navegador lo permite; si no, se informa una vez de forma accesible).
- **Dado** que apago el micrófono o la app pasa a segundo plano, **cuando** ocurre,
  **entonces** se libera el bloqueo de apagado y la pantalla vuelve a su
  comportamiento normal.
- **Dado** pantalla completa, **cuando** cambia el tamaño, **entonces** las bolas se
  recolocan (HU-02) y los controles siguen accesibles.
- **Dado** teclado y lector de pantalla, **cuando** uso el botón de pantalla
  completa, **entonces** tiene etiqueta ("Pantalla completa" / "Salir de pantalla
  completa"), foco visible y tamaño ≥ 44/48.

## Dependencias
Bloqueada por: HU-02 · Bloquea a: —

## Decisiones confirmadas
- Pantalla completa en web y escritorio e inmersiva en móvil. — fuente: usuario (2026-11-29)
- Pantalla siempre encendida mientras escucha. — fuente: usuario
- Pausa en segundo plano (HU-01): al pausar se libera el bloqueo. — fuente: usuario

## Buenas prácticas exigidas
- Tests: Test-First (`test-first`). Lógica de cuándo pedir y liberar el bloqueo con Services falsos (unit). Botón y atajos con widget tests.
- Diseño: `flutter-architecture` (pantalla completa y wakelock detrás de Services), SOLID, KISS, YAGNI y una clase por fichero.
- Plataformas: `flutter-platforms` para la configuración por SO.
- Accesibilidad: WCAG 2.1 AA en el botón y salida siempre disponible.

## Definition of Done
- [ ] Todos los criterios Given/When/Then pasan con tests automatizados
- [ ] Probado en las 6 plataformas
- [ ] Buenas prácticas cumplidas y revisadas en el PR; CI en verde

## Fuera de alcance
- Modo kiosco o bloqueo de la app (guided access): solo si se pide.

## Handoff
`architect-agent` debe elegir los paquetes de pantalla completa y wakelock y
definir los atajos de teclado de cada plataforma.
