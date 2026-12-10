# HU-01 — El umbral es una pastilla que se arrastra sobre la barra
Plan: [README](README.md) · Jira: [NOISY-35](https://fortizfe.atlassian.net/browse/NOISY-35) · Prioridad: P2 · Puntos: 2 · Labels: barra-compacta
Clientes: web, macOS, Windows, Linux, Android, iOS (layouts compacto y expandido)

## Contexto y valor
Hoy el umbral ocupa dos piezas: una marca fina de 4 px sobre la barra y, en
una línea aparte, «Umbral 60», que sigue a la marca
(`lib/ui/main/widgets/meter_track.dart`, `threshold_slider.dart`,
`threshold_label.dart`). Esa línea añade alto a la franja en los dos layouts.
Además, la marca es estrecha y cuesta agarrarla en una pizarra táctil.
Con esta HU, el umbral es una pastilla «Umbral 60» que va **sobre** la
barra, con una raya que marca el punto exacto. Se agarra mejor y desaparece
la línea de debajo. Es la pieza que necesita la franja compacta de la HU-02.

## Historias
- Como docente quiero ver y mover el umbral con una pastilla «Umbral 60»
  sobre la barra, para saber de un vistazo dónde salta el aviso y ajustarlo
  sin apuntar a una raya fina.

## Criterios de aceptación

### Aspecto
- **Dado** el umbral en 60 y el aviso activado, **cuando** veo la barra,
  **entonces** hay una pastilla «Umbral 60» con una raya vertical dentro
  justo en el 60 % de la barra y el texto a un lado de la raya, sin taparlo,
  y ya no hay ninguna línea «Umbral 60» bajo la barra.
- **Dado** el umbral en la mitad izquierda de la barra, **cuando** veo la
  pastilla, **entonces** el texto está a la derecha de la raya
  («┃ Umbral 30»); **dado** el umbral pasada la mitad, el texto está a la
  izquierda («Umbral 70 ┃»). Al arrastrar de un lado a otro de la mitad, la
  pastilla cambia de lado una sola vez, sin parpadear.
- **Dado** el layout compacto (barra de 14 px) o el expandido, **cuando**
  veo la barra, **entonces** la pastilla es la misma en los dos y tiene un
  alto de toque de al menos 48 px.
- **Dado** el nivel por encima del umbral, **cuando** la barra se vuelve
  roja, **entonces** la pastilla no cambia de color (colores de la marca de
  hoy: `thresholdMarker` y su contorno).
- **Dado** el modo claro u oscuro, o el contraste alto, **cuando** veo la
  pastilla, **entonces** su texto tiene un contraste de al menos 4,5:1 y la
  pastilla se distingue de la barra y del relleno, también del rojo.

### Extremos
- **Dado** el umbral en 0 o en 100, **cuando** veo la pastilla, **entonces**
  la raya está en el extremo exacto de la barra, nunca sobre la punta
  redonda de la pastilla, y la pastilla sobresale del final de la barra
  como mucho su relleno del lado de la raya (~10 px). Nunca se corta ni sale
  de la franja.

### Mover el umbral
- **Dado** la pastilla, **cuando** la arrastro, **entonces** el umbral
  cambia de 1 en 1 entre 0 y 100, la pastilla y su texto siguen al dedo o al
  ratón, y el valor se guarda como hoy.
- **Dado** un toque en la barra fuera de la pastilla, **cuando** suelto,
  **entonces** el umbral no cambia (como hoy: solo se arrastra la marca).
- **Dado** el foco del teclado en la pastilla, **cuando** pulso las flechas,
  **entonces** el umbral cambia de 1 en 1 y el anillo de foco rodea la
  pastilla.
- **Dado** un lector de pantalla, **cuando** llego a la pastilla,
  **entonces** oigo lo mismo que hoy («Umbral: 60», o «Umbral: 60, aviso
  desactivado») y puedo subirlo y bajarlo con los gestos de ajuste.

### Aviso desactivado
- **Dado** el aviso desactivado en Ajustes, **cuando** veo la barra,
  **entonces** la pastilla está atenuada al 60 %, dice «Umbral 60 · Aviso
  desactivado» y se puede seguir arrastrando.
- **Dado** el aviso desactivado en el móvil a 320 px de ancho o con texto
  grande, **cuando** el texto no cabe en la pastilla, **entonces** se
  desvanece el final y la pastilla no sale de la franja.

### Texto grande y movimiento
- **Dado** texto al 200 %, **cuando** veo la barra en los dos layouts,
  **entonces** la pastilla crece con el texto sin solapar el número ni los
  controles; la franja crece si hace falta.
- **Dado** movimiento reducido, **cuando** muevo el umbral, **entonces** la
  pastilla salta a su sitio sin animación.

## Dependencias
Bloqueada por: — · Bloquea a: HU-02 (la franja compacta usa la pastilla)

## Decisiones confirmadas
- El umbral pasa a ser una pastilla sobre la barra, en los dos layouts.
  — fuente: usuario (2026-12-10)
- Texto «Umbral 60» también en el móvil. — fuente: usuario (2026-12-10)
- Aviso desactivado: atenuada al 60 %, «Umbral 60 · Aviso desactivado»,
  arrastrable. — fuente: usuario (2026-12-10)
- La raya está siempre en el valor exacto y el texto a un lado: a la
  derecha en la mitad izquierda de la barra, a la izquierda pasada la mitad.
  En 0 y 100 la pastilla puede sobresalir de la barra ~10 px (su relleno del
  lado de la raya), nunca de la franja. Sustituye a «en los extremos se queda
  dentro de la barra». — fuente: usuario (2026-12-10)
- No cambia de color por encima del umbral. — fuente: usuario (2026-12-10)
- Solo se arrastra la pastilla; teclado y lector de pantalla como hoy.
  — fuente: `lib/ui/main/widgets/threshold_slider.dart` (HU-03 del plan
  001), confirmado por el usuario («todo igual»)

## Buenas prácticas exigidas
- Tests: Test-First (`test-first`). Widget: posición de la pastilla y de su
  raya en 0, 1, 50, 99 y 100; que no haya línea «Umbral» bajo la barra;
  arrastre de la pastilla frente a toque en la barra; flechas del teclado;
  semántica; aviso desactivado; texto al 200 % en compacto (320 px) y en
  expandido. Ajustar los tests de `MeterTrack` y `ThresholdLabel` que
  cambien.
- Diseño: `flutter-architecture` y `flutter-design`. Seguir con el `Slider`
  del SDK y su `SliderThemeData` (nueva forma de pulgar con texto) salvo que
  `architect-agent` justifique otra opción. Tamaños y colores como tokens.
- Accesibilidad: WCAG 2.1 AA; diana de 48; contraste 4,5:1; foco visible;
  movimiento reducido.
- Seguridad y privacidad: sin red ni disco.
- Errores y observabilidad: sin logs nuevos.
- Documentación: README (umbral), `specs/001-noisyclass-v1/design.md` §4.2–4.3
  y `specs/007-barra-superior-compacta/`.

## Definition of Done
- [ ] Todos los criterios Given/When/Then pasan con tests automatizados
- [ ] Buenas prácticas exigidas cumplidas y revisadas
- [ ] Quality gates en verde (format, analyze, cobertura ≥ 80 %, CI × 6)
- [ ] Documentación actualizada
- [ ] Revisado a ojo en compacto (390 px) y en expandido (1376 px), en claro
      y en oscuro

## Fuera de alcance
- Reorganizar la franja expandida: HU-02.
- Cambiar el rango, el paso o el guardado del umbral.
- Mostrar el valor mientras se arrastra en un globo aparte: la pastilla ya
  lo dice.

## Handoff
`architect-agent` debe decidir:
- Si la pastilla se pinta como pulgar del `Slider` (un `SliderComponentShape`
  con `TextPainter`) o como widget por encima del slider. Debe conservar la
  semántica, el foco, el arrastre solo del pulgar y el tamaño con texto
  grande.
- Cómo se calcula el desplazamiento en los extremos (la pastilla dentro de
  la barra, la raya en el valor) y dónde vive esa cuenta (función pura con
  tests).
- Qué queda de `ThresholdLabel` y de `ThresholdMarkerShape`.
