# NoisyClass

Flutter app that listens to the room and shows its noise level on a 0–100
scale, so a class (or any shared space) can see how much noise it makes.
Runs on web, macOS, Windows, Linux, Android and iOS.

Privacy: the audio only lives in memory to compute the level. It is never
recorded, written to disk or sent anywhere, and the app makes no network
calls.

Plan and user stories: [`.hu/001-noisyclass-v1/`](.hu/001-noisyclass-v1/) ·
technical design: [`specs/001-noisyclass-v1/`](specs/001-noisyclass-v1/).

## Requirements

| For | You need |
|---|---|
| Everything | [Flutter](https://docs.flutter.dev/get-started/install) **3.50.1** stable (Dart 3.14) |
| Web | Chrome, Edge, Firefox or Safari (recent) |
| macOS / iOS | macOS with Xcode (and CocoaPods if Flutter asks for it); an iOS simulator or device |
| Android | Android Studio or the Android SDK, JDK 21, an emulator or device |
| Windows | Visual Studio 2022 with "Desktop development with C++" |
| Linux | `sudo apt install clang cmake ninja-build pkg-config libgtk-3-dev libx11-dev libxi-dev liblzma-dev libstdc++-12-dev libgstreamer1.0-dev libgstreamer-plugins-base1.0-dev` to build; see [Linux runtime](#linux-runtime) to run |

Check your setup with `flutter doctor`. `window_manager` (full screen on
desktop) builds its native core with the host's C/C++ toolchain, also for
`flutter test`: Xcode on macOS, Visual Studio on Windows, the Linux
packages above on Linux.

## Get started

```sh
flutter pub get          # also generates the ES/EN texts (lib/l10n, not versioned)
flutter run -d <device>  # list devices with: flutter devices
```

| Platform | Run | Release build | Output |
|---|---|---|---|
| Web | `flutter run -d chrome` | `flutter build web --release --no-web-resources-cdn` | `build/web/` |
| macOS | `flutter run -d macos` | `flutter build macos --release` | `build/macos/Build/Products/Release/NoisyClass.app` |
| Windows | `flutter run -d windows` | `flutter build windows --release` | `build/windows/x64/runner/Release/` |
| Linux | `flutter run -d linux` | `flutter build linux --release` | `build/linux/x64/release/bundle/` |
| Android | `flutter run -d <device id>` | `flutter build apk --release` | `build/app/outputs/flutter-apk/app-release.apk` |
| iOS | `flutter run -d <device id>` | `flutter build ios --release --no-codesign` | `build/ios/iphoneos/Runner.app` |

The Android release APK is signed with the debug key and the iOS build is
unsigned: store signing is out of scope for v1. To run on a real iPhone, open
`ios/Runner.xcworkspace` in Xcode once and pick your team under *Signing &
Capabilities*.

## Teacher guide

The app has a built-in user guide for teachers, in Spanish and English: open
it with **How does it work? Read the guide** on the start screen or with
**Settings > Help > User guide**. Its texts live in `lib/l10n/*.arb`
(`manual*` keys); keep them in step with the app when a feature changes.

## Microphone permission

NoisyClass asks for the microphone only when you press **Start listening**.
If you said no, turn it on here and press **Try again**:

| Platform | Where |
|---|---|
| iOS | Settings > NoisyClass > Microphone |
| Android | Settings > Apps > NoisyClass > Permissions > Microphone |
| macOS | System Settings > Privacy & Security > Microphone > NoisyClass |
| Windows | Settings > Privacy & security > Microphone > *Let desktop apps access your microphone* |
| Linux | No permission prompt; the microphone must be available to PulseAudio/PipeWire |
| Web | The microphone (or lock) icon in the address bar > allow the microphone |

The web version needs a secure context: `https://` or `localhost` (what
`flutter run -d chrome` uses).

### Choosing the microphone

**Settings > Microphone** lists the input devices when there are two or more
(plus *System default*); with one it is shown without a choice. Listening
switches to the chosen one at once. If the saved microphone is not
connected when the app starts, NoisyClass uses the system default and says so
(the choice is kept for when it comes back).

| Platform | Choice |
|---|---|
| macOS, Windows, Linux, Android | List of input devices |
| Web | List of input devices; their names appear once the microphone is allowed |
| iOS | Not possible: the system picks the input (built-in, headphones or Bluetooth). Settings shows *System microphone* and explains it |

Settings are kept on the device only (NSUserDefaults, Android
SharedPreferences, the browser's localStorage, a file in the app's support
folder on Windows and Linux) and survive restarts; nothing is sent anywhere.

If NoisyClass on Windows or Linux starts with the default settings every
time and no longer keeps changes, its settings file may be damaged (for
example after a power cut while saving). Close the app and delete it:

- Linux: `~/.local/share/io.github.fortizfe.noisyclass/shared_preferences.json`
- Windows: `%APPDATA%\NoisyClass contributors\NoisyClass\shared_preferences.json`

### Linux runtime

Audio capture uses PulseAudio's tools and FFmpeg; the alert sounds (HU-04)
use GStreamer:

```sh
sudo apt install pulseaudio-utils ffmpeg gstreamer1.0-plugins-good
```

Without them the app shows "No microphone found" with the install command.

## The threshold (plan 007, HU-01)

The alert threshold is a pill, "Threshold 60", over the meter bar, on the
phone and on the board alike. The vertical mark inside it sits at the exact
value; the text goes beside the mark (right of it in the left half of the
bar, left of it past the middle, switching once as you drag across).

- **Move it** by dragging the pill (by its mark or its text), in steps of 1
  from 0 to 100; a tap or a drag on the rest of the bar does nothing. With
  the keyboard: Tab to it, then the arrow keys. Screen readers hear
  "Threshold: 60" and can adjust it. The value is saved at once.
- **Alert off** (Settings): the pill stays, dimmed, reads
  "Threshold 60 · Alert off" and can still be moved.

## The meter strip on a board or desktop (plan 007, HU-02)

From 840 px wide the strip on top has two floors, about half as tall as
before (~116 px at 1376 × 768), so the balls get the room:

- **Top row**: the level as a big number (7 % of the window height, 56 to
  96 pt), "out of 100" with the state under it ("Noise level",
  "▲ Above the threshold" in red, or why there is no level), the counters'
  pills ("Alerts 2 ↺", "★ Stars 1 ↺"; the ↺ resets after a confirmation and
  is named "Reset alert counter" / "Reset stars"), a thin divider and the
  buttons (microphone, full screen, settings).
- **Below it**: the meter bar across the whole strip, with the threshold
  pill.
- **Short of room** (narrow window or large text), in this order: the
  pills' labels fade, then the buttons keep only their icon (same tooltip
  and name), then the row splits in two (number and state on top, counters
  and buttons below). The strip grows; nothing is cut or overlaps. The step
  depends on the window, the language and the text size, never on the
  state, so no button moves under the finger.
- **Keyboard**: Tab follows the reading order: ↺ alerts, ↺ stars,
  microphone, full screen, settings, threshold.

## Classroom mode (HU-10)

- **Full screen**: the button in the control bar, or the keyboard: `F`
  everywhere, `⌃⌘F` on macOS (also *View > Enter Full Screen*), `F11` on
  Windows and Linux. `Esc` leaves it (a sheet or dialog on top closes
  first). Web: the page goes full screen through the browser (`F11` and
  `Esc` are the browser's own; the button follows them); Safari on iPhone
  has no full screen for pages, so the button is hidden there. Android and
  iOS: the system bars hide (immersive); a system swipe shows them for a
  moment without leaving.
- **Screen always on** only while the app listens: it is released when the
  microphone is turned off, the app is hidden or the microphone fails.
  Browsers without the Screen Wake Lock API show a notice once per session.
- Desktop windows can't get smaller than 420 × 600.

## The "Little fox" theme (plan 002)

The fox is the default theme. With it, the Animation section of the settings
shows two more rows:

- **Pet size**: 20–60 % of the play area's height (30 % by default, never
  under 80 px).
- **Animated background**: on by default. The fox walks over a kawaii
  mountain landscape (day in the light theme, night in the dark one). With
  this switch on, the clouds drift, the sun (or the moon) looks sad during an
  alert and smiles again with the fox, and in the light theme the sky turns
  to night while the fox sleeps. Off, or with reduced motion (the system's or
  the app's), the landscape stays still: a smiling day (or night in the dark
  theme).

Both values are kept with the other settings, and "Reset settings" brings
back the defaults.

Since plan 011 (HU-03) the fox is drawn from its pet sheet
(`assets/pets/fox/`, made with the `crear-mascota` skill): it trots, and its
tricks are waving a paw (the only one with reduced motion), turning on the
spot, sitting and wagging its tail, and chasing its tail. A teacher who had
it chosen keeps it.

### The theme picker (plan 004, HU-01)
The themes come in two groups, each under its own heading: **Pets** first
(the fox, the bunny, and more pets in the order they arrive), then **Balls**.
Two cards per row; screen readers read the headings as headings, and Tab
never stops on them.

### Angry balls (plan 006, HU-01)
With a ball theme, an alert makes the balls angry: they jump once and the
play area shakes. They stay angry while the noise goes on and calm down
after a second in a row under the threshold, like the pets. With the alert
off, or while not listening, they are always calm.

### The "Little bunny" theme (plan 003)
A second pet, after the fox in the theme picker: a kawaii cream-white bunny
with pink ears. It behaves like the fox (sad with an alert until a second of
quiet, asleep with the microphone off, a trick when tapped) but in its own
way: it moves on in hops with short rests, and its tricks are a binky (a
twisting jump with a heart), washing its face, wiggling its ears and nose,
and a wave (the only one with reduced motion, when it also stops hopping).
**Pet size** and **Animated background** are shared by both pets: whatever
is chosen with one is kept with the other. It hops over its own carrot
meadow (plan 003, HU-02): soft green hills with a burrow, carrots poking
out, daisies and tufts of grass, under the same living sky as the fox's
mountains (day or night with the theme, the sun's face, night while it
sleeps).

Since plan 011 (HU-04) the bunny is drawn from its pet sheet
(`assets/pets/bunny/`, made with the `crear-mascota` skill): it moves on in
short quick hops, and its tricks are waving a paw (the only one with reduced
motion), a binky with a turn in the air, washing its face, and wiggling its
ears and nose. A teacher who had it chosen keeps it.

Each sheet takes about 50 MB once decoded, so only the pet on screen keeps
its whole sheet: the theme picker shows a still image of each pet, decoded
one at a time, and a pet that leaves the screen frees its sheet (plan 011,
HU-04).

### The "Little elephant" theme (plan 004, HU-02)
A third pet, after the bunny: a kawaii pastel grey-blue elephant with pink
ears and cheeks. It behaves like the other pets (sad with an alert until a
second of quiet, asleep and lying down with the microphone off, a trick when
tapped) but in its own way: it walks on with heavy steps, its body swaying
and its trunk swinging, and its tricks are spraying water from its trunk,
flapping its ears, rearing up on its back legs and a trunk wave (the only
one with reduced motion, when it also stops swaying). It shares **Pet size**
and **Animated background** with the other pets.

Since plan 011 (HU-05) the elephant is drawn from its pet sheet
(`assets/pets/elephant/`, made with the `crear-mascota` skill), now in
profile like the fox and the bunny: it walks in heavy swaying steps, and its
tricks are waving its trunk (the only one with reduced motion), flapping its
ears, rearing up on its back legs and a happy trumpet (it replaces the water
spray, since a sheet carries no effects). A teacher who had it chosen keeps
it.

### The savanna of the elephant (plan 004, HU-03)
The elephant walks on its own landscape: soft golden hills with
flat-topped acacias and bushes, and a still waterhole on the ground, under
the sky every pet shares (sun or moon with a face, clouds, stars at night,
night while it sleeps, **Animated background**). Day in the light theme,
night in the dark one. A new landscape is a `LandscapeScenery` with its
palettes; what only it has (here the acacias and the water) goes in its own
`LandscapeDetails`.

### The "Little panda" theme (plan 008, HU-01)
A fourth pet, after the elephant: a classic kawaii panda, off-white with
warm charcoal (not black) eye patches, ears, legs and shoulder band, and pink
cheeks. It behaves like the other pets (sad with an alert until a second of
quiet, asleep and curled up with the microphone off, a trick when tapped)
but in its own way: it waddles on, slow and clumsy, rocking from side to
side without leaving the floor (as fast as the fox on average), and its
tricks are eating its own bamboo stalk, rolling over in a ball where it is,
lying belly up kicking its legs and a paw wave (the only one with reduced
motion, when it also stops waddling). It shares **Pet size** and
**Animated background** with the other pets.

Since plan 011 (HU-06) the panda is drawn from its pet sheet
(`assets/pets/panda/`, made with the `crear-mascota` skill), now in profile
like the fox, the bunny and the elephant: it still waddles clumsily,
rocking from side to side, and keeps its four tricks: a paw wave, now
sitting (the only one with reduced motion), eating its bamboo stalk,
rolling over in a ball and kicking its legs on its back. A teacher who had
it chosen keeps it.

### The bamboo forest of the panda (plan 008, HU-02)
The panda walks on its own landscape: soft green hills with canes in three
layers (thin and pale at the back, clumps with nodes and leaves in the
middle, big canes framing the front edges), rocks and bushes, under the sky
every pet shares (sun or moon with a face, clouds, stars at night, night
while it sleeps, **Animated background**). Day in the light theme, night in
the dark one. The bamboo is still scenery, always behind the panda; its own
colours are a `BambooPalette` (`LandscapeDetails`).

### The "Kitten" theme (plan 009, HU-01)
A fifth pet, after the panda: a kawaii orange tabby with soft stripes, a
cream belly and muzzle, pink cheeks and whiskers. It behaves like the other
pets (sad with an alert until a second of quiet, asleep and curled up with
its tail round it with the microphone off, a trick when tapped) but in its
own way: it trots on lightly with its tail up and swinging (as fast as the
fox), and its tricks are chasing its own ball of yarn, washing its face
(the only one with reduced motion, when it also stops bobbing and swinging
its tail), stretching with a yawn and chasing its tail round where it is.
Sad, its ears go flat and its tail lies on the floor. It walks along the
top of a wall in front of its city rooftops (HU-02), and shares **Pet size**
and **Animated background** with the other pets.

Since plan 011 (HU-07) the kitten is drawn from its pet sheet
(`assets/pets/kitten/`, made with the `crear-mascota` skill), in profile
like the other pets: it still trots with its tail up and keeps its four
tricks (washing its face, the only one with reduced motion, sitting;
batting its ball of yarn; stretching with a yawn; turning round after its
tail). A teacher who had it chosen keeps it. With it, every pet is drawn
from its sheet: none is drawn in code any more.

### The city rooftops of the kitten (plan 009, HU-02)
The kitten walks along the top of a wall that crosses the whole scene. Behind
it is a city in three layers: a pale far city with little windows, a row of
houses with facades, windows and chimneys, and big tiled roofs just behind
the wall. Above it is the sky every pet shares (sun or moon with a face,
clouds, stars at night, night while it sleeps, **Animated background**). It
is day in the light theme and night in the dark one, when some windows glow
with a fixed warm light. The same windows always glow, and they light up
with the night's fade, without flickering. Nothing in the city moves; its own
colours are a `RooftopsPalette` (`LandscapeDetails`).

### The "Little penguin" theme (plan 010, HU-03)
A sixth pet, after the kitten, and the first drawn from a pet sheet
(`assets/pets/penguin/`, made with the `crear-mascota` skill): a kawaii
penguin with a very light slate back, a white belly and face, an orange
beak and feet and pink cheeks. It waddles from side to side with its
flippers out. Its tricks are sliding on its belly, flapping, waving (the
only one with reduced motion) and a little hop with a turn. Like the other
pets, it gets sad with an alert until a second of quiet, falls asleep
sitting with the microphone off, and does a trick when tapped. It walks on
its polar ice floe (HU-04), and shares **Pet size** and **Animated
background** with the other pets. While its sheet loads (once per session)
the landscape shows without it.

### The polar ice floe of the penguin (plan 010, HU-04)
The penguin walks on a pale ice floe that crosses the bottom of the scene,
with its far edge and a few cracks. Behind it is a still sea with a few
glints and faceted icebergs, and two ranges of snowy peaks: pale small ones
far away, bigger and darker ones nearer. Above it is the sky every pet
shares (sun or moon with a face, clouds, stars at night, night while it
sleeps, **Animated background**). It is day in the light theme and night in
the dark one. Nothing on the ice or the sea moves; its own colours are an
`IceFloePalette` (`LandscapeDetails`). The penguin's dark outline and light
body together read 3:1 on every colour of it, all through the fade between
day and night.

### The "Little fawn" theme (plan 019, HU-01)
A seventh pet, after the penguin, drawn from its pet sheet
(`assets/pets/fawn/`, made with the `crear-mascota` skill) and dressed for
Christmas: a happy kawaii fawn in pure profile, light fawn with white
spots and a cream belly, with little forked antlers, a Santa hat whose tip
flops back with a white pompom and a tiny bell, and holly on its near
antler. It trots lightly. Its tricks are catching a snowflake on its tongue
(the only one with reduced motion), a pronk with its four legs stiff,
shaking off the snow that settles on it, and nodding so its bell swings
(no sound). Like the other pets, it gets sad with an alert until a second
of quiet, lies down to sleep with the microphone off, and does a trick when
tapped. It is always in the picker, not only at Christmas. It walks in its
snowy Christmas forest (HU-02), and shares **Pet size** and **Animated
background** with the other pets.

### The snowy Christmas forest of the fawn (plan 019, HU-02)
The fawn walks on snowy ground that crosses the bottom of the scene. Behind
it are a log cabin with a snowy roof and a window, a Christmas tree with
baubles, lights and a star, and gifts at its foot, repeated across wide
windows. Further back are two rows of snowy firs: small pale ones on a far
hill, bigger and darker ones nearer. Above it is the sky every pet shares.
It is day in the light theme and night in the dark one. By night the
tree's lights, its star and the window glow warm and still; nothing blinks.
Snow falls over the forest, behind the fawn and the sun: a few big round
flakes that take about 14 s to cross the scene and come back in at the
top. With **Animated background** off or with reduced motion, the flakes
stay still. Its own colours are a `SnowyForestPalette`
(`LandscapeDetails`). The fawn's dark outline and light body together read
3:1 on every colour of it, all through the fade between day and night.

The snow is the only part of a landscape that some pets have and others
don't: a `PetLandscape` with a `Snowfall` gets a fourth layer, `snow`,
between its hills and the sun, which repaints with the sky; the others
keep their three layers.

### Adding a pet (plan 004, HU-02)
Every pet is in one registry, `Pets` (`lib/ui/pet/pets.dart`): the main
screen, the "Pets" group of the theme picker, the pet rows of the settings,
the dependencies and the shared pet tests (`test/ui/pet/pets_test.dart`) all
read it. Since plan 011 every pet is drawn from its sheet (plan 010) and
needs no code of its own in `lib/`. A new pet, made with the
`crear-mascota` skill, needs:

1. Its sheet in `assets/pets/<id>/` (declared in `pubspec.yaml`), drawn by
   its art in `tool/pets/<id>/`.
2. A `BallThemeId` value with `isPet: true`, after the last pet (values are
   saved by name: never rename one).
3. Its `_sheetPet(...)` entry in `Pets.all`, in the same order, over a
   `PetSheetRepository` and its landscape.
4. Its two ARB texts (theme name and screen-reader label), the same as its
   manifest's.

The shared tests then cover it: in the picker, chosen and saved, sad, asleep,
tricks, inside the area, accessible. `NOISYCLASS_PET=<id>` runs the pet
screenshots and the performance test with it.

### Pet sheets (plan 010, HU-01)
A pet can also be described as data: a **pet sheet**, one image with every
frame of every state and a `pet.json` manifest. The format, **NoisyClass Pet
Sheet v1**, is specified in [`docs/pet-sheet-v1.md`](docs/pet-sheet-v1.md)
(inspired by Codex pets, with the app's own states: walk, idle, sad, asleep
and 2–4 tricks). Its rules live in `lib/domain/pet_sheet/`
(`PetSheetManifest.parse`, `PetSheetValidator`); the app plays them with
`SheetPetViewModel` (plan 010, HU-03), and every pet is one since plan 011.

The tools need Flutter's engine, so they run under `flutter test`:

- **Export** a pet drawn in code (a `PetSheetArt`, `tool/pet_sheet/`) with
  `PetSheetExporter.exportTo(art, folder)`: it writes `pet.json`,
  `sheet.png` and `contact-sheet.png` and returns what is wrong. Each pet's
  sheet test does it, for example the kitten's:

  ```bash
  flutter test test/tool/pets/kitten/kitten_sheet_test.dart \
    --dart-define=PET_SHEET_OUT=build/pet_sheets/kitten
  ```
- **Validate** any sheet folder (PNG, or lossless WebP made with
  `cwebp -lossless -exact`):

  ```bash
  flutter test tool/pet_sheet/validate_pet_sheet_test.dart \
    --dart-define=PET_SHEET=build/pet_sheets/kitten/pet.json
  ```

### Creating a pet (plan 010, HU-02)
Ask Claude Code for a new pet ("crea una mascota pingüino", "create a pet")
and the project skill [`crear-mascota`](.claude/skills/crear-mascota/SKILL.md)
guides it from start to PR:

1. It gathers what the pet is like (animal, colours, walk, 2–4 tricks and
   the gentle one, ES/EN names, landscape).
2. It makes an animated sketch and **waits for your approval**.
3. It draws the pet in code: `tool/pets/<id>/` (art and colours), with its
   test in `test/tool/pets/<id>/`.
4. It exports and validates the sheet into `assets/pets/<id>/`.
5. It checks the contact sheet, adds the art to `ASSETS_LICENSES.md` and
   sums up.

It never registers the pet in the app: that is its theme's own work
("Adding a pet" above, plus `assets/pets/<id>/` in `pubspec.yaml`).

### Appearance (plan 002, HU-05)
The **Appearance** section of the settings chooses **System** (the default:
the app follows the light or dark mode of the device), **Light** or
**Dark**. The whole app changes at once, the fox's landscape included (day or
night), and the choice is kept.

