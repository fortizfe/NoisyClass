# HU-02 — Bolas de colores que rebotan con el sonido
Plan: [README](README.md) · Jira: [NOISY-3](https://fortizfe.atlassian.net/browse/NOISY-3) · Prioridad: P1 · Puntos: 8 · Labels: animación
Clientes: web, macOS, Windows, Linux, Android, iOS

## Contexto y valor
Es la parte "divertida": el ruido se ve como bolas que saltan más cuanto más
alto se habla, y así el grupo entiende su nivel sin leer números. Es el tema por
defecto, "bolas de colores".

## Historias
- Como docente quiero que en la pantalla principal haya bolas de colores que
  saltan con el ruido, para que la clase vea de forma divertida cuánto ruido hace.
- Como docente quiero que el número de bolas se adapte al tamaño de pantalla,
  para que se vea bien en un móvil y en una pizarra digital.

## Criterios de aceptación
- **Dado** que estoy escuchando, **cuando** hay silencio, **entonces** las bolas
  reposan en el suelo de la pantalla, con gravedad hacia abajo.
- **Dado** que estoy escuchando, **cuando** el nivel sube, **entonces** las bolas
  que están en el suelo reciben un impulso hacia arriba proporcional al nivel ×
  sensibilidad (sensibilidad por defecto 100 %). A más ruido, saltan más alto.
- **Dado** que las bolas se mueven, **cuando** chocan entre sí o con los bordes,
  **entonces** rebotan sin atravesarse ni salirse de la pantalla.
- **Dado** el tema por defecto, **cuando** se crean las bolas, **entonces** tienen
  varios colores y tamaños distintos, con arte propio (nada de bouncyballs.org).
- **Dado** el número de bolas en automático, **cuando** se abre la app en una
  pantalla de cualquier tamaño, **entonces** hay entre 25 y el máximo permitido para
  esa pantalla (tope 250), proporcional al área.
- **Dado** que cambia el tamaño de la ventana o la orientación, **cuando** termina
  el cambio, **entonces** las bolas se recolocan dentro del área visible sin
  perderse.
- **Dado** el máximo de bolas en un dispositivo de gama media, **cuando** se anima,
  **entonces** se mantienen 60 fps (medido con el perfilador de Flutter en modo
  profile).
- **Dado** que el micrófono está apagado o la app en segundo plano, **cuando**
  ocurre, **entonces** la animación se detiene o reposa y no consume CPU sin
  necesidad.
- **Dado** que el sistema tiene activado el movimiento reducido, **cuando** hay
  ruido, **entonces** las bolas se mueven de forma suavizada (saltos más cortos,
  sin cambios bruscos) y el nivel sigue siendo comprensible.
- **Dado** un lector de pantalla, **cuando** se enfoca el área de animación,
  **entonces** se describe como decorativa y el lector usa el medidor de HU-01 para
  el nivel. El lector no recorre las bolas una a una.
- **Dado** una pantalla compacta o expandida, **cuando** se ve la pantalla
  principal, **entonces** las bolas ocupan el área de juego sin tapar el medidor ni
  los controles.

## Dependencias
Bloqueada por: HU-01 (nivel de ruido) · Bloquea a: HU-03, HU-06, HU-07, HU-08, HU-10

## Decisiones confirmadas
- Tema por defecto: bolas de colores con gravedad hacia abajo. — fuente: usuario (2026-11-29)
- Sensibilidad 10–200 %, por defecto 100 %; se ajusta en HU-06. — fuente: usuario
- Número de bolas: mínimo 25 y máximo según pantalla (tope 250), por defecto automático. — fuente: usuario
- 60 fps con el máximo de bolas en gama media. — fuente: usuario
- Referencia orientativa: la física usa integración de Verlet, con colisiones bola-bola y bola-borde y un impulso a las bolas del suelo proporcional a volumen × sensibilidad. — fuente: código de bouncyballs.org

## Buenas prácticas exigidas
- Tests: Test-First (`test-first`). La física (impulso, colisiones, límites y cálculo del número de bolas) se prueba en unit tests deterministas con semilla. El área de juego, con widget tests.
- Diseño: `flutter-architecture` (la física es lógica pura, separada del render), SOLID, KISS, YAGNI y una clase por fichero. `flutter-design` y `apple-design` para el aspecto y el movimiento.
- Accesibilidad: movimiento reducido del sistema, nunca más de 3 destellos por segundo y área decorativa excluida de Semantics.
- Rendimiento: 60 fps medido; sin crear objetos por frame innecesariamente.
- Licencias: arte propio o con licencia compatible, con la fuente registrada.

## Definition of Done
- [ ] Todos los criterios Given/When/Then pasan con tests automatizados
- [ ] Medición de 60 fps documentada en el PR (dispositivo y nº de bolas)
- [ ] Buenas prácticas cumplidas y revisadas en el PR
- [ ] CI en verde (analyze, tests, cobertura ≥ 80 %, builds)

## Fuera de alcance
- Otros temas: van en HU-08 y HU-09.
- Interacción con las bolas: va en HU-07.
- Ajustes de sensibilidad y número de bolas: van en HU-06.
- Reacción especial al superar el umbral: va en HU-03.

## Handoff
`architect-agent` debe decidir:
- El motor de física (propio o un paquete) y el método de render (CustomPainter, Flame…) que garanticen 60 fps en las 6 plataformas.
- La fórmula del máximo de bolas según el área.
- El diseño visual de las bolas, a validar con el usuario.
