# HU-13 — Tema Zorrito kawaii
Plan: [README](README.md) · Jira: [NOISY-14](https://fortizfe.atlassian.net/browse/NOISY-14) · Prioridad: P3 · Puntos: 5 · Labels: animación, temas
Clientes: web, macOS, Windows, Linux, Android, iOS

## Contexto y valor
Un personaje con emociones conecta con los niños más pequeños mejor que unas
bolas: ven a un zorrito feliz que pasea y hace gracias, y que se pone triste y
llora cuando hay demasiado ruido. El grupo entiende sin palabras que el ruido
"le hace daño", y la vuelta a la calma tiene una recompensa visible: el zorrito
vuelve a estar contento.

## Historias
- Como docente quiero elegir el tema "Zorrito", para que el grupo vea a un
  personaje kawaii que reacciona al ruido de la clase.
- Como alumno quiero que el zorrito esté contento y haga gracias cuando hay
  calma, para tener un motivo para mantener el ruido bajo.

## Criterios de aceptación

### Selección del tema
- **Dado** el selector de temas de ajustes (HU-06/HU-08), **cuando** lo abro,
  **entonces** aparece "Zorrito" (ES) / "Little fox" (EN) con su vista previa,
  después de los temas existentes, y se puede elegir y queda guardado como los
  demás.
- **Dado** el tema Zorrito elegido, **cuando** abro ajustes, **entonces** no se
  muestran las filas "Número de bolas" ni "Sensibilidad"; **y cuando** elijo
  otro tema, vuelven a aparecer con los valores que tenían guardados, sin cambios.
- **Dado** el tema Zorrito, **cuando** está activo, **entonces** en el área de
  juego no hay bolas: solo un zorrito, de unos 30 % del alto del área (con un
  mínimo y un máximo para que se vea bien en un móvil y en una pizarra), que se
  apoya en el suelo del área.

### Feliz (escuchando, nivel por debajo del umbral)
- **Dado** que la app escucha y no hay aviso activo, **cuando** pasa el tiempo,
  **entonces** el zorrito pasea de lado a lado por el suelo del área con
  saltitos, mirando hacia donde camina, y se da la vuelta al llegar a un borde.
- **Dado** el zorrito feliz, **cuando** cambia el nivel de ruido (sin llegar a
  disparar el aviso), **entonces** su paseo no cambia: la velocidad y los
  saltitos son siempre los mismos.
- **Dado** el zorrito feliz, **cuando** pasan entre 20 y 40 s (al azar),
  **entonces** hace una gracia elegida al azar entre saludar con la patita,
  girar sobre sí mismo, saltar con un corazón, y sentarse y menear la cola;
  nunca repite la misma gracia dos veces seguidas, y al terminar sigue paseando.
- **Dado** el zorrito feliz, **cuando** lo toco o hago clic sobre él,
  **entonces** hace una gracia al azar (con las mismas reglas) y el temporizador
  de la siguiente gracia vuelve a empezar.
- **Dado** el zorrito, **cuando** toco o hago clic en el área fuera de él o
  intento arrastrarlo, **entonces** no pasa nada (no se arrastra, no salta).
- **Dado** un toque sobre un control (micro, ajustes, umbral, pantalla
  completa, contador), **cuando** el zorrito está debajo, **entonces** el toque
  va al control, nunca al zorrito.

### Triste (aviso)
- **Dado** el umbral y el tiempo sostenido de los ajustes (HU-03/HU-06),
  **cuando** salta el aviso, **entonces** el zorrito deja de pasear, se sienta,
  agacha las orejas, pone cara triste y llora (lágrimas que caen).
- **Dado** el zorrito triste, **cuando** salta el aviso, **entonces** el resto
  del aviso es igual que en los demás temas: mensaje animado, sonido elegido
  (HU-04), +1 en el contador (HU-05), temblor del área y anuncio al lector de
  pantalla.
- **Dado** el zorrito triste, **cuando** el nivel sigue por encima del umbral
  (misma regla que el medidor: número mostrado > umbral), **entonces** sigue
  triste el tiempo que haga falta, aunque el mensaje del aviso ya se haya ido.
- **Dado** el zorrito triste, **cuando** el nivel baja del umbral y se mantiene
  por debajo 1 s seguido, **entonces** deja de llorar, se levanta contento y
  vuelve a pasear; **y si** el nivel vuelve a superar el umbral antes de ese
  segundo, **entonces** sigue triste y la cuenta del segundo vuelve a empezar.
- **Dado** el zorrito triste, **cuando** lo toco, **entonces** no hace ninguna
  gracia.
- **Dado** el aviso desactivado en ajustes, **cuando** el nivel supera el
  umbral el tiempo que sea, **entonces** el zorrito nunca se pone triste.
- **Dado** el zorrito triste, **cuando** desactivo el aviso en ajustes,
  **entonces** vuelve a estar feliz.

### Dormido (no se escucha)
- **Dado** el micro apagado, la app en pausa (segundo plano) o un error de
  micrófono, **cuando** el tema Zorrito está activo, **entonces** el zorrito se
  sienta, cierra los ojos y salen unas "z" suaves; no pasea ni hace gracias, y
  tocarlo no hace nada.
- **Dado** el zorrito dormido, **cuando** la app vuelve a escuchar,
  **entonces** se despierta y vuelve a pasear feliz.
- **Dado** el zorrito triste, **cuando** apago el micro, **entonces** pasa a
  dormido (la tristeza termina).

### Transiciones y rendimiento
- **Dado** cualquier cambio de estado (feliz, gracia, triste, dormido),
  **cuando** ocurre, **entonces** el zorrito pasa de una postura a otra de forma
  suave (sin saltos bruscos ni destellos).
- **Dado** el cambio de tema hacia o desde Zorrito, **cuando** lo elijo,
  **entonces** la transición es breve y sin destellos, como entre los demás
  temas (HU-08).
- **Dado** el zorrito animándose en cualquier estado, **cuando** mido en modo
  profile, **entonces** se mantienen 60 fps en un Android de gama media y en
  Chrome.

### Movimiento reducido y accesibilidad
- **Dado** el movimiento reducido (del sistema o el interruptor de la app),
  **cuando** el zorrito está feliz, **entonces** pasea despacio sin saltitos y
  su única gracia (temporizada o al tocarlo) es un saludo suave.
- **Dado** el movimiento reducido, **cuando** está triste, **entonces** muestra
  la cara triste con una lágrima quieta (sin lágrimas cayendo); **y cuando**
  está dormido, las "z" están quietas.
- **Dado** el movimiento reducido, **cuando** salta el aviso, **entonces** el
  área no tiembla (igual que en HU-03).
- **Dado** cualquier estado, **cuando** se anima, **entonces** nunca hay más de
  3 destellos por segundo (WCAG 2.3.1): nada parpadea ni cambia de brillo de
  golpe.
- **Dado** un lector de pantalla, **cuando** llega al área de juego,
  **entonces** la trata como decorativa con una etiqueta propia del tema (ES/EN)
  que dice que el nivel se lee en el medidor; los cambios de ánimo del zorrito
  no se anuncian (el aviso ya se anuncia, HU-03).
- **Dado** el selector de temas con un lector de pantalla, **cuando** enfoco
  "Zorrito", **entonces** se anuncian su nombre y si está seleccionado.

### Layouts
- **Dado** el layout compacto (< 840) y el expandido (≥ 840), **cuando** el
  tema Zorrito está activo, **entonces** el zorrito pasea dentro del área de
  juego sin quedar tapado por la franja del medidor ni por la barra de
  controles, y nunca se sale del área.
- **Dado** que cambia el tamaño de la ventana o la orientación (o entro en
  pantalla completa, HU-10), **cuando** ocurre, **entonces** el zorrito
  recalcula su tamaño y su recorrido y sigue dentro del área.

## Dependencias
Bloqueada por: HU-03 (detector del aviso), HU-07 (capa de toques del área),
HU-08 (selector de temas y fundido de cambio de tema); las tres fusionadas.
· Bloquea a: HU-12 (la guía debe mencionar el tema).

## Decisiones confirmadas
- Animal: zorrito, estilo cartoon kawaii. — fuente: usuario (2026-12-08)
- En este tema no hay bolas: solo el zorrito. — fuente: usuario (2026-12-08)
- Pasea siempre igual; el nivel de ruido solo cuenta para ponerlo triste. —
  fuente: usuario (2026-12-08, sustituye a "con más ruido salta más alto")
- Triste y llorando desde que salta el aviso; se mantiene mientras el nivel
  esté por encima del umbral; vuelve a feliz tras 1 s seguido por debajo. —
  fuente: usuario (2026-12-08)
- Con el aviso desactivado nunca se pone triste. — fuente: usuario (2026-12-08)
- Triste: se sienta a llorar (no pasea). — fuente: usuario (2026-12-08)
- El aviso no cambia en este tema: mensaje, sonido, contador y temblor. —
  fuente: usuario (2026-12-08)
- Gracias: saludar, girar, saltar con corazón, sentarse y menear la cola; una
  cada 20–40 s al azar, sin repetir la anterior. — fuente: usuario (2026-12-08)
- Tocar o hacer clic: hace una gracia; triste o dormido no reacciona; no se
  arrastra. — fuente: usuario (2026-12-08)
- Micro apagado, pausa o error: se sienta y se duerme ("z"). — fuente: usuario
  (2026-12-08)
- Con este tema se ocultan "Número de bolas" y "Sensibilidad"; sus valores no
  cambian. — fuente: usuario (2026-12-08)
- Nombre: "Zorrito" / "Little fox". Tamaño ~30 % del alto del área, con mínimo
  y máximo. — fuente: usuario (2026-12-08)
- Movimiento reducido: paseo lento sin saltitos, solo saludo suave, lágrima
  quieta, "z" quietas. — fuente: usuario (2026-12-08)
- Construcción: arte propio dibujado en código (sin imágenes, animaciones
  externas ni paquetes nuevos), animación procedural por posturas y estados en
  Dart puro. — fuente: usuario (2026-12-08), aceptó la recomendación frente a
  Rive y Lottie
- Validación del arte: boceto animado (paseando, saludando, triste, dormido)
  antes de programar, y capturas de la app en el PR. — fuente: usuario
  (2026-12-08)
- Prioridad P3, 5 puntos, dentro del plan 001 (épica NOISY-1). — fuente:
  usuario (2026-12-08)

## Buenas prácticas exigidas
- Tests: Test-First (`test-first`). Máquina de estados del zorrito y regla de
  tristeza con histéresis en unit tests con reloj falso; render de cada estado,
  toques, ajustes ocultos, layouts, 200 % y guías de accesibilidad en widget
  tests; integración del aviso → triste → feliz con el micro falso.
- Diseño: `flutter-architecture`. Estado y reglas en Dart puro; un tema nuevo
  sin romper los de bolas (abierto/cerrado). SOLID, KISS, YAGNI y una clase por
  fichero. `flutter-design`, `apple-design` y `animate` para el arte y el
  movimiento; tokens de duración y curva solo en `lib/ui/core/theme/`.
- Accesibilidad: WCAG 2.1 AA, movimiento reducido, ≤ 3 destellos/s,
  decorativo para lectores de pantalla, sin depender del color.
- Privacidad: sin red, sin disco (CI greps).
- Licencias: arte propio, registrado en `ASSETS_LICENSES.md` como GPL-3.0.
- Rendimiento: 60 fps en profile (Android gama media y Chrome).
- Documentación: README (temas) y plan.md/design.md actualizados.

## Definition of Done
- [ ] Boceto del zorrito (paseando, saludando, triste, dormido) aprobado por el
      usuario antes de programar
- [ ] Todos los criterios Given/When/Then pasan con tests automatizados
- [ ] Capturas de la app (claro/oscuro; feliz, gracia, triste, dormido) en el PR
      y arte validado por el usuario
- [ ] 60 fps medidos en profile y documentados en el PR
- [ ] Arte registrado en `ASSETS_LICENSES.md`; textos ES/EN
- [ ] Buenas prácticas cumplidas y revisadas (`reviewer-agent`); CI en verde

## Fuera de alcance
- Otros animales o personajes: cuando haya demanda tras probar el zorrito.
- Varios zorritos a la vez: si un solo personaje se queda corto en pizarras grandes.
- Arrastrar el zorrito o moverlo inclinando el dispositivo.
- Sonidos propios del zorrito (el aviso usa los de HU-04).
- Personalizar el zorrito (colores, accesorios, nombre).
- Que el paseo dependa del nivel de ruido.

## Handoff
`architect-agent` debe decidir:
- Cómo encaja un tema sin bolas en el modelo de temas y el área de juego
  (y cómo se ocultan las dos filas de ajustes).
- La máquina de estados (feliz, gracia, triste, dormido) y la regla de
  tristeza con 1 s de histéresis, en `lib/domain/`.
- El arte del zorrito y sus posturas, para el boceto que valida el usuario.
