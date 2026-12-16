# HU-01 — Manual del docente en la app, enlazado desde la vista inicial y Ajustes
Plan: [README](README.md) · Jira: [NOISY-82](https://fortizfe.atlassian.net/browse/NOISY-82) · Puntos: 5 · Prioridad: P2 · Labels: manual
Clientes: web, macOS, Windows, Linux, Android, iOS

## Contexto y valor
Hoy la app solo se explica con su lema y con los textos de cada control.
Un docente que la abre por primera vez no tiene dónde consultar cómo
empezar, qué significa el umbral o qué hacer si el micro no funciona. Un
manual corto y sencillo dentro de la app, siempre a mano y sin conexión,
le permite usarla solo.

## Historias
- Como docente que abre NoisyClass por primera vez quiero un manual desde
  la vista inicial, para entender qué hace y cómo empezar antes de dar
  permiso al micro. — P2, todos.
- Como docente que ya la usa quiero abrir el manual desde Ajustes, para
  consultar una función concreta (umbral, estrellas, cuenta atrás…) sin
  salir de la app. — P2, todos.
- Como docente con un problema (micro denegado o desconectado) quiero
  pasos claros para mi dispositivo, para resolverlo sin ayuda. — P2, todos.

## Criterios de aceptación

### Boceto previo
- **Dado** esta HU, **cuando** empieza, **entonces** se presenta un boceto
  de la pantalla del manual (compacto y expandido, claro y oscuro), de los
  dos enlaces y el texto completo del manual en ES, y el usuario lo aprueba
  antes de programar.

### Enlace en la vista inicial
- **Dado** la vista inicial antes de escuchar, **cuando** la veo,
  **entonces** debajo de «Empezar a escuchar» hay un botón de texto
  secundario para abrir el manual (p. ej. «¿Cómo funciona? Ver el manual»;
  texto final en el boceto), menos destacado que el botón principal.
- **Dado** el mensaje de permiso denegado, sin micro o no compatible,
  **cuando** lo veo, **entonces** el enlace al manual sigue visible.
- **Dado** el enlace, **cuando** lo activo con toque, clic, Intro o
  Espacio, **entonces** se abre el manual; al cerrarlo vuelvo a la vista
  inicial con el foco en el enlace.

### Enlace en Ajustes
- **Dado** el panel de Ajustes (hoja en compacto, panel lateral en
  expandido), **cuando** llego al final, **entonces** hay una fila «Manual
  de uso» justo antes de «Restablecer ajustes».
- **Dado** esa fila, **cuando** la activo, **entonces** se abre el manual a
  pantalla completa; al cerrarlo vuelvo a Ajustes, tal como estaban, con
  el foco en la fila.
- **Dado** la escucha activa, **cuando** abro y cierro el manual,
  **entonces** la escucha, el aviso, las estrellas y la cuenta atrás siguen
  como estaban.

### Pantalla del manual
- **Dado** el manual abierto, **cuando** lo veo, **entonces** ocupa toda la
  ventana, con el título «Manual de uso» y el botón «Cerrar» arriba, fijos,
  y debajo un índice con las secciones y el texto en una sola página con
  scroll.
- **Dado** el índice, **cuando** toco una sección, **entonces** la página se
  desplaza hasta su título (sin animación con movimiento reducido) y el
  lector de pantalla la anuncia.
- **Dado** el manual, **cuando** pulso «Cerrar», Esc (escritorio y web) o
  atrás (botón o gesto en Android, gesto en iOS), **entonces** se cierra y
  vuelvo a donde estaba.
- **Dado** el idioma de la app (ES o EN, con fallback EN), **cuando** abro
  el manual, **entonces** está en ese idioma; si lo cambio en Ajustes,
  el manual sale en el nuevo idioma la próxima vez que lo abro.
- **Dado** el modo claro u oscuro, **cuando** abro el manual, **entonces**
  usa los colores y la tipografía de la app (tokens de
  `lib/ui/core/theme/`).

### Contenido
- **Dado** el manual, **cuando** lo leo, **entonces** tiene estas secciones,
  en este orden: Primeros pasos y permiso del micro · Leer el nivel y
  ajustar el umbral · El aviso · Estrellas · Cuenta atrás · Temas y
  mascotas · Pantalla completa y pantalla encendida · Elegir el micro ·
  Apariencia e idioma · Privacidad · Problemas frecuentes.
- **Dado** el texto en ES, **cuando** lo leo, **entonces** usa tuteo, frases
  cortas y palabras de uso común, sin jerga técnica, y nombra los controles
  con el mismo texto que tienen en la app.
- **Dado** un paso que menciona un control con icono (micro, ajustes,
  pantalla completa…), **cuando** lo leo, **entonces** junto al texto aparece
  el mismo icono que tiene en la app; el icono es decorativo para el lector
  de pantalla (el texto ya nombra el control).
- **Dado** lo que describe el manual, **cuando** se compara con la app,
  **entonces** coincide con su comportamiento actual (verificado en el
  código en la review).
- **Dado** «Problemas frecuentes», **cuando** lo leo, **entonces** los pasos
  para volver a dar permiso al micro son solo los de la plataforma en la que
  se ejecuta la app (iOS, Android, macOS, Windows, Linux o navegador), los
  mismos que da hoy el mensaje de permiso denegado.

### Layouts y accesibilidad
- **Dado** una ventana compacta (< 840), **cuando** leo el manual,
  **entonces** el texto ocupa el ancho con márgenes; **dado** una expandida
  (≥ 840), el texto va en una columna centrada de ancho de lectura cómodo.
- **Dado** texto al 200 %, **cuando** leo el manual, **entonces** nada se
  corta ni se solapa; «Cerrar» y el título se reparten si no caben juntos.
- **Dado** el teclado, **cuando** recorro el manual con Tab, **entonces**
  «Cerrar» va primero, después el índice en orden, con el foco visible.
- **Dado** un lector de pantalla, **cuando** recorro el manual, **entonces**
  el título y cada sección se anuncian como encabezados.
- **Dado** los enlaces, la fila y los botones, **cuando** los toco,
  **entonces** miden al menos 44 × 44 (iOS) / 48 × 48 (Android) y el texto
  cumple AA (4,5:1) en claro y oscuro.

### Privacidad
- **Dado** el manual, **cuando** se abre, **entonces** no hace ninguna
  llamada de red ni escribe en disco (el texto va dentro de la app).

## Dependencias
Bloqueada por: nada. · Bloquea a: nada.

## Decisiones confirmadas
- Pantalla dentro de la app, sin red ni dependencias nuevas. — fuente:
  usuario (2026-12-16)
- Texto con los iconos de la app; sin capturas. — fuente: usuario
  (2026-12-16)
- Guía completa por tareas, con las secciones de arriba. — fuente: usuario
  (2026-12-16)
- Enlace en Ajustes como fila al final, antes de «Restablecer ajustes». —
  fuente: usuario (2026-12-16)
- Enlace en la vista inicial como botón de texto bajo «Empezar a
  escuchar», también con el mensaje de permiso. — fuente: usuario
  (2026-12-16)
- Pantalla completa con «Cerrar» (Esc, atrás) que vuelve a donde estabas;
  índice que salta a la sección, en una sola página. — fuente: usuario
  (2026-12-16)
- Tuteo; permisos del micro solo de la plataforma actual. — fuente:
  usuario (2026-12-16)
- Prioridad P2; una HU y una PR. — fuente: usuario (2026-12-16)
- Los textos finales (enlace, títulos y cuerpo del manual) se aprueban en el
  boceto. — fuente: usuario (2026-12-16, buenas prácticas con boceto)

## Buenas prácticas exigidas
- Tests: Test-First (`test-first`).
  - Widget: enlace en la vista inicial (también con permiso denegado), fila
    en Ajustes antes de «Restablecer ajustes», abrir y cerrar (Cerrar, Esc,
    atrás) con el foco devuelto, índice que salta a la sección, secciones en
    orden, ES y EN, compacto y expandido, texto al 200 %, Semantics.
  - Unit: pasos de permiso según la plataforma (reutilizando
    `permissionInstructions`).
  - integration_test: abrir el manual desde la vista inicial y cerrarlo.
- Diseño: `flutter-architecture` (una clase por fichero; sin router) y
  `flutter-design`; reutiliza lo que ya hay (`LabeledControlButton`,
  `SettingsSection`, `permissionInstructions`). Tokens solo en
  `lib/ui/core/theme/`. SOLID, KISS y YAGNI.
- Accesibilidad: WCAG 2.1 AA.
- Seguridad y privacidad: sin red ni disco.
- Documentación: el texto del manual con `user-docs`; README (sección de
  uso) y `specs/`.

## Definition of Done
- [ ] Boceto (pantalla, enlaces y texto ES) aprobado por el usuario
- [ ] Todos los criterios Given/When/Then pasan con tests automatizados
- [ ] Gates en verde (format, analyze, cobertura ≥ 80 %, CI)
- [ ] Capturas en el PR (vista inicial, Ajustes y manual; claro y oscuro; compacto y expandido; ES y EN)
- [ ] README y `specs/` actualizados
- [ ] Review `code-review-ponytail --post` en el PR

## Fuera de alcance
- Página web pública del manual: si se pide compartirlo fuera de la app.
- Capturas o vídeos: se quedan viejos con cada tema o idioma.
- Búsqueda en el manual: si crece mucho.
- Consejos pedagógicos de uso en el aula: si se piden.
- Tutorial guiado o ayuda contextual en cada control.
- Otros idiomas además de ES y EN.

## Handoff
`architect` decide:
- Cómo se abre el manual sin router (`Navigator.push` de una ruta a pantalla
  completa, desde la vista inicial y desde encima de Ajustes) y cómo vuelve
  el foco.
- Dónde vive el texto: cadenas en `lib/l10n/*.arb` (una por título y
  párrafo) frente a otra forma sin dependencias nuevas, y cómo se modelan
  secciones, párrafos e iconos para que añadir una sección no toque las
  demás.
- Cómo salta el índice (claves por sección y `Scrollable.ensureVisible`) y
  cómo se anuncia.
- Cómo explicar los controles que no existen en todas las plataformas
  (pantalla completa en Safari de iPhone, elegir el micro en iOS): lo decide
  el texto del boceto.
