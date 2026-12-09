# HU-02 — Tamaño del zorrito configurable
Plan: [README](README.md) · Jira: [NOISY-17](https://fortizfe.atlassian.net/browse/NOISY-17) · Prioridad: P2 · Labels: temas, ajustes
Clientes: web, macOS, Windows, Linux, Android, iOS

## Contexto y valor
NoisyClass se usa en un móvil, en un portátil y en una pizarra digital. Hoy el
zorro mide un 30 % fijo del alto del área, entre 120 y 320 px. En una pizarra
grande se queda pequeño para el fondo de la clase, y en un móvil puede ocupar
demasiado. El docente necesita ajustarlo a su pantalla y a su grupo.

## Historias
- Como docente quiero ajustar el tamaño del zorrito en ajustes, para que todo
  el grupo lo vea bien en mi pantalla.
- Como docente quiero que el tamaño elegido se guarde, para no tener que
  ajustarlo en cada clase.

## Criterios de aceptación

### Control en ajustes
- **Dado** el tema Zorrito, **cuando** abro ajustes, **entonces** en la sección
  Animación, debajo del selector de temas, aparece el slider "Tamaño del
  zorrito" (ES) / "Fox size" (EN) con su valor en %. Va del 20 % al 60 % en
  pasos de 5 %, con el 30 % por defecto.
- **Dado** otro tema (bolas, caras, números, ojos o burbujas), **cuando** abro
  ajustes, **entonces** el slider no se ve; **y cuando** vuelvo al Zorrito,
  aparece con el valor que tenía guardado.
- **Dado** el slider, **cuando** lo arrastro, **entonces** el zorro cambia de
  tamaño en vivo detrás del panel de ajustes; **y cuando** lo suelto, el valor
  se guarda (mismo patrón que "Sensibilidad": se guarda al soltar).
- **Dado** un tamaño guardado, **cuando** reinicio la app, **entonces** el
  zorro tiene ese tamaño.
- **Dado** un valor guardado fuera de rango, dañado o de otro tipo, **cuando**
  se leen los ajustes, **entonces** el tamaño es 30 % (regla tolerante campo a
  campo) y el resto de ajustes no cambia.
- **Dado** cualquier tamaño, **cuando** pulso "Restablecer ajustes" y confirmo,
  **entonces** vuelve al 30 %.

### Tamaño del zorro en el área
- **Dado** un tamaño N %, **cuando** el zorro se dibuja, **entonces** su alto
  es el N % del alto del área de juego.
- **Dado** un área pequeña (móvil apaisado, ventana mínima), **cuando** el N %
  daría menos de 80 px, **entonces** el zorro mide 80 px.
- **Dado** un área en la que el zorro (con su salto más alto y sus gracias) no
  cabría, **cuando** se dibuja, **entonces** se reduce lo justo para no salirse
  nunca del área ni quedar tapado por la franja del medidor o la barra de
  controles (HU-13).
- **Dado** una pantalla grande (pizarra o pantalla completa), **cuando** elijo
  60 %, **entonces** el zorro crece por encima de los 320 px de antes: ya no hay
  tope en píxeles.
- **Dado** un cambio de tamaño (por el slider, por la ventana o por la
  orientación), **cuando** el zorro está paseando, **entonces** su recorrido se
  recalcula, sigue dentro del área y continúa desde un punto válido, sin
  saltos bruscos ni destellos.
- **Dado** un cambio de tamaño en cualquier estado (gracia, triste o dormido),
  **cuando** ocurre, **entonces** el estado no se interrumpe.
- **Dado** el zorro a cualquier tamaño, **cuando** lo toco, **entonces** la zona
  de toque sigue al dibujo (HU-13) y nunca baja de 44 × 44 px.
- **Dado** la vista previa del tema en el selector, **cuando** cambio el
  tamaño, **entonces** la vista previa no cambia (es una miniatura).

### Rendimiento
- **Dado** el 60 % en una pantalla 4K a pantalla completa, **cuando** mido en
  profile, **entonces** se mantienen 60 fps en Chrome y en macOS.

### Accesibilidad
- **Dado** un lector de pantalla, **cuando** enfoco el slider, **entonces** se
  anuncian su nombre y su valor en % ("Tamaño del zorrito, 30 %"), y cambia en
  pasos de 5 % con los gestos o las flechas del teclado.
- **Dado** el teclado, **cuando** navego por ajustes, **entonces** el slider
  recibe el foco en orden y se ajusta con las flechas.
- **Dado** el texto al 200 %, **cuando** veo la fila, **entonces** la etiqueta y
  el valor no se cortan ni se solapan.
- **Dado** el movimiento reducido, **cuando** cambio el tamaño, **entonces** el
  zorro cambia sin animación de crecimiento.

### Layouts
- **Dado** el layout compacto (< 840, hoja de ajustes) y el expandido (≥ 840,
  panel lateral), **cuando** uso el slider, **entonces** funciona igual, con
  objetivos táctiles de al menos 44/48 px.

## Dependencias
Bloqueada por: — · Bloquea a: — (si HU-04 se hace a la vez, coordinar el orden
de filas de la sección Animación)

## Decisiones confirmadas
- Control: slider del 20 % al 60 % del alto del área, en pasos de 5 % y por defecto 30 % (el tamaño de hoy). — fuente: usuario (2026-12-09)
- Límites en píxeles: como mínimo 80 px y sin tope (desaparece el de 320 px). Nunca más alto de lo que cabe en el área. — fuente: usuario (2026-12-09)
- Solo se ve con el tema Zorrito. El valor se guarda aunque se cambie de tema y "Restablecer ajustes" lo devuelve a 30 %. — fuente: usuario (2026-12-09)
- Hoy el tamaño sale de `AppSpacing.foxHeightShare`, `foxMinHeight` y `foxMaxHeight` (`lib/ui/core/theme/app_spacing.dart`), que usa `FoxViewModel`. — fuente: código
- Los rangos y pasos de cada ajuste viven en `AppSettings`. — fuente: `lib/domain/models/app_settings.dart`

## Buenas prácticas exigidas
- Tests: Test-First (`test-first`).
  - Unit tests: rango, paso y lectura tolerante en `AppSettings`; cálculo del alto (%, mínimo de 80 px y lo que cabe en el área); recorrido al cambiar de tamaño.
  - Widget tests: el slider solo con Zorrito, guardar al soltar, Semantics, 200 % y layouts.
  - Integration test: cambiar el tamaño y reiniciar.
- Diseño: `flutter-architecture`. El rango va en `AppSettings` y el cálculo en Dart puro testeable; reutilizar `SettingsSliderRow`. SOLID, KISS, YAGNI.
- Accesibilidad: WCAG 2.1 AA, slider accesible con teclado y lector, y movimiento reducido.
- Privacidad: el valor va con los demás ajustes; sin red ni disco nuevos.
- Rendimiento: 60 fps en profile al 60 %.
- i18n: etiqueta ES/EN.
- Documentación: README, guía para docentes y `specs/` (tabla de ajustes).

## Definition of Done
- [ ] Todos los criterios Given/When/Then pasan con tests automatizados
- [ ] Capturas en el PR: 20 %, 30 % y 60 %, en compacto y expandido
- [ ] 60 fps medidos en profile al 60 % y documentados en el PR
- [ ] Textos ES/EN
- [ ] Buenas prácticas cumplidas y revisadas (`reviewer-agent`); CI en verde
- [ ] Documentación actualizada

## Fuera de alcance
- Tamaños fijos (pequeño, mediano, grande): descartado en favor del slider.
- Cambiar el tamaño con un gesto de pellizco sobre el zorro.
- Que el tamaño dependa del ruido o del estado del zorro.
- Tamaño de las bolas en los demás temas: ya lo cubre "Número de bolas".
- Cambiar la velocidad del paseo según el tamaño: el architect decide si hace falta escalarla para que se vea igual.

## Handoff
`architect-agent` debe decidir:
- Cómo pasa el tamaño de `AppSettings` a `FoxViewModel`, sustituyendo los tokens fijos.
- Cómo se calcula el máximo que cabe en el área (con saltos y gracias).
- Si la velocidad del paseo y la altura de los saltitos escalan con el tamaño.