## Stars for calm time (plan 005)
Next to the alerts counter, the group earns a **star** for every 5 minutes
(or the interval chosen in Settings) of listening without an alert. A ring around the star shows the way to the
next one; a new star pops and glows briefly (still with reduced motion) and
screen readers hear "New star! N stars".
- Time only runs while listening: with the microphone off or lost, the
  progress waits, and it never jumps ahead after the app was hidden.
- An alert puts the progress back to 0 (the stars stay). With the alert
  turned off, noise that would have fired it does the same, silently.
- **Reset** (the ↺ next to the number, after confirming) puts the stars
  and the progress back to 0,
  without touching the alerts. Stars are never saved: each session starts
  at 0.
- Phone: both counters sit in a glass row just above the control bar.
  Board or desktop: in the meter strip, as two pills side by side,
  "Alerts 2 ↺" and "★ Stars 1 ↺", between the number and the buttons
  (plan 007, HU-02).
- **Settings → Stars** (HU-02): the **Stars** switch shows or hides the
  counter (hidden, no time runs; turned on again, the stars of the session
  are still there and the progress starts from 0), and **One star every**
  sets the interval, 1 to 30 minutes (5 by default). A new interval, once
  the slider is let go, puts the progress back to 0; the stars stay. Both
  are saved on the device; **Reset settings** brings back on and 5 minutes.

