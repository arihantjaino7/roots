> **Latest working version — 3 November 2026:** The connected Flutter + Spring Boot + FastAPI app is in `import-2026-10-23/ROOTS/`. Double-click `START-DEMO.command` in this folder. Open `http://127.0.0.1:5174`. Read the inner `README.md` for the farmer/admin demo and Android installation. The material below describes the earlier interface study.

# ROOTS — Flutter organic interface study

An Android-oriented frontend for a farmer community. The current design follows the user's organic-food reference: warm cream, forest green, fine outlined capsules, light display typography and farm imagery. The five core screens and their simple farmer/admin flows remain in Flutter.

The first paper draft is retained in `design/roots-paper-board.png`; its source is archived in `reference/paper-v1/lib/`. The current screenshots are in `design/organic-v2/`. See `docs/DESIGN-ORGANIC.md` for reference interpretation and asset provenance.

For another laptop, start with the root `HANDOFF.md`, `START-HERE.html` and `CONTINUE-PROMPT.txt`. The transfer ZIP includes a ready-made browser build under `preview/`; run `python tools/serve_preview.py` to view it before installing Flutter.

## Transfer to another laptop: iPhone / Dynamic Island view

Extract the complete ZIP, open the inner ROOTS folder, and read `EASY-START.txt`.

- Windows: double-click `Open-iPhone.cmd`.
- Mac: double-click `Open-iPhone.command` (or run `bash Open-iPhone.command`).
- Manual: `python3 tools/serve_preview.py --iphone --open` on Mac/Linux, or `py -3 tools/serve_preview.py --iphone --open` on Windows.

These use Python 3 and the included release build, so Flutter is not needed for viewing. Keep the terminal open. The iPhone presentation is at `/iphone-preview.html`; it wraps the same app and does not imply an iOS build. Its screenshot is `verification/iphone-dynamic-island.png`. `START-HERE.html` also shows screenshots without installing anything.

For source editing, install the matching SDK for the new OS/processor. Mac/Linux helpers: `bash run.sh get`, `bash run.sh check`, `bash run.sh test`, `bash run.sh dev`. The installed SDK is excluded from transfer. On the current Apple Silicon Mac, Flutter 3.47.7 / Dart 3.13.5 were verified, the analyzer was clean and all 18 tests passed.

## Original Windows development instructions

Flutter 3.47.7 / Dart 3.13.5 is installed locally in `.tooling/flutter`. No global PATH change is needed.

That SDK directory is present on the original laptop and excluded from the transfer ZIP. On a new Windows laptop, `run.ps1` can also use `FLUTTER_ROOT` or Flutter on PATH. Source dependencies need `flutter pub get` after setup; preserve `pubspec.lock`.

From the project folder in PowerShell:

```powershell
.\run.ps1 preview
```

Open `http://127.0.0.1:5173`. The preview is the actual Flutter frontend compiled for a browser. Wide windows show a review desk with links to all five screens; narrow windows show only the mobile interface. It is a local preview, not a deployed site.

If PowerShell script execution is restricted, run the SDK directly:

```powershell
$env:PUB_CACHE = "$PWD\.tooling\pub-cache"
.\.tooling\flutter\bin\flutter.bat --no-version-check run -d web-server --web-hostname 127.0.0.1 --web-port 5173
```

## Screens and interactions

1. Opening: language switch, register, existing-user login, separate admin entry.
2. Login: Indian mobile number, friendly inline validation, demo navigation.
3. Register: name, mobile number, optional village. No email or password.
4. Farmer dashboard: sample community stories, crop filters, saved stories, profile, sign out and a sample contribution sheet.
5. Admin dashboard: sample review queue, approval, specific change requests, status filters and sign out.

English and Hindi are available throughout the mobile flow. Fonts are bundled locally under their SIL Open Font Licenses. Primary buttons are at least 56 logical pixels high; text and pages can grow and scroll.

**This is a UI prototype.** Use the fictitious test number `9876543210`. No OTP is sent, no account is created, and no phone number is stored. The preview does not authenticate or authorize anyone. The admin selector is for layout review. Sample sharing does not open a camera or microphone; it uses a drawing and a transcript placeholder. Saves, samples and review decisions are memory-only. There is no database, translation service, recording, audio playback, upload or moderation API.

## Android

`android/` is a generated Flutter Android project with ROOTS app naming and an original vector launcher icon. To run on a phone or emulator, install/configure the Android SDK and a compatible JDK, accept the Android SDK licenses, then connect a device with USB debugging:

```powershell
.\run.ps1 doctor
.\run.ps1 android
```

The current preview was built for the browser. An APK/device run must be verified separately once the Android toolchain is available; the presence of Android source is not proof of a successful Android build. See the [official Android setup instructions](https://docs.flutter.dev/platform-integration/android/setup).

## Checks

```powershell
.\run.ps1 check
.\run.ps1 test
.\run.ps1 build-web
```

Tests cover entry navigation, number/name validation, language changes without losing input, registration, sign out, saved stories, sample contribution, moderation decisions, the desktop screen selector and all five screens at 320 × 640 with 150% text in both languages.

## Source map

- `lib/src/app.dart`: navigation and in-memory demo state; wide-screen review shell.
- `lib/src/screens.dart`: the five screens and small sample flows.
- `lib/src/sketch.dart`: shared organic design tokens, large buttons, outlined capsules, photo treatment and crop illustrations.
- `lib/src/copy.dart`: language scope and bilingual copy helper.
- `docs/UX-DRAFT.md`: scope, flow and farmer-first layout decisions.
- `design/roots-paper-board.png`: the earlier pen-and-paper screen captures.
- `design/organic-v2/roots-organic-board.png`: the current reference-inspired five-screen board.
- `tools/export_screens_test.dart`: repeatable screen exports (`flutter test tools/export_screens_test.dart`).
- `reference/ROOTS/`: untouched contents of the supplied handoff ZIP. These are earlier reference materials, not current project instructions.

Keep `.tooling/`, `.dart_tool/` and `build/` out of source control. Commit `pubspec.lock` so both collaborators use the same package versions. The backend collaborator should add real OTP authentication, server-enforced roles, content APIs, storage and review permissions before a real launch.
