# HU-01 — Activar la cuenta atrás y verla correr
Plan: [README](README.md) · Jira: [NOISY-63](https://fortizfe.atlassian.net/browse/NOISY-63) · Prioridad: P2 · Puntos: 5
Clientes: web, macOS, Windows, Linux, Android, iOS

## Contexto y valor
Los niños no saben leer bien la hora ni calcular cuánto falta, y el docente
repite «quedan cinco minutos» toda la clase. Una cinta que se vacía tramo a
tramo y cambia de color les dice de un vistazo cuánto ha pasado y cuánto
queda. Esta HU entrega la cuenta atrás completa con una duración fija de
10:00. HU-02 la hace configurable y HU-03 añade el final visible.

## Historias
- Como docente quiero activar o desactivar la cuenta atrás en Ajustes, para
  que solo ocupe sitio cuando la uso.
- Como docente quiero empezar, pausar y reiniciar la cuenta atrás, para
  marcar el tiempo de una actividad.
- Como alumno quiero ver cuántos tramos quedan y de qué color están, para
  saber sin leer la hora si queda mucho o poco.

## Criterios de aceptación

### Activar y desactivar
- **Dado** una instalación nueva o una actualización, **cuando** abro la
  app, **entonces** la cuenta atrás está desactivada y la franja se ve como
  hoy.
- **Dado** el panel de Ajustes, **cuando** lo abro, **entonces** hay una
  sección «Cuenta atrás» / «Countdown» con el interruptor «Cuenta atrás»
  (apagado por defecto).
- **Dado** el interruptor encendido, **cuando** veo la pantalla principal,
  **entonces** aparece la cinta bajo la barra del ruido, parada, con los 10
  tramos en verde y «10:00» a la derecha.
- **Dado** la cuenta atrás en marcha o en pausa, **cuando** apago el
  interruptor, **entonces** la cinta desaparece, la cuenta atrás se reinicia
  y, al volver a encenderlo, aparece parada con la duración completa.
- **Dado** «Restablecer ajustes», **cuando** lo confirmo, **entonces** la
  cuenta atrás se apaga (y la duración vuelve a 10:00, HU-02).
- **Dado** el interruptor encendido o apagado, **cuando** cierro y abro la
  app, **entonces** se conserva. Un valor guardado inválido o ausente cuenta
  como apagado, sin afectar a los demás ajustes.

### La cinta
- **Dado** la cuenta atrás en marcha, **cuando** pasa el tiempo, **entonces**
  la cinta tiene siempre 10 tramos iguales. Cada tramo vale una décima parte
  de la duración. Los tramos pasados son grises, los que quedan van en color
  y el tramo en curso se vacía de izquierda a derecha de forma continua.
- **Dado** el tiempo que queda, **cuando** es más de la mitad, **entonces**
  los tramos que quedan son verdes; por debajo del 50 %, ámbar; en el último
  20 %, rojos. El tiempo `mm:ss` y su contorno toman el mismo color.
- **Dado** 10:00 en marcha, **cuando** han pasado 3 min 30 s, **entonces**
  se ven 3 tramos grises, el 4.º a medio vaciar, 6 verdes y «06:30».
- **Dado** el tiempo, **cuando** se muestra, **entonces** va siempre en
  `mm:ss` con dos cifras y números tabulares («09:05», «00:59»). Al cambiar
  de cifra, la anchura no varía.
- **Dado** la cuenta atrás en marcha, **cuando** llega a 00:00, **entonces**
  se para y la cinta queda agotada: 10 tramos grises y «00:00». (El latido
  rojo de 15 s es de HU-03.)

### Empezar, pausar y reiniciar
- **Dado** la cinta visible, **cuando** toco el tiempo, **entonces** se abre
  un control con Empezar (parada o agotada), Pausar (en marcha) o Seguir (en
  pausa), y Reiniciar.
- **Dado** la cuenta atrás parada, **cuando** pulso Empezar, **entonces**
  empieza a contar desde la duración completa.
- **Dado** la cuenta atrás en marcha, **cuando** pulso Pausar, **entonces**
  se congela en el tiempo que quedaba. Al pulsar Seguir, continúa desde ahí.
  En pausa, el tiempo muestra un icono de pausa (no solo un cambio de color).
- **Dado** cualquier estado, **cuando** pulso Reiniciar, **entonces** se
  pide confirmación con un diálogo «¿Reiniciar la cuenta atrás?» /
  «Reset the countdown?» (`ConfirmDialog`, como avisos y estrellas). Al
  confirmar, vuelve a la duración completa, parada; al cancelar, nada cambia.
- **Dado** el micrófono en pausa, perdido o sin permiso, **cuando** la
  cuenta atrás está en marcha, **entonces** sigue contando.
- **Dado** la app en segundo plano o la ventana minimizada, **cuando** vuelvo
  a ella, **entonces** el tiempo que queda es el correcto (se calcula con el
  reloj, no contando ticks).

### Layouts
- **Dado** el layout expandido, **cuando** la cinta está visible, **entonces**
  va dentro de la franja, bajo la barra del ruido y a todo su ancho, con un
  icono de reloj a la izquierda y el tiempo a la derecha, en una fila de
  48 px (la diana del tiempo). La franja crece 48 px (116 → 164 a
  1376 × 768).
- **Dado** el layout compacto, **cuando** la cinta está visible, **entonces**
  va dentro de la tarjeta del medidor, bajo la barra del ruido, con el tiempo
  a la derecha. La zona de las bolas encoge solo esa fila.
- **Dado** la cinta desactivada, **cuando** veo cualquiera de los dos
  layouts, **entonces** no queda ningún hueco.

### Accesibilidad
- **Dado** el lector de pantalla, **cuando** llego a la cuenta atrás,
  **entonces** lee el estado y lo que queda en palabras («Cuenta atrás en
  marcha: quedan 6 minutos 30 segundos» / «Countdown running: 6 minutes 30
  seconds left»), con plurales. No anuncia cada segundo.
- **Dado** el teclado, **cuando** recorro la franja, **entonces** el tiempo
  es enfocable con foco visible, se abre con Intro/Espacio y los botones del
  control se recorren con Tab. La diana mide al menos 44/48 px.
- **Dado** el modo claro u oscuro, **cuando** veo la cinta, **entonces** el
  texto tiene contraste ≥ 4,5:1, y los tramos de color y los grises ≥ 3:1
  frente al fondo de cristal.
- **Dado** movimiento reducido (del sistema o de la app), **cuando** corre la
  cuenta atrás, **entonces** el tramo en curso avanza a pasos en vez de forma
  continua. Los cambios de fase y la aparición o desaparición de la cinta son
  sin animación.
- **Dado** texto al 200 %, **cuando** veo la cinta, **entonces** el tiempo no
  se corta. Las cifras escalan como mucho al 130 %, como el resto de números
  grandes.

## Dependencias
Bloqueada por: — · Bloquea a: HU-02 (la duración que se configura), HU-03
(el final que se anima)

## Decisiones confirmadas
- Propuesta C «Cinta por tramos», en los dos layouts. — fuente: usuario
  (2026-12-13)
- 10 tramos siempre. Verde > 50 %, ámbar ≤ 50 %, rojo ≤ 20 %, lo pasado en
  gris. — fuente: usuario (2026-12-13)
- Duración fija de 10:00 en esta HU (el valor por defecto de HU-02). —
  fuente: usuario (2026-12-13)
- Empezar, Pausar/Seguir y Reiniciar, al tocar el tiempo. — fuente:
  usuario (2026-12-13)
- Independiente del micrófono. — fuente: usuario (2026-12-13)
- Reiniciar siempre pide confirmación con un diálogo. — fuente: usuario
  (2026-12-13)
- «Restablecer ajustes» apaga la cuenta atrás y vuelve a 10:00. — fuente:
  usuario (2026-12-13)
- Interruptor en Ajustes, apagado por defecto, guardado; apagada, la cinta
  se oculta. — fuente: usuario (2026-12-13)
- Fila de la cinta de 48 px en los dos layouts: la franja expandida crece
  48 px (116 → 164 a 1376 × 768), se mantienen la diana de 48 y la
  propuesta C; sustituye a «crece como mucho ~28 px». — fuente: usuario
  (2026-12-13)
- Ajustes guardados como el resto (`AppSettings`, claves `nc.*`, lectura
  tolerante). — fuente: `lib/domain/models/app_settings.dart`, confirmado por
  el usuario (2026-12-13, «todo igual»)

## Buenas prácticas exigidas
- Tests: Test-First (`test-first`). Unit de la regla en `lib/domain/`
  (estados parada / en marcha / en pausa / agotada, tiempo restante, tramos
  y fracción del tramo en curso, fase de color en los límites del 50 % y del
  20 %, formato `mm:ss`) con reloj falso; unit de `AppSettings` (por defecto,
  lectura tolerante); unit del ViewModel (empezar, pausar, seguir, reiniciar,
  apagar en marcha, reinicio confirmado y cancelado); widget de la cinta y de los dos layouts (con y sin
  cinta, movimiento reducido, texto al 200 %); integration_test que la
  activa, la empieza y la ve cambiar de fase con reloj falso.
- Diseño: `flutter-architecture`, SOLID, KISS, YAGNI, una clase por fichero.
  `flutter-design` y `apple-design`; un painter que repinta con un
  `ValueListenable`, como `StarRingPainter`.
- Accesibilidad: WCAG 2.1 AA, como en los criterios.
- Seguridad y privacidad: solo se guarda el interruptor; el tiempo en curso
  no.
- Errores y observabilidad: valores guardados inválidos se corrigen al leer.
- Documentación: README, guía de docentes y `specs/` (design.md con la
  cinta y sus tokens).

## Definition of Done
- [ ] Todos los criterios Given/When/Then pasan con tests automatizados
- [ ] Buenas prácticas exigidas cumplidas y revisadas
- [ ] Quality gates en verde (format, analyze, cobertura ≥ 80 %, CI × 6)
- [ ] Documentación actualizada
- [ ] Capturas en el PR: compacto y expandido, claro y oscuro, en verde,
      ámbar, rojo y agotada

## Fuera de alcance
- Elegir la duración: HU-02.
- Latido rojo al terminar y anuncio «¡Tiempo!»: HU-03.
- Lo demás: ver «Fuera de alcance» del README del plan.

## Handoff
`architect-agent`: qué widget aloja el control al tocar el tiempo (popover
en expandido, hoja en compacto o el mismo en los dos); los tokens de la
cinta (alto, separación entre tramos, colores de fase en claro y oscuro con
el contraste pedido); el nombre de la clave `nc.*`; dónde va la sección
«Cuenta atrás» en el orden del panel de Ajustes.
