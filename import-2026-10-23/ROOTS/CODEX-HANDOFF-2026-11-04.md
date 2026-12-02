You are continuing work on the ROOTS farmer app in:
/Users/arihantjain/Desktop/ROOTS/import-2026-10-23/ROOTS

Another assistant (Claude Code) audited this project on 4 November 2026 and made changes. Read this first, then README.md. This folder is not a git repo, so there is no diff to look at; the changed files are listed below.

## 1. What the audit found (before the changes)

- The real entry point is lib/main.dart -> RootsApp(api: RootsApi()) -> ConnectedFarmerScreen / ConnectedAdminScreen in lib/src/connected_screens.dart. The api == null screens in screens.dart and farmer_community.dart are the older UI-only code; test/app_test.dart only covers those.
- preview/ (served by tools/serve_preview.py and the iPhone launchers) is an OLD UI-only build from 23 Oct with no API calls. The connected web build is build/web/ (served by tools/demo.py on port 5174).
- Pending -> admin review -> approval -> feed is correct and enforced server-side. Roles, ownership and logout are enforced server-side.
- OTP was fully fake: fixed codes returned in the API response, and the default Spring profile was "demo", so a deployed server would expose the seeded admin (9000000001 / 654321).
- The database is file-backed H2 in MySQL mode. MySQL/Docker has never been run.
- Beej (ai-service/main.py) is a keyword FAQ over 6 hardcoded entries, not an LLM or RAG. Keywords such as "kisan", "किसान", "pm" and "save" cause wrong matches (for example "मैं किसान हूँ… कीड़े" returns the PM-KISAN answer).
- No push notifications, no translation, a static 4-point map, and lease/friends are local state only.
- The APK has http://127.0.0.1:8080/api compiled in and needs a Mac backend plus `adb reverse`. Cleartext HTTP is enabled only in the debug manifest, and release is signed with the debug key.
- Other open bugs:
  - The feed is unpaginated and returns base64 photos inline.
  - A post's language is taken from the UI toggle, not from the text (connected_screens.dart, the submit() request body).
  - Photo validation checks magic bytes only.
  - The token is stored in plain SharedPreferences.
  - There are no schema migrations.
  - An admin cannot unpublish an approved post, and there is no review audit trail.

## 2. What was changed (priorities 1 and 2 of the audit)

### Priority 1: the demo profile is now opt-in

- **backend/src/main/resources/application.properties**
  - Removed `spring.profiles.default=demo`.
  - Added the `roots.sms.*`, `roots.limits.*` and `roots.bootstrap-admin-*` properties.
  - Added `roots.allow-demo-non-loopback`.
  - Added `server.forward-headers-strategy`.
- **backend/src/main/java/in/roots/api/Operations.java** (new) contains three classes:
  - **StartupGuard:** startup fails when there is no profile and the SMS URL or token is missing, when the SMS URL is not https (localhost allowed), or when the demo profile listens on anything other than 127.0.0.1 without `ROOTS_ALLOW_DEMO_NON_LOOPBACK=true`. It also logs a warning when H2 is used outside demo.
  - **AdminBootstrap:** `ROOTS_BOOTSTRAP_ADMIN_PHONE` creates or promotes one admin at startup.
  - **Maintenance:** an hourly @Scheduled job deletes expired challenges and sessions and purges the rate-limit buckets.
- **RootsApplication.java:** added @EnableScheduling.
- **RootsApi.java:** DemoSeed now has @Order(1) so that it runs before AdminBootstrap.
- **tools/demo.py:** now starts the jar with `--spring.profiles.active=demo`.
- **compose.yaml:** the profile is now `${ROOTS_PROFILE:-demo}`, with `ROOTS_ALLOW_DEMO_NON_LOOPBACK` set and the SMS and admin variables passed through.
- **.env.example:** documents the production variables.

### Priority 2: a real OTP path

