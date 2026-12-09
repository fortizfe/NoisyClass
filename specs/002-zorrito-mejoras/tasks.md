# Mejoras del tema Zorrito — Tareas

## HU-01 — Zorrito como tema por defecto
- [x] **T01.1 Tests** `settings_repository_test.dart` (migración única) y `app_settings_test.dart` (valor por defecto).
- [x] **T01.2 Impl.** `AppSettings.themeId = fox`; migración y marca en `SettingsRepository.load()`/`reset()`.
- [x] **T01.3** Tests existentes con las bolas explícitas (`test/helpers/ball_settings.dart`).
- [x] **T01.4 Integration** `settings_persistence_test.dart`: primer arranque con el zorro.
- [x] **T01.5** `specs/001-noisyclass-v1/plan.md` (tabla de ajustes) y este plan.
- [ ] **T01.6 (manual)** Web y macOS: instalación limpia → zorro; con otro tema guardado → zorro una vez y luego se respeta.

## HU-02 — Tamaño del zorrito configurable
- [x] **T02.1 Tests** `fox_height_test.dart`, `app_settings_test.dart`, `fox_view_model_test.dart`, `settings_view_model_test.dart`.
- [x] **T02.2 Impl.** `AppSettings.foxSize`; `lib/domain/fox/fox_height.dart`; `FoxViewModel` con `SettingsRepository`; `AppSpacing.foxMinHeight = 80`.
- [x] **T02.3 Tests** `theme_picker_test.dart` (fila del slider).
- [x] **T02.4 Impl.** Fila en `animation_settings_section.dart`; `setFoxSize`; ARB ES/EN.
- [x] **T02.5 Integration** `settings_persistence_test.dart` (tamaño que sobrevive al reinicio).
- [ ] **T02.6 (manual)** Capturas al 20/30/60 % (compacto y expandido) y fps en profile al 60 % para el PR.

## HU-03 — Fondo kawaii de montañas con sol
_Pendiente de diseño y boceto._

## HU-04 — Fondo con vida
_Pendiente de diseño (tras HU-03)._
