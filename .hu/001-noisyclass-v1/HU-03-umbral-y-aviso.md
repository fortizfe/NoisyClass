# HU-03 — Fijar un umbral y recibir el aviso
Plan: [README](README.md) · Jira: [NOISY-4](https://fortizfe.atlassian.net/browse/NOISY-4) · Prioridad: P1 · Puntos: 8 · Labels: alerta, animación
Clientes: web, macOS, Windows, Linux, Android, iOS

## Contexto y valor
Es el objetivo principal del producto: que el grupo sepa cuándo hace demasiado
ruido. A diferencia de la referencia, el umbral es explícito y se ve sobre el
medidor, y el aviso solo salta si el ruido se mantiene, así una palmada suelta
no lo dispara.

## Historias
- Como docente quiero fijar el nivel máximo de ruido permitido sobre el medidor,
  para adaptarlo a la actividad (examen, trabajo en grupo, recreo).
- Como grupo queremos un aviso animado y divertido cuando hacemos demasiado
  ruido durante un rato, para darnos cuenta y bajar la voz.

## Criterios de aceptación

### Umbral
- **Dado** la pantalla principal, **cuando** la veo, **entonces** el medidor muestra
  una marca del umbral (por defecto 60) en la escala 0–100, distinguible por
  forma o posición y no solo por color.
- **Dado** el control de umbral, **cuando** lo muevo con ratón, dedo o teclado
  (flechas), **entonces** el umbral cambia entre 0 y 100 en pasos de 1 y la marca
  se actualiza al momento. El lector de pantalla anuncia "Umbral: N".
- **Dado** la alerta desactivada (interruptor de HU-06), **cuando** veo el medidor,
  **entonces** la marca del umbral sigue visible pero atenuada, con la etiqueta "Aviso
  desactivado" / "Alert off", y se puede seguir moviendo. El lector de pantalla anuncia
  "Umbral: N, aviso desactivado".

### Disparo sostenido
- **Dado** el umbral 60, un tiempo sostenido de 2 s y una pausa de 5 s,
  **cuando** el nivel supera 60 durante menos de 2 s seguidos, **entonces** no salta
  ningún aviso.
- **Dado** esos valores, **cuando** el nivel supera 60 durante 2 s seguidos,
  **entonces** salta el aviso.
- **Dado** que acaba de saltar un aviso, **cuando** el nivel sigue por encima
  durante los 5 s siguientes, **entonces** no salta otro aviso hasta que pasa la
  pausa y vuelven a cumplirse los 2 s seguidos.
- **Dado** que la alerta está desactivada (interruptor de HU-06), **cuando** el
  nivel supera el umbral, **entonces** no se muestra ningún aviso, aunque las bolas
  siguen reaccionando al sonido.
- **Dado** que el micrófono está apagado o la app en segundo plano, **cuando**
  ocurre, **entonces** no se acumula tiempo sostenido ni salta ningún aviso.

### Aviso (multimodal)
- **Dado** que salta un aviso, **cuando** se muestra, **entonces** aparece un mensaje
  grande y animado, elegido al azar del idioma activo: ES "¡Shhh!", "¡Demasiado
  ruido!", "¡Bajad la voz!"; EN "Shhh!", "Too noisy!", "Quiet, please!". Dura unos
  2 s y desaparece solo.
- **Dado** que salta un aviso, **cuando** se muestra, **entonces** las bolas
  reaccionan: cambian de aspecto (expresión o icono de "enfado", no solo un
  tinte), dan un salto grande hacia arriba y tiemblan brevemente.
- **Dado** que salta un aviso, **cuando** hay un lector de pantalla activo,
  **entonces** el mensaje se anuncia como alerta (live region).
- **Dado** el sonido desactivado o un usuario que no oye, **cuando** salta el aviso,
  **entonces** el aviso se entiende igualmente por el texto y el movimiento. Nunca
  depende solo del color ni solo del sonido.
- **Dado** cualquier aviso, **cuando** se anima, **entonces** no hay más de 3
  destellos por segundo ni grandes áreas parpadeando (WCAG 2.3.1).
- **Dado** el movimiento reducido activo (del sistema o el propio de HU-06),
  **cuando** salta el aviso, **entonces** el mensaje aparece con un fundido, sin
  temblor ni salto grande, y el cambio de aspecto de las bolas se mantiene.

### Layouts
- **Dado** una pantalla compacta, **cuando** salta el aviso, **entonces** el mensaje
  cabe completo sin cortarse (también con el texto al 200 %).
- **Dado** una pantalla expandida (pizarra digital), **cuando** salta el aviso,
  **entonces** el mensaje se lee desde el fondo del aula.

## Dependencias
Bloqueada por: HU-02 (bolas) · Bloquea a: HU-04, HU-05

## Decisiones confirmadas
- Umbral explícito sobre un medidor visible, escala 0–100, por defecto 60. — fuente: usuario (2026-11-29)
- Disparo sostenido de 2 s y pausa de 5 s por defecto; configurables (sostenido 0,5–10 s, pausa 0–30 s) en HU-06. — fuente: usuario
- Mensajes ES/EN listados arriba, elegidos al azar. — fuente: usuario
- Reacción de las bolas: cambian de aspecto, salto grande y temblor. — fuente: usuario
- Accesibilidad: movimiento reducido, sin destellos peligrosos y aviso multimodal. — fuente: usuario
- Referencia: el mensaje dura unos 2 s, igual que en bouncyballs.org. — fuente: código de bouncyballs.org
- Con la alerta desactivada, la marca del umbral sigue visible, atenuada y movible, con la etiqueta "Aviso desactivado". — fuente: usuario (2026-11-29)
- El control de umbral está en el medidor y también en Ajustes (HU-06); los dos editan el mismo valor. — fuente: architect (plan aprobado por el usuario, 2026-11-29)

## Buenas prácticas exigidas
- Tests: Test-First (`test-first`). El detector de umbral sostenido y la pausa se prueban en unit tests con reloj y fuente de nivel falsos (sin esperas reales). El aviso y las semantics, con widget tests.
- Diseño: `flutter-architecture` (el detector es lógica pura, separada de la UI), SOLID, KISS, YAGNI y una clase por fichero. `flutter-design` y `apple-design` para la animación del aviso.
- Accesibilidad: WCAG 2.1 AA, live region, nunca más de 3 destellos por segundo, movimiento reducido y aviso multimodal.
- Rendimiento: el aviso no baja de 60 fps con el máximo de bolas.
- i18n: mensajes en ES y EN.

## Definition of Done
- [ ] Todos los criterios Given/When/Then pasan con tests automatizados
- [ ] Revisión de destellos documentada en el PR
- [ ] Buenas prácticas cumplidas y revisadas en el PR
- [ ] CI en verde (analyze, tests, cobertura ≥ 80 %, builds)

## Fuera de alcance
- Sonido del aviso: va en HU-04.
- Contador de avisos: va en HU-05.
- Configurar los tiempos y la alerta on/off: va en HU-06 (aquí se usan los valores por defecto).
- Umbrales distintos por franja horaria o actividad guardada: solo si los docentes lo piden.

## Handoff
`architect-agent` debe decidir:
- Dónde vive el control de umbral (sobre el medidor o en ajustes, o en ambos).
- El diseño del aviso y de la reacción de las bolas, incluido el aspecto en modo reducido, a validar con el usuario.
