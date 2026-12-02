# ROOTS · connected Android milestone

The latest Flutter UI is now connected to a Java 21 / Spring Boot backend and Python / FastAPI Beej service. Work is in this folder; the outer ROOTS folder contains older history.

## Show it tomorrow

From the outer ROOTS folder, double-click **START-DEMO.command**. Or, from this folder:

```sh
python3 tools/demo.py --open
```

Open http://127.0.0.1:5174. Keep the terminal open. Ctrl+C stops services started by the launcher. Demo logs are in `.run/`; database files are in `backend/data/` and survive restarts.

| Account | Mobile | Local demo code |
| --- | --- | --- |
| Farmer | 9876543210 | 123456 |
| Admin | 9000000001 | 654321 |

These accounts and fixed codes exist only in the **demo** profile, which the launcher turns on with `--spring.profiles.active=demo`. Started without a profile, the API refuses to boot until a real SMS gateway is configured (see below).

New farmers can register with a fictitious valid-format Indian number, name and village. Their demo code is 123456. The app labels the code as local: **no SMS is sent**. Codes expire in five minutes, allow five failed attempts, cannot be reused, and have a 30-second resend delay. Admin rights come from the database, never from the entry button.

## Real SMS sign-in (non-demo)

Run the API without the demo profile and set:

| Variable | Meaning |
| --- | --- |
| `ROOTS_SMS_URL` | HTTPS endpoint of your SMS gateway or relay (required) |
| `ROOTS_SMS_TOKEN` | Bearer token sent to that endpoint (required) |
| `ROOTS_SMS_SENDER` | Sender name included in the request (default `ROOTS`) |
| `ROOTS_BOOTSTRAP_ADMIN_PHONE` | Creates, or promotes, this one number as admin at startup |
| `ROOTS_FORWARD_HEADERS` | `native` only when a trusted proxy sets `X-Forwarded-For` |

The API POSTs `{"to":"+91…","message":"…","sender":"…"}` with `Authorization: Bearer <token>` and treats any 2xx reply as sent. Gateways with a different format (MSG91, Twilio, etc.) need a small relay or a new `SmsSender` class in `backend/src/main/java/in/roots/api/SmsSender.java`. Indian SMS also needs DLT sender and template registration with your provider; the message text is `roots.sms.template` in `application.properties`.

In this mode codes are random, never returned by the API, and the response is the same whether or not the number is registered. An unknown number learns it has not joined only after entering the code. Limits: 20 code requests per connection per hour, 5 per number per hour, 30-second resend delay, 30 verify attempts per connection per 10 minutes, 5 per code. Expired codes and sessions are deleted hourly. The limits are in memory, so they apply per API instance.

The API will not start if: no profile is set and the SMS URL or token is missing; the SMS URL is not HTTPS (localhost excepted); or the demo profile listens on anything other than 127.0.0.1 without `ROOTS_ALLOW_DEMO_NON_LOOPBACK=true` (set only inside the private Docker network).

The webhook sender is tested against a local fake gateway, not a real SMS provider.

Suggested demonstration:

1. Sign in as a farmer. Search or filter stories; open one and save it.
2. Tap Post. Select a crop, add a title and experience; attach a JPEG/PNG from Gallery if desired. Send for review.
3. Me → My experiences shows **Waiting for review**. It is absent from the public community feed.
4. Sign out. Use Admin sign in with the admin account above. Approve the submission or ask for a change.
5. Sign back in as the farmer. Refresh; approved content appears in the feed. Requested changes show the admin’s reason and can be edited/resubmitted.
6. Tap Beej and ask “How do I share an experience?” or “मिट्टी की जाँच कैसे करें?”
7. Open the top-right community icon for the map. Markers are labelled sample district locations, not real farmers.
8. Reload the app to demonstrate account restoration and durable stories/bookmarks.

## Android

The installable file is `deliverables/ROOTS-progress-debug.apk` (version 0.2.0+2).

The debug APK uses `http://127.0.0.1:8080/api` and is for local development. Connect a USB-debugging Android phone or emulator, start the demo server, then:

```sh
bash tools/android-demo.sh install
```

This sets `adb reverse tcp:8080 tcp:8080`, installs the APK and opens ROOTS. Keep USB connected and the backend running on the Mac. The APK is not a self-contained offline backend. Debug cleartext access is enabled only in the debug manifest; release traffic must use HTTPS.

