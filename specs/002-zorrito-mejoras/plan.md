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

## HU-02 · Tamaño del zorrito configurable

- **Ajuste** `AppSettings.foxSize` (double, `nc.foxSize`): 0,20–0,60 en pasos de 0,05, por defecto 0,30. La
  lectura es tolerante campo a campo. Los pasos se redondean dividiendo por los pasos por unidad
  (`n / (1 / step)`), para que 0,45 sea exactamente el double 0,45 (con `n × 0,05` no lo es). Se aplica también a
  `_step` de `SettingsViewModel`.
- **Cálculo en Dart puro:** `lib/domain/fox/fox_height.dart`, función `foxHeight(...)`.
  - Pedido: `max(alto del área × share, mínimo)`.
  - Lo que cabe: `min(alto / (1 + salto más alto), ancho / aspectRatio)`.
  - Resultado: `min(pedido, lo que cabe)`. El área gana al mínimo.
- **Tokens:** desaparecen `AppSpacing.foxHeightShare` y `foxMaxHeight`; `foxMinHeight` pasa de 120 a 80.
- **FoxViewModel** recibe el `SettingsRepository` y lee `foxSize` en cada frame, así que el slider en movimiento
  (`preview`) redimensiona el zorro al momento sin reconstruir widgets.
  - El recorrido ya era relativo (`_brain.x` ∈ 0–1), así que un cambio de tamaño lo mantiene dentro del área y
    no interrumpe el estado.
  - La velocidad del paseo y los saltos ya escalaban con el alto del zorro. Para que un zorro grande en un área
    estrecha no se dé la vuelta varias veces por segundo, la velocidad relativa se calcula como
    `velocidad / max(recorrido, ancho del zorro)`: cruzar el recorrido tarda al menos lo que tarda en andar su
    propio ancho.
- `SettingsSliderRow` recibe `step` (por defecto 1) en lugar de `divisions`. Las divisiones se calculan en un único
  sitio.
- **UI:** `AnimationSettingsSection` muestra `SettingsSliderRow` "Tamaño del zorrito" / "Fox size" solo con el
  Zorrito, debajo del selector, en el sitio de las filas de bolas. El valor cambia en vivo al arrastrar y se
  guarda al soltar, como "Sensibilidad".
- **Tests:**
  - `test/domain/fox/fox_height_test.dart`.
  - `app_settings_test.dart`: rango, paso y lectura tolerante.
  - `fox_view_model_test.dart`: sigue al ajuste y a `preview`; el salto cabe; cambio de tamaño paseando.
  - `settings_view_model_test.dart`: rango y paso; guardar al soltar.
  - `theme_picker_test.dart`: fila con el zorro, Semantics, teclado, ES, oculta con bolas y texto al 200 %.
  - `integration_test/settings_persistence_test.dart`: cambiar el tamaño en el panel, ver crecer al zorro y
    reiniciar.
