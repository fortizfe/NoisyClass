# Asset licences

Every bundled font, sound and image, with its source, licence and the date it was
obtained. Nothing is taken from bouncyballs.org.

**GPL-3.0 compatibility (checked 2026-11-30):** the project is GPL-3.0 ([`LICENSE`](LICENSE)); every Dart/Flutter dependency in `pubspec.lock`, direct and transitive, is BSD-3, MIT or Apache-2.0 (all GPL-3.0 compatible), Roboto is OFL 1.1 (fonts may be bundled with software under any licence) and the sounds are CC0 1.0 (public domain).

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

<!-- HU-08 -->
### Ball art, themes "Faces", "Numbers" and "Eyes" (no files: drawn at run time)
- Author: NoisyClass project (own work, design.md section 5), drawn in code by
  [`lib/ui/playground/skins/face_ball_skin.dart`](lib/ui/playground/skins/face_ball_skin.dart)
  (with [`face_pens.dart`](lib/ui/playground/skins/face_pens.dart)),
  [`lib/ui/playground/skins/number_ball_skin.dart`](lib/ui/playground/skins/number_ball_skin.dart)
  and [`lib/ui/playground/skins/eye_ball_skin.dart`](lib/ui/playground/skins/eye_ball_skin.dart),
  with the colours of `BallArtColors` and `AppColors.ballPalette`. The faces
  and eyes are simple geometric shapes (circles, arcs, lines); no emoji font,
  icon set or third-party drawing is used or traced, and nothing comes from
  bouncyballs.org.
- The numerals of "Numbers" are text set at run time in the app's font: the
  platform's system font on native platforms (not bundled) and the bundled
  Roboto on the web (SIL OFL 1.1, see "Fonts" above).
- Licence: GPL-3.0 (same licence as the repository, see [`LICENSE`](LICENSE)).
- Created: 2026-12-01.
<!-- /HU-08 -->

<!-- plan 014, HU-01 -->
### Little fox art, pet sheet (`assets/pets/fox/`)
- Author: NoisyClass project (own work), drawn in code by
  [`tool/pets/fox/fox_sheet_art.dart`](tool/pets/fox/fox_sheet_art.dart)
  with the colours of `FoxSheetColors`, from the sketch the user approved
  on 2026-12-13: a kawaii orange fox in pure profile, built as a small 3D
  rig of balls and tapered capsules turned round its axis and projected,
  with a cream throat, lower face and tail tip, dark socks and one pink
  cheek; it trots, waves a paw, turns on the spot through every view, sits
  and wags its tail, and chases its tail. No image, font, icon set or
  third-party drawing is used or traced. It replaces the earlier sheet of
  plan 011, HU-03, which replaced the code-drawn art of plan 001, HU-13.
- Licence: GPL-3.0 (same licence as the repository, see [`LICENSE`](LICENSE)).
- Created: 2026-12-13.
<!-- /plan 014 -->

<!-- plan 002, HU-03 and HU-04 -->
### Mountain landscape of the fox (no files: drawn at run time)
- Author: NoisyClass project (own work), drawn in code by
  [`lib/ui/pet/widgets/landscape_painter.dart`](lib/ui/pet/widgets/landscape_painter.dart)
  with the colours of `FoxLandscapeColors`, from the sketches the user
  approved on 2026-12-09: a sky gradient, a sun and a moon with faces
  (smiling, sad, asleep), clouds, stars, round mountains with snow, hills and
  a meadow with flowers, made of simple shapes (circles, ovals, curves). No
  image, font, icon set, animation file or third-party drawing is used or
  traced.
- Licence: GPL-3.0 (same licence as the repository, see [`LICENSE`](LICENSE)).
- Created: 2026-12-09.
<!-- /plan 002 -->

