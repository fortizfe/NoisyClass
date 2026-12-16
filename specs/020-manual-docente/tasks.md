# Plan 020 — Tareas (HU-01, NOISY-82)

Rama: `hu-020-01-manual-docente-NOISY-82` · PR: `feat(manual): the teacher's user guide, linked from the start screen and settings (plan 020 HU-01, NOISY-82)`

0. **Boceto aprobado** (pantalla compacta y expandida, clara y oscura, los dos enlaces y el texto ES de `design.md` §3). — `flutter-design`
1. **Textos ES/EN** en `lib/l10n/*.arb`, según `design.md` §3 (EN traducido con el mismo tono). — `user-docs`
2. **Test → `ManualStep`, `ManualSection`, `manualSections`** (orden, plataforma, solo web). — `flutter-architecture`, `test-first`
3. **Test → `ManualRoute` + `showManual`** (sin animación con movimiento reducido). — `flutter-architecture`, `test-first`
4. **Test → `LargeTitleBar`** extraída de `SettingsPanel` (los tests de Ajustes siguen en verde). — `flutter-design`, `test-first`
5. **Test → `ManualSectionView` y `ManualScreen`** (Cerrar, Esc, atrás, índice, Semantics, layouts, 200 %, foco), con el token `manualMaxWidth`. — `flutter-design`, `test-first`
6. **Test → enlace al manual en `StartBody`** (reposo y permiso denegado; el foco vuelve). — `flutter-design`, `test-first`
7. **Test → `ManualSettingsSection` en `SettingsPanel`** (antes de Restablecer; Ajustes sigue abierto y el foco vuelve). — `flutter-design`, `test-first`
8. **integration_test**: abrir el manual desde la vista inicial y cerrarlo. — `test-first`
9. **README** (una línea en la sección de uso) y gates: format, analyze, tests con cobertura ≥ 80 % y los greps de red y disco. — `flutter-platforms`
