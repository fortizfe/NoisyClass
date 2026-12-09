# HU-05 — Elegir modo claro u oscuro
Plan: [README](README.md) · Jira: [NOISY-20](https://fortizfe.atlassian.net/browse/NOISY-20) · Prioridad: P2 · Labels: apariencia, ajustes
Clientes: web, macOS, Windows, Linux, Android, iOS

## Contexto y valor
Hoy NoisyClass sigue siempre el modo claro u oscuro del sistema
(`MaterialApp` con `theme` y `darkTheme`, sin `themeMode`, en
`lib/app/app.dart`). El docente no siempre controla el ordenador del aula, y a
veces quiere la versión de noche del Zorrito en un aula a oscuras o la de día
en un proyector con mucha luz. Con un selector en ajustes puede cambiar de
modo libremente sin tocar el sistema.

## Historias
- Como docente, quiero elegir en ajustes entre "Sistema", "Claro" y
  "Oscuro", para ver la app como mejor se ve en mi aula sin cambiar el modo
  del ordenador.
- Como docente que no toca nada, quiero que la app siga al sistema como
  hasta ahora.

## Criterios de aceptación

### Selector
- **Dado** el panel de ajustes, **cuando** lo abro, **entonces** hay una
  sección "Apariencia" / "Appearance", justo antes de "Idioma", con tres
  opciones: "Sistema" / "System", "Claro" / "Light" y "Oscuro" / "Dark".
  Se ve con todos los temas (bolas y Zorrito).
- **Dado** un dispositivo sin ajustes guardados, **cuando** abro la sección,
  **entonces** está marcada "Sistema" y la app sigue el modo del sistema,
  igual que hoy.
- **Dado** "Claro" u "Oscuro", **cuando** lo elijo, **entonces** toda la app
  (pantalla de inicio, pantalla principal, ajustes, diálogos, avisos) cambia a
  ese modo al momento, sin cerrar ajustes, y el valor se guarda.
- **Dado** "Claro" u "Oscuro" elegido, **cuando** el sistema cambia de modo,
  **entonces** la app no cambia.
- **Dado** "Sistema" elegido, **cuando** el sistema cambia de modo con la app
  abierta, **entonces** la app cambia con él (como hoy).
- **Dado** un valor elegido, **cuando** reinicio la app, **entonces** se abre
  en ese modo desde el primer fotograma.

### Ajustes guardados
- **Dado** un valor guardado dañado, de otro tipo o desconocido, **cuando** se
  leen los ajustes, **entonces** queda "Sistema" y el resto no cambia.
- **Dado** cualquier valor, **cuando** pulso "Restablecer ajustes" y confirmo,
  **entonces** vuelve a "Sistema".

### Con el tema Zorrito
- **Dado** el Zorrito, **cuando** elijo "Oscuro", **entonces** el paisaje pasa
  a la escena de noche (HU-03) con su fundido breve, sin destellos; con
  "Claro", a la de día. Las reglas de HU-04 (noche al dormir en modo claro,
  caras del sol o la luna) no cambian.

### Transición
- **Dado** un cambio de modo, **cuando** ocurre, **entonces** es un fundido
  breve de colores, sin destellos (≤ 3 por segundo, WCAG 2.3.1), también con
  movimiento reducido.

### Accesibilidad
- **Dado** un lector de pantalla, **cuando** llego a la sección, **entonces**
  se anuncian el título, cada opción y cuál está seleccionada, como en
  "Idioma".
- **Dado** el teclado, **cuando** recorro ajustes, **entonces** llego a las
  tres opciones en orden y las cambio con espacio o intro (o flechas, como en
  "Idioma").
- **Dado** el modo claro y el oscuro, **cuando** mido el contraste de la
  sección, **entonces** el texto cumple 4,5:1 y los botones de radio 3:1
  (WCAG 2.1 AA).
- **Dado** el texto al 200 %, **cuando** veo la sección, **entonces** las
  etiquetas no se cortan.

### Layouts
- **Dado** el layout compacto (< 840, hoja de ajustes) y el expandido
  (≥ 840, panel lateral), **cuando** veo la sección, **entonces** cada opción
  tiene un objetivo táctil de al menos 44/48 px.

## Dependencias
Bloqueada por: — · Bloquea a: —

## Decisiones confirmadas
- Tres opciones: "Sistema", "Claro" y "Oscuro"; por defecto "Sistema" (quien no toque nada sigue como hoy). — fuente: usuario (2026-12-09)
- Sección propia "Apariencia" con botones de radio, como "Idioma", justo antes de "Idioma". — fuente: usuario (2026-12-09)
- Prioridad P2, dentro del plan 002. — fuente: usuario (2026-12-09)
- Se sincroniza con Jira como historia del epic NOISY-15, que se reabre. — fuente: usuario (2026-12-09)
- La app ya tiene tema claro y oscuro (`AppTheme.light()` y `AppTheme.dark()`) y hoy sigue al sistema. — fuente: `lib/app/app.dart`
- El paisaje del Zorrito elige día o noche con el brillo del `Theme` (HU-03), así que sigue al modo elegido sin cambios. — fuente: `lib/ui/fox/widgets/fox_view.dart`
- "Restablecer ajustes" devuelve todos los ajustes a sus valores por defecto. — fuente: `SettingsRepository.reset()`
- Buenas prácticas: las mismas del plan. — fuente: usuario (2026-12-09)

## Buenas prácticas exigidas
- Tests: Test-First (`test-first`).
  - Unit tests: valor por defecto, lectura tolerante y guardado del nuevo ajuste en `AppSettings`; el setter del `SettingsViewModel`.
  - Widget tests: la sección (título, tres opciones, selección, Semantics, teclado, 200 %, compacto y expandido) y el `themeMode` de la app según el valor, incluido "Sistema" con el brillo del sistema.
  - Integration test: elegir "Oscuro", reiniciar y abrir en oscuro.
- Diseño: `flutter-architecture` (el valor vive en `AppSettings`; la app lo traduce a `ThemeMode`). Reutilizar el patrón de `LanguagePicker`. SOLID, KISS, YAGNI.
- Accesibilidad: WCAG 2.1 AA, movimiento reducido y ≤ 3 destellos por segundo.
- Privacidad: el valor va con los demás ajustes; sin red ni disco nuevos.
- i18n: textos ES/EN.
- Documentación: README (ajustes) y `specs/` (tabla de ajustes y diseño de la HU).

## Definition of Done
- [ ] Todos los criterios Given/When/Then pasan con tests automatizados
- [ ] Capturas en el PR: la sección en claro y en oscuro, compacto y expandido
- [ ] Textos ES/EN
- [ ] Buenas prácticas cumplidas y revisadas (`reviewer-agent`); CI en verde
- [ ] Documentación actualizada

## Fuera de alcance
- Un botón rápido de claro/oscuro en la pantalla principal: si los docentes cambian de modo a menudo durante la clase.
- Cambio automático según la hora del día: el sistema ya lo ofrece con "Sistema".
- Más apariencias (alto contraste propio, colores de acento): si se piden.
- El color de la pantalla de carga nativa o web antes de que arranque Flutter: sigue al sistema; solo si se nota un destello al abrir.

## Handoff
`architect-agent` debe decidir:
- El nombre y la clave del ajuste (p. ej. un enum en `lib/domain/models/` con clave `nc.*`) y cómo se pasa a `MaterialApp.themeMode` en `App`.
- Si la transición usa la animación de tema de `MaterialApp` tal cual o un token propio.