<!-- plan 015, HU-01 -->
### Little bunny art, pet sheet (`assets/pets/bunny/`)
- Author: NoisyClass project (own work), drawn in code by
  [`tool/pets/bunny/bunny_sheet_art.dart`](tool/pets/bunny/bunny_sheet_art.dart)
  with the colours of `BunnySheetColors`, from the sketch the user approved
  on 2026-12-13: a kawaii cream bunny in pure profile, built as a small 3D
  rig of balls and tapered capsules (the shared rig of
  [`tool/pet_sheet/rig/`](tool/pet_sheet/rig/)) turned round its axis and
  projected: a big rump, a round muzzle growing out of the head, long pink
  ears in depth, short front legs, a teardrop thigh with a long foot, the
  far legs a shade darker, a white belly and cotton tail; it hops, waves a
  paw, does a binky turning through three-quarter, front and back views,
  washes its face, and wiggles its ears and nose. No image, font, icon set
  or third-party drawing is used or traced. It replaces the earlier sheet
  of plan 011, HU-04, which replaced the code-drawn art of plan 003, HU-01.
- Licence: GPL-3.0 (same licence as the repository, see [`LICENSE`](LICENSE)).
- Created: 2026-12-13.
<!-- /plan 015 -->

<!-- plan 003, HU-02 -->
### Carrot meadow of the bunny (no files: drawn at run time)
- Author: NoisyClass project (own work), drawn in code by
  [`lib/ui/bunny/widgets/meadow_scenery.dart`](lib/ui/bunny/widgets/meadow_scenery.dart)
  with the colours of `BunnyLandscapeColors`, from the sketch the user
  approved on 2026-12-09: soft green hills, a burrow, carrots, daisies, pink
  flowers and tufts of grass, made of simple shapes (curves, ovals,
  circles), under the sky of the fox's landscape. No image, font, icon set
  or third-party drawing is used or traced.
- Licence: GPL-3.0 (same licence as the repository, see [`LICENSE`](LICENSE)).
- Created: 2026-12-09.
<!-- /plan 003, HU-02 -->

<!-- plan 016, HU-01 -->
### Little elephant art, pet sheet (`assets/pets/elephant/`)
- Author: NoisyClass project (own work), drawn in code by
  [`tool/pets/elephant/elephant_sheet_art.dart`](tool/pets/elephant/elephant_sheet_art.dart)
  with the colours of `ElephantSheetColors`, from the sketch the user
  approved on 2026-12-13: a kawaii blue-grey elephant in pure profile, built
  as a small 3D rig of balls and tapered capsules turned and projected (a
  barrel body, a big head with its ringed trunk in one outline, flat fan
  ears, thick legs by pairs with toenails, a thin tail with its tuft); it
  walks slowly one foot at a time, waves its trunk, flaps its ears, rears up
  and trumpets. No image, font, icon set or third-party drawing is used or
  traced. It replaces the earlier sheet of plan 011, HU-05.
- Licence: GPL-3.0 (same licence as the repository, see [`LICENSE`](LICENSE)).
- Created: 2026-12-13.
<!-- /plan 016 -->

<!-- plan 004, HU-03 -->
### Savanna of the elephant (no files: drawn at run time)
- Author: NoisyClass project (own work), drawn in code by
  [`lib/ui/elephant/widgets/savanna_scenery.dart`](lib/ui/elephant/widgets/savanna_scenery.dart)
  with the colours of `ElephantLandscapeColors`, from the sketch the user
  approved on 2026-12-09: soft golden hills, flat-topped acacias, bushes,
  tufts of dry grass and a waterhole, made of simple shapes (curves, ovals,
  lines), under the sky of the fox's landscape. No image, font, icon set
  or third-party drawing is used or traced.
- Licence: GPL-3.0 (same licence as the repository, see [`LICENSE`](LICENSE)).
- Created: 2026-12-09.
<!-- /plan 004, HU-03 -->

