# Story swipe direction — Windows verification

The story deck now uses the standard leftward gesture: right-to-left advances to the next story; left-to-right returns to the previous story. Full and crop-filtered feeds use the same direction. Mouse drag is enabled for this deck so the browser preview can be checked directly. Existing Next/Previous buttons and other app behavior are preserved.

Existing Flutter 3.47.7 / Dart 3.13.5 was reused. `flutter --no-version-check analyze` is clean. `flutter --no-version-check test test/app_test.dart tools/export_screens_test.dart` passed **25 checks**. The existing paging test now checks both touch and mouse in both directions, category reset, Next and leftward paging within wheat.

`flutter --no-version-check pub get --enforce-lockfile` passed; no package upgrade or project recreation.

A clean release web build passed with `--no-web-resources-cdn --no-wasm-dry-run --pwa-strategy=none`; output was copied into `preview/` with the iPhone wrapper preserved. The existing non-blocking Cupertino font and deprecated PWA-option notices remain.

Browser at **http://localhost:5175/iphone-preview.html**: a real mouse drag across the story card from right to left advanced **1/6 → 2/6**; the reverse drag returned **2/6 → 1/6**. The final preview is left on Hindi home. Screenshot after advancing: `iphone-left-swipe-next-en.jpg`.

Final preview JavaScript SHA256: `d929aa70bc022a5f9450c0b3a8d8df8cbb07b003bf057fe8a0e92b959bbad4db`.

`pubspec.lock` is unchanged: `f3280aace2b5e3578d2fab97137a42abfb160c88e3770fd6de4ea374aa765f62`.

The iPhone frame is a browser presentation. No native Android/iOS build or physical-device run was performed.
