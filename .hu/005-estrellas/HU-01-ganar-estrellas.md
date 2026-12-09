# HU-01 — Ganar estrellas por tiempo en calma
Plan: [README](README.md) · Jira: [NOISY-29](https://fortizfe.atlassian.net/browse/NOISY-29) · Prioridad: P2 · Puntos: 3 · Labels: estrellas
Clientes: web, macOS, Windows, Linux, Android, iOS

## Contexto y valor
El contador de avisos (plan 001, HU-05) cuenta lo que sale mal. Las estrellas
premian lo que sale bien: cada rato de calma suma una, y el grupo tiene un
reto en positivo («¡vamos a por la tercera estrella!»).

## Historias
- Como docente quiero que el grupo gane una estrella por cada intervalo de
  calma, para reforzar el buen comportamiento y no solo señalar el ruido.
- Como alumno quiero ver cuánto falta para la siguiente estrella, para
  esforzarme en mantener la calma.
- Como docente quiero poner las estrellas a cero cuando quiera, para empezar
  un reto nuevo (otra clase, otra actividad).

## Criterios de aceptación

### Ganar estrellas
- **Dado** que abro la app, **cuando** llego a la pantalla principal,
  **entonces** veo el contador de estrellas en 0 y el progreso vacío.
- **Dado** el micro escuchando y ningún aviso, **cuando** pasan 5 minutos,
  **entonces** el contador sube a 1 y el progreso vuelve a empezar; a los 10
  minutos, 2; y así sucesivamente.
- **Dado** un intervalo a medias, **cuando** salta un aviso de ruido,
  **entonces** el progreso vuelve a 0 y las estrellas ya ganadas no cambian.
- **Dado** el aviso desactivado en Ajustes, **cuando** el ruido supera el
  umbral el tiempo que habría hecho saltar el aviso (mismo umbral, mismos
  segundos sostenidos y pausa entre avisos), **entonces** el progreso vuelve
  a 0, sin mostrar ni sonar ningún aviso.
- **Dado** un intervalo a medias, **cuando** paro el micro o se pierde,
  **entonces** el progreso se congela; **cuando** vuelve a escuchar,
  **entonces** sigue desde donde estaba.
- **Dado** el micro parado o sin permiso, **cuando** pasa el tiempo,
  **entonces** no se gana ninguna estrella.
- **Dado** que la app pasa a segundo plano o el sistema retrasa los
  temporizadores, **cuando** vuelve, **entonces** no se ganan estrellas «de
  golpe» por tiempo en que no se escuchaba.

### Progreso y celebración
- **Dado** un intervalo en curso, **cuando** miro el contador, **entonces**
  un indicador (anillo o barra) muestra la parte recorrida del intervalo, con
  contraste ≥ 3:1 frente a su fondo.
- **Dado** que se gana una estrella, **cuando** sube el número, **entonces**
  la estrella hace un «pop» con brillo breve (≤ 1 s, sin destellos de más de
  3 por segundo) y sin sonido.
- **Dado** movimiento reducido (del sistema o de la app), **cuando** se gana
  una estrella, **entonces** el número cambia sin pop ni brillo y el
  progreso no se anima de forma continua.

### Reiniciar
- **Dado** el botón «Reiniciar estrellas», **cuando** lo pulso, **entonces**
  aparece el diálogo «¿Reiniciar estrellas?» (Cancelar / Reiniciar),
  accesible con teclado y lector de pantalla.
- **Dado** el diálogo, **cuando** confirmo, **entonces** las estrellas y el
  progreso vuelven a 0 y el foco pasa a la lectura del contador; **cuando**
  cancelo, **entonces** no cambia nada.
- **Dado** 0 estrellas y progreso 0, **cuando** miro el botón, **entonces**
  está desactivado.
- **Dado** que reinicio las estrellas, **cuando** miro el contador de avisos,
  **entonces** no ha cambiado (y al revés).
- **Dado** que cierro y vuelvo a abrir la app, **cuando** arranca,
  **entonces** las estrellas están en 0: no se guardan.

### Accesibilidad e idiomas
- **Dado** un lector de pantalla, **cuando** enfoco el contador, **entonces**
  se anuncia «Estrellas: N» / «Stars: N».
- **Dado** que se gana una estrella, **cuando** sube, **entonces** el lector
  anuncia una vez «¡Nueva estrella! N estrellas» / «New star! N stars», con
  plural correcto en ES y EN; el progreso no se anuncia mientras avanza.
- **Dado** un texto escalado al 200 %, **cuando** veo el contador,
  **entonces** el número no se corta; la etiqueta cede antes, como en el
  contador de avisos.

### Layouts
- **Dado** una pantalla compacta (< 840), **cuando** veo la pantalla
  principal, **entonces** «★ N» con su progreso y su botón de reinicio están
  junto al contador de avisos, en una cápsula justo encima de la barra de
  controles, sin desbordar ni a 320 px con texto al 200 % y con objetivos
  ≥ 44/48.
- **Dado** una pantalla expandida (≥ 840), **cuando** veo la franja del
  medidor, **entonces** «Estrellas N» con su progreso y «Reiniciar» están
  debajo de «Avisos en esta sesión», sin tapar la animación.

## Dependencias
Bloqueada por: — · Bloquea a: HU-02 (los ajustes configuran este contador)

## Decisiones confirmadas
- 1 estrella por intervalo completo sin aviso; un aviso reinicia el
  intervalo y no quita estrellas. — fuente: usuario (2026-12-09)
- El tiempo solo corre escuchando y se pausa sin perderse. — fuente: usuario
  (2026-12-09)
- Con el aviso apagado cuenta si el detector «habría saltado». — fuente:
  usuario (2026-12-09)
- Intervalo fijo de 5 minutos en esta HU; configurable en HU-02. — fuente:
  usuario (2026-12-09, desglose)
- ★ N con progreso; celebración breve sin sonido; anuncio al lector. —
  fuente: usuario (2026-12-09)
- Reinicio con diálogo, pone estrellas y progreso a 0; botón propio, no
  compartido con los avisos. — fuente: usuario (2026-12-09)
- Junto al contador de avisos en compacto y expandido. — fuente: usuario
  (2026-12-09)
- Compacto: los dos contadores en una cápsula encima de la barra (en la
  barra no cabían). — fuente: usuario (2026-12-09, durante el desarrollo)
- Solo de sesión, sin guardar. — fuente: usuario (2026-12-09)

## Buenas prácticas exigidas
- Tests: Test-First (`test-first`). Unit de la regla en `lib/domain/` con
  tiempo inyectado (ganar, aviso, pausa, reanudar, reinicio, sin saltos tras
  segundo plano); unit del ViewModel; widget del contador (semantics,
  botón desactivado, diálogo, movimiento reducido, compacto y expandido);
  integration_test del flujo con reloj falso.
- Diseño: `flutter-architecture`, SOLID, KISS, YAGNI y una clase por
  fichero; reutilizar `ConfirmDialog`, `ControlButton`,
  `LabeledControlButton` y los tokens existentes. `flutter-design`,
  `apple-design` y `animate` para la celebración.
- Accesibilidad: WCAG 2.1 AA, 44/48, anuncios sin duplicar, movimiento
  reducido.
- Seguridad y privacidad: sin red ni disco; las estrellas solo en memoria.
- Errores y observabilidad: micro perdido = pausa, nunca un error; sin logs
  nuevos.
- Documentación: README (funcionalidades), guía de docentes, `specs/005-estrellas/`.

## Definition of Done
- [ ] Todos los criterios Given/When/Then pasan con tests automatizados
- [ ] Buenas prácticas exigidas cumplidas y revisadas
- [ ] Quality gates en verde (format, analyze, cobertura ≥ 80 %, CI × 6)
- [ ] Documentación actualizada
- [ ] Capturas compacto y expandido, claro y oscuro, en el PR

## Fuera de alcance
- Configurar o apagar el contador: HU-02.
- Sonido de premio, metas y estrellas guardadas: ver README del plan.

## Handoff
`architect-agent` debe decidir:
- Cómo se detecta la «calma» con el aviso apagado (compartir el detector con
  `AlertViewModel` o una instancia propia).
- La forma del indicador de progreso (anillo alrededor de la estrella o
  barra) dentro del espacio de la barra compacta.
