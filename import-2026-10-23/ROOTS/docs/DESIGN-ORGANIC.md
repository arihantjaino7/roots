Latest 23 October 2026: Lease / Borrow + Notifications (General / Government Schemes), cute Add Friends icon replacing the top plus, contribution panel removed, real next-story peek on the right. Post still opens sharing. All new requests/listings are session-only demos; live scheme updates are not connected. Mac: analyzer clean, 32 tests passed, release web build passed. Current screenshot: verification/iphone-story-peek-en.png. Older Windows results and older UI descriptions below are historical.

# ROOTS — organic reference study 02

Current swipe direction: right-to-left advances to the next story; left-to-right returns to the previous story, including within a crop category.

## Current mascot pass — reference-led pixel puppet

The latest reference replaces the rounded generated mascot with an original earthy square seed-shell pet. A small cream face, square black eyes, stepped outlines and leaf crown keep the quiet pixel-pet feel. The drawing is native Flutter code so eyes, hands, leaves, shell and feet can act separately. There is no bitmap-only wobble: blink/wink, gaze, hand waves, leaf folding/ruffling, sitting and body squash/tilt have independent channels.

Tap the character itself to open the chat demo with a reaction; its small Ask/पूछें bubble is another entry. Holding/stroking still plays, and desktop hover follows the cursor. The character inside the chat sheet is interactive. Existing navigation, contribution controls, crop photos and layout remain. No automatic help popup or backend was added.

## Previous navigation and mascot pass — 22 October 2026

Five clear destinations replace the previous four-item farmer bar: Home, Crops, Post, Saved and Me. WhatsApp-style selection highlights the icon area; the labels remain visible. All five icons are original Flutter canvas drawings with consistent rounded strokes and small farming details. The centre plus and top-right plus reuse the existing demo contribution sheet. The lime contribution panel is larger again and uses a first-experience invitation until a local sample is submitted.

Chat is represented by the floating Beej character rather than a Help tab. The original 2D artwork is in `assets/images/beej-mascot.png`, with its exact Imagegen prompt in `BEEJ-MASCOT.md`. Native Flutter motion provides a small continuous bob/breathing sway and a tap bounce; reduced-motion preferences disable the loop. Home's footer reserves space for this fixed companion, keeping save/next controls available. No automatic inactivity prompt or actual chatbot/search integration is implemented.

Two additional illustrative wheat/rice cards allow category-specific swipe review. The original palette, bilingual interface and five core app routes remain.

## Previous farmer-home layout update — 22 October 2026

The latest requested pass simplifies farmer home while keeping the palette and the five existing screen routes. Search is the first large field; sharing is a single compact lime action. Four clearly labelled crop photographs replace the text-only crop chips. One community example is visible at a time, with a rightward swipe or a labelled Next button to advance. The persistent Help item in bottom navigation reserves the chatbot's place without covering stories. Search and chat are layout placeholders; no search engine, chatbot, backend or agricultural advice has been added.

The crop photos are existing web photographs bundled locally, with sources in `CROP-PHOTO-CREDITS.md`. No image generation was performed in this pass. Existing farm imagery and crop drawings are preserved. `design/organic-v2/04-farmer.png` and the five-screen board are exported from the updated Flutter widgets.

The user's new reference is a set of cream and forest-green phone designs over a photograph of farm rows. The new request authorises trying this direction on the existing Flutter frontend.

## Interpretation

- Warm cream `#F5EBD8` is the default app background.
- Forest green `#29441F` carries primary actions and prominent sections.
- Fresh lime `#E0EB98` highlights the farmer's contribution action.
- Fine green outlines and capsule shapes echo the reference's circled words and labels.
- Display type is lighter and upright; the paper draft's handwritten headings are removed from the current UI.
- Farm photography appears in the opening screen and the desktop review background. Separate wheat and rice illustrations identify sample crops.
- The reference's arbitrary percentage is not used as app data. The admin's large count is the actual number of pending sample posts.

Main buttons remain at least 58 logical pixels tall. Hindi is available throughout. Registration still needs only a name and phone number, with village optional. The desktop review shell is not part of the Android mobile interface.

## Deliverables

- Current Flutter source: `lib/`.
- Current board: `design/organic-v2/roots-organic-board.png`.
- Individual screens: `design/organic-v2/01-welcome.png` through `05-admin.png`.
- Earlier source: `reference/paper-v1/lib/`; earlier paper board remains under `design/`.

## Generated image asset

Saved project asset: `assets/images/farm-landscape.png`.

Created with the **built-in Imagegen tool**, not the fallback CLI. It is a generated illustrative landscape, not a photograph supplied by a real farmer. The original generated file is retained under the Codex generated-images directory. The wheat/rice art is native Flutter canvas code, and app screens are captured from actual widgets.

Final image prompt:

> Use case: photorealistic-natural. Asset type: photograph used behind an Indian farmer community mobile app UI and as the background of its design presentation. Create one polished but natural agricultural landscape photograph, landscape 3:2 format. A small Indian vegetable farm in the plains, straight rich green crop rows and dark earthen paths leading toward a distant low tree line, softly hazy pale blue sky in the top quarter, late afternoon warm sunshine coming from the right. Eye level viewpoint, real soil texture and believable leaves, calm, welcoming, earthy greens and warm cream light, premium organic editorial photography inspired by minimal natural-food branding. No people, no buildings in foreground, no tractors, no mountains, no packaging, no text, no letters, no logos, no watermark, no app interface. Keep sufficient field detail in lower half and clean horizon for flexible cropping.

All login, contributions and review decisions are UI samples. Real OTP, recording, uploads and moderation APIs are still outside this design pass.
