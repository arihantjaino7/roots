# Simplified farmer-home layout — Windows verification

Verified on 22 October 2026 in the extracted existing project at `C:\Users\Ariha\OneDrive\Desktop\ROOTS\ROOTS`.

## Scope

Layout only: prominent search field, compact sharing action, four crop photo categories, one local story per horizontal page, and a persistent Help entry with an unavailable-chat placeholder. Search and chatbot services are not implemented. Local category/card navigation is provided for reviewing the layout. Existing memory-only sharing, saved stories, login and moderation remain demos.

## Environment and checks actually run

- Existing Windows x64 Flutter 3.47.7 stable / Dart 3.13.5 SDK reused from the parent workspace's `.tooling/flutter`; no SDK upgrade or project recreation.
- Existing Python 3.13.7 used directly. The `py -3` launcher did not detect this installation, so the server uses the installed `Python313/python.exe`.
- `flutter --no-version-check pub get --enforce-lockfile`: passed.
- `flutter --no-version-check analyze`: no issues found.
- `flutter --no-version-check test test/app_test.dart tools/export_screens_test.dart`: all **20** checks passed, comprising the original 18 and two checks for paging/category reset and the Help placeholder.
- The exporter now preloads the four added crop assets so its screenshots contain the photographs.
- Final web build after clearing generated build caches: `flutter --no-version-check build web --release --no-web-resources-cdn --no-wasm-dry-run`: passed. Its files were copied to `preview/`; the original iPhone wrapper was retained. Bundled local CanvasKit is used.
- A non-blocking Cupertino font tree-shaking warning was emitted. This interface uses Material icons, which were visually checked.

## Browser review

Current preview: **http://localhost:5174/iphone-preview.html**. Port 5174 and the fresh hostname were used to avoid a previously cached app on port 5173. The included Python server serves the extracted project's `preview/` directory.

The updated iPhone presentation was checked in English and Hindi. The four photo thumbnails, single story card, compact share action, next-card navigation, category preview and Help placeholder were reviewed. The iPhone frame is a browser mockup, not a native iOS build or device run.

- `iphone-simple-home-hi.jpg`: final browser capture of the Hindi farmer layout, including a selected rice category.
- `iphone-help-layout-hi.jpg`: browser capture of the reserved chatbot layout.
- `design/organic-v2/04-farmer.png` and `roots-organic-board.png`: updated Flutter widget exports.

No Android or iOS build/device run was performed.

## Preservation and output integrity

The welcome, login, registration, admin and shared-widget source outside the farmer screen remain identical to the ZIP (apart from adding the farmer-layout import). `lib/main.dart`, `lib/src/app.dart`, `lib/src/copy.dart`, `lib/src/sketch.dart`, the original farm landscape and the iPhone wrapper remain byte-identical. The four sourced crop photos have credits in `docs/CROP-PHOTO-CREDITS.md`; no image generation was used.

- Unchanged `pubspec.lock` SHA-256: `f3280aace2b5e3578d2fab97137a42abfb160c88e3770fd6de4ea374aa765f62`.
- Matching final `build/web/main.dart.js` and `preview/main.dart.js` SHA-256: `57c60c4157bf8c5c3cdc6b58adf167fed5a1eb66112dc445886dbbb9ed8acc6c1`.

The original transfer manifest predates these requested edits and has not been replaced. Before-edit source/design copies are under `.tooling/validation/before-simple-home/`; the supplied ZIP remains unchanged.
