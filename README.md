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
| Linux | `sudo apt install clang cmake ninja-build pkg-config libgtk-3-dev liblzma-dev libstdc++-12-dev libgstreamer1.0-dev libgstreamer-plugins-base1.0-dev` to build; see [Linux runtime](#linux-runtime) to run |

Check your setup with `flutter doctor`.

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
```

Licences of bundled fonts, sounds and art: [`ASSETS_LICENSES.md`](ASSETS_LICENSES.md).

## License

NoisyClass is free software, licensed under the
[GNU General Public License v3.0](LICENSE) (GPL-3.0).
© 2026 NoisyClass contributors.
