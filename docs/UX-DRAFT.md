# ROOTS: first layout draft

Current user request takes precedence over the older handoff: use Flutter + Dart, begin a native Android frontend, and make a basic paper sketch before choosing the final design language.

## Entry flow

```text
Opening ── new farmer ── Register ── Farmer home
   │
   ├── existing farmer ── Login ──── Farmer home
   │
   └── admin entry ────── Login ──── Admin review
```

Login and registration currently navigate locally after validation. They do not implement authentication. The production flow should send an OTP, verify it on the server, and derive role permissions from a trusted backend. Never allow a user-selected role to grant admin permissions.

## A farmer should see one clear next action

- Opening explains the app using a field drawing and three simple ideas: show, share, learn.
- Login asks for a familiar mobile number. Registration adds only a name and an optional village.
- Home gives sharing one large button, then shows community experiences.
- Bottom navigation has three destinations: Home, Saved, Me. Each has an icon and a word.
- Crop choices are visible; they are not hidden in a menu.
- Hindi can be selected at any point without clearing entered form text.
- Real microphone/listening support is a future task. The sample voice button is explicitly a placeholder, not a fake recorder.

## Admin review

The admin focuses on one contribution and two decisions: approve or ask for a change. Change requests offer specific, plain-language reasons. Pending, approved and changes lists update locally in the prototype. These example decisions do not reach real people.

## Paper-stage decisions

Warm paper, dark pencil-like outlines, original farm line drawings and a restrained wash are structural placeholders. Shared tokens live in `sketch.dart`. The reviewer desk appears only at wide browser sizes; it is not part of the Android phone flow.

No real personal information is needed to review the prototype. Weather, analytics, engagement counts and other extra features have been omitted from this first draft. All sample names and posts are illustrative.

## Check with farmers before finalising

This is an accessibility-informed starting point, not usability validation. Test on an actual lower-end Android phone, with sunlight and large system text. Ask farmers to open the app, find a crop experience, save it and contribute without coaching. Confirm labels and dialect with the intended farming community. Add additional regional languages after choosing the first audience.

## Next design pass

Apply the user's forthcoming reference to the same five screens. Confirm the preferred default language, then decide colours, type, imagery and component shape. Keep low typing effort and generous tap areas even if the visual style changes.
