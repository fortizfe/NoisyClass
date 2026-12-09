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

## HU-03 · Fondo kawaii de montañas con sol

- **Dónde:** `FoxView` dibuja el zorro dentro de una **ventana con esquinas redondeadas** (`AppRadii.panel`) y el
  margen de la franja del medidor (`screenCompact` / `screenExpanded`), sobre el paisaje (decisión del usuario).
  El zorro y el paisaje comparten el rectángulo: el suelo del zorro es el borde inferior de la pradera.
- **Composición (dominio puro):** `LandscapeLayout.of(w, h)` elige la escena ancha (800 × 450) o la alta
  (360 × 640) y la escala con un único factor a la altura del área (sin deformar): montañas, nieve y pradera siempre
  enteras. Si el área es más ancha, se repiten copias una al lado de otra, centradas (las colinas empiezan y acaban a
  la misma altura y se pintan capa a capa, sin costuras); si es más estrecha, solo se recortan los lados. El sol o la luna, las nubes y las estrellas van en coordenadas del área (arriba a la derecha el sol, con su
  halo): nunca quedan cortados.
- **Colores:** `LandscapePalette` (día y noche, `lerp`) y `FoxLandscapeColors` en `lib/ui/core/theme/`, los del
  boceto aprobado. Tests: el pelaje del zorro es más saturado que montañas y pradera, la luna es lo más claro de la
  noche, y el texto sobre el cristal del aviso cumple 4,5:1 (el icono rojo, 3:1) sobre cualquier color del fondo.
- **Día ↔ noche:** el brillo del `Theme` (que `MaterialApp` cambia a mitad de su propia transición: el fundido del
  paisaje empieza unos 100 ms tarde, sin destellos). Un `TweenAnimationBuilder` funde los colores en
  `MotionTokens.landscapeFade` (300 ms); el cambio hacia o desde el Zorrito usa el fundido de temas de HU-08.
- **Rendimiento:** el paisaje está en su propio `RepaintBoundary` y no escucha los frames del zorro.
- **Miniatura del selector:** `FoxPreviewPainter(palette:)` pinta el paisaje y el zorro encima.
- **Accesibilidad:** dentro del `ExcludeSemantics` del zorro: no añade nodos.

## HU-04 · Fondo con vida

- **Estado del cielo (dominio puro):** `FoxSky` deriva del `FoxActivity` del zorro, sin reglas propias:
  - cara (`SkyMood`): sonríe al pasear o en una gracia, triste cuando el zorro está triste, ojos cerrados cuando
    duerme;
  - noche (0–1): sube mientras duerme y baja al despertar, desde donde esté;
  - nubes: `cloudShift`, la parte (0–1) de un viaje de lado a lado.
  Cada cara tiene un peso que va hacia 0 o 1 en `MotionTokens.skyFace` (400 ms); la noche, en `skyNight` (3 s).
  Sin "Fondo animado" o con movimiento reducido, vuelve a un día sonriente con los mismos cambios suaves y las nubes
  se quedan donde están. `settle` lo coloca sin transición cuando el zorro aparece en pantalla.
- **Ajuste:** `AppSettings.animatedBackground` (`nc.animatedBackground`, `true` por defecto). Interruptor en la
  sección Animación, solo con el Zorrito (como el tamaño).
- **ViewModel:** `FoxViewModel` avanza el cielo en cada frame del zorro. Las nubes van a `cloudDriftShare` (1/10)
  de la velocidad del paseo. Expone `skyFrame` (avisa cuando el cielo cambió) y `nightFrame` (solo cuando la noche
  se mueve).
- **Capas:** `LandscapePainter` pinta una o varias `LandscapeLayer` (cielo con estrellas y nubes, colinas, sol).
  `FoxView` usa tres `CustomPaint`, cada uno en su `RepaintBoundary`: el cielo y el sol repintan con `skyFrame`;
  las colinas, con `nightFrame`. Con el fondo quieto, nada se repinta.
- **Noche al dormir:** la paleta del tema se mezcla con la de noche según la noche del cielo (con `easeInOut`). En
  modo oscuro ya es de noche y no cambia. En modo claro llega al 80 % de la noche (`FoxLandscapeColors.sleepNight`):
  con la noche completa, el texto secundario del aviso de micro perdido (que sale justo cuando el zorro duerme por un
  error) quedaba a 4,35:1 sobre el cristal claro. Al 80 % cumple 4,5:1 en toda la transición (test).
- **Caras:** una sola cara cuyos ojos, cejas y boca se interpolan con los pesos: el cambio es un morph suave, sin
  destellos.

## HU-05 · Elegir modo claro u oscuro

- **Ajuste:** `AppThemeMode { system, light, dark }` en `lib/domain/models/app_theme_mode.dart` (Dart puro, sin
  depender de `ThemeMode` de Flutter). `AppSettings.themeMode` se guarda en `nc.themeMode` (por defecto `system`);
  la lectura es tolerante, como los demás enums.
- **App:** el `Selector` de `App` añade `themeMode` y lo traduce a `MaterialApp.themeMode`. La transición es la
  animación de tema de `MaterialApp` (un fundido de colores breve, sin destellos), sin token propio.
- **Ajustes:** `AppearancePicker`, con el mismo patrón que `LanguagePicker` (`RadioGroup` y `RadioListTile`,
  Material en todas las plataformas por contraste), colocado justo antes de "Idioma". `SettingsViewModel.setThemeMode`.
- **Zorrito:** sin cambios. `FoxView` ya elige día o noche según el brillo del `Theme`.