To rebuild:

```sh
bash tools/android-demo.sh build
```

For an Android emulator without adb reverse, compile with `--dart-define=API_URL=http://10.0.2.2:8080/api`. For a deployed backend use an HTTPS URL. Runtime scripts discover Java, SDK, Maven and Python tooling under the outer `.tooling/`; these are local tools, not files to commit or send as source.

Voice dictation uses the device speech service with microphone permission and may need connectivity. Read-aloud uses installed system voices. Both require a device/browser that supports the language. Dictation text is editable. Camera/gallery selection rejects unsupported or oversized files; text-only submissions also work.

## Stack and scope

| Layer | Implementation |
| --- | --- |
| App | Flutter/Dart; existing UI and Beej character retained |
| API | Java 21, Spring Boot 3.5.7, JDBC, server validation and role checks |
| Database | Verified local persistent H2; MySQL connector + Docker setup included |
| Assistant | Python/FastAPI; keyword retrieval from six reviewed bilingual knowledge entries; source links |
| Maps | flutter_map / OpenStreetMap; attributed, no location permissions, sample districts |

The assistant is **curated retrieval**, not an LLM or full RAG pipeline. Unknown questions receive a useful fallback; it does not invent crop diagnoses or pesticide doses. User posts remain in the author’s original language; automatic translation is pending. Lease / Borrow explicitly explains its next-milestone status. Real friend requests, direct messaging, live weather/market feeds, push notifications and government-feed ingestion are pending.

Local demo sessions are saved in app preferences, while only hashed session tokens are stored in the database. Before a public pilot, connect and test a real SMS gateway, move rate limits to a shared store if running more than one API instance, add secure mobile token storage, HTTPS hosting, private object storage for media, versioned DB migrations, moderation auditing, pagination, privacy/account deletion flows and operational monitoring. Do not expose the demo profile publicly: its codes and accounts are intentionally shown for review.

## MySQL development setup

Docker is not installed on this Mac, so this path is configured but not runtime-verified here. Local H2 is a convenience for the presentation, not a proposed replacement for MySQL.

```sh
cp .env.example .env
# Set two distinct local passwords in .env.
docker compose up --build
```

For a connected physical phone while an emulator is also running, set `ANDROID_SERIAL` to the phone serial shown by `adb devices` before running the installer.

The API uses the same SQL schema and endpoints with the MySQL JDBC driver. MySQL storage lives in the `roots-mysql` Docker volume. To use an existing database, set `DB_URL`, `DB_USER`, `DB_PASSWORD`. `AI_URL` defaults to http://127.0.0.1:8001. `CORS_ORIGINS` defaults to the local browser ports; restrict it when hosting.

## Development checks

Use project-local Java/Maven or Java 21 and Maven on PATH:

```sh
cd backend
mvn test package
cd ../ai-service
python3 -m venv .venv
.venv/bin/pip install -r requirements.txt pytest httpx
.venv/bin/python -m pytest -q
```

Flutter: `bash run.sh check`, `bash run.sh test`, or `flutter test test/`. On this Mac, the installed macOS 27 SDK and linker mismatch needs the narrow project-local wrapper for native dependency tests:

```sh
PATH="$PWD/tools/macos-sdk-bin:$PATH" bash run.sh test
```

The wrapper is only for this machine’s Flutter tests; it does not modify global Xcode settings or affect Android builds. Lockfiles are committed inputs; preserve them.

## Main source

- `lib/main.dart`: launches the connected app.
- `lib/src/api.dart`: HTTP client, session handling and post model.
- `lib/src/connected_screens.dart`: verified sign-in, live farmer/admin flows, contributions, assistant and map.
- `lib/src/app.dart`: navigation, language and restored account state.
- `lib/src/farmer_home.dart`: existing photo/story deck, now accepting live stories and working search.
- `backend/src/main/java/in/roots/api/`: auth, profile, posts, saves, review and assistant gateway.
- `backend/src/main/resources/schema.sql`: relational schema shared by H2/MySQL.
- `ai-service/main.py`: bilingual retrieval service.
- `compose.yaml`: optional MySQL + Spring + FastAPI local deployment.

Earlier UI-only screens remain available to existing visual tests through `RootsApp()` without an API. The actual `main.dart` always supplies `RootsApi`; the shipped app uses real backend calls.

Native evidence and detailed verification limits: `verification/PROGRESS-2026-11-03.md`.
