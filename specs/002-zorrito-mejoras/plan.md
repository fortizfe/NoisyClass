# Mejoras del tema Zorrito — Diseño técnico

HUs: [.hu/002-zorrito-mejoras/](../../.hu/002-zorrito-mejoras/README.md). Parte del diseño de
[specs/001-noisyclass-v1/](../001-noisyclass-v1/plan.md): capas, tokens, ajustes y tema Zorrito (§HU-13).

## HU-01 · Zorrito como tema por defecto

- `AppSettings.themeId` vale por defecto `BallThemeId.fox`. Las instalaciones nuevas, "Restablecer ajustes" y un
  `nc.themeId` desconocido o dañado dan el zorro.
- **Migración única** en `SettingsRepository.load()` (capa de datos; la UI no sabe nada):
  - Clave nueva `nc.foxDefaultApplied` (bool), en la `allowList` junto a las de `AppSettings` pero fuera de
    `AppSettings` (no es un ajuste).
  - Si no vale `true`: el tema pasa a `fox` (se escribe solo `nc.themeId` si cambia; el resto de claves no se toca)
    y después se escribe la marca, **solo si el tema se pudo guardar** (si no, el siguiente arranque lo reintenta).
  - Si la marca no se puede escribir, `_guard` lo reporta a `FlutterError` sin romper el arranque. El zorro queda
    para la sesión y la migración se repite en el siguiente arranque.
  - `reset()` borra las claves `nc.*` (marca incluida) y vuelve a escribir la marca, para que el tema elegido
    después del restablecimiento no se pierda en el siguiente arranque.
- KISS: una marca, sin un sistema genérico de versiones de esquema. Una migración futura sería otra clave.
- **Tests:**
  - `test/data/repositories/settings_repository_test.dart`, grupo "the fox becomes the theme, once":
    instalación nueva, otro tema guardado, zorro ya guardado, tema desconocido, arranques repetidos, reset,
    marca que no se puede escribir y tema que no se puede escribir.
  - `test/ui/settings/theme_picker_test.dart`: en una instalación nueva el selector marca y anuncia el Zorrito.
  - `integration_test/settings_persistence_test.dart`: primer arranque con el zorro; después de elegir bolas, se
    respetan al reiniciar.
- **Tests existentes:** el zorro nunca se queda quieto (`pumpAndSettle` no termina). Los tests que no son del zorro
  usan `test/helpers/ball_settings.dart` (`ballDefaults`, `ballSettingsRepository()`) para seguir con las bolas.
  Los que leen el almacenamiento del dispositivo parten de un dispositivo ya migrado.
