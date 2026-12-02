# ROOTS — current portable handoff

Prepared on **22 October 2026**, using the user's Asia/Calcutta date. This file describes the current working state. It is a project summary, not a verbatim chat export.

## Latest transfer update — iPhone frame included

The latest request is to send this complete project to another laptop, including the new iPhone view and a continuation prompt. The app itself remains the same Flutter frontend demo.

- **New presentation:** `preview/iphone-preview.html` shows the existing Flutter web app inside an illustrative iPhone frame with Dynamic Island, status bar and home indicator. It is not a native iOS build or physical-device screenshot.
- **Latest capture:** `verification/iphone-dynamic-island.png`.
- **Easy launch:** extract fully, then double-click `Open-iPhone.cmd` on Windows or `Open-iPhone.command` on Mac. These require Python 3, choose a free localhost port and open the iPhone preview in the browser. Keep that terminal open. See `EASY-START.txt`.
- **Manual launch:** `python3 tools/serve_preview.py --iphone --open` on Mac/Linux, or `py -3 tools/serve_preview.py --iphone --open` on Windows. Default port is 5173; use `--port 5174` if busy. The printed URL ends in `/iphone-preview.html`.
- **Mac verification:** restored the original transfer with all 149 file hashes matching, installed official Flutter 3.47.7 / Dart 3.13.5 for Apple Silicon under `.tooling/flutter`, enforced the existing lockfile, analyzer clean, all 18 checks passed, and visually verified the original preview and iPhone wrapper. Original source/assets and packaged screen references were preserved.
- **Source development helper:** `run.sh` uses a project-local SDK and package cache on Mac/Linux. Use `bash run.sh get`, `bash run.sh check`, `bash run.sh test`, or `bash run.sh dev` (source preview on port 5174). `run.ps1` remains the Windows Flutter helper; use Python or the new launchers for the ready-built preview.
- Android SDK, full Xcode and CocoaPods were absent on this Mac. No Android/iOS native build was performed. Installed SDKs/caches are intentionally excluded from this portable archive; install the matching SDK for the destination OS/processor when editing.

The version metadata below originated on Windows; `ENVIRONMENT.json` now also records this Mac verification. `verification/MAC-SETUP-2026-10-22.md` provides the historical setup record. Local form values, saved stories and moderation decisions reset on another laptop.

## Start here on the other laptop

1. Extract the ZIP completely. Open the inner **ROOTS** folder as the project workspace.
2. Paste `CONTINUE-PROMPT.txt` into the new Codex chat, attaching the ZIP or making this extracted workspace available.
3. Open `START-HERE.html` to inspect the current screenshots without installing anything.
4. For the ready-made app preview, run `python tools/serve_preview.py` from this folder and open the printed local URL. The packaged `preview/` is the existing release web build; this step does not need Flutter. Python 3 is required. If `python` is not the command on the new laptop, use `py -3` on Windows or `python3` on macOS/Linux.
5. For the latest iPhone view use the launchers above, or add `--iphone --open` to the Python command.
6. Set up Flutter for editing as described below. The original SDK and machine caches are intentionally excluded from the ZIP.

The old laptop's localhost server does not transfer. Start a new server on the new laptop. The UI's memory-only saved posts, form contents and review decisions are not persistent user data and will reset.

## What the user is building

Two collaborators are making an Android phone app for Indian farmers. The frontend stack is **Flutter + Dart**. The central requirement is extremely easy use by farmers with limited reading and mobile experience: large clear actions, icons with words, few choices, little typing, readable regional text and a welcoming interface.

The requested core screens are opening, login, registration, farmer dashboard and admin dashboard. Farmers will eventually share crop/seed experiences and learn from other farmers. The current work is a frontend UI prototype.

## How we got here

- The user's original `ROOTS-complete-handoff.zip` contained static mockup images and HTML presentations, with no working Flutter project. Those contents remain under `reference/ROOTS/`.
- The user then requested Flutter + Dart and a basic pen-and-paper layout. A working Flutter frontend, shared components, tests and screen exports were created. That first source is archived in `reference/paper-v1/lib/`, with earlier images in `design/`.
- The user supplied an organic food UI reference and said to try something similar. The attachment is saved as `reference/organic-style.png`.
- The **current working design** follows that reference: warm cream, forest green, outlined capsules, lighter upright type, a farm landscape and botanical crop illustrations. This is an ongoing design study; it is not a claim of final user approval or farmer usability validation.
- The latest user request was to package this exact state and provide a continuation prompt for another laptop.

## Current visuals to preserve until the next requested change

