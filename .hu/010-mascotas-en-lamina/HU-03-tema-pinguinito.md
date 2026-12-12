# HU-03 — Tema «Pingüinito» desde su lámina (motor de láminas)
Plan: [README](README.md) · Jira: [NOISY-52](https://fortizfe.atlassian.net/browse/NOISY-52) · Prioridad: P2 · Puntos: 8 · Labels: temas, animación, láminas
Clientes: web, macOS, Windows, Linux, Android, iOS

## Contexto y valor
Esta HU lleva el formato a la app: un motor que reproduce cualquier lámina
válida como una mascota más. Lo estrena una mascota nueva, un pingüino
kawaii, creado con la skill de HU-02. El docente gana un personaje nuevo, y
el proyecto, la forma de añadir mascotas sin programar su lógica.

## Historias
- Como docente quiero elegir el tema «Pingüinito», para cambiar de personaje
  y mantener el interés del grupo.
- Como alumno quiero ver al pingüino paseando balanceándose y haciendo
  gracias cuando hay calma, para tener un motivo para mantener el ruido bajo.
- Como creador de mascotas quiero que una lámina válida funcione en la app
  sin escribir su lógica, para añadir mascotas solo con su lámina.

## Criterios de aceptación

### Boceto y creación con la skill
- **Dado** esta HU, **cuando** empieza, **entonces** el pingüino se crea con
  la skill de HU-02: el usuario aprueba su boceto (cada estado, de día y de
  noche) antes de dibujarlo, y su lámina pasa el validador.

### Aspecto y comportamiento del pingüino
- **Dado** el pingüino, **cuando** lo veo, **entonces** es un pingüino
  kawaii con lomo azul pizarra suave, barriga blanca, pico y patas naranjas
  y mejillas rosas, con el estilo de las otras mascotas.
- **Dado** que la app escucha y no hay aviso, **cuando** pasa el tiempo,
  **entonces** pasea de lado a lado con pasitos cortos balanceándose y las
  alitas abiertas. Mira hacia donde va y se da la vuelta en los bordes, con
  la misma velocidad media que las otras mascotas.
- **Dado** el pingüino feliz, **cuando** pasan entre 20 y 40 s (al azar) o
  lo toco, **entonces** hace una gracia al azar, sin repetirla dos veces
  seguidas: deslizarse sobre la barriga (en su sitio), aletear, saludar con
  el ala o un saltito con giro. Al terminar, sigue paseando.
- **Dado** el aviso, **cuando** salta, **entonces** el pingüino entra en
  tristeza (se sienta o encoge, según su lámina) y llora. Si estaba a media
  gracia, la corta. Tras 1 s bajo el umbral sale de la tristeza (con
  `sad-exit` o `sad-enter` al revés) y vuelve a pasear. Con el aviso
  desactivado nunca se pone triste.
- **Dado** el micro apagado, la app en pausa o un error de micrófono,
  **cuando** el tema está activo, **entonces** se acurruca y duerme, con las
  «z» que dibuja la app. Tocarlo no hace nada; al volver a escuchar, se
  despierta.

### Motor de láminas
- **Dado** una mascota de lámina, **cuando** la app la muestra, **entonces**
  reproduce cada fila con sus fotogramas, duraciones y modo del manifiesto:
  en bucle `walk`, `idle`, `sad` y `sleep`; una vez las entradas y las
  gracias.
- **Dado** el paseo hacia la izquierda, **cuando** no hay `walk-left`,
  **entonces** la app refleja `walk`.
- **Dado** un cambio de estado (empezar una gracia, entrar o salir de la
  tristeza, dormirse, despertarse), **cuando** ocurre, **entonces** pasa por
  sus filas de entrada o salida en lugar de un corte seco, y una gracia
  cortada por el aviso pasa directamente a `sad-enter`.
- **Dado** el pingüino, **cuando** el área es estrecha o cambia de tamaño,
  **entonces** cabe y sigue dentro, con la línea de suelo apoyada en el
  paisaje y la misma regla de tamaño que las otras mascotas («Tamaño de la
  mascota»).
- **Dado** la lámina, **cuando** se dibuja a cualquier tamaño de pizarra,
  **entonces** se escala con suavizado y sin parpadeos entre fotogramas.
- **Dado** el motor, **cuando** se registra la mascota, **entonces** basta
  con su lámina y manifiesto como assets, sus textos ES/EN, un valor `isPet`
  en `BallThemeId` y una entrada en `Pets` tras el gato. La pantalla, el
  selector y los ajustes no se tocan, y los tests comunes de mascotas la
  cubren.
- **Dado** una lámina que no se puede cargar o no cumple el formato,
  **cuando** se elige el tema, **entonces** se ve el paisaje sin mascota y se
  registra el error en depuración. Mientras se decodifica la lámina, también
  se ve solo el paisaje. La app no se cierra.

### Selección y paisaje
- **Dado** el selector, **cuando** lo abro, **entonces** «Pingüinito» (ES) /
  «Little penguin» (EN) aparece en «Mascotas», tras «Gatito», con su vista
  previa (de día o de noche según el modo). Se elige y se guarda como los
  demás; en una instalación nueva el tema sigue siendo el Zorrito.
- **Dado** el tema Pingüinito, **cuando** abro ajustes, **entonces** aparecen
  «Tamaño de la mascota» y «Fondo animado», compartidos con las otras
  mascotas.
- **Dado** el tema Pingüinito, **cuando** está activo, **entonces** pasea
  sobre las montañas del zorro hasta que exista la banquisa (HU-04), con el
  cielo vivo común.

### Movimiento reducido, accesibilidad y rendimiento
- **Dado** el movimiento reducido (del sistema o de la app), **cuando** el
  pingüino está feliz, **entonces** avanza despacio mostrando la imagen fija
  (primer fotograma de `idle`) y su única gracia es saludar con el ala.
  Triste y dormido, sus filas quedan en un fotograma fijo y las «z» quietas.
- **Dado** un lector de pantalla, **cuando** llega al área, **entonces** la
  trata como decorativa, con la etiqueta del manifiesto (ES/EN) que dice que
  el nivel se lee en el medidor.
- **Dado** el pingüino sobre el paisaje en claro, en oscuro y en la noche al
  dormir, **cuando** lo veo, **entonces** su silueta destaca a ≥ 3:1
  (comprobado en un test sobre su lámina).
- **Dado** cualquier animación, **cuando** se mueve, **entonces** nunca hay
  más de 3 destellos por segundo.
- **Dado** el pingüino en cualquier estado, **cuando** mido en profile,
  **entonces** se mantienen 60 fps en un Android de gama media y en Chrome.
- **Dado** las otras cinco mascotas, **cuando** se añade el motor,
  **entonces** se comportan igual y sus tests siguen en verde.

## Dependencias
Bloqueada por: HU-02 (la skill con la que se crea el pingüino). · Bloquea a: HU-04.

## Decisiones confirmadas
- Primera mascota de lámina: un pingüino nuevo creado con la skill. —
  fuente: usuario (2026-12-12)
- Azul pizarra y blanco, pico y patas naranjas, mejillas rosas. — fuente:
  usuario (2026-12-12)
- Anda balanceándose. Gracias: deslizarse sobre la barriga, aletear, saludar
  con el ala (la suave) y saltito con giro. — fuente: usuario (2026-12-12)
- «Pingüinito» / «Little penguin»; tras el gato en `Pets`. — fuente: usuario
  (2026-12-12; orden de llegada como en el plan 009)
- Si la lámina falla, el paisaje sin mascota. — fuente: usuario (2026-12-12)
- Hasta la banquisa (HU-04), las montañas del zorro. — fuente: usuario
  (2026-12-12, aceptó el desglose)
- P2; tamaño y «Fondo animado» compartidos; el Zorrito sigue por defecto;
  sin sonidos propios. — fuente: usuario (2026-12-12, «todo igual»)

## Buenas prácticas exigidas
- Tests: Test-First (`test-first`).
  - El reproductor de filas (fotograma según el tiempo, modos, entradas y
    salidas, gracia cortada) en unit tests de Dart puro.
  - Vista, selector y ajustes en widget tests; los comunes salen del
    registro.
  - La lámina del pingüino pasa el validador en un test, y su contraste se
    comprueba sobre la lámina.
  - La integración aviso → triste → feliz con el micro falso
    (`NOISYCLASS_PET`).
- Diseño: `flutter-architecture`; el motor comparte `PetViewModel` y
  `PetView` como las otras mascotas. SOLID, KISS y YAGNI.
- Accesibilidad: WCAG 2.1 AA, movimiento reducido, ≤ 3 destellos/s.
- Seguridad y privacidad: sin red ni disco; las láminas van como assets.
- Errores: el fallo de carga se registra en depuración y no rompe la app.
- Licencias: el arte del pingüino, registrado en `ASSETS_LICENSES.md`.
- Rendimiento: 60 fps en profile; la lámina se decodifica una vez.
- Documentación: README (temas y mascotas en lámina) y `specs/`.

## Definition of Done
- [ ] Boceto del pingüino aprobado por el usuario antes de dibujarlo
- [ ] Pingüino creado con la skill; su lámina pasa el validador
- [ ] Todos los criterios Given/When/Then pasan con tests automatizados
- [ ] Los tests de las otras cinco mascotas siguen en verde
- [ ] Capturas en el PR (claro y oscuro; feliz, cada gracia, triste y dormido) y medida de fps
- [ ] Arte en `ASSETS_LICENSES.md`; textos ES/EN
- [ ] Revisión de `reviewer-agent`; CI en verde

## Fuera de alcance
- La banquisa polar (HU-04).
- Importar láminas del usuario; exportar a Codex.
- Pasar a lámina las mascotas dibujadas en código.
- Sonidos propios del pingüino.

## Handoff
`architect-agent` debe decidir:
- Cómo se cargan y decodifican las láminas (assets, una vez, tamaño en
  memoria) y cómo se elige el fotograma por tiempo.
- Cómo encaja el motor en `PetViewModel` (posturas por fila en lugar de
  dibujo) y cómo se comprueba el contraste de la silueta sobre la lámina.
