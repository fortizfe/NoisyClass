# HU-01 — Tema Gatito
Plan: [README](README.md) · Jira: [NOISY-47](https://fortizfe.atlassian.net/browse/NOISY-47) · Prioridad: P2 · Puntos: 5 · Labels: temas, animación
Clientes: web, macOS, Windows, Linux, Android, iOS

## Contexto y valor
Un quinto personaje, un gatito kawaii, da al docente otra forma de renovar
el interés del grupo sin perder lo que funciona: el ruido pone triste a la
mascota y la calma la hace feliz. Desde el plan 004, añadir una mascota
supone sus propios ficheros y una entrada en el registro `Pets`
(`lib/ui/pet/pets.dart`).

## Historias
- Como docente quiero elegir el tema «Gatito», para cambiar de personaje y
  mantener el interés del grupo.
- Como alumno quiero ver al gato paseando y haciendo gracias de gato cuando
  hay calma, para tener un motivo para mantener el ruido bajo.

## Criterios de aceptación

### Boceto previo
- **Dado** esta HU, **cuando** empieza, **entonces** se presenta un boceto
  animado del gato (paseando, cada gracia, triste y dormido, de día y de
  noche) y el usuario lo aprueba antes de programar al gato.

### Registro de mascotas
- **Dado** el registro de mascotas, **cuando** se añade el gato, **entonces**
  basta con sus propios ficheros (gracias, dibujo, colores, textos), un valor
  `isPet` en `BallThemeId` y una entrada en `Pets` tras el panda. La
  pantalla principal, el selector y los ajustes no se tocan.
- **Dado** los tests comunes de mascotas, **cuando** el gato está en el
  registro, **entonces** lo cubren sin escribirlos de nuevo: aparece en el
  selector, se elige y se guarda, muestra las filas de mascota, cabe en el
  área, responde a los toques, se pone triste, se duerme y cumple la
  accesibilidad.
- **Dado** el zorro, el conejo, el elefante y el panda, **cuando** se añade
  el gato, **entonces** se comportan igual que antes, sus tests siguen en
  verde y los temas guardados se conservan.

### Selección del tema
- **Dado** el selector, **cuando** lo abro, **entonces** «Gatito» (ES) /
  «Kitten» (EN) aparece en el grupo «Mascotas», tras «Pandita», con su
  vista previa (de día o de noche según el modo). Se elige y queda guardado
  como los demás.
- **Dado** una instalación nueva, **cuando** abro la app, **entonces** el tema
  sigue siendo el Zorrito.
- **Dado** el tema Gatito, **cuando** abro ajustes, **entonces**, igual que
  con las otras mascotas, no aparecen «Número de bolas» ni «Sensibilidad», y
  sí «Tamaño de la mascota» y «Fondo animado», con los mismos valores que las
  otras mascotas.

### Aspecto
- **Dado** el gato, **cuando** lo veo, **entonces** es un gatito kawaii
  atigrado naranja: rayas suaves en la cabeza, el lomo y la cola, barriga y
  hocico crema, mejillas rosas, nariz rosa, bigotes y orejas cortas y
  puntiagudas. El estilo es el de las otras mascotas: formas redondeadas,
  ojos grandes y trazo suave.
- **Dado** el gato junto al zorro, **cuando** los comparo, **entonces** se
  distinguen a primera vista (rayas, bigotes, orejas cortas, cola fina y sin
  punta blanca).

### Feliz: pasito ligero con la cola alta
- **Dado** que la app escucha y no hay aviso activo, **cuando** pasa el
  tiempo, **entonces** el gato pasea de lado a lado con un pasito ligero, la
  cola levantada y balanceándose. Mira hacia donde va y se da la vuelta al
  llegar a un borde. De media va igual de rápido que el zorro.
- **Dado** el gato de cualquier tamaño, **cuando** el área es estrecha o
  cambia de tamaño, **entonces** cabe y sigue dentro, con la misma regla que
  las otras mascotas.

### Gracias de gato
- **Dado** el gato feliz, **cuando** pasan entre 20 y 40 s (al azar) o lo
  toco, **entonces** hace una gracia al azar entre estas:
  - perseguir un ovillo: saca un ovillo de lana, le da toques con la pata y
    lo persigue un poco;
  - lavarse la cara: se sienta, se lame la pata y se frota la cara;
  - desperezarse: estira las patas delanteras, arquea el lomo y bosteza;
  - perseguirse la cola: da vueltas intentando atrapar su cola.

  Nunca repite la misma dos veces seguidas y, al terminar, sigue paseando
  (las mismas reglas que las otras mascotas).
- **Dado** perseguir el ovillo o perseguirse la cola, **cuando** el gato está
  cerca de un borde, **entonces** ni él ni el ovillo salen del área.
- **Dado** el gato, **cuando** toco fuera de él, **entonces** no pasa nada.
  Un toque sobre un control va al control.

### Triste, dormido y paisaje
- **Dado** el aviso, **cuando** salta, **entonces** el gato deja de pasear,
  se sienta, aplasta las orejas, baja la cola, pone cara triste y llora. Si
  estaba a media gracia, la corta (el ovillo desaparece). Vuelve a pasear
  feliz tras 1 s bajo el umbral. Con el aviso desactivado nunca se pone
  triste (las mismas reglas que las otras mascotas, también al cambiar de
  layout, plan 006 HU-02).
- **Dado** el micro apagado, la app en pausa o un error de micrófono,
  **cuando** el tema está activo, **entonces** el gato se hace un ovillo con
  la cola rodeándolo, cierra los ojos y salen unas «z» suaves. Tocarlo no
  hace nada y, al volver a escuchar, se despierta.
- **Dado** el tema Gatito, **cuando** está activo, **entonces** pasea sobre
  las montañas del zorro (hasta que existan los tejados, HU-02), con el
  cielo vivo común: día o noche, cara del sol o de la luna, noche al dormir
  y «Fondo animado».

### Transiciones, rendimiento, movimiento reducido y accesibilidad
- **Dado** cualquier cambio de estado o de tema, **cuando** ocurre,
  **entonces** la transición es suave y breve, sin destellos (≤ 3 por
  segundo).
- **Dado** el movimiento reducido (del sistema o de la app), **cuando** el
  gato está feliz, **entonces** avanza despacio sin balancear la cola y su
  única gracia es lavarse la cara. Triste, la lágrima queda quieta; dormido,
  las «z» quedan quietas.
- **Dado** un lector de pantalla, **cuando** llega al área, **entonces** la
  trata como decorativa, con una etiqueta propia del tema (ES/EN) que dice
  que el nivel se lee en el medidor.
- **Dado** el gato sobre el paisaje en claro, en oscuro y en la noche al
  dormir, **cuando** lo veo, **entonces** su silueta destaca a ≥ 3:1.
- **Dado** el gato en cualquier estado, **cuando** mido en profile,
  **entonces** se mantienen 60 fps en un Android de gama media y en Chrome.
- **Dado** el layout compacto y el expandido, y los cambios de ventana,
  orientación o pantalla completa, **cuando** ocurren, **entonces** el gato
  sigue dentro del área, sin quedar tapado por el medidor ni por los
  controles.

## Dependencias
Bloqueada por: nada (el registro de mascotas ya existe, plan 004). · Bloquea a: HU-02.

## Decisiones confirmadas
- Gatito kawaii atigrado naranja, rayas suaves, barriga y hocico crema,
  mejillas rosas y bigotes. — fuente: usuario (2026-12-11)
- Gracias: perseguir un ovillo, lavarse la cara (la gracia suave),
  desperezarse y perseguirse la cola. — fuente: usuario (2026-12-11)
- El gato saca su propio ovillo: no lo toma del paisaje. — fuente: usuario
  (2026-12-11)
- Pasito ligero con la cola alta; de media va como el zorro. — fuente:
  usuario (2026-12-11)
- Hasta que existan los tejados (HU-02), las montañas del zorro. — fuente:
  usuario (2026-12-11, aceptó el desglose)
- Nombre «Gatito» / «Kitten»; P2; tamaño y «Fondo animado» compartidos; el
  Zorrito sigue por defecto; sin sonidos propios. — fuente: usuario
  (2026-12-11)
- Entra en `Pets` tras el panda (orden de llegada). — fuente:
  `lib/ui/pet/pets.dart`, confirmado por el usuario (2026-12-11)

## Buenas prácticas exigidas
- Tests: Test-First (`test-first`).
  - Las reglas del paseo y de las gracias van en unit tests.
  - Dibujo, vista, selector y ajustes, en widget tests. Los tests comunes
    salen del registro.
  - La integración aviso → triste → feliz se prueba con el micro falso
    (`NOISYCLASS_PET`).
  - Los colores y el contraste se calculan en tests de tokens, como
    `panda_art_colors_test`.
- Diseño: `flutter-architecture`; SOLID (la pantalla y el selector no se
  tocan), KISS y YAGNI. Una clase por fichero; tokens solo en
  `lib/ui/core/theme/`.
- Accesibilidad: WCAG 2.1 AA, movimiento reducido, ≤ 3 destellos/s.
- Seguridad y privacidad: sin red ni disco (lo comprueban los greps de la
  CI); no se guarda ningún dato nuevo más allá del tema.
- Errores y observabilidad: no aplica (no hay red ni servicios nuevos).
- Licencias: arte propio, registrado en `ASSETS_LICENSES.md`.
- Rendimiento: 60 fps en profile.
- Documentación: README (temas) y `specs/`.

## Definition of Done
- [ ] Boceto del gato aprobado por el usuario antes de programarlo
- [ ] Todos los criterios Given/When/Then pasan con tests automatizados
- [ ] Los tests del zorro, el conejo, el elefante y el panda siguen en verde sin cambiar su comportamiento
- [ ] Capturas en el PR (claro y oscuro; feliz, cada gracia, triste y dormido) y medida de fps
- [ ] Arte registrado en `ASSETS_LICENSES.md`; textos ES/EN
- [ ] Revisión de `reviewer-agent`; CI en verde

## Fuera de alcance
- Los tejados de ciudad: HU-02.
- Que el gato interactúe con la escena.
- Varias mascotas a la vez, o personalizar el gato (color, nombre).
- Sonidos propios (maullido).
- Otras variantes de pelaje.

## Handoff
`architect-agent` debe decidir:
- Cómo se dibuja la cola alta que se balancea (parte animada del dibujo
  frente a poses).
- Cómo se resuelven perseguirse la cola (giro del dibujo frente a poses
  propias) y el ovillo que rueda sin salir del área.
