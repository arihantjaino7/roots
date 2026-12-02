# Beej as the chatbot button — Windows verification

Verified on 22 October 2026 in the existing extracted ROOTS Flutter project.

The floating Beej character itself now opens the existing chatbot-layout sheet on a tap while playing its touch reaction. The Ask/पूछें bubble continues to open the same sheet. The button has a hand cursor and the accessible name “Open Beej chat” / “बीज से बात करें”. It responds on release without waiting for a double tap. Hold/stroke/hover animations remain; the in-chat avatar remains playful without reopening the sheet.

Checks actually run with the existing Flutter 3.47.7 / Dart 3.13.5 SDK:

- `flutter --no-version-check analyze`: clean.
- `flutter --no-version-check test test/app_test.dart tools/export_screens_test.dart`: **25 checks passed**. The chat-navigation test now taps the character itself and separately verifies the Ask bubble. The animation test confirms that repeated body taps animate and open chat. Existing hold/drag/hover checks pass.
- `flutter --no-version-check pub get --enforce-lockfile`: passed.
- Clean release web build passed with `--no-web-resources-cdn --no-wasm-dry-run --pwa-strategy=none`; copied into `preview/` while preserving the iPhone wrapper. Existing non-blocking Cupertino font and deprecated PWA-option notices remain.
- Browser at **http://localhost:5175/iphone-preview.html**: clicked the actual “Open Beej chat” character control, confirmed the chat sheet, returned to stories and checked the Hindi button label. Final tab is on Hindi farmer home.

Browser artifacts: `iphone-beej-button-chat-en.jpg` and `iphone-beej-button-home-hi.jpg`.

`pubspec.lock` unchanged: `f3280aace2b5e3578d2fab97137a42abfb160c88e3770fd6de4ea374aa765f62`.

Release preview JavaScript SHA256: `6ee500fe2067a5a79105a3ece9e27f5bc39db0b957d56103ee7327c664c1a5d3`.

The chatbot remains the existing frontend placeholder. No backend or real replies were added. The iPhone frame is a browser presentation; no native Android/iOS build or physical-device run was performed.
