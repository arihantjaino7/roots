# Pixel Beej — Windows verification

Verified on 22 October 2026 in the existing extracted Flutter project at `C:\Users\Ariha\OneDrive\Desktop\ROOTS\ROOTS`.

## Current character and interactions

The previous rounded bitmap has been replaced in the running app by an original squarish 2D pixel character inspired by the supplied reference. Native Flutter canvas parts include an earthy seed shell, cream face, square eyes, pink cheeks, two leaves, hands and feet. No new image generation or animation package was used. The old bitmap remains as history but is no longer bundled or loaded.

- Idle: uneven blinking, independent hand and leaf movement, occasional wave and relaxed sit.
- Body tap: cycles hop, wink and cheerful reactions. Double tap celebrates.
- Crown tap: leaf ruffle/fold. Side tap: hand wave.
- Hold: sits, closes eyes and folds leaves. Release: stretches back.
- Stroke/drag: eyes follow touch while body and leaves wobble; release recovers.
- Desktop hover: pointer-following gaze and curious lean.
- Reduced-motion preferences stop continuous animation.

The character stays in its existing lower-right position. Touching it plays with it; the separate Ask / पूछें bubble opens the existing chat-layout placeholder. The larger chat-sheet character is interactive too. There is no actual chatbot service, automatic help popup or inactivity monitoring. Navigation, sample feeds, first-post invitation, forms and memory-only behavior remain in place.

Source: `lib/src/beej_character.dart` and `lib/src/farmer_mascot.dart`. Supplied reference: `reference/mascot-v2/pet-style-reference.png`.

## Checks actually run

Existing Windows Flutter **3.47.7 stable / Dart 3.13.5** was reused.

- `flutter --no-version-check pub get --enforce-lockfile`: passed.
- `flutter --no-version-check analyze`: clean.
- `flutter --no-version-check test test/app_test.dart tools/export_screens_test.dart`: **25 checks passed**.
- Animation checks sample open/closed eyes and independently moving hands/leaves over time; repeated taps produce different reactions. Gesture tests cover held rest, folded leaves, drag wobble, touch gaze and desktop hover/reset.
- Existing forms, navigation, crop paging, saved stories, moderation and all five core screens at 320px / 150% text in English and Hindi still pass.
- A clean release web build passed with `--no-web-resources-cdn --no-wasm-dry-run --pwa-strategy=none`; output was copied into `preview/`, preserving the iPhone wrapper.
- The installed SDK accepts the deprecated PWA-strategy flag. The pre-existing non-blocking Cupertino font tree-shaking warning remains; the Material and canvas icons render correctly.

## Browser review

The included Python server was started on port **5175** with Python **3.13.7**. Final preview: **http://localhost:5175/iphone-preview.html**. The ready build disables service-worker caching and bundles CanvasKit.

The actual browser review confirmed the pixel character on farmer home, pet activation staying on home, the separate Ask bubble opening the chat placeholder, return to stories and Hindi labels. The final tab is left on Hindi farmer home. Touch/hold/drag and pointer-animation assertions were run in Flutter widget tests; this is not a physical-phone gesture test.

- `iphone-pixel-beej-home-hi.jpg`: final Hindi browser screenshot.
- `iphone-pixel-beej-chat-en.jpg`: English chat placeholder with the native character.
- `beej-pixel-poses.png`: exported Idle, Blink, Wave and Rest artwork poses.
- `design/organic-v2/04-farmer.png` and `design/organic-v2/roots-organic-board.png`: refreshed widget exports.

The iPhone frame is a browser presentation. No Android/iOS native build or physical-device run was performed.

## Integrity

- `pubspec.lock` unchanged: `f3280aace2b5e3578d2fab97137a42abfb160c88e3770fd6de4ea374aa765f62`.
- Final `build/web/main.dart.js` and `preview/main.dart.js` SHA256: `1aa3c53572f65f2d59265da54e6ec08e84d696ac1c8a9da9446dd86f1a519de2`.
- Before-edit sources: `.tooling/validation/before-pixel-beej/`.
- The original ZIP and transfer-baseline manifest remain untouched. No package upgrade, SDK replacement, backend work or project recreation.
