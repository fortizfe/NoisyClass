# Asset licences

Every bundled font, sound and image, with its source, licence and the date it was
obtained. Nothing is taken from bouncyballs.org.

**GPL-3.0 compatibility (checked 2026-11-30):** the project is GPL-3.0 ([`LICENSE`](LICENSE)); every Dart/Flutter dependency in `pubspec.lock`, direct and transitive, is BSD-3, MIT or Apache-2.0 (all GPL-3.0 compatible), Roboto is OFL 1.1 (fonts may be bundled with software under any licence) and the planned sounds are CC0 1.0 (public domain).

## Fonts

### Roboto 400 / 500 / 600 / 700 / 800 (`assets/fonts/`)
Bundled only so that Flutter web never requests fonts from Google (native
platforms use the system font).

- Author: The Roboto Project Authors (Google).
- Licence: SIL Open Font License 1.1, no Reserved Font Name. Full text:
  [`assets/fonts/OFL.txt`](assets/fonts/OFL.txt) (copied from
  https://github.com/googlefonts/roboto-3-classic/blob/main/OFL.txt).
- Source: official release **Roboto v3.016** of the `googlefonts/roboto-3-classic`
  repository, https://github.com/googlefonts/roboto-3-classic/releases/tag/v3.016 —
  file https://github.com/googlefonts/roboto-3-classic/releases/download/v3.016/Roboto_v3.016.zip
  (SHA-256 `1653dbe12f248da8fb0b9920db7b9496cd677ed3981154f6f15285c8bd4e334f`).
- Downloaded: 2026-11-29 (400, 500, 600, 700); 800 added on 2026-11-30 from the same zip (same SHA-256).

| File | Origin in the zip | Modified | SHA-256 |
|---|---|---|---|
| `Roboto-Regular.ttf` (400) | `web/static/Roboto-Regular.ttf` | no | `a6ec0ffaad7339c18c90c6a9728465e9003ae725a8769401af356a8afe523690` |
| `Roboto-Medium.ttf` (500) | `web/static/Roboto-Medium.ttf` | no | `71f5e045584ffccfe28e89abc8b4d91841c824c9c9a8379009ef6711f22b462d` |
| `Roboto-Bold.ttf` (700) | `web/static/Roboto-Bold.ttf` | no | `07ee011e62fd0dd0639f730fe20f6a49e325ecc1110134fadfb0062acdee3772` |
| `Roboto-SemiBold.ttf` (600) | instance of `web/split/Roboto[wdth,wght].ttf` | yes (see below) | `bbd166cb21015b44da6ae48aef49bc0fc4e039036c5679ea39ceaf40d84a4bbe` |
| `Roboto-ExtraBold.ttf` (800) | instance of `web/split/Roboto[wdth,wght].ttf` | yes (see below) | `ca583f46c2f7d284980a98bf928955f2d8d7d77ba9f35adba5ac02d72bb86afd` |

**Modification (SemiBold, ExtraBold).** The release ships no static SemiBold (600)
or ExtraBold (800) (its static weights are Thin, Light, Regular, Medium, Bold and
Black), and Google Fonts only publishes Roboto as a variable font. Both are static
instances of the variable font from the same release (SHA-256
`8a47e36419b7f549f7cbb1150223bd9d3de2e535dc9233f2120dd1932cda9d93`; no outlines
edited), made with fontTools 4.69.1:

```bash
fonttools varLib.instancer 'web/split/Roboto[wdth,wght].ttf' wght=600 wdth=100 \
  --update-name-table --static -o Roboto-SemiBold.ttf
fonttools varLib.instancer 'web/split/Roboto[wdth,wght].ttf' wght=800 wdth=100 \
  --update-name-table --static -o Roboto-ExtraBold.ttf
```

Allowed by OFL 1.1 (modified versions may be redistributed under the same
licence; Roboto declares no Reserved Font Name).

## Images

### App icon (`assets/icon/`)
- Author: NoisyClass project (own work, design.md section 6), drawn in code by
  [`tool/generate_app_icon.dart`](tool/generate_app_icon.dart). No third-party art.
- Licence: GPL-3.0 (same licence as the repository, see [`LICENSE`](LICENSE)).
- Created: 2026-11-29. Platform icons are generated from it with
  `flutter_launcher_icons` (dev dependency, MIT).

### Ball art, theme "Coloured balls" (no files: drawn at run time)
- Author: NoisyClass project (own work, design.md section 5), drawn in code
  by [`lib/ui/playground/skins/color_ball_skin.dart`](lib/ui/playground/skins/color_ball_skin.dart)
  with the palette of `AppColors.ballPalette` (system tones of design.md
  section 2.2). No third-party art and nothing from bouncyballs.org.
- Licence: GPL-3.0 (same licence as the repository, see [`LICENSE`](LICENSE)).
- Created: 2026-11-30.

<!-- HU-03 -->
### Angry look of the balls, all themes (no files: drawn at run time)
- Author: NoisyClass project (own work, design.md section 5: frowning brows as
  the angry look shared by every theme; on the coloured balls, also dot eyes
  and a mouth curved down), drawn in code by
  [`lib/ui/playground/skins/angry_brows.dart`](lib/ui/playground/skins/angry_brows.dart)
  and [`lib/ui/playground/skins/color_ball_skin.dart`](lib/ui/playground/skins/color_ball_skin.dart)
  with the ink colour `AppColors.ballInk`. No third-party art and nothing from
  bouncyballs.org.
- Licence: GPL-3.0 (same licence as the repository, see [`LICENSE`](LICENSE)).
- Created: 2026-11-30.
<!-- /HU-03 -->
