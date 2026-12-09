# Plan 004 — Elefantito kawaii y N mascotas: diseño técnico

HUs: `.hu/004-elefantito/` · Jira: épica NOISY-24.

## HU-01 — Selector de temas en dos grupos (NOISY-25)

- `ThemePicker` (`lib/ui/settings/widgets/theme_picker.dart`) sigue con el
  título «Tema» y ahora pinta dos `ThemeGroup`: primero «Mascotas»
  (`settingsThemePets`) y después «Bolas» (`settingsThemeBalls`).
- `ThemeGroup` (`lib/ui/settings/widgets/theme_group.dart`, nuevo): el título
  en `titleSmall`, con `Semantics(header: true)` y sin foco, y debajo sus
  tarjetas, dos por fila. El `Wrap` con `LayoutBuilder` pasa del selector al
  grupo, sin cambios.
- Las tarjetas de mascota siguen escritas a mano en el selector (zorro y
  conejo). La HU-02 las sacará del registro de mascotas, de modo que el
  selector no se toque con cada mascota nueva.
- Sin cambios de datos ni de ajustes guardados.

Tests: `theme_picker_test.dart` (grupos, encabezados, orden ES/EN, Tab de la
última mascota a la primera bola, 200 % en compacto y expandido, guías de
accesibilidad en claro y oscuro) y `settings_panel_test.dart` (orden de Tab
completo).

## HU-02 — Tema Elefantito y registro de mascotas (NOISY-26)
Pendiente de diseño.

## HU-03 — Sabana con charca (NOISY-27)
Pendiente de diseño.