<!-- plan 017, HU-01 -->
### Little panda art, pet sheet (`assets/pets/panda/`)
- Author: NoisyClass project (own work), drawn in code by
  [`tool/pets/panda/panda_sheet_art.dart`](tool/pets/panda/panda_sheet_art.dart)
  with the colours of `PandaSheetColors`, from the sketch the user approved
  on 2026-12-14: a kawaii white-and-black panda in pure profile, built as a
  small 3D rig of balls and tapered capsules turned and projected (a barrel
  body with the black shoulder band, a big head with a short soft muzzle in
  one outline, a button nose, one eye on its black patch, round ears in
  depth, thick black legs by pairs, a little white tail); it waddles, sits
  to wave, eats a bamboo cane, scratches its back standing up and yawns
  with a stretch. No image, font, icon set or third-party drawing is used
  or traced. It replaces the earlier sheet of plan 011, HU-06.
- Licence: GPL-3.0 (same licence as the repository, see [`LICENSE`](LICENSE)).
- Created: 2026-12-14.
<!-- /plan 017 -->

<!-- plan 008, HU-02 -->
### Bamboo forest of the panda (no files: drawn at run time)
- Author: NoisyClass project (own work), drawn in code by
  [`lib/ui/panda/widgets/bamboo_scenery.dart`](lib/ui/panda/widgets/bamboo_scenery.dart)
  with the colours of `PandaLandscapeColors`, from the sketch the user
  approved on 2026-12-11: soft green hills, bamboo canes with nodes and
  leaves, rocks and bushes, made of simple shapes (curves, ovals, rounded
  rectangles, lines), under the sky of the fox's landscape. No image, font,
  icon set or third-party drawing is used or traced.
- Licence: GPL-3.0 (same licence as the repository, see [`LICENSE`](LICENSE)).
- Created: 2026-12-11.
<!-- /plan 008, HU-02 -->

<!-- plan 018, HU-01 -->
### Kitten art, pet sheet (`assets/pets/kitten/`)
- Author: NoisyClass project (own work), drawn in code by
  [`tool/pets/kitten/kitten_sheet_art.dart`](tool/pets/kitten/kitten_sheet_art.dart)
  with the colours of `KittenSheetColors`, from the sketch the user approved
  on 2026-12-14: a kawaii orange tabby in pure profile, built as a small 3D
  rig of balls and tapered capsules turned and projected (a slender body
  with a cream chest and tabby stripes, a big head with a short muzzle in
  one outline, a pink nose, whiskers, one eye, pointed ears in depth,
  slender legs by pairs with a cat's haunch, a long round tail along a
  Bézier curve, and its own ball of yarn); it stalks, washes its face,
  kneads, bats its yarn and pounces. No image, font, icon set or
  third-party drawing is used or traced. It replaces the earlier sheet of
  plan 011, HU-07.
- Licence: GPL-3.0 (same licence as the repository, see [`LICENSE`](LICENSE)).
- Created: 2026-12-14.
<!-- /plan 018 -->

<!-- plan 009, HU-02 -->
### City rooftops of the kitten (no files: drawn at run time)
- Author: NoisyClass project (own work), drawn in code by
  [`lib/ui/kitten/widgets/rooftops_scenery.dart`](lib/ui/kitten/widgets/rooftops_scenery.dart)
  with the colours of `KittenLandscapeColors`, from the sketch the user
  approved on 2026-12-11: a far city, houses with windows and chimneys,
  tiled roofs and the top of a wall, made of simple shapes (rectangles,
  triangles, curves, lines), under the sky of the fox's landscape. No
  image, font, icon set or third-party drawing is used or traced.
- Licence: GPL-3.0 (same licence as the repository, see [`LICENSE`](LICENSE)).
- Created: 2026-12-11.
<!-- /plan 009, HU-02 -->

