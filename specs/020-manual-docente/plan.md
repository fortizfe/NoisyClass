# Plan 020 — Manual del docente: diseño técnico

HU: `.hu/020-manual-docente/HU-01-manual-del-docente.md` · Jira: NOISY-82
(épica NOISY-81). Pantalla, textos y accesibilidad: `design.md`. Tareas:
`tasks.md`.

## Resumen
Una pantalla nueva, `ManualScreen`, se abre con `showManual(context)`, que
empuja una ruta de página (`ManualRoute`) en el `Navigator` de la app. No hay
router: la ruta se apila sobre la vista inicial o sobre Ajustes, y al cerrarla
se vuelve a donde estabas con el foco donde estaba. El texto son cadenas
ARB (ES/EN). Una función pura, `manualSections`, las agrupa en secciones y
pasos (texto con icono opcional) y añade los pasos del permiso de la
plataforma reutilizando `permissionInstructions`. Hay dos puntos de entrada:
un `TextActionButton` en `StartBody`, y
`ManualSettingsSection` («Ayuda» › «Manual de uso») al final de
`SettingsPanel`, antes de `ResetSettingsButton`.

## Respuestas al Handoff de la HU
| Pregunta | Decisión |
|---|---|
| Cómo se abre sin router | `Navigator.of(context).push(ManualRoute(...))`. `ManualRoute` extiende `MaterialPageRoute` para conservar la transición de cada plataforma, incluido el gesto atrás de iOS y macOS y el atrás de Android, y pone la duración a cero con movimiento reducido. Desde Ajustes la ruta se apila sobre la hoja o el panel lateral (el mismo `Navigator` raíz), así que al cerrarla Ajustes sigue abierto tal como estaba. El `FocusScope` de la ruta de abajo recupera su último foco al volver, sin código extra; lo cubre un test. |
| Dónde vive el texto | **Cadenas en `lib/l10n/*.arb`**: `manualTitle`, `manualOpen`, `manualHelpSection`, `manualIndexTitle` y, por sección, `manual<Seccion>Title` + `manual<Seccion><N>` (un párrafo o paso por clave). Así gen-l10n garantiza que ES y EN tienen las mismas claves, el idioma sigue a la app y no hace falta ninguna dependencia. |
| Modelo de secciones | `ManualSection(title, steps)` y `ManualStep(text, {icon})`, inmutables, en `lib/ui/manual/`. Los arma `manualSections(l10n, platform:, isWeb:)`. Añadir una sección es añadir un elemento a esa lista y sus claves ARB, sin tocar las demás. |
| Cómo salta el índice | Una `GlobalKey` por sección en el estado de `ManualScreen`. Al tocar una entrada se llama a `Scrollable.ensureVisible(alignment: 0)` (`MotionTokens.fade` o `Duration.zero` con movimiento reducido) y se anuncia el título con `SemanticsService.sendAnnouncement`, igual que hace `AnnounceOnChange`. |
| Controles que no existen en todas las plataformas | Lo decide el texto (`design.md` §3): «si no ves el botón, tu dispositivo no lo permite» para pantalla completa y una frase para iOS en «Elegir el micro». En «Problemas frecuentes», el caso «navegador no compatible» solo sale en web. |
| Esc | Un `CallbackShortcuts` con Esc → `Navigator.maybePop` y un `Focus(autofocus)` que, como en `FullscreenShortcuts`, recibe las teclas cuando ningún control tiene el foco. Como la ruta tiene su propio ámbito de foco, Esc no llega a la pantalla principal (ahí saldría de pantalla completa). |

