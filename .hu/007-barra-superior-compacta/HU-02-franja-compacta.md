# HU-02 — La franja de la pizarra ocupa la mitad
Plan: [README](README.md) · Jira: [NOISY-36](https://fortizfe.atlassian.net/browse/NOISY-36) · Prioridad: P2 · Puntos: 3 · Labels: barra-compacta
Clientes: web, macOS, Windows, Linux, Android, iOS (layout expandido, ≥ 840 px de ancho)

## Contexto y valor
En el layout expandido la franja mide ~200 px
(`lib/ui/main/widgets/main_expanded_layout.dart`). Lo que más alto ocupa es
la columna de la derecha: «Avisos en esta sesión 2 [Reiniciar]», «★
Estrellas 1 [Reiniciar]» y debajo los tres botones, tres filas de 48 px. El
número (12 % del alto, 88–176 pt) suma otro tanto, y la barra con «Nivel de
ruido» encima y «Umbral 60» debajo ocupa otras tres líneas. Esta HU aplica
la propuesta B: una sola fila con todo y la barra a todo el ancho debajo, con
la pastilla de la HU-01. La franja baja a ~112 px y las bolas ganan ese
espacio.

Referencia visual: artboard «B · Medidor en el borde» de
<https://claude.ai/artifact/6ZWC8JsnxbYYMAAfuhycgi>.

## Historias
- Como docente quiero una franja superior más baja, con la misma
  información y los mismos controles, para que las bolas (o la mascota)
  tengan más sitio en la pizarra.

## Criterios de aceptación

### Disposición
- **Dado** el layout expandido, **cuando** veo la franja, **entonces** tiene
  dos pisos: arriba una fila con, de izquierda a derecha, el número, «de 100»
  con el estado debajo («Nivel de ruido», «▲ Por encima del umbral» o el
  motivo de no tener nivel), un hueco flexible, las píldoras de los
  contadores, un separador y los botones Micrófono, Pantalla completa y
  Ajustes; abajo, la barra del nivel a todo el ancho de la franja, con la
  pastilla del umbral de la HU-01.
- **Dado** una ventana de 1376 × 768 con texto al 100 %, **cuando** veo la
  franja, **entonces** mide ~112 px de alto (hoy ~200) y nada se corta ni se
  solapa.
- **Dado** que cambia el alto de la ventana, **cuando** veo el número,
  **entonces** mide el 7 % del alto de la ventana, entre 56 y 96 pt (hoy
  12 %, 88–176), sin mover lo de alrededor al cambiar de cifras.
- **Dado** el nivel por encima del umbral, **cuando** veo la franja,
  **entonces** la barra se vuelve roja y bajo «de 100» aparece «▲ Por encima
  del umbral» en rojo: nunca solo el color.
- **Dado** el micrófono apagado, en pausa o perdido, **cuando** veo la
  franja, **entonces** el número es «—», la barra está vacía y bajo «de 100»
  aparece el motivo con su icono (como hoy `MeterStatusLine`).

### Contadores en píldora
- **Dado** el contador de avisos, **cuando** veo la franja, **entonces** es
  una píldora «Avisos 2 [↺]»: etiqueta corta, número de 24 pt y un botón ↺
  de 48 px solo con icono, con tooltip y nombre accesible «Reiniciar contador
  de avisos» (EN «Reset alert counter»).
- **Dado** las estrellas activadas, **cuando** veo la franja, **entonces**
  hay una píldora «★ Estrellas 1 [↺]» con el anillo de progreso, y el ↺ con
  tooltip y nombre «Reiniciar estrellas». Con las estrellas desactivadas, la
  píldora no aparece y no queda hueco.
- **Dado** un contador en 0 (o estrellas sin progreso), **cuando** veo su ↺,
  **entonces** está desactivado, como hoy.
- **Dado** que pulso ↺, **cuando** confirmo en el diálogo de siempre,
  **entonces** el contador vuelve a 0 y el foco pasa a la lectura del
  contador, como hoy.
- **Dado** un lector de pantalla, **cuando** llego a una píldora, **entonces**
  oigo lo mismo que hoy («Avisos en esta sesión: 2», «Estrellas: 1») y la
  estrella nueva se sigue anunciando una vez.

### Botones
- **Dado** espacio de sobra, **cuando** veo los botones, **entonces** llevan
  icono y etiqueta («Apagar micrófono», «Pantalla completa», «Ajustes»), como
  hoy.
- **Dado** el panel de Ajustes abierto, **cuando** lo veo, **entonces** sale
  justo debajo de la nueva franja, sin taparla.

### Poco ancho y texto grande
- **Dado** que la fila no cabe (ventana estrecha o texto grande),
  **cuando** se recorta, **entonces** lo hace en este orden: 1) se
  desvanecen las etiquetas «Avisos» y «Estrellas» (el número nunca encoge),
  2) los tres botones quedan solo con icono, con tooltip y nombre accesible,
  3) solo si aun así no cabe, la fila se parte en dos: número y estado arriba,
  contadores y botones debajo. La franja crece y nada se corta ni se solapa.
- **Dado** una ventana de 840 px de ancho con texto al 100 %, **cuando** veo
  la franja, **entonces** cabe en una fila (como mucho con los botones solo
  con icono).
