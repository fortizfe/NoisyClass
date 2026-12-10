# HU-01 — Las bolas siguen enfadadas mientras dura el ruido
Plan: [README](README.md) · Jira: [NOISY-32](https://fortizfe.atlassian.net/browse/NOISY-32) · Prioridad: P2 · Puntos: 2 · Labels: bolas-enfadadas
Clientes: web, macOS, Windows, Linux, Android, iOS

## Contexto y valor
Hoy, cuando salta un aviso, las bolas se enfadan solo 2 s y vuelven a la
calma aunque el ruido siga. El grupo recibe un mensaje contradictorio: hay
ruido, pero las bolas ya están tranquilas. Las mascotas siguen tristes
mientras dura el ruido. Con esta HU, las bolas hacen lo mismo y su cara
refleja el ruido del aula de verdad.

## Historias
- Como alumno quiero que las bolas sigan enfadadas mientras hacemos ruido,
  para darme cuenta de que todavía hay que bajar la voz.
- Como docente quiero que los temas de bolas y de mascotas reaccionen igual
  al ruido, para que cambiar de tema no cambie el mensaje al grupo.

## Criterios de aceptación

### Enfado mientras dura el ruido
- **Dado** un tema de bolas, el aviso activado y el micro escuchando,
  **cuando** salta un aviso, **entonces** todas las bolas ponen cara de
  enfado, dan un salto y la zona tiembla (como ahora).
- **Dado** las bolas enfadadas, **cuando** el nivel sigue por encima del
  umbral más de 2 s, **entonces** siguen enfadadas todo ese tiempo.
- **Dado** las bolas enfadadas, **cuando** el nivel lleva 1 s seguido por
  debajo del umbral (o en el umbral: `isOverThreshold`), **entonces**
  vuelven a la calma.
- **Dado** las bolas enfadadas, **cuando** el nivel baja del umbral menos de
  1 s y vuelve a subir, **entonces** siguen enfadadas y la cuenta del segundo
  empieza de nuevo cuando vuelva a bajar.
- **Dado** las bolas enfadadas, **cuando** el ruido baja enseguida (menos de
  2 s después del aviso), **entonces** vuelven a la calma 1 s después de
  bajar, aunque el mensaje del aviso siga en pantalla.
- **Dado** las bolas enfadadas y el ruido alto, **cuando** salta otro aviso
  (pasado el tiempo de espera entre avisos), **entonces** saltan y la zona
  tiembla otra vez, y siguen enfadadas.
- **Dado** las bolas enfadadas y quietas (el playground no simula frames),
  **cuando** vuelven a la calma, **entonces** se ve la cara tranquila sin
  esperar a que se muevan.

### Sin aviso o sin escuchar
- **Dado** el aviso desactivado en Ajustes, **cuando** el ruido supera el
  umbral, **entonces** las bolas no se enfadan.
- **Dado** las bolas enfadadas, **cuando** desactivo el aviso en Ajustes,
  **entonces** vuelven a la calma al momento.
- **Dado** las bolas enfadadas, **cuando** paro el micro, se pierde o se
  retira el permiso, **entonces** vuelven a la calma al momento.

### Cambio de tema
- **Dado** las bolas enfadadas, **cuando** cambio a otro tema de bolas,
  **entonces** las nuevas bolas siguen enfadadas con el dibujo de enfado de
  su tema, con la misma regla de fin.
- **Dado** un tema de mascota y un aviso reciente con el ruido todavía alto,
  **cuando** cambio a un tema de bolas, **entonces** las bolas salen
  tranquilas y se enfadan con el siguiente aviso.

### Dibujo y movimiento
- **Dado** cualquier tema de bolas, **cuando** están enfadadas, **entonces**
  usan su dibujo de enfado actual: cejas fruncidas en Colores, Números y
  Caras, y párpado oblicuo con pupila pequeña en Ojos. El enfado nunca es
  solo un cambio de color.
- **Dado** un tema de bolas que rueda, **cuando** están enfadadas,
  **entonces** la cara sigue derecha todo el tiempo que dura el enfado (como
  ahora).
- **Dado** movimiento reducido (del sistema o de la app), **cuando** salta
  un aviso, **entonces** las bolas ponen cara de enfado y la mantienen con
  la misma regla, sin salto ni temblor.

### Accesibilidad y layouts
- **Dado** un lector de pantalla, **cuando** las bolas se enfadan o se
  calman, **entonces** no hay anuncios nuevos: el aviso ya se anuncia, como
  ahora.
- **Dado** una pantalla compacta (< 840) o expandida (≥ 840), en claro y en
  oscuro, **cuando** dura el enfado, **entonces** se ve igual que el enfado
  actual, sin cambios de layout.
- **Dado** el modo aula a pantalla completa, **cuando** dura el ruido,
  **entonces** las bolas se comportan igual.

## Dependencias
Bloqueada por: — · Bloquea a: HU-02 (NOISY-33)

## Decisiones confirmadas
- El enfado empieza cuando salta el aviso. — fuente: usuario (2026-12-10)
- Acaba tras 1 s seguido por debajo del umbral, como las mascotas
  (`PetSadness.recoverySeconds`). No hay duración mínima. — fuente: usuario
  (2026-12-10)
- Sin aviso activado o sin escuchar, nunca hay enfado. — fuente: usuario
  (2026-12-10)
- Ojos mantiene su párpado; ningún dibujo cambia. — fuente: usuario
  (2026-12-10)
- Cada aviso trae un salto y un temblor. — fuente: usuario (2026-12-10)
- Al pasar de una mascota a un tema de bolas, salen tranquilas; entre dos
  temas de bolas, el enfado se mantiene. — fuente: usuario (2026-12-10)
- `isOverThreshold` es la regla de umbral. — fuente:
  `lib/domain/alert/over_threshold.dart`

## Buenas prácticas exigidas
- Tests: Test-First (`test-first`). Unit de la regla en `lib/domain/` (si
  cambia o se comparte `PetSadness`, sus tests siguen en verde). Unit de
  `PlaygroundViewModel` con dt inyectado: enfado sostenido, 1 s de
  recuperación, rebote en el umbral, aviso apagado, micro parado, segundo
  aviso, movimiento reducido, aparecer tras una mascota y dormir con
  enfado. Widget/painter: repinta al cambiar el humor con el playground
  dormido. Actualizar `main_screen_alert_test` y el integration_test del
  aviso con un tema de bolas.
- Diseño: `flutter-architecture`, SOLID, KISS, YAGNI y una clase por
  fichero. Una sola regla de «enfadado/triste» para bolas y mascotas, sin
  duplicar lógica. Sin tokens nuevos salvo que hagan falta (y entonces solo
  en `lib/ui/core/theme/`).
- Accesibilidad: WCAG 2.1 AA; enfado por forma, no por color; movimiento
  reducido.
- Seguridad y privacidad: sin red ni disco.
- Errores y observabilidad: perder el micro = calma, nunca un error; sin
  logs nuevos.
- Documentación: README (funcionalidades), guía de docentes, comentarios de
  `BallMood`/`PlaygroundViewModel` y `specs/006-bolas-enfadadas/`.

## Definition of Done
- [x] Todos los criterios Given/When/Then pasan con tests automatizados
- [x] Buenas prácticas exigidas cumplidas y revisadas
- [x] Quality gates en verde (format, analyze, cobertura ≥ 80 %, CI × 6)
- [x] Documentación actualizada
- [x] Sin frames de más: con bolas quietas y enfadadas, el playground duerme

## Fuera de alcance
- Dibujos de enfado nuevos (cejas en Ojos incluidas).
- Cambios en las mascotas, el mensaje, el sonido o el detector de avisos.
- Enfadarse antes de que salte el aviso o con una duración mínima.

## Handoff
`architect-agent` debe decidir:
- Si `PetSadness` se mueve a un sitio común (p. ej. `lib/domain/alert/`) y
  se renombra para bolas y mascotas, o si el playground lo usa tal cual.
- De dónde lee `PlaygroundViewModel` el umbral, el estado de escucha y si el
  aviso está activado (hoy solo recibe `level` y `settings`).
- Cómo sabe el playground que «aparece» tras una mascota, para olvidar el
  enfado (equivalente a `PetViewModel.show()` / `PetSadness.reset()`).
- Cómo se mantiene el enfado y se repinta la vuelta a la calma con el
  playground dormido, sin simular frames de más.
