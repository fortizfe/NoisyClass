# NoisyClass

NoisyClass listens to the room and shows its noise level on a 0–100 scale, so
a class (or any shared space) can see how much noise it makes. Above a
threshold it raises an alert. It runs on web, macOS, Windows, Linux, Android
and iOS, in English and Spanish.

**Private by design.** The audio only lives in memory to compute the level:
it is never recorded, written to disk or sent anywhere. The app makes no
network calls, has no backend and no accounts. Settings stay on the device.

## What it does

- **Meter**: the level as a big number and a bar, with a draggable threshold
  pill (keyboard and screen reader too).
- **Alert**: when the noise stays over the threshold, a big message, a
  sound (*Shh*, *Beep* or none) and an alert counter. Time over the
  threshold and the pause between alerts are adjustable; the alert can be
  turned off.
- **Stars**: the group earns a star for every few minutes (1–30, 5 by
  default) of listening without an alert.
- **Countdown**: an optional 10-segment ribbon under the bar that children
  read without knowing the time (1:00 to 99:59, 10:00 by default).
- **Themes**: balls that bounce with the noise (*Colored balls*, *Faces*,
  *Numbers*, *Eyes*; on Android and iOS they follow the device's tilt) or a
  pet that walks over its own landscape, gets sad with an alert, sleeps
  with the microphone off and does a trick when tapped:

  | Pet | Landscape |
  |---|---|
  | Little fox | Mountains |
  | Little bunny | Carrot meadow |
  | Little elephant | Savanna with a waterhole |
  | Little panda | Bamboo forest |
  | Kitten | City rooftops |
  | Little penguin | Polar ice floe |
  | Little fawn (in a Santa hat) | Snowy Christmas forest, with falling snow |

- **Classroom mode**: full screen (button, `F`, `⌃⌘F` on macOS, `F11` on
  Windows and Linux) and the screen kept on while listening.
- **Settings**: alert, stars, countdown, animation (theme, sensitivity,
  pet size, animated background, number of balls, reduce motion),
  microphone, appearance (system, light, dark) and language.
- **Teacher guide**: a built-in user guide in both languages, from **How
  does it work? Read the guide** on the start screen or **Settings > Help >
  User guide**. It is the place for usage details; its texts are the
  `manual*` keys of `lib/l10n/*.arb` and must follow the app when a feature
  changes.

Layouts adapt at 840 px of window width: compact (phone) below, expanded
(board, desktop) from there.

## Requirements

| For | You need |
|---|---|
| Everything | [Flutter](https://docs.flutter.dev/get-started/install) **3.50.1** stable (Dart 3.14) |
| Web | A recent Chrome, Edge, Firefox or Safari |
| macOS / iOS | Xcode (and CocoaPods if Flutter asks for it); an iOS simulator or device |
| Android | Android Studio or the Android SDK, JDK 21, an emulator or device |
| Windows | Visual Studio 2022 with "Desktop development with C++" |
| Linux (build) | `sudo apt install clang cmake ninja-build pkg-config libgtk-3-dev libx11-dev libxi-dev liblzma-dev libstdc++-12-dev libgstreamer1.0-dev libgstreamer-plugins-base1.0-dev` |
| Linux (run) | `sudo apt install pulseaudio-utils ffmpeg gstreamer1.0-plugins-good` (capture and alert sounds) |

Check your setup with `flutter doctor`. `window_manager` builds its native
core with the host's C/C++ toolchain, also for `flutter test`.

## Get started

```sh
flutter pub get          # also generates the ES/EN texts (lib/l10n/*.dart, not versioned)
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

Store signing is not set up: the Android APK is signed with the debug key and
the iOS build is unsigned. To run on a real iPhone, open
`ios/Runner.xcworkspace` in Xcode once and pick your team under *Signing &
Capabilities*. The version is in `pubspec.yaml` (`x.y.z+build`).

## Microphone

The app asks for the microphone only when **Start listening** is pressed. If
it was denied, allow it here and press **Try again**:

| Platform | Where |
|---|---|
| iOS | Settings > NoisyClass > Microphone |
| Android | Settings > Apps > NoisyClass > Permissions > Microphone |
| macOS | System Settings > Privacy & Security > Microphone > NoisyClass |
| Windows | Settings > Privacy & security > Microphone > *Let desktop apps access your microphone* |
| Linux | No prompt; the microphone must be available to PulseAudio/PipeWire |
| Web | The microphone (or lock) icon in the address bar; needs `https://` or `localhost` |

**Settings > Microphone** lists the input devices when there are two or more
(on the web, with names once the microphone is allowed). iOS picks the input
itself, so it shows *System microphone*. If the saved microphone is missing
at start, the system default is used and the app says so.

Settings are kept on the device only (NSUserDefaults, SharedPreferences,
the browser's localStorage, or a file in the app's support folder). If the
Windows or Linux file gets damaged (the app always starts with the defaults),
close the app and delete it:

- Linux: `~/.local/share/io.github.fortizfe.noisyclass/shared_preferences.json`
- Windows: `%APPDATA%\NoisyClass contributors\NoisyClass\shared_preferences.json`

## Tests and quality gates

```sh
dart format --output=none --set-exit-if-changed lib test integration_test tool
flutter analyze --fatal-infos --fatal-warnings   # very_good_analysis
flutter test --coverage                          # unit + widget tests
flutter test integration_test -d macos           # or -d linux / -d windows / a device
```

Integration tests run the real app with fake microphone and services, and use
the same settings storage as an installed NoisyClass: the settings test
resets it, so an installed copy on that device loses its settings.
`--dart-define=NOISYCLASS_PET=<id>` runs the pet screenshots with one pet
(the fox by default). The pet performance test is off unless asked for, in
profile mode (the report goes to `build/perf/report.json`):

```sh
NOISYCLASS_REPORT_DIR=build/perf flutter drive --profile -d macos \
  --driver=test_driver/integration_test.dart \
  --target=integration_test/pet_performance_test.dart \
  --dart-define=NOISYCLASS_PERF=true --dart-define=NOISYCLASS_PET=<id>
```

## CI and deployment

[`.github/workflows/ci.yml`](.github/workflows/ci.yml) runs on every pull
request and push to `main`:

| Job | What |
|---|---|
| `test` | Format, analyze, the network and disk-write greps over `lib/` (plus no `INTERNET` permission on Android and no `network.client` in the macOS Release entitlements), tests and the 80 % line coverage gate (`lib/l10n/` and `lib/main.dart` excluded) |
| `integration` | Integration tests on Linux (xvfb) |
| `build-web` | Web release build, uploaded for the deploy |
| `build` × 5 | Android, Linux, Windows, macOS and iOS builds; macOS and iOS are informative (`continue-on-error`) since GitHub's macOS runners are often short of capacity |
| `deploy-web` | After `test`, `integration` and `build-web`: deploys `build/web` to Vercel and runs [`tool/smoke_test_web.sh`](tool/smoke_test_web.sh) |
| `preview-comment` | On pull requests, posts the preview URL in one comment |

The web is hosted on Vercel (project `noisyclass`, production at
`noisyclass.vercel.app`). GitHub Actions deploys it; Vercel never builds the
app and its Git deployments are off. A pull request from this repository
gets a preview (protected by Vercel Authentication), a push to `main` goes
to production, and a manual run of the workflow on `main` re-deploys
production. Forks get no deployment.

[`vercel.json`](vercel.json) serves the SPA rewrite and the security headers,
including the Content-Security-Policy (`connect-src 'self'`). It is an HTTP
header, not a `<meta>` in `web/index.html`, which would break `flutter run -d
chrome` hot reload. The secrets (`VERCEL_TOKEN`, `VERCEL_ORG_ID`,
`VERCEL_PROJECT_ID`, `VERCEL_AUTOMATION_BYPASS_SECRET`) live only in the
GitHub repository settings.

Checking a deployment by hand (Vercel CLI signed in to the team):

```sh
flutter build web --release --no-web-resources-cdn
vercel link --project noisyclass         # once; writes .vercel/ (ignored by Git)
vercel build && vercel deploy --prebuilt # preview only: production comes from CI
tool/smoke_test_web.sh <url>             # set VERCEL_AUTOMATION_BYPASS_SECRET for protected URLs
```

## Project layout

```
lib/
  main.dart          runApp(App(...))
  app/               composition root: App, dependency wiring, home switcher
  domain/            pure Dart: audio level, alert, stars, countdown, physics, pet sheets
  data/              services (microphone, sounds, window, tilt…) and repositories
  ui/                a view model and widgets per feature; ui/core = theme tokens and shared widgets
  l10n/              app_en.arb / app_es.arb (the generated Dart is not versioned)
test/                mirrors lib/ (fakes in test/fakes, helpers in test/helpers)
integration_test/    end-to-end flows with fake services
tool/                app icon generator, pet sheet tools (pet_sheet/) and pet art (pets/<id>/)
assets/              fonts (Roboto, for the web), sounds, app icon and pet sheets (pets/<id>/)
docs/                NoisyClass Pet Sheet v1 format
.hu/ · specs/        user stories and technical design, one folder per plan
```

Architecture: provider + `ChangeNotifier`, no router. Design tokens live only
in `lib/ui/core/theme/`.

App icon: its art is in `tool/generate_app_icon.dart`; regenerate with
`dart run tool/generate_app_icon.dart && dart run flutter_launcher_icons`.

## Pets

Every pet is drawn from a **pet sheet**: one image with every frame of every
state (walk, idle, sad, asleep and 2–4 tricks) and a `pet.json` manifest, in
the format [NoisyClass Pet Sheet v1](docs/pet-sheet-v1.md). The app plays it
with `SheetPetViewModel`; only the pet on screen keeps its decoded sheet.

**Creating or redrawing a pet**: ask Claude Code ("create a pet", "crea una
mascota pingüino", "rehaz el zorrito") and the project skill
[`crear-mascota`](.claude/skills/crear-mascota/SKILL.md) guides it. It
gathers what the pet is like, shows an animated sketch and waits for
approval, draws the pet in code in `tool/pets/<id>/` (test in
`test/tool/pets/<id>/`), exports and validates the sheet into
`assets/pets/<id>/` and adds it to `ASSETS_LICENSES.md`.

**Adding it to the app** (the skill doesn't):

1. Declare `assets/pets/<id>/` in `pubspec.yaml`.
2. Add a `BallThemeId` value with `isPet: true` after the last pet (values
   are saved by name: never rename one).
3. Add its `_sheetPet(...)` entry to `Pets.all` in
   [`lib/ui/pet/pets.dart`](lib/ui/pet/pets.dart), with its landscape.
4. Add its two ARB texts (theme name and screen-reader label).

The shared pet tests (`test/ui/pet/pets_test.dart`) then cover it.

The sheet tools need Flutter's engine, so they run under `flutter test`:

```sh
# export a pet's sheet
flutter test test/tool/pets/kitten/kitten_sheet_test.dart \
  --dart-define=PET_SHEET_OUT=build/pet_sheets/kitten
# validate any sheet folder
flutter test tool/pet_sheet/validate_pet_sheet_test.dart \
  --dart-define=PET_SHEET=build/pet_sheets/kitten/pet.json
```

## How we work

Each development is a plan in [`.hu/`](.hu/) (user stories with
Given/When/Then criteria) with its technical design in [`specs/`](specs/),
tracked in Jira (project `NOISY`). One pull request per user story, with CI
green and a review before merging. The project's binding rules (network,
privacy, tokens, gates) are in [`CLAUDE.md`](CLAUDE.md).

## License

NoisyClass is free software, licensed under the
[GNU General Public License v3.0](LICENSE) (GPL-3.0).
© 2026 NoisyClass contributors.

Bundled fonts, sounds and art, with their sources and licences:
[`ASSETS_LICENSES.md`](ASSETS_LICENSES.md).
