# HU-01 — Tema Conejito
Plan: [README](README.md) · Jira: [NOISY-22](https://fortizfe.atlassian.net/browse/NOISY-22) · Prioridad: P2 · Puntos: 5 · Labels: temas, animación
Clientes: web, macOS, Windows, Linux, Android, iOS

## Contexto y valor
El Zorrito engancha a los niños, pero con los días el personaje deja de
sorprender. Un segundo personaje, un conejito kawaii, permite al docente
cambiar y renovar el interés sin perder lo que funciona: el grupo entiende sin
palabras que el ruido pone triste al conejo y que la calma lo hace feliz.

## Historias
- Como docente quiero elegir el tema "Conejito", para cambiar de personaje y
  mantener el interés del grupo.
- Como alumno quiero ver al conejito saltando y haciendo gracias de conejo
  cuando hay calma, para tener un motivo para mantener el ruido bajo.

## Criterios de aceptación

### Boceto previo
- **Dado** esta HU, **cuando** empieza, **entonces** se presenta un boceto
  animado del conejito (saltando, cada gracia, triste y dormido) y el usuario
  lo aprueba antes de programar.

### Selección del tema
- **Dado** el selector de temas de ajustes, **cuando** lo abro, **entonces**
  aparece "Conejito" (ES) / "Little bunny" (EN) con su vista previa, justo
  después de "Zorrito", y se puede elegir y queda guardado como los demás.
- **Dado** una instalación nueva, **cuando** abro la app, **entonces** el tema
  sigue siendo el Zorrito (el conejito no cambia el tema por defecto).
- **Dado** el tema Conejito, **cuando** abro ajustes, **entonces** como con el
  zorro no se ven "Número de bolas" ni "Sensibilidad", y sí "Tamaño de la
  mascota" y "Fondo animado"; **y cuando** elijo otro tema de bolas, vuelven
  las filas de bolas con sus valores sin cambios.
- **Dado** el tema Conejito, **cuando** está activo, **entonces** en el área
  solo hay un conejito, apoyado en el suelo, sobre el paisaje de montañas del
  zorro (hasta que exista su prado, HU-02).

### Tamaño y fondo compartidos con el zorro
- **Dado** el tamaño elegido con el zorro, **cuando** cambio al conejito,
  **entonces** el conejito usa el mismo valor (un único ajuste, del 20 al 60 %
  del alto del área, por defecto 30 %); **y si** lo cambio con el conejito, el
  zorro también lo tiene al volver.
- **Dado** "Fondo animado", **cuando** cambio entre zorro y conejito,
  **entonces** es el mismo valor para los dos.
- **Dado** que el texto de la fila de tamaño decía "zorro", **cuando** lo veo
  con cualquiera de las dos mascotas, **entonces** dice "Tamaño de la mascota"
  (ES) / "Pet size" (EN). El valor guardado del zorro se conserva.
- **Dado** el conejito de cualquier tamaño, **cuando** el área es estrecha o
  cambia de tamaño, **entonces** cabe y sigue dentro del área, con la misma
  regla que el zorro (no da la vuelta sin parar en un área estrecha).

### Feliz: avanza a saltos
- **Dado** que la app escucha y no hay aviso activo, **cuando** pasa el tiempo,
  **entonces** el conejito avanza de lado a lado con saltos cortos encadenados
  y pausas breves entre saltos, mirando hacia donde va, y se da la vuelta al
  llegar a un borde.
- **Dado** el conejito feliz, **cuando** cambia el nivel de ruido sin disparar
  el aviso, **entonces** sus saltos no cambian (siempre iguales, como el zorro).

### Gracias de conejo
- **Dado** el conejito feliz, **cuando** pasan entre 20 y 40 s (al azar),
  **entonces** hace una gracia al azar entre: un salto alegre con giro en el
  aire (binky), lavarse la cara con las patitas, mover las orejas y la nariz, y
  saludar con la patita. Nunca repite la misma dos veces seguidas, y al
  terminar sigue saltando.
- **Dado** el conejito feliz, **cuando** lo toco o hago clic sobre él,
  **entonces** hace una gracia al azar (mismas reglas) y el temporizador de la
  siguiente vuelve a empezar.
- **Dado** el conejito, **cuando** toco fuera de él o intento arrastrarlo,
  **entonces** no pasa nada; **y** un toque sobre un control va al control,
  nunca al conejito.

### Triste (aviso)
- **Dado** el umbral y el tiempo sostenido de los ajustes, **cuando** salta el
  aviso, **entonces** el conejito deja de saltar, se sienta, baja las orejas,
  pone cara triste y llora (lágrimas que caen). El resto del aviso es igual que
  en los demás temas (mensaje, sonido, contador, temblor, anuncio).
- **Dado** el conejito triste, **cuando** el nivel sigue por encima del umbral,
  **entonces** sigue triste; **y cuando** baja del umbral 1 s seguido, vuelve a
  saltar feliz (misma regla y misma histéresis que el zorro).
- **Dado** el conejito triste, **cuando** lo toco, **entonces** no hace ninguna
  gracia.
- **Dado** el aviso desactivado, **cuando** el nivel supera el umbral,
  **entonces** el conejito nunca se pone triste; **y si** estaba triste y lo
  desactivo, vuelve a estar feliz.

### Dormido (no se escucha)
- **Dado** el micro apagado, la app en pausa o un error de micrófono,
  **cuando** el tema Conejito está activo, **entonces** el conejito se tumba o
  se acurruca, cierra los ojos y salen unas "z" suaves; no salta ni hace
  gracias, y tocarlo no hace nada. Al volver a escuchar, se despierta y vuelve
  a saltar feliz. Triste y con el micro apagado pasa a dormido.

### Fondo (montañas del zorro, provisional)
- **Dado** el tema Conejito, **cuando** está activo, **entonces** el paisaje de
  montañas se comporta igual que con el zorro: día o noche según el modo, sol
  o luna con cara que sigue el ánimo del conejito, nubes y noche al dormir,
  "Fondo animado" y movimiento reducido.

### Transiciones y rendimiento
- **Dado** cualquier cambio de estado, **cuando** ocurre, **entonces** el
  conejito pasa de una postura a otra de forma suave, sin destellos.
- **Dado** el cambio de tema hacia o desde Conejito (también entre Zorrito y
  Conejito), **cuando** lo elijo, **entonces** la transición es breve y sin
  destellos, como entre los demás temas.
- **Dado** el conejito en cualquier estado, **cuando** mido en profile,
  **entonces** se mantienen 60 fps en un Android de gama media y en Chrome.

### Movimiento reducido y accesibilidad
- **Dado** el movimiento reducido (sistema o app), **cuando** está feliz,
  **entonces** avanza despacio sin saltar y su única gracia es un saludo
  suave; triste, lágrima quieta; dormido, "z" quietas; el área no tiembla.
- **Dado** cualquier estado, **cuando** se anima, **entonces** nunca hay más
  de 3 destellos por segundo (WCAG 2.3.1).
- **Dado** un lector de pantalla, **cuando** llega al área de juego,
  **entonces** la trata como decorativa con una etiqueta propia del tema
  (ES/EN) que dice que el nivel se lee en el medidor; los cambios de ánimo no
  se anuncian.
- **Dado** el selector de temas con lector de pantalla o teclado, **cuando**
  llego a "Conejito", **entonces** se anuncian su nombre y si está
  seleccionado, y es una parada de tabulación más, tras "Zorrito".
- **Dado** el conejito sobre el paisaje en claro y oscuro, **cuando** lo veo,
  **entonces** se distingue del fondo (contorno o contraste ≥ 3:1 en su
  silueta, como el zorro).

### Layouts
- **Dado** el layout compacto (< 840) y el expandido (≥ 840), **cuando** el
  tema Conejito está activo, **entonces** el conejito salta dentro del área sin
  quedar tapado por el medidor ni por los controles, y nunca se sale.
- **Dado** que cambia la ventana, la orientación o entro en pantalla completa,
  **cuando** ocurre, **entonces** recalcula tamaño y recorrido y sigue dentro.

## Dependencias
Bloqueada por: nada (plan 001 HU-13 y plan 002 fusionados). · Bloquea a: HU-02.

## Decisiones confirmadas
- Animal: conejito kawaii, blanco crema con el interior de las orejas y las
  mejillas rosas. — fuente: usuario (2026-12-09)
- Mismas decisiones de diseño que el zorrito (estados, reglas de tristeza,
  aviso, toques, movimiento reducido, accesibilidad, arte en código, boceto
  previo, capturas en el PR). — fuente: usuario (2026-12-09)
- Gracias propias de conejo: binky, lavarse la cara, mover orejas y nariz,
  saludar; mismas reglas de tiempo y toque que el zorro. — fuente: usuario
  (2026-12-09)
- Avanza a saltos de conejo, siempre igual; con movimiento reducido, despacio
  sin saltar. — fuente: usuario (2026-12-09)
- Tamaño y "Fondo animado" compartidos con el zorro; el Zorrito sigue por
  defecto; el conejito va después del zorro en el selector. — fuente: usuario
  (2026-12-09)
- Mientras no exista su prado (HU-02), vive en las montañas del zorro. —
  fuente: usuario (2026-12-09, aceptó el desglose)
- Nombre "Conejito" / "Little bunny". Prioridad P2. — fuente: usuario
  (2026-12-09)
- La etiqueta de la fila de tamaño pasa a ser genérica ("Tamaño de la
  mascota" / "Pet size") porque se comparte. — fuente: consecuencia directa de
  compartir el valor (usuario, 2026-12-09); se valida en el boceto.

## Buenas prácticas exigidas
- Tests: Test-First (`test-first`). Reglas del conejito (saltos, gracias sin
  repetir, tristeza con histéresis, dormido) en unit tests con reloj falso;
  render de cada estado, toques, ajustes, layouts, 200 % y guías de
  accesibilidad en widget tests; integración aviso → triste → feliz con el
  micro falso.
- Diseño: `flutter-architecture`. Lo común a las dos mascotas (tristeza,
  sueño, temporizador de gracias, tamaño, paisaje, cielo) se comparte; lo
  propio del conejo (saltos, gracias, dibujo) va en sus propios ficheros. El
  zorro no cambia de comportamiento. Una clase por fichero; tokens solo en
  `lib/ui/core/theme/`.
- Accesibilidad: WCAG 2.1 AA, movimiento reducido, ≤ 3 destellos/s,
  decorativo para lectores de pantalla.
- Privacidad: sin red, sin disco (CI greps).
- Licencias: arte propio, registrado en `ASSETS_LICENSES.md`.
- Rendimiento: 60 fps en profile (Android gama media y Chrome).
- Documentación: README (temas) y `specs/` actualizados.

## Definition of Done
- [ ] Boceto del conejito (saltando, cada gracia, triste, dormido) aprobado
      por el usuario antes de programar
- [ ] Todos los criterios Given/When/Then pasan con tests automatizados
- [ ] Capturas de la app (claro/oscuro; feliz, gracia, triste, dormido) en el PR
- [ ] Los tests del zorro siguen en verde sin cambiar su comportamiento
- [ ] Arte registrado en `ASSETS_LICENSES.md`; textos ES/EN
- [ ] Revisión de `reviewer-agent`; CI en verde

## Fuera de alcance
- El prado propio: HU-02.
- Más mascotas, varias a la vez, o personalizar el conejito (colores, nombre).
- Tamaño o fondo por mascota.
- Sonidos propios del conejito.
- Que los saltos dependan del nivel de ruido.

## Handoff
`architect-agent` debe decidir:
- Cómo separar lo común de las mascotas (estado, reglas, tamaño, paisaje,
  cielo, vista) de lo propio de cada animal sin romper el zorro, y cómo
  renombrar o no `foxSize` sin perder el valor guardado.
- Cómo encaja el paso a saltos (con pausas) en el modelo de paseo del zorro.
