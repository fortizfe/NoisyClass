# HU-01 — Tema Pandita
Plan: [README](README.md) · Jira: [NOISY-44](https://fortizfe.atlassian.net/browse/NOISY-44) · Prioridad: P2 · Puntos: 5 · Labels: temas, animación
Clientes: web, macOS, Windows, Linux, Android, iOS

## Contexto y valor
Un cuarto personaje, un panda kawaii, da al docente otra forma de renovar el
interés del grupo sin perder lo que funciona: el ruido pone triste a la
mascota y la calma la hace feliz. Desde el plan 004, añadir una mascota
supone sus propios ficheros y una entrada en el registro `Pets`
(`lib/ui/pet/pets.dart`).

## Historias
- Como docente quiero elegir el tema «Pandita», para cambiar de personaje y
  mantener el interés del grupo.
- Como alumno quiero ver al panda paseando y haciendo gracias de panda
  cuando hay calma, para tener un motivo para mantener el ruido bajo.

## Criterios de aceptación

### Boceto previo
- **Dado** esta HU, **cuando** empieza, **entonces** se presenta un boceto
  animado del panda (paseando, cada gracia, triste y dormido, de día y de
  noche) y el usuario lo aprueba antes de programar al panda.

### Registro de mascotas
- **Dado** el registro de mascotas, **cuando** se añade el panda, **entonces**
  basta con sus propios ficheros (gracias, dibujo, colores, textos), un valor
  `isPet` en `BallThemeId` y una entrada en `Pets` tras el elefante. La
  pantalla principal, el selector y los ajustes no se tocan.
- **Dado** los tests comunes de mascotas, **cuando** el panda está en el
  registro, **entonces** lo cubren sin escribirlos de nuevo: aparece en el
  selector, se elige y se guarda, muestra las filas de mascota, cabe en el
  área, responde a los toques, se pone triste, se duerme y cumple la
  accesibilidad.
- **Dado** el zorro, el conejo y el elefante, **cuando** se añade el panda,
  **entonces** se comportan igual que antes, sus tests siguen en verde y los
  temas guardados se conservan.

### Selección del tema
- **Dado** el selector, **cuando** lo abro, **entonces** «Pandita» (ES) /
  «Little panda» (EN) aparece en el grupo «Mascotas», tras «Elefantito», con
  su vista previa (de día o de noche según el modo). Se elige y queda
  guardado como los demás.
- **Dado** una instalación nueva, **cuando** abro la app, **entonces** el tema
  sigue siendo el Zorrito.
- **Dado** el tema Pandita, **cuando** abro ajustes, **entonces**, igual que
  con las otras mascotas, no aparecen «Número de bolas» ni «Sensibilidad», y
  sí «Tamaño de la mascota» y «Fondo animado», con los mismos valores que las
  otras mascotas.

### Aspecto
- **Dado** el panda, **cuando** lo veo, **entonces** es un panda kawaii
  clásico. Las manchas de los ojos, las orejas, las patas y la banda de los
  hombros son de gris carbón cálido (no negro puro), el resto blanco roto, y
  tiene las mejillas rosas. El estilo es el de las otras mascotas: formas
  redondeadas, ojos grandes y trazo suave.
- **Dado** los ojos del panda, **cuando** están sobre las manchas oscuras,
  **entonces** se distinguen (el brillo de los ojos destaca sobre la mancha).

### Feliz: contoneo torpe
- **Dado** que la app escucha y no hay aviso activo, **cuando** pasa el
  tiempo, **entonces** el panda pasea de lado a lado con un contoneo lento y
  algo torpe. El cuerpo se balancea de un lado a otro sin despegarse del
  suelo, mira hacia donde va y se da la vuelta al llegar a un borde. De media
  va igual de rápido que el zorro.
- **Dado** el panda de cualquier tamaño, **cuando** el área es estrecha o
  cambia de tamaño, **entonces** cabe y sigue dentro, con la misma regla que
  las otras mascotas.

### Gracias de panda
- **Dado** el panda feliz, **cuando** pasan entre 20 y 40 s (al azar) o lo
  toco, **entonces** hace una gracia al azar entre estas:
  - comer bambú: se sienta, saca un tallo de bambú y lo mordisquea;
  - voltereta: rueda hacia delante hecho una bola y se levanta;
  - tumbarse panza arriba: se deja caer de espaldas y patalea contento;
  - saludar con la pata: se sienta y saluda con la pata.

  Nunca repite la misma dos veces seguidas y, al terminar, sigue paseando
  (las mismas reglas que las otras mascotas).
- **Dado** la voltereta o tumbarse panza arriba, **cuando** el panda está
  cerca de un borde, **entonces** no sale del área.
- **Dado** el panda, **cuando** toco fuera de él, **entonces** no pasa nada.
  Un toque sobre un control va al control.

### Triste, dormido y paisaje
- **Dado** el aviso, **cuando** salta, **entonces** el panda deja de pasear,
  se sienta, baja las orejas, pone cara triste y llora. Si estaba a media
  gracia, la corta (el tallo de bambú desaparece). Vuelve a pasear feliz tras
  1 s bajo el umbral. Con el aviso desactivado nunca se pone triste (las
  mismas reglas que las otras mascotas, también al cambiar de layout, plan
  006 HU-02).
- **Dado** el micro apagado, la app en pausa o un error de micrófono,
  **cuando** el tema está activo, **entonces** el panda se tumba hecho un
  ovillo, cierra los ojos y salen unas «z» suaves. Tocarlo no hace nada y, al
  volver a escuchar, se despierta.
- **Dado** el tema Pandita, **cuando** está activo, **entonces** pasea sobre
  las montañas del zorro (hasta que exista el bosque de bambú, HU-02), con
  el cielo vivo común: día o noche, cara del sol o de la luna, noche al
  dormir y «Fondo animado».

### Transiciones, rendimiento, movimiento reducido y accesibilidad
- **Dado** cualquier cambio de estado o de tema, **cuando** ocurre,
  **entonces** la transición es suave y breve, sin destellos (≤ 3 por
  segundo).
- **Dado** el movimiento reducido (del sistema o de la app), **cuando** el
  panda está feliz, **entonces** avanza despacio sin contonearse y su única
  gracia es saludar con la pata. Triste, la lágrima queda quieta; dormido,
  las «z» quedan quietas.
- **Dado** un lector de pantalla, **cuando** llega al área, **entonces** la
  trata como decorativa, con una etiqueta propia del tema (ES/EN) que dice
  que el nivel se lee en el medidor.
- **Dado** el panda sobre el paisaje en claro, en oscuro y en la noche al
  dormir, **cuando** lo veo, **entonces** su silueta destaca a ≥ 3:1. El
  blanco del panda debe destacar también sobre el cielo y las nubes de día.
- **Dado** el panda en cualquier estado, **cuando** mido en profile,
  **entonces** se mantienen 60 fps en un Android de gama media y en Chrome.
- **Dado** el layout compacto y el expandido, y los cambios de ventana,
  orientación o pantalla completa, **cuando** ocurren, **entonces** el panda
  sigue dentro del área, sin quedar tapado por el medidor ni por los
  controles.

## Dependencias
Bloqueada por: nada (el registro de mascotas ya existe, plan 004). · Bloquea a: HU-02.

## Decisiones confirmadas
- Panda kawaii clásico: blanco y negro suavizado (el negro pasa a gris
  carbón cálido), con mejillas rosas. — fuente: usuario (2026-12-10)
- Gracias: comer bambú, voltereta, tumbarse panza arriba y saludar con la
  pata (la gracia suave). — fuente: usuario (2026-12-10)
- El panda saca su propio tallo de bambú: no lo toma del paisaje. — fuente:
  usuario (2026-12-10)
- Contoneo torpe con balanceo, sin despegarse del suelo; de media va como el
  zorro. — fuente: usuario (2026-12-10)
- Hasta que exista el bosque de bambú (HU-02), las montañas del zorro. —
  fuente: usuario (2026-12-10, aceptó el desglose)
- Nombre «Pandita» / «Little panda»; P2; tamaño y «Fondo animado»
  compartidos; el Zorrito sigue por defecto; sin sonidos propios. — fuente:
  usuario (2026-12-10)
- Entra en `Pets` tras el elefante (orden de llegada). — fuente:
  `lib/ui/pet/pets.dart`, confirmado por el usuario (2026-12-10)

## Buenas prácticas exigidas
- Tests: Test-First (`test-first`).
  - Las reglas del contoneo y de las gracias van en unit tests.
  - Dibujo, vista, selector y ajustes, en widget tests. Los tests comunes
    salen del registro.
  - La integración aviso → triste → feliz se prueba con el micro falso
    (`NOISYCLASS_PET`).
  - Los colores y el contraste se calculan en tests de tokens, como
    `elephant_art_colors_test`.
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
- [ ] Boceto del panda aprobado por el usuario antes de programarlo
- [ ] Todos los criterios Given/When/Then pasan con tests automatizados
- [ ] Los tests del zorro, el conejo y el elefante siguen en verde sin cambiar su comportamiento
- [ ] Capturas en el PR (claro y oscuro; feliz, cada gracia, triste y dormido) y medida de fps
- [ ] Arte registrado en `ASSETS_LICENSES.md`; textos ES/EN
- [ ] Revisión de `reviewer-agent`; CI en verde

## Fuera de alcance
- El bosque de bambú: HU-02.
- Que el panda arranque bambú del paisaje o interactúe con la escena.
- Varias mascotas a la vez, o personalizar el panda (color, nombre).
- Sonidos propios.
- Panda rojo u otras variantes.

## Handoff
`architect-agent` debe decidir:
- Cómo encaja el contoneo torpe en el paseo común. Puede reutilizar el
  balanceo del paso pesado del elefante si es el mismo mecanismo.
- Cómo se resuelven la voltereta y tumbarse panza arriba (rotación del
  dibujo frente a poses propias) sin salir del área.
