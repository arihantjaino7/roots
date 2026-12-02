# Beej — ROOTS farming companion

## Current pixel puppet — 22 October 2026

The latest user request replaces the rounded bitmap with a squarish 2D/pixel character guided by `reference/mascot-v2/pet-style-reference.png`. The current character is original Flutter canvas artwork in `lib/src/beej_character.dart`. The brown seed shell, inset cream face, square eyes, stepped outlines and leaf crown are independently drawn parts. It does not load the earlier generated PNG and no new image generation was used for this pass.

`lib/src/farmer_mascot.dart` controls blink, wink, gaze, left/right hand rotation, left/right leaf rotation and folding, body squash/tilt, sitting and foot lift separately. Idle includes irregular blinks, a small wave and a brief relaxed pose. Mobile gestures provide leaf ruffling, hand waving, alternating body-tap reactions, double-tap celebration, a held sleepy sit and stroke/drag wobble with a release response. Desktop pointer hover adds eye following and a curious lean. Motion stays inside the fixed companion's bounds, and reduced-motion settings stop the idle loop.

Tap the **character itself** to open the chat layout while it reacts. The **Ask / पूछें** bubble opens the same layout. Holding or stroking still plays with the character. Its button label is “Open Beej chat” / “बीज से बात करें”, and the pointer uses a hand cursor. The floating button does not wait for double-tap recognition. The chat sheet also uses the interactive native puppet; tapping that avatar plays without reopening the sheet, and double tapping it celebrates. The chatbot is still a placeholder. No inactivity monitoring or automatic popup has been added.

## Earlier bitmap artwork — superseded

An original project mascot generated with the built-in Imagegen tool on 22 October 2026. Asset: `assets/images/beej-mascot.png`. The PNG keeps its generated transparency and is copied into this project; it does not depend on the generated-images directory at runtime.

The character is a cream seed/sprout buddy with leaf hands, a straw farmer hat and green boots. It is an original farming character, not a copy of a Codex pet. Flutter supplies a gentle idle bob, breathing/tilt and a tap bounce before the chat-layout placeholder opens. Its position stays fixed above the bottom bar on farmer pages. Reduced-motion preferences stop the continuous movement. No inactivity tracking or automatic help popup is implemented.

The five navigation icons are original Flutter canvas drawings in `lib/src/farmer_navigation.dart`, rather than generated bitmaps. Their destinations are Home, Crops, Post, Saved and Me. The mascot is outside this bar.

## Generation prompt

Use case: illustration-story. Asset type: transparent 2D mascot character for the existing ROOTS Flutter farming app, shown as a small always-visible floating companion. Create one original very cute little farm sprout creature called Beej: a plump warm-cream seed-shaped body, two small green leaf arms, tiny forest-green boots, rosy cheeks, large friendly dark oval eyes and a tiny smile. A small woven golden straw farmer hat with a green band sits above the eyes, with a pair of fresh green seedling leaves peeking from the hat. Charming soft flat 2D cartoon game-pet style with clean forest-green outlines, rounded silhouette, restrained cel shading, no 3D rendering, no realism. The character stands facing the viewer with one leaf hand slightly raised in a welcoming wave. Palette matches cream #F5EBD8, forest #29441F, lime #E0EB98 with warm straw yellow. Centered full body, all leaves, hands, hat and boots clearly inside the frame with generous transparent padding, silhouette readable at 80px high. A single character only. Genuinely transparent background and alpha, no solid background, no checkerboard, no badge, no ground plane, no scenery, no speech bubble, no writing, no text, no logo, no watermark. Original farming personality inspired by the friendliness of a desktop companion, without copying any existing mascot.