<!-- plan 010, HU-04 -->
### Polar ice floe of the penguin (no files: drawn at run time)
- Author: NoisyClass project (own work), drawn in code by
  [`lib/ui/penguin/widgets/ice_floe_scenery.dart`](lib/ui/penguin/widgets/ice_floe_scenery.dart)
  with the colours of `PenguinLandscapeColors`, from the sketch the user
  approved on 2026-12-12: snowy far and near peaks, a still sea with
  glints and icebergs, and an ice floe with cracks, made of simple shapes
  (polygons, rectangles, curves, lines), under the sky of the fox's
  landscape. No image, font, icon set or third-party drawing is used or
  traced.
- Licence: GPL-3.0 (same licence as the repository, see [`LICENSE`](LICENSE)).
- Created: 2026-12-12.
<!-- /plan 010, HU-04 -->

<!-- plan 019, HU-02 -->
### Snowy Christmas forest of the fawn (no files: drawn at run time)
- Author: NoisyClass project (own work), drawn in code by
  [`lib/ui/fawn/widgets/snowy_forest_scenery.dart`](lib/ui/fawn/widgets/snowy_forest_scenery.dart)
  and [`lib/ui/pet/widgets/snowfall.dart`](lib/ui/pet/widgets/snowfall.dart)
  with the colours of `FawnLandscapeColors`, from the sketch the user
  approved on 2026-12-16: two rows of snowy firs, a log cabin with a snowy
  roof, a Christmas tree with baubles, lights and a star, gifts, the snowy
  ground and round falling snowflakes, made of simple shapes (triangles,
  rectangles, circles, ovals, curves, lines), under the sky of the fox's
  landscape. No image, font, icon set or third-party drawing is used or
  traced.
- Licence: GPL-3.0 (same licence as the repository, see [`LICENSE`](LICENSE)).
- Created: 2026-12-16.
<!-- /plan 019, HU-02 -->

<!-- plan 021, HU-01 -->
### Little penguin art, pet sheet (`assets/pets/penguin/`)
- Author: NoisyClass project (own work), drawn in code by
  [`tool/pets/penguin/penguin_sheet_art.dart`](tool/pets/penguin/penguin_sheet_art.dart)
  with the colours of `PenguinSheetColors`, from the sketch the user
  approved on 2026-12-16: a cheerful kawaii penguin in pure profile, built
  on the shared 3D rig of balls and tapered capsules, with a very light
  slate back, a white belly and face, one eye, a pink cheek, a beak of two
  rounded orange mandibles in one outline with the head, flippers, orange
  webbed feet (the far flipper and foot a shade darker) and a little fish;
  it waddles, waves, slides on its belly, flaps and catches a fish. No
  image, font, icon set or third-party drawing is used or traced. It
  replaces the earlier sheet of plan 010, HU-03.
- Licence: GPL-3.0 (same licence as the repository, see [`LICENSE`](LICENSE)).
- Created: 2026-12-16.
<!-- /plan 021, HU-01 -->

<!-- plan 019, HU-01 -->
### Little fawn art, pet sheet (`assets/pets/fawn/`)
- Author: NoisyClass project (own work), drawn in code by
  [`tool/pets/fawn/fawn_sheet_art.dart`](tool/pets/fawn/fawn_sheet_art.dart)
  with the colours of `FawnSheetColors`, from the sketch the user approved
  on 2026-12-15: a happy kawaii fawn in pure profile with white spots, a
  cream belly, little forked antlers, a Santa hat with a pompom and a tiny
  bell, and holly on its near antler, built on the shared 3D rig of
  `tool/pet_sheet/rig/`; it trots, catches a snowflake, pronks, shakes off
  snow and jingles its bell. No image, font, icon set or third-party drawing
  is used or traced.
- Licence: GPL-3.0 (same licence as the repository, see [`LICENSE`](LICENSE)).
- Created: 2026-12-15.
<!-- /plan 019, HU-01 -->

<!-- HU-04 -->
## Sounds