## Ficheros
Nuevos (una clase por fichero):
| Fichero | Qué |
|---|---|
| `lib/ui/manual/manual_step.dart` | `ManualStep`: texto + `IconData?` |
| `lib/ui/manual/manual_section.dart` | `ManualSection`: título + pasos |
| `lib/ui/manual/manual_sections.dart` | función `manualSections(...)` → `List<ManualSection>` |
| `lib/ui/manual/widgets/manual_route.dart` | `ManualRoute<T>`: `MaterialPageRoute` sin animación con movimiento reducido |
| `lib/ui/manual/widgets/show_manual.dart` | función `showManual(context)` |
| `lib/ui/manual/widgets/manual_screen.dart` | `ManualScreen`: barra de título, índice, secciones, Esc, columna de lectura |
| `lib/ui/manual/widgets/manual_section_view.dart` | `ManualSectionView`: encabezado + pasos (icono decorativo) |
| `lib/ui/settings/widgets/manual_settings_section.dart` | `ManualSettingsSection`: sección «Ayuda» con la fila «Manual de uso» |
| `lib/ui/core/widgets/text_action_button.dart` | `TextActionButton`: botón de texto sin fondo, compartido con «Restablecer ajustes» (review de la PR #62) |
| `lib/ui/core/widgets/chevron_row.dart` | `ChevronRow`: fila con icono opcional, título y flecha, compartida por el índice y la fila «Manual de uso» (review de la PR #62) |
| `lib/ui/core/widgets/large_title_bar.dart` | `LargeTitleBar`: título grande + «Cerrar», extraído de `SettingsPanel` para usarlo en los dos sitios |

Cambian:
- `lib/ui/settings/widgets/settings_panel.dart`: usa `LargeTitleBar` y añade
  `ManualSettingsSection` antes de `ResetSettingsButton`.
- `lib/ui/settings/widgets/reset_settings_button.dart`: dibuja su texto con
  `TextActionButton`.
- `lib/ui/start/widgets/start_body.dart`: `TextActionButton` bajo «Empezar a
  escuchar» y bajo `PermissionMessage`.
- `lib/ui/core/theme/app_spacing.dart`: `manualMaxWidth = 680` (columna de
  lectura, ~70 caracteres con `bodyLarge`).
- `lib/l10n/app_es.arb`, `lib/l10n/app_en.arb`: los textos.
- `README.md`: una línea sobre el manual en la sección de uso.

## Capas
Solo UI: no hay estado ni datos. Ni ViewModel ni repositorio, porque el
manual no tiene estado de negocio (YAGNI). `manualSections` vive en
`lib/ui/manual/` porque depende de `AppLocalizations` e `IconData`; no es
dominio. Importa `permissionInstructions` de `lib/ui/start/widgets/`.
`ponytail:` si un tercer sitio lo usa, se mueve a `lib/ui/core/`.

## Tests (test-first)
| Capa | Fichero | Cubre |
|---|---|---|
| unit | `test/ui/manual/manual_sections_test.dart` | 11 secciones en orden, ninguna vacía; pasos de permiso según la plataforma o web; «navegador no compatible» solo en web |
| widget | `test/ui/manual/manual_screen_test.dart` | título y Cerrar fijos; Cerrar, Esc y atrás cierran; el índice salta (sección visible tras tocar) y anuncia; encabezados en Semantics; iconos excluidos de Semantics; compacto con márgenes, expandido ≤ `manualMaxWidth`; texto al 200 % sin desbordes; orden de Tab; ES y EN |
| widget | `test/ui/manual/manual_route_test.dart` | duración cero con movimiento reducido |
| widget | `test/ui/start/start_screen_test.dart` (+) | enlace en reposo y con permiso denegado; abre el manual; al cerrar, el foco vuelve al enlace |
| widget | `test/ui/settings/settings_panel_test.dart` (+) | «Manual de uso» justo antes de «Restablecer ajustes»; abre el manual; al cerrar Ajustes sigue abierto con el foco en la fila |
| integration | `integration_test/` (el flujo existente de la vista inicial) | abrir el manual desde la vista inicial y cerrarlo |

## Alternativas rechazadas
- Markdown en assets con `flutter_markdown`: añade una dependencia y un
  parser para ~60 párrafos.
- Un único texto largo por sección con `\n\n`: no deja poner un icono por
  paso.
- Hoja o panel lateral como Ajustes: el usuario eligió pantalla completa.
- `PageRouteBuilder` con fundido: pierde el gesto atrás de iOS.
- `ExpansionTile` por sección: el usuario eligió un índice que salta.
- Página web con `url_launcher`: rompe la regla de no usar red; el usuario
  eligió pantalla en la app.

## Fuera de alcance (técnico)
- Atrás del navegador en web: sin router, la historia del navegador no
  cierra el manual; los cierres son «Cerrar» y Esc. Entraría con un router.
- Enlaces profundos al manual o a una sección.
