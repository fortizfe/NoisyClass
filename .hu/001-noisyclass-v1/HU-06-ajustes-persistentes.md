# HU-06 — Ajustes guardados en el dispositivo
Plan: [README](README.md) · Jira: [NOISY-7](https://fortizfe.atlassian.net/browse/NOISY-7) · Prioridad: P1 · Puntos: 5 · Labels: ajustes
Clientes: web, macOS, Windows, Linux, Android, iOS

## Contexto y valor
Cada aula y cada actividad es distinta. El docente ajusta la app una vez y la
encuentra igual la próxima vez, sin cuentas ni servidor.

## Historias
- Como docente quiero un panel de ajustes con sensibilidad, número de bolas,
  micrófono, alerta, tiempos del aviso, movimiento reducido e idioma, para
  adaptar NoisyClass a mi espacio.
- Como docente quiero que los ajustes se guarden en el dispositivo, para no
  repetirlos cada día.

## Criterios de aceptación

### Panel
- **Dado** la pantalla principal, **cuando** abro los ajustes, **entonces** veo el
  panel sin perder de vista la animación (o con la vuelta clara) y lo puedo cerrar
  con un botón, con Esc (web y escritorio) o con el gesto o botón atrás (Android
  e iOS).
- **Dado** el ajuste de sensibilidad, **cuando** lo muevo, **entonces** va de 10 % a
  200 % (por defecto 100 %), se muestra el valor y las bolas reaccionan más o menos
  al momento. No cambia el umbral.
- **Dado** el ajuste de número de bolas, **cuando** lo muevo, **entonces** va de 25 al
  máximo de esta pantalla (tope 250), con una opción "Automático" (por defecto),
  y la animación se actualiza.
- **Dado** el selector de micrófono, **cuando** lo abro, **entonces** veo los
  dispositivos de entrada disponibles. Al elegir uno, la medida pasa a ese
  dispositivo sin reiniciar la app. Si solo hay uno, se muestra sin elegir. Si la
  plataforma no permite elegir, se muestra "Micrófono del sistema" y se explica.
- **Dado** el micrófono guardado y que ya no está conectado, **cuando** arranco,
  **entonces** se usa el predeterminado del sistema y se avisa de forma accesible.
- **Dado** el interruptor de alerta, **cuando** lo apago, **entonces** dejan de
  mostrarse avisos (HU-03) y se ocultan las opciones de sonido y tiempos.
- **Dado** los tiempos del aviso, **cuando** los ajusto, **entonces** el tiempo
  sostenido va de 0,5 a 10 s (por defecto 2 s) y la pausa de 0 a 30 s (por defecto
  5 s).
- **Dado** el ajuste de umbral (también accesible desde el medidor de HU-03),
  **cuando** lo cambio aquí, **entonces** se refleja en el medidor y al revés.
- **Dado** el interruptor de movimiento reducido propio, **cuando** lo activo,
  **entonces** la app se comporta como con el ajuste del sistema activo. Si el del
  sistema está activo, el propio aparece activado y no se puede desactivar desde
  la app.
- **Dado** el selector de idioma, **cuando** elijo "Español", "English" o "Sistema"
  (por defecto), **entonces** todos los textos cambian al momento. Con "Sistema"
  en un idioma distinto de ES o EN, se usa inglés.
- **Dado** el selector de tema (que se llena en HU-08 y HU-09), **cuando** lo abro,
  **entonces** aparecen los temas disponibles y se guarda el elegido.
- **Dado** el botón "Restablecer ajustes", **cuando** lo confirmo, **entonces** todo
  vuelve a sus valores por defecto.

### Persistencia
- **Dado** que cambio cualquier ajuste, **cuando** cierro y vuelvo a abrir la app
  (y en web, al recargar), **entonces** el ajuste se conserva. Se guarda solo en el
  dispositivo o navegador y no se envía nada por red.
- **Dado** un valor guardado corrupto o fuera de rango, **cuando** arranco,
  **entonces** se usa su valor por defecto y la app no falla.

### Accesibilidad y layouts
- **Dado** el teclado, **cuando** recorro el panel, **entonces** llego a todos los
  controles con un orden lógico y foco visible, y los sliders se mueven con las
  flechas.
- **Dado** un lector de pantalla, **cuando** enfoco cada control, **entonces** se
  anuncian su nombre, su valor y su unidad.
- **Dado** una pantalla compacta, **cuando** abro los ajustes, **entonces** el panel
  ocupa la pantalla o una hoja inferior con scroll y objetivos ≥ 44/48. **Dado** una
  expandida, **entonces** aparece como panel lateral o diálogo sin tapar el medidor.
- **Dado** el texto al 200 %, **cuando** veo el panel, **entonces** nada se corta.

## Dependencias
Bloqueada por: HU-02 · Bloquea a: — (HU-03, HU-04 y HU-08 usan sus ajustes; si HU-06 llega antes, sus controles se activan cuando existan)

## Decisiones confirmadas
- Ajustes: umbral, sensibilidad, número de bolas, selector de micrófono, alerta on/off, sonido (HU-04), tiempos, tema, movimiento reducido propio e idioma. — fuente: usuario (2026-11-29)
- Rangos: sensibilidad 10–200 % (100 %); bolas de 25 al máximo de la pantalla (tope 250), automático por defecto; umbral 0–100 (60); sostenido 0,5–10 s (2 s); pausa 0–30 s (5 s). — fuente: usuario
- Idioma: el del sistema más un selector manual; inglés como reserva. — fuente: usuario
- Persistencia solo local, sin cuentas ni red. — fuente: usuario

## Buenas prácticas exigidas
- Tests: Test-First (`test-first`). Repositorio de ajustes con almacenamiento falso (unit: valores por defecto, rangos y datos corruptos). Panel con widget tests (teclado y semantics). Persistencia real con integration_test.
- Diseño: `flutter-architecture` (un Repository de ajustes y un ViewModel del panel), SOLID, KISS, YAGNI y una clase por fichero. `flutter-design` para el panel adaptativo.
- Plataformas: `flutter-platforms` para enumerar micrófonos en cada plataforma.
- Accesibilidad: WCAG 2.1 AA completo en formularios.
- Privacidad: almacenamiento local, sin datos personales.

## Definition of Done
- [ ] Todos los criterios Given/When/Then pasan con tests automatizados
- [ ] Selector de micrófono probado en cada plataforma (documentando dónde no es posible elegir)
- [ ] Buenas prácticas cumplidas y revisadas en el PR; CI en verde

## Fuera de alcance
- Perfiles de ajustes por actividad o aula: solo si se pide.
- Sincronizar los ajustes entre dispositivos: requeriría cuentas, fuera de v1.

## Handoff
`architect-agent` debe decidir:
- El mecanismo de almacenamiento local en las 6 plataformas.
- Cómo se enumeran y eligen los micrófonos en cada una (y dónde no se puede).
- El diseño del panel, a validar con el usuario.