## Countdown (plan 012)
A countdown (10 minutes by default) that children read without knowing the time: a
ribbon of 10 equal segments under the noise bar, with the time left
(`mm:ss`) on its right.
- **Settings → Countdown** turns it on (off by default; the switch is saved
  on the device, **Reset settings** turns it off). Off, the ribbon takes no
  room; turned off while counting, the countdown is reset.
- **Tap the time** (or focus it and press Enter or Space) to open its
  control: **Start**, **Pause** / **Resume**, and **Reset** (after a
  confirmation). Board or desktop: a popover under the meter strip; phone:
  a sheet at the bottom.
- **Choosing the duration** (stopped, paused or finished): in the same
  control, − and + set the minutes (1–99) and the seconds (00–59), from
  1:00 to 99:59; with the keyboard, Tab to a value and ↑ / ↓. **Apply**
  stops the countdown with the new duration (no confirmation) and keeps
  the control open on Start; while a change is not applied, Start /
  Resume are off. Closing without applying changes nothing. While running
  the steppers are off. The duration is saved on the device
  (`nc.countdownSeconds`, total seconds; an invalid saved value gives
  10:00) and **Reset settings** brings back 10:00.
- Past segments turn grey and the current one empties from left to right.
  What is left is green while more than half is left, amber from half and
  red in the last fifth. Paused, the time shows a pause icon.