- **Dado** texto al 200 %, **cuando** veo la franja a 840 y a 1376 px de
  ancho, **entonces** todo es legible, nada se corta, y las bolas conservan
  su alto mínimo (si no, la pantalla se desplaza como hoy).

### Pantalla completa y cambios de layout
- **Dado** el modo aula, **cuando** entro o salgo de pantalla completa,
  **entonces** la franja se reajusta al nuevo tamaño (número entre 56 y 96).
- **Dado** que la ventana cruza el breakpoint de 840, **cuando** cambia de
  layout, **entonces** el compacto queda como estaba (solo con la pastilla de
  la HU-01).

### Accesibilidad y movimiento
- **Dado** el teclado, **cuando** recorro la franja con Tab, **entonces** el
  orden es: pastilla del umbral, contadores, Micrófono, Pantalla completa,
  Ajustes (o el que `architect-agent` justifique como el de lectura), con el
  foco siempre visible.
- **Dado** el modo claro u oscuro, **cuando** veo las píldoras y los botones,
  **entonces** su texto tiene un contraste de al menos 4,5:1.

## Dependencias
Bloqueada por: HU-01 (la pastilla del umbral) · Bloquea a: —

## Decisiones confirmadas
- Propuesta B: fila superior + barra a todo el ancho debajo. — fuente:
  usuario (2026-12-10)
- Número: el 7 % del alto de la ventana, entre 56 y 96 pt (56 hasta 800
  de alto, 96 desde 1372). Sustituye al 12 %, que a 768 de alto daba una
  franja de ~152 px. — fuente: usuario (2026-12-10)
- Píldoras «Avisos 2 [↺]» y «★ Estrellas 1 [↺]», con el reinicio solo como
  icono, tooltip, nombre «Reiniciar contador de avisos / estrellas» y el
  mismo diálogo. — fuente: usuario (2026-12-10)
- Orden de recorte: etiquetas de los contadores → botones solo con icono →
  dos filas. — fuente: usuario (2026-12-10)
- El layout compacto no mueve sus controles. — fuente: usuario (2026-12-10)
- «Reiniciar contador de avisos» / «Reset alert counter» en los dos layouts:
  es la misma clave, así que también cambia el tooltip del compacto.
  — fuente: usuario (2026-12-10)
- La barra en expandido se queda en 24 px, como hoy. — fuente: usuario
  (2026-12-10)
- Separador vertical de 1 px entre contadores y botones, como excepción a
  `specs/001-noisyclass-v1/design.md` §2.4. — fuente: usuario (2026-12-10)

## Buenas prácticas exigidas
- Tests: Test-First (`test-first`). Widget: alto de la franja a 1376 × 768
  (≤ 120 px) y altura máxima con el número a 96; los tres pasos del recorte
  a 1376, 1000 y 840 px y con texto al 200 %; píldoras (etiqueta corta,
  tooltip, nombre accesible, desactivado en 0, diálogo y foco); estrellas
  ocultas; estado sin nivel; el panel de ajustes debajo. Integration: la
  pantalla principal en expandido sigue funcionando (umbral, reinicio,
  pantalla completa).
- Diseño: `flutter-architecture` y `flutter-design`. Reutilizar
  `SessionCounter`, `ControlButton` y `LabeledControlButton` (el recorte de
  etiquetas ya existe en `SessionCounter`); tokens nuevos solo en
  `lib/ui/core/theme/`; borrar lo que quede sin uso
  (`stripControlsMaxShare`, `counterExpanded`, `meterBarExpanded`…).
- Accesibilidad: WCAG 2.1 AA; dianas de 48; contraste; tooltips; texto al
  200 %; orden de foco.
- Seguridad y privacidad: sin red ni disco.
- Errores y observabilidad: sin logs nuevos.
- Rendimiento: el nivel repinta solo la barra y el número.
- Documentación: README («Board or desktop: in the meter strip…»),
  `specs/001-noisyclass-v1/design.md` §4.3 y
  `specs/007-barra-superior-compacta/`.

## Definition of Done
- [x] Todos los criterios Given/When/Then pasan con tests automatizados
- [x] Buenas prácticas exigidas cumplidas y revisadas
- [x] Quality gates en verde (format, analyze, cobertura ≥ 80 %, CI × 6)
- [x] Documentación actualizada
- [ ] Revisado a ojo a 840, 1376 y 1920 px de ancho, en claro y en oscuro
      (pendiente: solo hay capturas de `screenshots_test` a 1280 × 800)

## Fuera de alcance
- El layout compacto, salvo la pastilla (HU-01).
- Ocultar o plegar la franja.
- Cambios en los textos largos de los contadores para el lector de pantalla.

## Handoff
`architect-agent` debe decidir:
- Cómo se mide si la fila cabe y se aplican los tres pasos de recorte (un
  `LayoutBuilder` con medidas como `LabeledControlButton.widthFor`, o un
  `Flex`/`Wrap` propio), con una función pura testeable.
- Si `SessionCounter` gana un modo «píldora» o si la píldora es un
  envoltorio de su modo compacto.
- El token del número (`meterValueExpanded` con 56–96) y los nuevos
  espaciados de la franja.