### Alert sounds (`assets/sounds/`)
The three alert sounds of HU-04, from [Freesound](https://freesound.org).
Each one is under **Creative Commons 0 (CC0 1.0, public domain dedication)**,
https://creativecommons.org/publicdomain/zero/1.0/ — checked on each sound's
page on 2026-11-29 (HU-04) and again on 2026-12-01, when they were downloaded.
Credit is not required by CC0; it is given anyway. Nothing from bouncyballs.org.

| File | Use | Title | Author | Freesound page | Licence |
|---|---|---|---|---|---|
| `shh_1.wav` | "Shh", variant 1 | "Shush!" | OwlStorm | https://freesound.org/people/OwlStorm/sounds/151224/ (id 151224) | CC0 1.0 |
| `shh_2.wav` | "Shh", variant 2 | "sh sound effect (voice shh)" | connerdrake98 | https://freesound.org/people/connerdrake98/sounds/701175/ (id 701175) | CC0 1.0 |
| `beep.wav` | "Beep" | "Beep warning" | SamsterBirdies | https://freesound.org/people/SamsterBirdies/sounds/467882/ (id 467882) | CC0 1.0 |

**Where they come from.** Freesound only lets signed-in users download the
original file, so each one is made from the sound's public high-quality
preview (Ogg Vorbis, the one its page plays), downloaded on 2026-12-01:

| File | Preview | Preview format | SHA-256 of the preview |
|---|---|---|---|
| `shh_1.wav` | https://cdn.freesound.org/previews/151/151224_140737-hq.ogg | Vorbis, 44.1 kHz stereo, 0.548 s | `010c09b56c38c5fb872518cecf885297f145e703ba15c62d5e6fe6f42b65bf4b` |
| `shh_2.wav` | https://cdn.freesound.org/previews/701/701175_14688220-hq.ogg | Vorbis, 48 kHz mono, 0.859 s | `941fb0e730430ef9e60095ff0cb3b22b64a43c3743e81b22212e62a8fd1a5fb8` |
| `beep.wav` | https://cdn.freesound.org/previews/467/467882_5487341-hq.ogg | Vorbis, 44.1 kHz mono, 1.717 s | `3f8da6e36187b7a97decde489b2bf83b036fbc9e6f4eaac522ad132dff53eac6` |

**Modifications (allowed by CC0).** All three: decoded and resampled to
44.1 kHz with macOS `afconvert` (`-d LEF32@44100 --src-complexity bats -r 127`),
mixed down to mono (average of the channels), peak normalised to −1 dBFS and
written as WAV PCM 16-bit mono 44.1 kHz. `beep.wav` is also cut to its first
0.6 s (two of its four beeps: a short beep, plan.md HU-04) with a 30 ms linear
fade-out at the end. Nothing else is edited.

| File | Length | Size | SHA-256 |
|---|---|---|---|
| `shh_1.wav` | 0.547 s | 48 300 B | `5181002f84b10251a1ad5901a630334b28f2dcc0e0396f28abdd90de141a3aaa` |
| `shh_2.wav` | 0.859 s | 75 770 B | `7925091df7019f9d88c78ef88656cc0399afae1764bc689530e58ec9eb4a800d` |
| `beep.wav` | 0.600 s | 52 964 B | `2ac1d446b2a93c3057f63000ce6f70dda1523a3edad1223c8854020145087fd5` |

**Why WAV PCM.** It is the one format every player behind `audioplayers`
decodes on all six platforms with nothing extra: AVPlayer on iOS and macOS
(which does not play Ogg Vorbis, the format of the previews), MediaPlayer and
SoundPool on Android, Media Foundation on Windows, GStreamer on Linux
(`wavparse`, in `gstreamer1.0-plugins-good`) and the `<audio>` element of
Chrome, Edge, Firefox and Safari. MP3 would also play almost everywhere, but
its encoder padding adds silence before the sound. At 1.4 s in total, the
three WAVs weigh 177 KB.
<!-- /HU-04 -->
