# HU-01 — Empezar a escuchar y ver el nivel de ruido
Plan: [README](README.md) · Jira: [NOISY-2](https://fortizfe.atlassian.net/browse/NOISY-2) · Prioridad: P1 · Puntos: 8 · Labels: audio, plataforma
Clientes: web, macOS, Windows, Linux, Android, iOS

## Contexto y valor
Es la base de NoisyClass: sin escuchar el micrófono y traducirlo a un nivel
visible no hay nada más. El docente abre la app, la autoriza a escuchar y la
clase ve su nivel de ruido en una escala 0–100. En esta HU se crea además el
proyecto Flutter para las 6 plataformas con lints, CI y README, para que el
resto de HUs se construyan encima.

## Historias
- Como docente quiero una pantalla de inicio con un botón para empezar a
  escuchar, para decidir cuándo se activa el micrófono.
- Como docente quiero ver en todo momento un medidor 0–100 con el nivel de
  ruido actual, para que la clase sepa cuánto ruido hace.
- Como docente quiero poder apagar y encender el micrófono, para dejar de
  escuchar sin cerrar la app.
- Como docente quiero que la app deje de escuchar cuando no está visible, para
  no gastar batería ni tener el micrófono abierto sin necesidad.

## Criterios de aceptación

### Inicio y permiso
- **Dado** que abro la app por primera vez, **cuando** carga, **entonces** veo la
  pantalla de inicio con el nombre NoisyClass, una frase que explica para qué se
  usa el micrófono (solo se mide el nivel y nunca se graba ni se envía) y un botón
  "Empezar a escuchar" / "Start listening".
- **Dado** que pulso "Empezar a escuchar", **cuando** el sistema o el navegador
  piden el permiso de micrófono y lo concedo, **entonces** la app pasa a la pantalla
  principal y el medidor empieza a reflejar el nivel.
- **Dado** que deniego el permiso, **cuando** vuelvo a la app, **entonces** veo un
  mensaje que explica que sin micrófono no se puede medir, con instrucciones para
  activarlo en esa plataforma y un botón "Reintentar". El mensaje se anuncia al
  lector de pantalla.
- **Dado** que el dispositivo no tiene micrófono o no se puede abrir, **cuando**
  pulso "Empezar a escuchar", **entonces** veo un mensaje de "No se ha encontrado
  ningún micrófono" con "Reintentar" y la app no se cuelga.
- **Dado** que el navegador no admite captura de audio, **cuando** abro la versión
  web, **entonces** veo un mensaje que lo indica y recomienda un navegador compatible.

### Medidor
- **Dado** que estoy escuchando, **cuando** hay silencio, **entonces** el medidor
  muestra un valor cercano a 0. **Cuando** hablo alto cerca del micrófono, el
  valor sube de forma visible y vuelve a bajar al callar.
- **Dado** que estoy escuchando, **cuando** el nivel cambia, **entonces** el medidor
  muestra el número 0–100 y una barra o forma proporcional (no solo color). Se
  refresca de forma fluida, sin saltos bruscos.
- **Dado** que uso un lector de pantalla, **cuando** enfoco el medidor, **entonces**
  se anuncia "Nivel de ruido: N de 100". No se anuncia en bucle cada cambio.

### Micrófono on/off y segundo plano
- **Dado** que estoy escuchando, **cuando** pulso el interruptor de micrófono,
  **entonces** el micrófono se libera (el indicador del sistema se apaga), el
  medidor muestra el estado "Micrófono apagado" y, al volver a pulsar, se reanuda.
- **Dado** que estoy escuchando, **cuando** la app o la pestaña pasan a segundo
  plano o se ocultan, **entonces** se deja de escuchar y de animar. **Cuando**
  vuelvo, se reanuda sola si el micrófono estaba encendido.
- **Dado** que el micrófono se desconecta en mitad de la sesión, **cuando** ocurre,
  **entonces** veo un aviso accesible con "Reintentar" y la app no se cuelga.

### Privacidad
- **Dado** cualquier uso, **cuando** se inspecciona la app (tests y revisión),
  **entonces** el audio no se escribe en disco ni se envía por red: solo se calcula
  el nivel en memoria y la app no hace ninguna petición de red.

### Accesibilidad y layouts
- **Dado** que uso teclado (web y escritorio), **cuando** navego, **entonces** puedo
  llegar al botón de inicio y al interruptor de micrófono con Tab y activarlos con
  Enter o Espacio, con foco visible.
- **Dado** una pantalla compacta (móvil en vertical), **cuando** veo la pantalla
  principal, **entonces** el medidor y el interruptor caben sin scroll y los
  objetivos táctiles miden ≥ 44×44 pt (iOS) o 48×48 dp (Android).
- **Dado** una pantalla expandida (escritorio, pizarra digital o tablet en
  horizontal), **cuando** veo la pantalla principal, **entonces** el medidor se lee
  desde el fondo del aula (tamaño y contraste AA).
- **Dado** el texto del sistema al 200 %, **cuando** veo las pantallas, **entonces**
  no se corta ni se solapa nada.

### Plataformas (permisos nativos)
- **Dado** iOS o macOS, **cuando** se pide el micrófono, **entonces** el diálogo del
  sistema muestra un texto de uso en ES/EN que explica que solo se mide el nivel.
- **Dado** Android, **cuando** se pide el micrófono, **entonces** la explicación es la
  frase de la pantalla de inicio (que se lee antes de pulsar "Empezar a escuchar") y el
  diálogo lo pone el sistema con su propio texto, que la app no puede cambiar.
- **Dado** cualquier plataforma, **cuando** se instala o se abre la app, **entonces** se
  ve el icono propio de NoisyClass (no el de Flutter).
- **Dado** cada plataforma (web, macOS, Windows, Linux, Android, iOS), **cuando** se
  ejecuta el build local, **entonces** el flujo inicio → permiso → medidor funciona.

### Proyecto base
- **Dado** el repositorio, **cuando** se abre un PR, **entonces** GitHub Actions
  ejecuta `flutter analyze` (lints estrictos, sin avisos), los tests con
  cobertura ≥ 80 % y el build de cada plataforma. El PR no se puede fusionar si
  algo falla.
- **Dado** el README, **cuando** alguien nuevo lo sigue, **entonces** puede ejecutar
  y compilar la app en cada plataforma.

## Dependencias
Bloqueada por: — · Bloquea a: HU-02, HU-11 (y, a través de ellas, al resto)

## Decisiones confirmadas
- Plataformas: web, macOS, Windows, Linux, Android e iOS. — fuente: usuario (2026-11-29)
- Escala relativa 0–100 sin calibrar; no se muestran dB. — fuente: usuario
- Pantalla de inicio con botón que pide el micrófono. — fuente: usuario
- Pausar en segundo plano. — fuente: usuario
- El audio solo vive en memoria y la app no usa la red; solo se pide el permiso de micrófono, con explicación. — fuente: usuario
- Textos en ES y EN; el idioma por defecto es el del sistema (inglés si no es ES ni EN). — fuente: usuario
- Repositorio en GitHub, CI en GitHub Actions, lints estrictos y cobertura ≥ 80 %. — fuente: usuario
- La referencia mide el volumen como la media del espectro de frecuencias (FFT 1024, suavizado 0,3). Es solo orientativo: el método lo decide el architect. — fuente: código de bouncyballs.org
- Diálogo de permiso: el texto de uso ES/EN solo existe en iOS y macOS; en Android la explicación es la frase de la pantalla de inicio y el diálogo lo pone el sistema. — fuente: usuario (2026-11-29)
- Icono propio sencillo (tres bolas sobre una barra de nivel, ver `specs/001-noisyclass-v1/design.md` §6), generado para las 6 plataformas en esta HU. — fuente: usuario (2026-11-29)
- Identificador de la app: `io.github.fortizfe.noisyclass`. — fuente: usuario (2026-11-29)
- Linux: las dependencias de audio (`pulseaudio-utils`, `ffmpeg`) se documentan en el README y, si faltan, la app lo indica en el mensaje de "No se ha encontrado ningún micrófono". — fuente: usuario (2026-11-29)

## Buenas prácticas exigidas
- Tests: Test-First (`test-first`). La lógica de nivel se prueba con una fuente de audio falsa (unit). Las pantallas y estados de permiso, con widget tests. El flujo inicio → medidor, con integration_test.
- Diseño: `flutter-architecture`. La captura de audio vive detrás de un Service sustituible para los tests. SOLID, KISS, YAGNI y una clase por fichero.
- Plataformas: `flutter-platforms` para los permisos de micrófono, entitlements (macOS e iOS) y la config por plataforma.
- Accesibilidad: WCAG 2.1 AA, Semantics en el medidor y el interruptor, foco visible, objetivos de 44/48 y escalado de texto.
- Privacidad y seguridad: sin escribir audio y sin red (con un test o check que lo verifique), permisos mínimos y licencias de dependencias revisadas.
- Rendimiento: el cálculo del nivel no bloquea la UI.
- i18n: todos los textos en ES y EN desde el primer commit.
- Documentación: README con requisitos y comandos por plataforma.

## Definition of Done
- [ ] Todos los criterios Given/When/Then pasan con tests automatizados (o tienen una comprobación manual documentada cuando dependen de un diálogo del sistema)
- [ ] Buenas prácticas exigidas cumplidas y revisadas en el PR (code review obligatorio)
- [ ] CI en GitHub Actions en verde: analyze sin avisos, tests, cobertura ≥ 80 % y build de las 6 plataformas
- [ ] README creado
- [ ] Probado manualmente en al menos un dispositivo o SO de cada plataforma

## Fuera de alcance
- Calibración y dB reales: solo si se quiere usar como sonómetro (fuera de v1).
- Selector de micrófono: va en HU-06.
- Umbral y avisos: van en HU-03.
- Firma y publicación en tiendas: en un plan posterior.

## Handoff
`architect-agent` debe decidir:
- Cómo se calcula y suaviza el nivel 0–100 en cada plataforma, y qué paquete de captura de audio usar.
- La estructura inicial del proyecto y la CI.
- El diseño de la pantalla de inicio y del medidor, a validar con el usuario.