- **backend/src/main/java/in/roots/api/SmsSender.java** (new): the SmsSender interface plus WebhookSmsSender, which POSTs `{"to":"+91…","message":"…","sender":"…"}` with `Authorization: Bearer <ROOTS_SMS_TOKEN>` to `ROOTS_SMS_URL`. Any 2xx reply counts as sent. MSG91, Twilio and similar providers need either a relay or another SmsSender class. Indian SMS also needs DLT template registration.
- **backend/src/main/java/in/roots/api/RateLimiter.java** (new): an in-memory sliding-window limiter. It only works for a single API instance.
- **RootsApi.java /auth/start:**
  - Outside demo, the code is a random 6-digit number, sent by SMS and never returned by the API.
  - If the SMS fails, the API returns 503 and deletes the challenge, so no cooldown starts.
  - The response is identical for registered and unregistered numbers; the old 404/409 responses are gone.
  - Limits: 20 starts per IP per hour, 5 per phone per hour, and the existing 30-second resend gap.
  - The demo profile still uses fixed codes and returns `demoCode`.
- **RootsApi.java /auth/verify:** 30 attempts per IP per 10 minutes, on top of the existing 5 per code. An unknown number with no registration name gets 404 "has not joined yet" only after the correct code is entered, and the code is then consumed. Re-registering an existing number signs in to the existing account.
- **lib/src/connected_screens.dart (_VerificationState):** shows "We sent a 6-digit code by SMS" when the response has no `demoCode`, instead of printing "null".
- **README.md:** new section "Real SMS sign-in (non-demo)".

### Tests

- **backend/src/test/java/in/roots/api/RootsApiTest.java:** updated for no-enumeration, with the limits raised for the demo tests.
- **backend/src/test/java/in/roots/api/RootsApiProductionTest.java** (new, 6 tests) runs with no profile against a fake local SMS gateway. It checks that:
  - the code goes by SMS and is never returned;
  - the demo admin does not exist and the bootstrap admin does;
  - known and unknown numbers get the same response;
  - a gateway failure returns 503 without starting a cooldown;
  - the per-IP limit works;
  - unsafe configurations refuse to start.
- **test/connected_test.dart:** a new test for SMS delivery without `demoCode`.

### Presentation

- **web/android-preview.html** (new): a Pixel-style Android frame (412 × 915 dp) that iframes ./index.html. It is copied into build/web/, so it is served at http://127.0.0.1:5174/android-preview.html.

## 3. Verified results

- Backend: `mvn test` passes 9/9 (3 RootsApiTest + 6 RootsApiProductionTest), and backend/target/roots-api-0.2.0.jar has been rebuilt.
- The rebuilt jar with no profile exits with "SMS provider not configured". With the demo profile it starts and returns `demoCode`.
- Flutter: `flutter analyze` reports no issues and `flutter test test/` passes 34/34. Both were run in a temporary copy using the project-local SDK and the tools/macos-sdk-bin wrapper.
- FastAPI: 3/3 tests pass.
- Live demo via tools/demo.py: farmer login, admin login, feed, admin queue, Beej in English and Hindi, and the map endpoint were all checked through the API.

## 4. Not done / not verified

- The APK (deliverables/ROOTS-progress-debug.apk) and build/web have NOT been rebuilt with the new Flutter verification text. The demo still works because it returns `demoCode`, but against a non-demo backend the old build would show "Verification code: null". Rebuild both.
- WebhookSmsSender has never been tested against a real SMS provider.
- The Android emulator integration test (integration_test/demo_test.dart) was not re-run after these changes.
- MySQL/Docker has still never been run.
- The remaining audit priorities are still open:
  1. MySQL + Flyway migrations + HTTPS hosting + a release-signed APK with an HTTPS API_URL + secure token storage.
  2. Move photos out of the database, re-encode them and strip EXIF, and paginate the feed.
  3. Device-test camera, gallery, dictation, read-aloud, edit/resubmit and logout; fix post-language detection; fix or narrow Beej's keyword matching.

## 5. Unrelated files to ignore

/Users/arihantjain/Desktop/ROOTS/server.js, public/ and data/ (in the OUTER ROOTS folder) are a separate throwaway web demo. They are not part of this app. Do not build on them; delete them only if the user agrees.

Keep the existing code style (terse Java with one-space indents, Copy(english, hindi) strings in Flutter) and preserve the lockfiles.