- Cream `#F5EBD8`, forest green `#29441F`, fresh lime `#E0EB98`.
- Main buttons at least 58 logical pixels high; rounded outlined fields and capsules.
- English and Hindi throughout the mobile interface.
- Original generated farm landscape bundled at `assets/images/farm-landscape.png`.
- Distinct wheat and rice illustrations drawn with Flutter canvas code.
- Wide browser windows show a review desk on the farm background; Android/mobile shows the app interface itself.
- Home's contribution panel is compact so the first sample story title appears sooner. Admin's approval and change-request actions both fit the initial 390 × 900 capture.

Use `design/organic-v2/roots-organic-board.png` as the current five-screen reference. `design/roots-paper-board.png` is the superseded paper draft. Do not confuse the old `.impeccable` planning files or old reference handoff with the current implementation.

## What works locally in the frontend

- Opening routes to registration, farmer login and separate admin login.
- Login validates a 10-digit Indian mobile number; registration requires name and mobile, with village optional.
- Language switching preserves entered form text.
- Farmer home has sample stories, crop filtering, saved stories, profile and sign out.
- The contribution sheet lets the reviewer try explicitly labelled sample photo/voice placeholders and displays a local review status.
- Admin can approve sample posts or request a specific change, then inspect pending/approved/changes filters.
- Test number: `9876543210`. No real personal information is needed.

## What has not been implemented

No real account creation, authentication, OTP delivery/verification, server-enforced admin role, database, camera access, recording, audio playback, upload, translation service or moderation API. Samples and review decisions stay in memory. The voice sample is a transcript placeholder, not a recorder. No production deployment has been made. No APK was built or tested, and no Android phone/emulator run was verified.

The original laptop did not have the Android SDK. The Android project source exists, but it is not evidence that an Android build has passed. Add backend or production capabilities only when the user requests that work.

## Development environment

The verified environment was:

- Flutter **3.47.7 stable**, framework commit `abaf9c523780a608bd46686fd5e53740a07077f8`.
- Dart **3.13.5**; DevTools **2.60.0**.
- Engine `deb287481e3ce9468f3434937ced4240a70539ca`.
- Original host: Windows; Android SDK absent.

`ENVIRONMENT.json` contains the original Flutter version metadata and the subsequent Mac verification. Inspect any existing SDK on the new laptop before installing. Prefer the same release from official Flutter sources for reproduction. Do not run `pub upgrade` or `flutter create .` merely to open this existing project. Preserve `pubspec.lock`.

On Windows, `run.ps1` resolves Flutter from project-local `.tooling/flutter`, then `FLUTTER_ROOT`, then PATH. It does not hard-code the old laptop's username. From the extracted project:

```powershell
.\run.ps1 check
.\run.ps1 test
.\run.ps1 preview
```

Or use the installed Flutter directly, which also works on macOS/Linux:

```text
flutter --no-version-check pub get
flutter --no-version-check analyze
flutter --no-version-check test test/app_test.dart tools/export_screens_test.dart
flutter --no-version-check run -d web-server --web-hostname 127.0.0.1 --web-port 5173
```

If port 5173 is busy, pick another port. For an Android run, configure Android SDK/JDK, accept licenses and connect an appropriate device; run `flutter doctor` and verify the actual device/build result.

## Validation already performed on the original laptop

- Analyzer: no issues found.
- 18 checks passed: 17 navigation/form/moderation/responsive tests plus one screenshot export.
- All five core screens were checked at 320 × 640 and 150% text in English and Hindi.
- Release web build passed after the final layout changes.
- Actual browser preview inspected in both languages.
- A non-blocking Cupertino font tree-shaking warning was emitted; this app uses Material icons, which rendered correctly.

Those are historical results. Recheck on the new development environment as appropriate. `verification/` preserves the records and browser captures.

## Package layout

- `lib/`, `android/`, `web/`: current frontend and platform source.
- `assets/`: local fonts, licenses and generated landscape.
- `test/`, `tools/export_screens_test.dart`: validation and screenshot exports.
- `design/organic-v2/`: current screenshots and board.
- `docs/`: UX and organic design notes, including the exact Imagegen prompt and provenance.
- `reference/`: original handoff, user reference image and earlier source.
- `preview/`: existing release web app, included only in the transfer ZIP. The packaged loader uses its bundled local CanvasKit files; the app code/assets match the release build.
- `FILE-MANIFEST.json`: byte sizes and SHA-256 hashes for the packaged files, excluding the manifest itself.
- `tools/package_handoff.py`: reproducible packer and checksum audit.

Excluded: installed SDK, package/build caches, IDE state, Git internals and machine-specific `android/local.properties`. Flutter regenerates local paths during setup. Runtime dependencies still need installation/download for source development.

## Next step

First reproduce the existing UI. Report any real environment issue accurately. Once the preview runs, continue with the user's next requested change instead of restarting design discovery or automatically replacing the current visual direction.
