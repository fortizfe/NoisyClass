# HU-03 — Fondo kawaii de montañas con sol (día y noche)
Plan: [README](README.md) · Jira: [NOISY-18](https://fortizfe.atlassian.net/browse/NOISY-18) · Prioridad: P2 · Labels: temas, animación
Clientes: web, macOS, Windows, Linux, Android, iOS

## Contexto y valor
Hoy el zorrito pasea sobre el fondo neutro de la app. Con un paisaje propio
(montañas, colinas, sol) el tema se convierte en un pequeño mundo para los
niños: el zorro "vive" en algún sitio. La escena tiene que ser kawaii, suave y
amable, del mismo estilo que el zorro, y nunca restar protagonismo al zorro ni
legibilidad al medidor.

## Historias
- Como alumno quiero ver al zorrito paseando por un paisaje de montañas con
  sol, para sentir que es un personaje con su propio mundo.
- Como docente quiero que el paisaje se adapte al modo claro y oscuro, para
  usarlo en aulas luminosas o con la luz apagada sin deslumbrar.

## Criterios de aceptación

### Boceto previo
- **Dado** esta HU, **cuando** empieza, **entonces** el architect presenta un
  boceto del fondo (día y noche, con el zorro encima, compacto y expandido) y
  el usuario lo aprueba antes de programar.

### Escena de día (modo claro)
- **Dado** el tema Zorrito y el modo claro, **cuando** veo el área de juego,
  **entonces** el fondo de toda el área es un paisaje kawaii de día:
  - cielo con degradado suave;
  - sol redondo con carita sonriente (la expresión que cambia es de HU-04);
  - 2 o 3 capas de montañas redondeadas con colores pastel;
  - colinas o pradera en primer plano;
  - algunas nubes redondeadas (quietas en esta HU).
- **Dado** el paisaje, **cuando** el zorro pasea, **entonces** sus pies
  descansan sobre el suelo de la pradera en todo su recorrido (el suelo del
  dibujo coincide con el suelo del zorro de HU-13).
- **Dado** el estilo del zorro (`FoxArtColors`: naranja, crema, tinta marrón),
  **cuando** se ve el zorro sobre el fondo, **entonces** el zorro destaca
  claramente sobre montañas y pradera: los colores del fondo son más suaves y
  menos saturados que el pelaje.

### Escena de noche (modo oscuro)
- **Dado** el tema Zorrito y el modo oscuro, **cuando** veo el área, **entonces**
  aparece el mismo paisaje de noche:
  - cielo azul oscuro;
  - luna con carita en lugar del sol;
  - estrellas suaves (quietas en esta HU);
  - montañas y pradera en tonos apagados.
- **Dado** el modo oscuro, **cuando** miro la escena en un aula a oscuras,
  **entonces** no deslumbra: ningún área grande es muy brillante (la luna es el
  elemento más claro).
- **Dado** que cambia el modo del sistema (claro ↔ oscuro) con la app abierta,
  **cuando** ocurre, **entonces** el fondo pasa a la otra escena con un fundido
  breve, sin destellos.

### Solo en el tema Zorrito
- **Dado** cualquier tema de bolas, **cuando** está activo, **entonces** el
  fondo es el de siempre (sin paisaje).
- **Dado** el cambio de tema hacia o desde Zorrito, **cuando** ocurre,
  **entonces** el paisaje entra o sale con el mismo fundido breve que ya usan
  los temas (HU-08), sin destellos.
- **Dado** la vista previa del tema Zorrito en el selector, **cuando** la veo,
  **entonces** muestra el zorro sobre una miniatura del paisaje (día en claro,
  noche en oscuro).

### Composición y layouts
- **Dado** el layout compacto (< 840) y el expandido (≥ 840), y cualquier
  proporción (móvil vertical, apaisado, pizarra 16:9, ventana mínima),
  **cuando** veo el área, **entonces** el paisaje la llena sin deformarse (las
  formas redondas siguen siendo redondas), sin huecos, y el sol o la luna
  siempre se ven enteros.
- **Dado** la franja del medidor y la barra de controles encima del área,
  **cuando** el paisaje está detrás, **entonces** el sol o la luna no queda
  tapado por ellas, y la composición deja el protagonismo al zorro.
- **Dado** que cambia el tamaño de la ventana, la orientación o la pantalla
  completa (HU-10), **cuando** ocurre, **entonces** el paisaje se recompone y el
  suelo sigue coincidiendo con los pies del zorro.
- **Dado** cualquier tamaño del zorro (HU-02, si ya está), **cuando** se dibuja,
  **entonces** el zorro sigue apoyado en el suelo.

### Contraste y accesibilidad
- **Dado** el medidor, el umbral, el contador, el mensaje del aviso y los
  controles encima del paisaje, **cuando** los mido en claro y en oscuro,
  **entonces** el texto cumple 4,5:1 y los iconos y bordes de controles 3:1
  (WCAG 2.1 AA) sobre el punto más desfavorable del fondo que tienen detrás.
- **Dado** un lector de pantalla, **cuando** llega al área de juego,
  **entonces** el paisaje es decorativo: se mantiene la etiqueta del tema de
  HU-13 y el paisaje no añade nodos ni anuncios.
- **Dado** el paisaje, **cuando** se dibuja, **entonces** no hay elementos que
  parpadeen ni destellen.
- **Dado** el modo de alto contraste del sistema (si la plataforma lo ofrece),
  **cuando** está activo, **entonces** los controles siguen cumpliendo el
  contraste de arriba.

### Rendimiento
- **Dado** el paisaje con el zorro animándose, **cuando** mido en profile,
  **entonces** se mantienen 60 fps en un Android de gama media y en Chrome. El
  paisaje estático no se vuelve a pintar en cada frame del zorro.

## Dependencias
Bloqueada por: — (HU-13 del plan 001 ya está fusionada) · Bloquea a: HU-04
(anima este fondo)

## Decisiones confirmadas
- Fondo: paisaje de montañas con sol, kawaii, acorde al zorrito y pensado para niños. — fuente: usuario (2026-12-09)
- En modo oscuro es de noche, con luna y estrellas suaves; en modo claro es de día, con sol. — fuente: usuario (2026-12-09)
- Solo para el tema Zorrito. — fuente: usuario (2026-12-09)
- Dibujado en código (CustomPainter), sin imágenes ni paquetes nuevos. Boceto aprobado por el usuario antes de programar y capturas en el PR. — fuente: usuario (2026-12-09)
- El sol tiene carita (la que cambia con el aviso es de HU-04). — fuente: usuario (2026-12-09)
- Colores del zorro: `lib/ui/core/theme/fox_art_colors.dart`. — fuente: código
- Boceto aprobado sin cambios (día y noche, compacto y expandido, paleta incluida): https://claude.ai/artifact/MGbhP8C5fgx6b8Sj5gohHr — fuente: usuario (2026-12-09)
- En la app, el paisaje llena el área de juego como una **ventana con esquinas redondeadas** y el mismo margen que la franja del medidor; la franja y los controles quedan fuera, encima y debajo (no flotan sobre el paisaje). — fuente: usuario (2026-12-09), aceptó la recomendación frente a "toda la pantalla"

## Buenas prácticas exigidas
- Tests: Test-First (`test-first`).
  - Unit tests: composición del paisaje (suelo = suelo del zorro, sol o luna siempre dentro y no tapado) para varias proporciones.
  - Widget tests: escena de día y de noche según el brillo, solo con el tema Zorrito, Semantics decorativo y layouts.
  - Golden tests de día y de noche si el proyecto los admite; si no, lo decide el architect.
- Diseño: `flutter-architecture` y `flutter-design`. Los colores del paisaje van como tokens en `lib/ui/core/theme/`, junto a `FoxArtColors`. Un painter por responsabilidad. SOLID, KISS, YAGNI.
- Accesibilidad: WCAG 2.1 AA (contraste de controles sobre el fondo), fondo decorativo y sin destellos.
- Privacidad: sin red ni disco.
- Licencias: arte propio, registrado en `ASSETS_LICENSES.md`.
- Rendimiento: 60 fps; capa estática cacheada (p. ej. `RepaintBoundary`) a criterio del architect.
- Documentación: README (temas) y `specs/`.

## Definition of Done
- [x] Boceto de día y de noche aprobado por el usuario antes de programar
- [x] Todos los criterios Given/When/Then pasan con tests automatizados
- [x] Capturas en el PR: día y noche, compacto y expandido, móvil vertical y pizarra 16:9
- [x] Contrastes medidos y documentados en el PR (claro y oscuro)
- [x] 60 fps medidos en profile y documentados en el PR
- [x] Arte registrado en `ASSETS_LICENSES.md`
- [x] Buenas prácticas cumplidas y revisadas (`reviewer-agent`); CI en verde
- [x] Documentación actualizada

## Fuera de alcance
- Animación del fondo (nubes que flotan, expresión del sol, noche al dormir, interruptor "Fondo animado"): HU-04.
- Fondo para los temas de bolas.
- Varios paisajes o elegir el paisaje.
- Quitar el fondo: descartado por el usuario.
- Elementos interactivos (tocar el sol, las nubes o los árboles).
- Parallax o paisaje que se desplaza con el zorro: si el paseo se queda corto en pantallas grandes.

## Handoff
`architect-agent` debe decidir:
- El arte del paisaje y su paleta de día y de noche, para el boceto que valida el usuario.
- Cómo se compone según la proporción (dónde van sol o luna, montañas y suelo).
- Cómo encaja el paisaje en el área de juego del tema Zorrito y cómo se
  garantiza el contraste de los controles encima (velo, material translúcido
  existente o paleta).
