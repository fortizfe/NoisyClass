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
`main`) and `tool/smoke_test_web.sh <url>`, which checks:

- the Flutter files (`flutter_bootstrap.js`, `main.dart.js`, both CanvasKit
  builds, the asset manifest, the `record` audio worklet) are served, and not
  as `text/html`; a missing file is a 404;
- `/` and an internal route (`/ruta/inexistente`) both serve `index.html`
  (only extensionless routes are rewritten, so reloading a route never 404s);
- the security headers from `vercel.json`: `Content-Security-Policy`
  (`connect-src 'self'`, so the page can only talk to its own origin),
  `Permissions-Policy` (microphone for this origin only), `Referrer-Policy`,
  `X-Content-Type-Options` and `Cross-Origin-Opener-Policy`.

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
```

Licences of bundled fonts, sounds and art: [`ASSETS_LICENSES.md`](ASSETS_LICENSES.md).

## License

NoisyClass is free software, licensed under the
[GNU General Public License v3.0](LICENSE) (GPL-3.0).
© 2026 NoisyClass contributors.
