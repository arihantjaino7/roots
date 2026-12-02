# Five-tab navigation and Beej — Windows verification

Verified on 22 October 2026 in the existing extracted Flutter project at `C:\Users\Ariha\OneDrive\Desktop\ROOTS\ROOTS`.

## Delivered layout

- Five bottom items: Home, Crops, Post, Saved and Me, with original canvas icons and a selected-icon pill.
- Help is no longer a bottom item. The fixed floating Beej mascot appears across farmer tabs.
- Transparent 2D mascot artwork generated using the built-in Imagegen tool and saved locally at `assets/images/beej-mascot.png`. Its exact prompt and provenance are in `docs/BEEJ-MASCOT.md`.
- Native Flutter idle bob/breathing/tilt and a tap bounce before opening the chat-layout placeholder. Reduced-motion preferences stop the idle animation. No inactivity timer or automatic help popup.
- A larger lime contribution panel plus a top-right plus and a centre Post action; all reuse the existing demo contribution sheet.
- The invitation and sheet say “first experience” until a sample is submitted in the current memory-only session.
- Six illustrative cards: two wheat, two rice, one apple and one coffee. Wheat/rice allow paging within their selected category.

Search and actual chatbot replies remain unimplemented layout placeholders. Login, sharing, saving and moderation remain local demos. No backend has been added.

## Checks actually run

Existing Windows Flutter **3.47.7 stable / Dart 3.13.5** was reused. No package upgrade, SDK replacement or project recreation.

- `flutter --no-version-check pub get --enforce-lockfile`: passed.
- `flutter --no-version-check analyze`: clean.
- `flutter --no-version-check test test/app_test.dart tools/export_screens_test.dart`: **22 checks passed**.
- The checks include the original navigation/forms/moderation coverage, all five core screens at 320px and 150% text in English/Hindi, crop/card paging, first-post entry points, the five-item bar, mascot tap behavior, and a dedicated test with animation enabled that verifies movement over time. Static layout exports use the supported reduced-motion setting.
- Final clean release web build passed with `--no-web-resources-cdn --no-wasm-dry-run --pwa-strategy=none`.
- Build output was copied into `preview/`; the original iPhone frame was retained. This review build uses bundled CanvasKit and disables service-worker caching. Flutter reports the PWA-strategy option as deprecated; it was accepted by this installed SDK.
- The existing non-blocking Cupertino font tree-shaking warning remains. Material/custom canvas icons rendered correctly.

## Browser verification and artifacts

Preview: **http://localhost:5175/iphone-preview.html**. The included Python server is running on port 5175; this fresh origin avoids old browser caches. Python 3.13.7 is used directly.

The five-icon bar, larger invitation, top-right plus, floating mascot, tap-to-chat layout, category picker, two wheat cards and English/Hindi text were checked in the actual browser frame. The final preview is left on the Hindi farmer home.

- `iphone-beej-home-en.jpg`: English browser layout.
- `iphone-beej-home-hi.jpg`: final Hindi browser layout.
- `iphone-beej-chat-en.jpg`: mascot chat-layout placeholder.
- `design/organic-v2/04-farmer.png` and the five-screen board: updated Flutter widget exports.

The iPhone frame is a browser presentation. No Android/iOS native build or device run was performed.

## Integrity

- `pubspec.lock` is unchanged: `f3280aace2b5e3578d2fab97137a42abfb160c88e3770fd6de4ea374aa765f62`.
- Final `build/web/main.dart.js` and `preview/main.dart.js` match: `139591af4d05c849c6d89bd7d8de4fe22f3907b7494b0f9174b5d324a05c9d0a`.
- The mascot PNG is RGBA, 1234 × 1274 pixels, with alpha ranging from 0 to 255; the generated alpha is preserved.
- Before-edit source is saved under `.tooling/validation/before-beej-v4/`. The supplied ZIP and its original transfer manifest remain untouched.
