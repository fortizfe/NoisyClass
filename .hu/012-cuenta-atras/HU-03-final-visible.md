# HU-03 — El final se ve: latido rojo de 15 s y cinta agotada
Plan: [README](README.md) · Jira: [NOISY-65](https://fortizfe.atlassian.net/browse/NOISY-65) · Prioridad: P3 · Puntos: 2
Clientes: web, macOS, Windows, Linux, Android, iOS

## Contexto y valor
Cuando se acaba el tiempo, el grupo tiene que enterarse sin que suene nada:
el aula puede estar en un examen o en silencio. La cinta late en rojo
durante 15 segundos y después se queda agotada, para que se vea que el
tiempo terminó hasta que el docente ponga otro.

## Historias
- Como alumno quiero ver claramente que el tiempo se ha acabado, para dejar
  lo que estoy haciendo.
- Como docente quiero que el aviso del final sea solo visual y breve, para
  que no interrumpa más de lo necesario.

## Criterios de aceptación

### Latido
- **Dado** la cuenta atrás en marcha, **cuando** llega a 00:00, **entonces**
  los 10 tramos y el tiempo «00:00» se ponen en rojo (el `over` de la app) y
  laten suavemente durante 15 segundos. No suena nada.
- **Dado** el latido, **cuando** se anima, **entonces** es una pulsación
  suave de opacidad, de 1 a 0,7 y vuelta, un latido por segundo (500 ms
  bajando y 500 ms subiendo, suave en los dos extremos), 15 latidos que
  acaban a opacidad completa; nunca más de 3 destellos por segundo, y no
  mueve ni tapa la barra del ruido, los contadores ni los botones.
- **Dado** el latido, **cuando** se anima, **entonces** laten los 10 tramos,
  el reloj (expandido) y el borde y el relleno de la cápsula del tiempo; el
  texto «00:00» se queda rojo fijo, sin latir.
- **Dado** el latido, **cuando** pasan 15 segundos, **entonces** se para y
  la cinta queda agotada: 10 tramos grises y «00:00» (como al terminar en
  HU-01).

### Después del final
- **Dado** la cinta agotada, **cuando** la miro, **entonces** sigue así
  hasta que el docente vuelva a poner un tiempo: Reiniciar (con su diálogo,
  HU-01) o aplicar una duración (HU-02). Entonces queda parada con la
  duración completa.
- **Dado** el latido en curso, **cuando** el docente reinicia o aplica una
  duración, **entonces** el latido se para al momento y la cinta queda
  parada con la duración completa.
- **Dado** el latido en curso, **cuando** el docente apaga la cuenta atrás
  en Ajustes, **entonces** la cinta desaparece sin terminar el latido.
- **Dado** la app en segundo plano o minimizada cuando llega a 00:00,
  **cuando** vuelvo a ella, **entonces** se ve el latido solo si no han
  pasado 15 s desde el final; si no, la cinta ya está agotada.
- **Dado** la app en segundo plano o minimizada cuando llega a 00:00 y
  con los 15 s ya pasados, **cuando** vuelvo a ella con el lector de
  pantalla, **entonces** se anuncia una vez «¡Tiempo!» / «Time's up!»
  aunque la cinta ya esté agotada.

### Accesibilidad y layouts
- **Dado** el lector de pantalla, **cuando** la cuenta atrás llega a 00:00,
  **entonces** se anuncia una vez «¡Tiempo!» / «Time's up!» (por
  `AnnounceOnChange` en iOS y escritorio y por una región viva en Android y
  web, como las estrellas).
- **Dado** la cinta latiendo o agotada, **cuando** el lector llega al
  tiempo, **entonces** lee «Cuenta atrás terminada» / «Countdown finished».
- **Dado** movimiento reducido (del sistema o de la app), **cuando** llega
  a 00:00, **entonces** la cinta se pone en rojo fijo, sin latir, durante
  los mismos 15 segundos, y después queda agotada.
- **Dado** el modo claro u oscuro, **cuando** la cinta está en rojo,
  **entonces** el tiempo tiene contraste ≥ 4,5:1 y los tramos ≥ 3:1 frente
  al fondo, también en el punto más tenue del latido.
- **Dado** el layout compacto o el expandido, **cuando** late, **entonces**
  se ve igual en los dos y no cambia el alto de la franja.

## Dependencias
Bloqueada por: HU-01 (la cinta y su estado agotado) · Bloquea a: —

## Decisiones confirmadas
- Al terminar, solo visual, sin sonido ni mensaje grande. — fuente: usuario
  (2026-12-13)
- Latido rojo durante 15 segundos y después cinta agotada hasta que el
  docente vuelva a poner un tiempo. — fuente: usuario (2026-12-13)
- Volver a poner un tiempo = Reiniciar o aplicar una duración. — fuente:
  usuario (2026-12-13)
- Con movimiento reducido, rojo fijo los mismos 15 s. — fuente: usuario
  (2026-12-13, aceptó el desglose)
- Qué late (P3 a): la opacidad de los tramos, el reloj y el borde y el
  relleno de la cápsula, de 1 a 0,7; el texto «00:00» queda rojo fijo. —
  fuente: usuario (2026-12-13)
- Ritmo (P4 a): un latido por segundo, 500 ms bajando y 500 ms subiendo,
  `easeInOut`, 15 latidos que acaban en opacidad completa. — fuente: usuario
  (2026-12-13)
- El lector en el latido (P5 a): el tiempo dice «Cuenta atrás terminada»,
  igual que agotada. — fuente: usuario (2026-12-13)
- Vuelta de segundo plano tras los 15 s (P6 a): se anuncia «¡Tiempo!» una
  vez igualmente. — fuente: usuario (2026-12-13)

## Buenas prácticas exigidas
- Tests: Test-First (`test-first`). Unit de la regla en `lib/domain/`
  (estado «terminando» durante 15 s y después agotada, con reloj falso;
  vuelta desde segundo plano antes y después de los 15 s); unit del
  ViewModel (reiniciar o apagar durante el latido); widget de la cinta
  latiendo, con movimiento reducido y agotada, y del anuncio; integration_test
  que llega a 00:00 con reloj falso y ve el latido y la cinta agotada.
- Diseño: `flutter-architecture`, SOLID, KISS, YAGNI, una clase por fichero.
  `flutter-design`, `apple-design` y `animate`: la duración y la curva del
  latido en `MotionTokens`, los 15 s como constante de la regla.
- Accesibilidad: WCAG 2.1 AA (2.3.1: menos de 3 destellos por segundo), como
  en los criterios.
- Seguridad y privacidad: nada nuevo se guarda.
- Errores y observabilidad: —
- Documentación: README, guía de docentes (qué pasa al terminar) y `specs/`.

## Definition of Done
- [ ] Todos los criterios Given/When/Then pasan con tests automatizados
- [ ] Buenas prácticas exigidas cumplidas y revisadas
- [ ] Quality gates en verde (format, analyze, cobertura ≥ 80 %, CI × 6)
- [ ] Documentación actualizada
- [ ] Vídeo o GIF del latido y capturas de la cinta agotada en el PR

## Fuera de alcance
- Sonido o vibración al terminar: descartado (solo visual).
- Que la mascota o las bolas reaccionen al final: si se pide.
- Lo demás: ver «Fuera de alcance» del README del plan.

## Handoff
`architect-agent`: cómo late (opacidad o escala, y su curva) dentro del
alto fijo de la cinta, y el estado nuevo de la regla para los 15 s del
final.
