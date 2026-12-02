# Verification — 21 October 2026

- Flutter 3.47.7 stable, Dart 3.13.5 installed in the project-local SDK.
- `flutter analyze --no-pub`: no issues found.
- `flutter test --no-pub test/app_test.dart tools/export_screens_test.dart`: 18 tests passed (17 UI checks plus one export).
- `flutter build web --release --no-pub --no-wasm-dry-run`: succeeded; output is `build/web/`.
- `run.ps1`: PowerShell parser check passed.
- Browser preview inspected at `http://127.0.0.1:5173`: opening, Hindi labels, login and farmer dashboard.
- `design/roots-paper-board.png` and the five individual PNGs are actual Flutter widget captures with the bundled fonts.
- `verification/browser-farmer.png` is a screenshot of the running browser preview.

The release build emitted a non-blocking Cupertino font-family tree-shaking warning. The app uses Material icons, which rendered correctly in the captures and browser inspection.

`flutter doctor -v` confirms Android SDK is absent and no Android device is connected. APK compilation and an actual Android phone/emulator run have not been performed. The SDK is intentionally invoked by its local path rather than modifying the system PATH. Windows desktop C++ tools are also absent; Windows desktop is not the target.

These checks verify frontend behavior and layout, not real authentication, backend permissions or farmer usability. All accounts and content are sample UI states.
