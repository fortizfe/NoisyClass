# HU-01 — Zorrito como tema por defecto
Plan: [README](README.md) · Jira: [NOISY-16](https://fortizfe.atlassian.net/browse/NOISY-16) · Prioridad: P1 · Labels: temas, ajustes
Clientes: web, macOS, Windows, Linux, Android, iOS

## Contexto y valor
El zorrito es el tema que mejor entienden los niños: un personaje que está
contento con calma y triste con ruido. Si es lo primero que ve el grupo al
abrir NoisyClass, el docente no tiene que descubrirlo en ajustes. Hoy el tema
por defecto es "Bolas de colores" (`AppSettings.themeId = BallThemeId.colorBalls`).

## Historias
- Como docente que abre NoisyClass por primera vez, quiero ver al zorrito sin
  tocar ajustes, para empezar a usar la app en clase en segundos.
- Como docente que ya usaba NoisyClass, quiero encontrarme el zorrito una vez
  tras actualizar, para conocer la nueva experiencia principal. Si prefiero
  otro tema, quiero que mi elección se respete a partir de ahí.

## Criterios de aceptación

### Instalación nueva
- **Dado** un dispositivo sin ajustes guardados, **cuando** abro la app y
  empiezo a escuchar, **entonces** el área de juego muestra el tema Zorrito.
- **Dado** un dispositivo sin ajustes guardados, **cuando** abro ajustes,
  **entonces** el selector de temas tiene "Zorrito" / "Little fox"
  seleccionado, y las filas "Sensibilidad" y "Número de bolas" no se ven
  (como ya pasa con el zorro, HU-13).
- **Dado** el Zorrito por defecto, **cuando** elijo otro tema y reinicio la
  app, **entonces** se abre con el tema que elegí.

### Usuarios que ya tenían la app (migración única)
- **Dado** un dispositivo con otro tema guardado (bolas, caras, números, ojos
  o burbujas) que nunca ha pasado por esta migración, **cuando** abro la app
  actualizada, **entonces** el tema pasa a ser Zorrito y queda guardado.
- **Dado** esa misma migración, **cuando** ocurre, **entonces** los demás
  ajustes guardados (umbral, sensibilidad, número de bolas, micrófono, aviso,
  sonido, tiempos, movimiento reducido, idioma) no cambian.
- **Dado** un dispositivo ya migrado, **cuando** elijo otro tema y vuelvo a
  abrir la app (una o muchas veces), **entonces** se respeta el tema elegido:
  la migración nunca se repite.
- **Dado** un dispositivo con el Zorrito ya guardado, **cuando** abro la app
  actualizada, **entonces** sigue en Zorrito y la migración queda marcada como
  hecha.
- **Dado** unos ajustes guardados dañados o con un tema desconocido, **cuando**
  se leen, **entonces** el tema resultante es Zorrito (el valor por defecto
  nuevo) y el resto de campos sigue la regla tolerante actual (campo a campo).
- **Dado** que no se puede escribir la marca de migración (fallo al guardar),
  **cuando** abro la app, **entonces** la app funciona con Zorrito en esa
  sesión sin mostrar ningún error, y la migración se vuelve a intentar en el
  siguiente arranque.

### Restablecer ajustes
- **Dado** cualquier tema elegido, **cuando** pulso "Restablecer ajustes" y
  confirmo, **entonces** el tema vuelve a Zorrito, y el resto de valores vuelve
  a sus valores por defecto como hasta ahora.
- **Dado** un restablecimiento, **cuando** después elijo otro tema y reinicio,
  **entonces** se respeta ese tema (restablecer no reactiva la migración).

### Pantalla de inicio y otros elementos
- **Dado** la pantalla de inicio (permiso de micrófono), **cuando** el tema por
  defecto es Zorrito, **entonces** la pantalla de inicio no cambia en esta HU
  (su marca y las bolas decorativas siguen igual).

### Accesibilidad
- **Dado** un lector de pantalla en ajustes, **cuando** enfoco el selector de
  temas en una instalación nueva, **entonces** se anuncia "Zorrito" /
  "Little fox" como seleccionado.
- **Dado** el Zorrito por defecto, **cuando** el área de juego recibe el foco
  del lector, **entonces** se anuncia la etiqueta decorativa propia del tema
  (HU-13), no la de las bolas.

### Layouts
- **Dado** el layout compacto (< 840) y el expandido (≥ 840), **cuando** se
  abre la app por primera vez, **entonces** el zorrito aparece dentro del área
  de juego como en HU-13, en ambos.

## Dependencias
Bloqueada por: — (HU-13 del plan 001 ya está fusionada) · Bloquea a: —

## Decisiones confirmadas
- El valor por defecto del tema es Zorrito (`BallThemeId.fox`). — fuente: usuario (2026-12-09)
- Se aplica a instalaciones nuevas, a "Restablecer ajustes" y, **una sola vez**, a todos los usuarios actuales aunque tuvieran otro tema guardado. — fuente: usuario (2026-12-09)
- Después de la migración se respeta siempre el tema que elija el usuario. — fuente: usuario (2026-12-09)
- Hoy el valor por defecto es `colorBalls` y los ajustes se leen de forma tolerante, campo a campo. — fuente: `lib/domain/models/app_settings.dart`
- "Restablecer ajustes" existe con diálogo de confirmación. — fuente: `lib/ui/settings/view_models/settings_view_model.dart` (`reset()`), `reset_settings_button.dart`

## Buenas prácticas exigidas
- Tests: Test-First (`test-first`).
  - Unit tests: valor por defecto de `AppSettings` y regla de migración (sin marca, con marca, ya en Zorrito, ajustes dañados, fallo al guardar) con un almacén falso.
  - Widget test: el selector con Zorrito en una instalación nueva.
  - Integration test: primer arranque con el Zorrito.
  - Los tests existentes que asumían `colorBalls` por defecto se actualizan sin perder cobertura de los temas de bolas.
- Diseño: `flutter-architecture`. La migración vive en la capa de datos (repositorio de ajustes), no en la UI. KISS: una marca guardada, sin sistema genérico de versiones de esquema salvo que el architect lo justifique.
- Accesibilidad: WCAG 2.1 AA; sin cambios de UI fuera del valor por defecto.
- Privacidad y seguridad: la marca se guarda junto a los demás ajustes (sin ficheros nuevos ni red).
- Errores: un fallo al guardar la marca no rompe el arranque ni muestra errores al usuario.
- Documentación: README (tema por defecto), guía para docentes en `docs/` y `specs/` (tabla de ajustes).

## Definition of Done
- [ ] Todos los criterios Given/When/Then pasan con tests automatizados
- [ ] Probado a mano en web y macOS: instalación limpia → Zorrito; con otro tema guardado → Zorrito una vez y luego se respeta el elegido
- [ ] Buenas prácticas cumplidas y revisadas (`reviewer-agent`)
- [ ] CI en verde (format, analyze, cobertura ≥ 80 %, integration, build × 6)
- [ ] Documentación actualizada

## Fuera de alcance
- Cambiar la pantalla de inicio para que muestre el zorrito: si se quiere una identidad de marca con el zorro.
- Avisar al usuario de la migración (mensaje o novedad): si los docentes se despistan con el cambio.
- Un tema por defecto distinto según la plataforma, el idioma o el tamaño de pantalla.
- Volver a migrar en futuras versiones: cada migración futura sería otra HU.

## Handoff
`architect-agent` debe decidir:
- Dónde y cómo se guarda la marca de migración (clave nueva junto a `nc.*`) y en qué punto del arranque se aplica.
- Qué tests existentes cambian por el nuevo valor por defecto.