- **At 00:00** it is only visual, nothing sounds: the 10 segments and
  «00:00» turn red and the segments, the clock and the time's capsule
  pulse gently (once a second) for 15 seconds; then the ribbon stays grey
  until the teacher sets a time again with **Reset** or **Apply** (or
  **Start** runs it again from the full duration), which also ends the
  pulse at once. With reduced motion the red stays still for the same
  15 seconds. Back from the background, the pulse shows only if those
  15 seconds have not passed yet.
- It counts on its own: with the microphone off or lost, and while the app
  is in the background (the time left comes from the clock). Only the
  switch and the duration are saved, never the time left.
- Screen readers hear the state and the time left in words ("Countdown
  running: 6 minutes 30 seconds left"), when they reach it, not every
  second; at 00:00 they hear "Time's up!" once (also when coming back to
  the app after the end) and the time reads "Countdown finished". With
  reduced motion the current segment moves in quarter steps.

## Tests and quality gates

```sh
dart format --output=none --set-exit-if-changed lib test integration_test tool
flutter analyze --fatal-infos --fatal-warnings
flutter test --coverage                  # unit + widget tests
flutter test integration_test -d macos   # or -d linux / -d windows / a device
```

The integration tests run the real app on the device: they use the same
settings storage as an installed NoisyClass with the same id. The settings
test resets it before and after running, so an installed copy on that
device loses its saved settings.

CI (`.github/workflows/ci.yml`) runs the same checks on every pull request,
greps `lib/` for network and disk-write APIs, requires ≥ 80 % line coverage
(generated `lib/l10n/` and `lib/main.dart` excluded) and builds the six
platforms.

## Deployment (web on Vercel)

The web version is hosted on Vercel (project `noisyclass`). GitHub Actions
deploys it; Vercel never builds the app and Git deployments are off
(`vercel.json`: `"git": { "deploymentEnabled": false }`).

| Event | Result |
|---|---|
| Pull request from this repository | Preview deployment; its URL is posted (and updated) in one PR comment |
| Push to `main` (merge) | Production deployment |
| Manual run on `main` (*Actions → CI → Run workflow*) | Production re-deploy of `main`, after the same checks |
| Pull request from a fork | No deployment (forks get no secrets) |

The manual run (`workflow_dispatch`) is for emergencies only, to re-deploy
`main`. On any other branch it runs the checks but deploys nothing:
production only ever serves `main`.

The `deploy-web` job in `.github/workflows/ci.yml` runs only after `test`,
`integration` and every `build` pass. It downloads the `build/web` artifact
(`flutter build web --release --no-web-resources-cdn`), then runs
`vercel pull` → `vercel build` → `vercel deploy --prebuilt` (`--prod` on
`main`) and `tool/smoke_test_web.sh <url>` (Flutter files, SPA rewrite, 404
for missing files and the `vercel.json` headers; details in the script).
On pull requests a separate `preview-comment` job, the only one allowed to
write to pull requests, posts the preview URL in a single comment.

On production the smoke test runs a second time, without the bypass header,
against the project's production domains (`noisyclass.vercel.app`): they
must be public. Previews and per-deployment URLs are protected by Vercel
Authentication: open them signed in to a Vercel account of the team. The
smoke test gets through with the `x-vercel-protection-bypass` header.

**Secrets** live only in the GitHub repository settings, never in the code:
`VERCEL_TOKEN`, `VERCEL_ORG_ID`, `VERCEL_PROJECT_ID` and
`VERCEL_AUTOMATION_BYPASS_SECRET` (Vercel → project → Settings → Deployment
Protection → Protection Bypass for Automation). Only the Vercel build and
deploy steps receive the token.

Check a deployment by hand (local CLI signed in to the team):

```sh
flutter build web --release --no-web-resources-cdn
vercel link --project noisyclass        # once; writes .vercel/ (ignored by Git)
vercel build && vercel deploy --prebuilt # preview only: production comes from CI
tool/smoke_test_web.sh <url>             # with VERCEL_AUTOMATION_BYPASS_SECRET set for protected URLs
```

To test `vercel.json` without deploying, `vercel dev` serves `build/web` with
the same rewrites and headers.

## Project layout

```
lib/
  main.dart        runApp(App(...))
  app/             composition root: App, dependency wiring, home switcher
  domain/          pure Dart: noise level meter, models
  data/            services (microphone via `record`) and repositories
  ui/              view models and widgets per feature; ui/core = tokens and shared widgets
  l10n/            app_en.arb / app_es.arb (generated Dart is not versioned)
test/              mirrors lib/ (fakes in test/fakes, helpers in test/helpers)
integration_test/  end-to-end flows with a fake microphone
tool/              app icon generator and pet sheet tools (tool/pet_sheet)
docs/              NoisyClass Pet Sheet v1 format
```

Licences of bundled fonts, sounds and art: [`ASSETS_LICENSES.md`](ASSETS_LICENSES.md).

## License

NoisyClass is free software, licensed under the
[GNU General Public License v3.0](LICENSE) (GPL-3.0).
© 2026 NoisyClass contributors.
