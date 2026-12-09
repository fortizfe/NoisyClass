# HU-02 — Tema Elefantito (con el registro de mascotas)
Plan: [README](README.md) · Jira: [NOISY-26](https://fortizfe.atlassian.net/browse/NOISY-26) · Prioridad: P2 · Puntos: 5 · Labels: temas, animación
Clientes: web, macOS, Windows, Linux, Android, iOS

## Contexto y valor
Un tercer personaje, un elefantito kawaii, da al docente otra forma de
renovar el interés del grupo sin perder lo que funciona: el ruido pone triste
a la mascota y la calma la hace feliz. Además, la app debe estar lista para N
mascotas: hoy cada mascota nueva obliga a tocar la pantalla principal, el
selector, los ajustes, la inyección de dependencias y los tests.

## Historias
- Como docente quiero elegir el tema «Elefantito», para cambiar de personaje
  y mantener el interés del grupo.
- Como alumno quiero ver al elefantito paseando y haciendo gracias de
  elefante cuando hay calma, para tener un motivo para mantener el ruido bajo.
- Como equipo de desarrollo queremos añadir una mascota futura con sus
  propios ficheros y una entrada en un registro único, para que cada mascota
  nueva cueste poco y no rompa las demás.

## Criterios de aceptación

### Boceto previo
- **Dado** esta HU, **cuando** empieza, **entonces** se presenta un boceto
  animado del elefantito (paseando, cada gracia, triste y dormido, de día y
  de noche) y el usuario lo aprueba antes de programar al elefante.

### Registro de mascotas (N mascotas)
- **Dado** el registro de mascotas, **cuando** la app arranca, **entonces**
  la pantalla principal, el grupo «Mascotas» del selector, las filas de
  ajustes de mascota y la creación de los modelos de cada mascota salen de
  ese registro, sin código escrito a mano para cada mascota.
- **Dado** una mascota nueva, **cuando** se añade, **entonces** basta con sus
  propios ficheros (reglas, dibujo, colores, textos) y una entrada en el
  registro; la pantalla, el selector y los ajustes no se tocan.
- **Dado** los tests, **cuando** se añade una mascota al registro,
  **entonces** los comunes (está en el selector, se elige y se guarda, filas
  de mascota, cabe en el área, toques, triste, dormido, accesibilidad) la
  cubren sin escribirlos de nuevo.
- **Dado** el zorro y el conejo, **cuando** pasan al registro, **entonces** se
  comportan exactamente igual que antes y sus tests siguen en verde.
- **Dado** un tema guardado de una mascota, **cuando** se actualiza la app,
  **entonces** se conserva (los valores guardados no cambian).

### Selección del tema
- **Dado** el selector, **cuando** lo abro, **entonces** «Elefantito» (ES) /
  «Little elephant» (EN) aparece en el grupo «Mascotas», tras «Conejito», con
  su vista previa (de día o de noche según el modo), y se elige y queda
  guardado como los demás.
- **Dado** una instalación nueva, **cuando** abro la app, **entonces** el tema
  sigue siendo el Zorrito.
- **Dado** el tema Elefantito, **cuando** abro ajustes, **entonces** como con
  las otras mascotas no se ven «Número de bolas» ni «Sensibilidad», y sí
  «Tamaño de la mascota» y «Fondo animado», con los mismos valores que las
  otras mascotas.

### Feliz: paso pesado
- **Dado** que la app escucha y no hay aviso activo, **cuando** pasa el
  tiempo, **entonces** el elefantito pasea de lado a lado con paso pesado y
  tranquilo, el cuerpo se mece y la trompa se balancea, sin despegarse del
  suelo, mirando hacia donde va, y se da la vuelta al llegar a un borde. De
  media va igual de rápido que el zorro.
- **Dado** el elefantito de cualquier tamaño, **cuando** el área es estrecha
  o cambia de tamaño, **entonces** cabe y sigue dentro, con la misma regla
  que las otras mascotas.

### Gracias de elefante
- **Dado** el elefantito feliz, **cuando** pasan entre 20 y 40 s (al azar) o
  lo toco, **entonces** hace una gracia al azar entre: rociar agua con la
  trompa (con gotitas), aletear las orejas, ponerse a dos patas con la trompa
  arriba y saludar con la trompa; nunca la misma dos veces seguidas, y al
  terminar sigue paseando (mismas reglas que las otras mascotas).
- **Dado** el elefantito, **cuando** toco fuera de él, **entonces** no pasa
  nada; un toque sobre un control va al control.

### Triste, dormido y paisaje
- **Dado** el aviso, **cuando** salta, **entonces** el elefantito deja de
  pasear, se sienta, baja las orejas y la trompa, pone cara triste y llora;
  vuelve a pasear feliz tras 1 s bajo el umbral; con el aviso desactivado
  nunca se pone triste (mismas reglas que las otras mascotas).
- **Dado** el micro apagado, la app en pausa o un error de micrófono,
  **cuando** el tema está activo, **entonces** el elefantito se tumba, cierra
  los ojos y salen unas «z» suaves; tocarlo no hace nada; al volver a
  escuchar se despierta.
- **Dado** el tema Elefantito, **cuando** está activo, **entonces** pasea sobre
  las montañas del zorro (hasta la sabana, HU-03), con el cielo vivo común
  (día o noche, cara del sol o la luna, noche al dormir, «Fondo animado»).

### Transiciones, rendimiento, movimiento reducido y accesibilidad
- **Dado** cualquier cambio de estado o de tema, **cuando** ocurre,
  **entonces** el paso es suave y breve, sin destellos (≤ 3 por segundo).
- **Dado** el movimiento reducido (sistema o app), **cuando** está feliz,
  **entonces** avanza despacio sin balancearse y su única gracia es el saludo
  con la trompa; triste, lágrima quieta; dormido, «z» quietas.
- **Dado** un lector de pantalla, **cuando** llega al área, **entonces** la
  trata como decorativa con una etiqueta propia del tema (ES/EN) que dice que
  el nivel se lee en el medidor.
- **Dado** el elefantito sobre el paisaje en claro, oscuro y la noche al
  dormir, **cuando** lo veo, **entonces** su silueta destaca a ≥ 3:1.
- **Dado** el elefantito en cualquier estado, **cuando** mido en profile,
  **entonces** se mantienen 60 fps en un Android de gama media y en Chrome.
- **Dado** el layout compacto y el expandido, y los cambios de ventana,
  orientación o pantalla completa, **cuando** ocurren, **entonces** el
  elefantito sigue dentro del área, sin quedar tapado por el medidor ni por
  los controles.

## Dependencias
Bloqueada por: HU-01 (el elefante aparece en el grupo «Mascotas»). · Bloquea a: HU-03.

## Decisiones confirmadas
- Elefantito kawaii gris azulado pastel, interior de las orejas y mejillas
  rosas. — fuente: usuario (2026-12-09)
- Gracias: rociar agua con la trompa, aletear las orejas, a dos patas con la
  trompa arriba y saludar con la trompa (la suave). — fuente: usuario
  (2026-12-09)
- Paso pesado con balanceo, sin despegarse del suelo, de media como el zorro.
  — fuente: usuario (2026-12-09)
- Registro único de mascotas como primer paso de esta HU. — fuente: usuario
  (2026-12-09)
- Hasta la sabana (HU-03), las montañas del zorro. — fuente: usuario
  (2026-12-09, aceptó el desglose)
- Nombre «Elefantito» / «Little elephant»; P2; tamaño y «Fondo animado»
  compartidos; el Zorrito sigue por defecto; sin sonidos propios. — fuente:
  usuario (2026-12-09)

## Buenas prácticas exigidas
- Tests: Test-First (`test-first`). El registro primero, con los tests del
  zorro y del conejo en verde sin cambiar su comportamiento; tests comunes
  por mascota a partir del registro; reglas del paso pesado y de las gracias
  en unit tests; dibujo, vista, selector y ajustes en widget tests;
  integración aviso → triste → feliz con el micro falso.
- Diseño: `flutter-architecture`; SOLID (abierto a mascotas nuevas sin
  modificar la pantalla ni el selector), KISS y YAGNI (sin plugins ni carga
  dinámica). Una clase por fichero; tokens solo en `lib/ui/core/theme/`.
- Accesibilidad: WCAG 2.1 AA, movimiento reducido, ≤ 3 destellos/s.
- Seguridad y privacidad: sin red, sin disco (CI greps); sin datos nuevos
  guardados más allá del tema.
- Licencias: arte propio, registrado en `ASSETS_LICENSES.md`.
- Rendimiento: 60 fps en profile.
- Documentación: README (temas y cómo añadir una mascota) y `specs/`.

## Definition of Done
- [ ] Boceto del elefantito aprobado por el usuario antes de programarlo
- [ ] Todos los criterios Given/When/Then pasan con tests automatizados
- [ ] Los tests del zorro y del conejo siguen en verde sin cambiar su comportamiento
- [ ] Capturas (claro/oscuro; feliz, cada gracia, triste, dormido) y fps en el PR
- [ ] Arte registrado en `ASSETS_LICENSES.md`; textos ES/EN
- [ ] Revisión de `reviewer-agent`; CI en verde

## Fuera de alcance
- La sabana: HU-03.
- Varias mascotas a la vez, o personalizar el elefante (color, nombre).
- Sonidos propios; que el agua interactúe con el paisaje.
- Mascotas como plugins o cargadas desde fuera de la app.

## Handoff
`architect-agent` debe decidir:
- La forma del registro de mascotas (qué guarda cada entrada, dónde vive para
  respetar la regla de dependencias, cómo crea los modelos y cómo se
  relaciona con `BallThemeId`) sin cambiar los valores guardados.
- Cómo encaja el paso pesado con balanceo en el paseo común.
