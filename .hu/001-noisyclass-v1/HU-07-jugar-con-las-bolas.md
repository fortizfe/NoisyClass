# HU-07 — Jugar con las bolas
Plan: [README](README.md) · Jira: [NOISY-8](https://fortizfe.atlassian.net/browse/NOISY-8) · Prioridad: P2 · Puntos: 5 · Labels: animación, interacción
Clientes: web, macOS, Windows, Linux, Android, iOS (inclinación: solo Android e iOS)

## Contexto y valor
Poder tocar, lanzar y mover las bolas hace la app más divertida y atractiva
para los niños (por ejemplo, como premio cuando el grupo está en silencio).

## Historias
- Como usuario quiero arrastrar y lanzar bolas con el ratón o el dedo, para
  jugar con ellas.
- Como usuario quiero tocar la pantalla para que las bolas salten.
- Como usuario de móvil o tablet quiero que las bolas caigan hacia donde inclino
  el dispositivo.

## Criterios de aceptación
- **Dado** una bola, **cuando** la agarro con el ratón o el dedo y la arrastro,
  **entonces** sigue al puntero. **Cuando** la suelto en movimiento, sale lanzada con
  la velocidad del gesto.
- **Dado** una pantalla táctil, **cuando** uso varios dedos a la vez, **entonces**
  puedo arrastrar varias bolas a la vez, una por dedo.
- **Dado** un toque o clic en una zona vacía, **cuando** ocurre, **entonces** las
  bolas que están en el suelo dan un salto.
- **Dado** Android o iOS con acelerómetro, **cuando** inclino el dispositivo,
  **entonces** la gravedad sigue la inclinación, respetando la orientación de la
  pantalla.
- **Dado** web y escritorio, o un dispositivo sin acelerómetro, **cuando** uso la
  app, **entonces** la gravedad es la normal del tema y no se piden permisos de
  sensores.
- **Dado** que interactúo con las bolas, **cuando** hay ruido o salta un aviso,
  **entonces** el medidor, el umbral y los avisos siguen funcionando igual.
- **Dado** el movimiento reducido activo, **cuando** lanzo o inclino, **entonces** la
  velocidad máxima se limita y la inclinación se desactiva.
- **Dado** que juego con las bolas, **cuando** toco cerca de los controles,
  **entonces** los controles tienen prioridad y no se pierde ningún toque.
- **Dado** el máximo de bolas, **cuando** arrastro varias, **entonces** se mantienen
  60 fps.
- **Dado** el teclado o un lector de pantalla, **cuando** se usa la app, **entonces**
  la interacción con las bolas es opcional y decorativa: nada esencial depende de
  ella.

## Dependencias
Bloqueada por: HU-02 · Bloquea a: HU-09 (reventar burbujas usa el mismo sistema de toques)

## Decisiones confirmadas
- Interacciones: arrastrar y lanzar (multitáctil), tocar para rebotar e inclinar el dispositivo. — fuente: usuario (2026-11-29)
- Referencia: la inclinación solo existe en móvil en bouncyballs.org. — fuente: código de bouncyballs.org

## Buenas prácticas exigidas
- Tests: Test-First (`test-first`). Física de lanzamiento e inclinación en unit tests deterministas. Gestos con widget tests (arrastre y multitáctil simulados). Sensor falso en los tests.
- Diseño: `flutter-architecture` (el sensor va detrás de un Service), SOLID, KISS, YAGNI y una clase por fichero. `apple-design` para la sensación de lanzamiento (inercia).
- Plataformas: `flutter-platforms` para los sensores en Android e iOS (sin permisos extra si no hacen falta).
- Accesibilidad: movimiento reducido; la interacción no es imprescindible.
- Rendimiento: 60 fps.

## Definition of Done
- [ ] Todos los criterios Given/When/Then pasan con tests automatizados
- [ ] Inclinación probada en un Android y un iOS reales
- [ ] Buenas prácticas cumplidas y revisadas en el PR; CI en verde

## Fuera de alcance
- Inclinación en navegadores móviles: solo si se pide; en v1 la inclinación es solo de las apps nativas Android e iOS.
- Juegos o puntuaciones con las bolas.

## Handoff
`architect-agent` debe decidir:
- El paquete de sensores.
- El modelo de gestos multitáctiles sobre el motor de HU-02.
