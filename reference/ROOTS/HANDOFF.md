# ROOTS — complete chat and project handoff

Prepared on 21 October 2026. This folder is portable: open `START-HERE.html` or `Roots-presentation.html` directly in any modern browser. No internet, installation, account, terminal, or localhost server is required to view the designs.

## What the user wants

An Android mobile platform for Indian farmers, with a farmer-facing interface and a separate admin approval panel. Farmers should share their farming experiences, such as trying a seed or growing a crop, through photos and short observations. Regional languages and translation between languages are important.

The main design priority is extreme simplicity for farmers with limited reading and digital literacy: large recognizable controls, very little typing, few choices, and easy photo/voice contribution. The app should look attractive and welcoming so farmers want to return and discover other farmers' experiences.

## The user's latest scope decisions — preserve these

1. This stage is **only a design / UI template to show a teacher (ma'am)**. Do not turn it into a functional app without a new request.
2. The user explicitly said: "koi working feature mat bana bas layout and design bana".
3. The interface should look like a **mobile app**, not a desktop dashboard or marketing website.
4. The user chose **visual mockups first**.
5. The primary layouts should now be **English**. Keep **Hindi reference pictures** to demonstrate the regional-language version.
6. The latest request was to package all files and the chat summary so work can continue on another laptop.

## What has been delivered

Three English high-fidelity portrait screens:

- `mockups/03-home-english.png` — farmer home: greeting, language choice, farming imagery, a prominent share action, crop filters, a community post, listening affordances, and simple bottom navigation.
- `mockups/04-share-english.png` — sharing: large camera target, voice contribution, crop choices, review reassurance, and a send-for-review action.
- `mockups/05-admin-english.png` — admin review: pending queue, farmer post, translation indicator, voice-note preview, approve and ask-for-changes actions.

Two Hindi companion reference images:

- `mockups/01-farmer-home.png` — farmer home in Hindi.
- `mockups/02-share-hindi.png` — sharing flow in Hindi.

Each image is 853 × 1844 pixels. They are static generated UI concepts. All exact generation prompts are saved beside the images as `.prompt.txt` files and embedded in the PNG metadata. They were created with the built-in ImageGen tool.

## Open and present the work

- `START-HERE.html` — entry page with links to the presentation, summary, and continuation prompt.
- `Roots-presentation.html` — self-contained presentation; all five images are embedded. It works by itself offline.
- `index.html` — lighter presentation gallery; keep the accompanying `mockups/` folder beside it. The three English layouts appear first, followed by the two Hindi references. On narrow screens, images stack vertically.
- Individual PNG files can be opened directly or inserted into a presentation.

The previous laptop's `http://127.0.0.1:5173/` preview address is not a hosted website. It will not transfer with the chat. Use the included HTML files directly on the new laptop.

## What does not exist yet

There is no working mobile application, Android project, APK, React/Flutter scaffold, database, API, login, upload, audio recording, live weather, translation service, or moderation backend. Camera, microphone, listening, language and review controls are **pictures in the mockups**. The HTML is only a presentation gallery. No deployment was requested or performed.

The screenshots are generated concept images, not emulator or device captures. The name **Roots** was inferred from the workspace folder and is provisional. Profiles, photographs, posts, counts and weather are illustrative, not real users or live data.

## Visual direction to preserve

The chosen direction is a welcoming village photo album: natural Indian farming imagery, airy light surfaces, forest-green text, fresh lime primary actions, generous rounded containers, and simple outline icons paired with words. Photo and voice sharing should remain prominent. Avoid dense forms, tiny labels, cluttered menus, analytics dashboards, decorative charts, and excessive gamification.

The primary presentation is English; Hindi imagery demonstrates the intended language support. Production language behavior and translation have not been implemented.

`DESIGN.md` documents observed colors, type hierarchy, shapes and components from the delivered images. Its sizes and colors are estimates from the raster concepts, not implemented or accessibility-tested Android tokens. The system status / gesture chrome is also concept-stage and needs Android-specific refinement if native implementation is later requested.

## Original references supplied by the user

- https://www.cosmos.so/e/1277340148
- https://www.cosmos.so/e/702358456
- https://www.cosmos.so/e/1453452954
- https://www.cosmos.so/e/823558592

All four were visually inspected during the session. They feature mobile plant / agricultural UI with light surfaces, green or lime accents, photography and rounded controls.

## Project context and review records

- `PRODUCT.md` — audience, purpose, confirmed scope, language decision and constraints.
- `DESIGN.md` — observed design system and concept-stage limitations.
- `.impeccable/briefs/mobile-concept.md` — direction, screen set and scope.
- `.impeccable/design.json` — design documentation sidecar with illustrative component previews.
- `.impeccable/config.json` — the user chose the comp-first workflow (`buildPath: comp`).
- `.impeccable/review/mockup-review.md` — independent finish review: **ship for static mockup scope**, with no material corrections required for the preview.
- `.impeccable/review/` — any saved presentation verification captures included in the source folder.

The design concept seed was `e9bffd25`, grounded candidate 6, "Village photo album". The initial roll was rerun with network access and corroborated. This is process context, not a user-facing product requirement.

`.impeccable/build/state.json` is a **legacy planning scaffold** started before the user clarified the static-only scope. It remains at the comps phase and names an unused planned artifact (`mockups/home.png`). That path is not a delivered file. Do not interpret this state as a broken app build or automatically start implementation to close its phases. No concept has been recorded as approved for code implementation; the user has only reviewed the visuals so far.

## How to continue in a new chat

Open the extracted `ROOTS` folder as the workspace. Read this file, `PRODUCT.md`, `DESIGN.md`, and the screen images. Paste `CONTINUE-PROMPT.txt` into the new chat. Preserve the latest scope and wait for the user's next requested design change; there is no need to repeat product discovery or re-create the existing images.

If implementation is explicitly requested later, choose an Android stack with the user, then turn the selected concept into real accessible components. Do not present the current PNGs as a functioning app. Future implementation should validate large touch targets, daylight contrast, regional text expansion, native Android system chrome, voice permission states, and clear review feedback.

## Package contents and integrity

`FILE-MANIFEST.json` lists every bundled source file, its size and SHA-256 checksum. The complete handoff ZIP includes the presentation, all five images and their prompts, product/design notes, summary, continuation prompt, and project context. The older `Roots-UI-mockups.zip` is omitted because it duplicates these files; the complete handoff archive replaces it for transfer. No local dependency installation, secret, or account credential is needed to view this project.
