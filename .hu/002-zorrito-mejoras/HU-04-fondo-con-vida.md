# HU-04 — Fondo con vida: nubes, sol con cara y noche al dormir
Plan: [README](README.md) · Jira: [NOISY-19](https://fortizfe.atlassian.net/browse/NOISY-19) · Prioridad: P2 · Labels: temas, animación, ajustes
Clientes: web, macOS, Windows, Linux, Android, iOS

## Contexto y valor
El paisaje de HU-03 está quieto. Si el mundo del zorro acompaña su ánimo, el
mensaje para los niños es más claro y más tierno:
- las nubes se mueven;
- el sol se pone triste cuando el zorro llora;
- se hace de noche cuando el zorro se duerme.
Algunos docentes o grupos (por ejemplo, niños que se distraen con facilidad)
necesitan un fondo quieto. Por eso hay un interruptor propio, además del
movimiento reducido.

## Historias
- Como alumno quiero que el sol se ponga triste cuando hay demasiado ruido y
  vuelva a sonreír con la calma, para entender que el ruido afecta a todo el
  mundo del zorrito.
- Como alumno quiero ver que se hace de noche cuando el zorrito se duerme, para
  entender que la app "descansa".
- Como docente quiero poder dejar el fondo quieto, para que no distraiga a mi
  grupo.

## Criterios de aceptación

### Nubes
- **Dado** el tema Zorrito con "Fondo animado" activado y sin movimiento
  reducido, **cuando** pasa el tiempo, **entonces** las nubes se desplazan
  despacio en horizontal (más lentas que el paseo del zorro). Al salir por un
  lado, vuelven a entrar por el otro sin saltos visibles.
- **Dado** la escena de noche, **cuando** pasa el tiempo, **entonces** las nubes
  (si las hay en la escena nocturna aprobada en el boceto) se mueven igual.

### Sol (o luna) con cara
- **Dado** el zorro feliz, en una gracia o dormido, **cuando** veo el sol (o la
  luna, de noche), **entonces** tiene cara sonriente; dormido, los ojos
  cerrados si así se aprueba en el boceto.
- **Dado** que salta el aviso y el zorro se pone triste (HU-13), **cuando**
  ocurre, **entonces** el sol (o la luna) pone cara triste, sin nube que lo
  tape.
- **Dado** el sol triste, **cuando** el zorro vuelve a estar feliz (regla de
  HU-13: 1 s seguido por debajo del umbral), **entonces** el sol vuelve a
  sonreír a la vez que el zorro.
- **Dado** el aviso desactivado en ajustes, **cuando** el nivel supera el
  umbral, **entonces** el sol nunca se pone triste (igual que el zorro).
- **Dado** cualquier cambio de cara, **cuando** ocurre, **entonces** es una
  transición suave, sin destellos.

### Noche al dormir (modo claro)
- **Dado** el modo claro y el zorro dormido (micro apagado, app en pausa o
  error de micrófono, HU-13), **cuando** se duerme, **entonces** el cielo pasa a
  la escena de noche de HU-03 (luna con cara, estrellas, tonos apagados) con
  una transición gradual de unos pocos segundos.
- **Dado** la noche por sueño, **cuando** el zorro se despierta (la app vuelve
  a escuchar), **entonces** el cielo vuelve a ser de día con una transición
  gradual.
- **Dado** que el zorro se duerme o se despierta a mitad de una transición,
  **cuando** ocurre, **entonces** la transición se invierte desde donde está,
  sin saltos.
- **Dado** el modo oscuro, **cuando** el zorro se duerme o se despierta,
  **entonces** la escena ya es de noche y no cambia (solo cambian las caras).
- **Dado** la noche por sueño, **cuando** el medidor, el aviso de micro perdido
  o los controles están encima, **entonces** siguen cumpliendo el contraste AA
  de HU-03 durante toda la transición y en la noche.

### Interruptor "Fondo animado"
- **Dado** el tema Zorrito, **cuando** abro ajustes, **entonces** en la sección
  Animación aparece el interruptor "Fondo animado" (ES) / "Animated background"
  (EN), activado por defecto. No se ve con los demás temas, y su valor se
  guarda aunque cambie de tema.
- **Dado** "Fondo animado" desactivado, **cuando** veo el paisaje, **entonces**
  todo el fondo está quieto: las nubes no se mueven, el sol o la luna mantiene
  la cara sonriente y en modo claro el cielo es siempre de día. El zorro sigue
  igual (pasea, se pone triste, se duerme).
- **Dado** que activo o desactivo el interruptor, **cuando** lo hago,
  **entonces** el fondo cambia sin destellos y el valor se guarda; **y cuando**
  reinicio la app, se respeta.
- **Dado** un valor guardado dañado o de otro tipo, **cuando** se leen los
  ajustes, **entonces** el interruptor queda activado (por defecto) y el resto
  no cambia.
- **Dado** cualquier valor, **cuando** pulso "Restablecer ajustes" y confirmo,
  **entonces** el interruptor vuelve a activado.

### Movimiento reducido
- **Dado** el movimiento reducido (del sistema o el interruptor de la app),
  **cuando** el tema Zorrito está activo, **entonces** el fondo se comporta como
  con "Fondo animado" desactivado, sea cual sea el valor del interruptor, y el
  interruptor sigue visible y conserva su valor.
- **Dado** cualquier animación del fondo, **cuando** se mueve, **entonces**
  nunca hay más de 3 destellos por segundo ni cambios bruscos de brillo
  (WCAG 2.3.1).

### Accesibilidad
- **Dado** un lector de pantalla, **cuando** el sol cambia de cara o se hace de
  noche, **entonces** no se anuncia nada (decorativo; el aviso ya se anuncia,
  HU-03 del plan 001).
- **Dado** un lector de pantalla o el teclado, **cuando** llego al interruptor,
  **entonces** se anuncian su nombre y su estado (activado o desactivado), y se
  cambia con espacio o intro.
- **Dado** el texto al 200 %, **cuando** veo la fila, **entonces** la etiqueta
  no se corta.

### Layouts y rendimiento
- **Dado** el layout compacto (< 840) y el expandido (≥ 840), **cuando** el
  fondo se anima, **entonces** todo ocurre dentro del área de juego, y el
  interruptor tiene objetivos táctiles de al menos 44/48 px.
- **Dado** el fondo animado con el zorro, **cuando** mido en profile,
  **entonces** se mantienen 60 fps en un Android de gama media y en Chrome.
- **Dado** el fondo quieto, **cuando** el zorro se anima, **entonces** el
  paisaje no se vuelve a pintar en cada frame.

## Dependencias
Bloqueada por: HU-03 (dibuja el paisaje de día y de noche) · Bloquea a: —
(si HU-02 se hace a la vez, coordinar el orden de filas de la sección Animación)

## Decisiones confirmadas
- Las nubes flotan. — fuente: usuario (2026-12-09)
- El sol tiene cara: sonríe en calma y durante el aviso pone **solo cara triste** (sin nube). De noche, la luna hace lo mismo. — fuente: usuario (2026-12-09)
- Cuando el zorro duerme, el cielo pasa a noche. — fuente: usuario (2026-12-09)
- Hay un interruptor "Fondo animado", activado por defecto y visible solo con el tema Zorrito. El valor se guarda y "Restablecer ajustes" lo vuelve a activar. — fuente: usuario (2026-12-09)
- Con movimiento reducido el fondo siempre está quieto. — fuente: usuario (2026-12-09)
- Sin "Fondo animado", la cara del sol no cambia y no hay paso a noche: el fondo es la escena estática de HU-03. — fuente: usuario (2026-12-09)
- Boceto de caras y paso a noche aprobado sin cambios (tablero «HU-04: caras y paso a noche» de https://claude.ai/artifact/MGbhP8C5fgx6b8Sj5gohHr): el sol o la luna sonríe en calma y en las gracias, pone cara triste con cejas caídas durante el aviso y cierra los ojos cuando el zorro duerme. Cambio de cara con fundido de 400 ms; paso a noche al dormir en 3 s, reversible; nubes a unas 1/10 de la velocidad del zorro. — fuente: usuario (2026-12-09)
- En modo claro, la noche por sueño llega al **80 %** de la paleta de noche (`FoxLandscapeColors.sleepNight`): con la noche completa, el texto secundario del aviso de micro perdido quedaba a 4,35:1 sobre el cristal claro; al 80 % cumple 4,5:1 en toda la transición y se siguen viendo luna, estrellas y tonos apagados. — fuente: usuario (2026-12-09), aceptó la recomendación de la review del PR #16
- La documentación para usuarios de esta HU es la sección del README («The "Little fox" theme»): el repositorio no tiene una guía para docentes aparte. — fuente: proyecto (`README.md`)
- Los estados del zorro (feliz, gracia, triste, dormido) y la regla de tristeza ya existen. — fuente: `lib/domain/fox/`, `lib/ui/fox/view_models/fox_view_model.dart`

## Buenas prácticas exigidas
- Tests: Test-First (`test-first`).
  - Unit tests con reloj falso: estado del fondo según el estado del zorro, el brillo, "Fondo animado" y el movimiento reducido; transición día ↔ noche reversible; bucle de las nubes.
  - Widget tests: interruptor solo con Zorrito, guardado y restablecer, Semantics, 200 % y layouts.
  - Integration test: aviso → sol triste → calma → sol sonriente; micro apagado → noche.
- Diseño: `flutter-architecture`. El estado del fondo se deriva del del zorro, sin duplicar reglas. Duraciones y curvas como tokens en `lib/ui/core/theme/motion_tokens.dart`. Skills `animate` y `apple-design` para el movimiento. SOLID, KISS, YAGNI.
- Accesibilidad: WCAG 2.1 AA, movimiento reducido, ≤ 3 destellos/s y contraste durante las transiciones.
- Privacidad: el valor va con los demás ajustes; sin red ni disco nuevos.
- Rendimiento: 60 fps; separar la capa estática de la animada.
- i18n: etiqueta ES/EN.
- Documentación: README, guía para docentes (interruptor) y `specs/`.

## Definition of Done
- [x] Boceto de las caras del sol y la luna (sonriente, triste, dormida) y de la transición a noche aprobado por el usuario
- [x] Todos los criterios Given/When/Then pasan con tests automatizados
- [x] Vídeo o GIF en el PR: nubes, aviso con sol triste y vuelta a la calma, paso a noche y vuelta, fondo quieto
- [x] 60 fps medidos en profile y documentados en el PR
- [x] Textos ES/EN
- [x] Buenas prácticas cumplidas y revisadas (`reviewer-agent`); CI en verde
- [x] Documentación actualizada

## Fuera de alcance
- Una nube que tapa el sol durante el aviso: descartado por el usuario (solo cara triste).
- Lluvia, viento u otros efectos de tiempo ligados al ruido: si los niños piden más reacción.
- Ciclo de día y noche según la hora real.
- Tocar el sol o las nubes para que reaccionen.
- Fondo animado en los temas de bolas.
- Sonidos ambientales del paisaje.

## Handoff
`architect-agent` debe decidir:
- Cómo se deriva el estado del fondo (cara del sol o la luna, día o noche) del estado del zorro y de los ajustes, en Dart puro.
- Las duraciones y curvas de las transiciones (cara, día ↔ noche, nubes).
- Cómo se separan la capa estática y la animada para mantener los 60 fps.
