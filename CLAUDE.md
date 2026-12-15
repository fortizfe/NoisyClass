# NoisyClass

Flutter app that listens to ambient noise and shows its level (0–100) with
bouncing balls and an alert over a threshold. Local only: no backend, no
accounts, no network.

- Plan and user stories: `.hu/001-noisyclass-v1/` · technical design:
  `specs/001-noisyclass-v1/` (`plan.md`, `design.md`, `tasks.md`).
- One PR per user story, CI green and a `code-review-ponytail --post` review on the PR before merging.

## Project profile
- App root: repo root (pubspec.yaml). Package: noisyclass. App id: io.github.fortizfe.noisyclass (iOS/macOS bundle id, Android applicationId). Platforms: web, macos, windows, linux, android, ios.
- Architecture: flutter-architecture (provider + ChangeNotifier, no router). Physics/level/detector = pure Dart in lib/domain/.
- Network rule: the app makes NO network calls. No INTERNET permission in android/app/src/main, no network.client in macOS Release, CSP connect-src 'self' on web, sent as an HTTP header from vercel.json (not a <meta> in web/index.html: it breaks `flutter run -d chrome` debug/hot reload). CI greps lib/ for network APIs (dart:io HttpClient, package:http, XMLHttpRequest/HttpRequest, fetch, dart:html, EventSource, sendBeacon).
- Privacy: audio only in memory; never written to disk. CI greps lib/ for File(/path_provider.
- Breakpoint: compact < 840 ≤ expanded (window width).
- Tokens: lib/ui/core/theme/ only (app code; pets drawn as sheets keep their colours in tool/pets/<id>/, since the app only reads their sheet). Web font: bundled Roboto; native: system font.
- Gates: dart format, flutter analyze (very_good_analysis), coverage ≥ 80 % (generated l10n excluded), build of 6 platforms (the macOS and iOS builds are informative: not required checks on main and `continue-on-error`, as GitHub's macOS runners often get no capacity).
- i18n: ES + EN via gen-l10n (lib/l10n/*.arb); fallback EN.
- CI: `.github/workflows/ci.yml` (jobs `test`, `integration`, `build-web` and `build` × 5; `deploy-web` waits for `test`, `integration` and `build-web` only). Release script: none (versions in `pubspec.yaml`, `x.y.z+build`).
- App icon: art in `tool/generate_app_icon.dart` → `dart run tool/generate_app_icon.dart && dart run flutter_launcher_icons` (Linux window icon set in `linux/runner/my_application.cc`).
- Asset licences: every font, sound or image goes in `ASSETS_LICENSES.md` (source, licence, date).
- Jira: site fortizfe.atlassian.net, project `NOISY`. One Epic per plan (`Plan NNN — <título>`) and one `Historia` per HU (`HU-NN — <título>`, parent = the Epic); dependencies as «Blocks» links. Labels: `P<n>`, `sp-<n>` and the theme ones (`temas`, `animación`, `láminas`, the pet's name…). Each HU file carries its key (`Jira: [NOISY-NN](…)`).
- Jira workflow: `Por hacer` → `En curso` → `En revisión` → `Listo`, moved by the skills as the *Jira workflow* section of `user-story` says: sync → Por hacer · `architect` starts the HU → En curso (and the Epic) · PR opened → En revisión (whoever runs `gh pr create`; else `code-review-ponytail`) · PR merged + «cerrar HU» → Listo (and the Epic with its last HU). Branch `hu-<plan>-<hu>-<slug>-NOISY-NN` and PR title ending in `(plan NNN HU-NN, NOISY-NN)`.
- Pet sheets (plan 010): format `docs/pet-sheet-v1.md`; art in `tool/pets/<id>/`, sheet in `assets/pets/<id>/`, test in `test/tool/pets/<id>/`. New pets are made with the skill `crear-mascota` (`.claude/skills/`); code-drawn pets are redone with its replace mode (plan 011).
