---
name: ROOTS static mobile concepts
description: Village photo album visual reference; raster estimates, not implemented app tokens.
colors:
  forest-ink: "#012f21"
  leaf-action: "#cbf675"
  ivory-ground: "#f8faf5"
  white-surface: "#fefefe"
  pale-leaf: "#f0fde7"
  quiet-text: "#3d5a55"
  selected-forest: "#20523c"
  quiet-chip: "#f1f3ee"
  review-amber: "#9b5109"
  review-cream: "#fff5d9"
typography:
  display:
    fontSize: "36px"
    fontWeight: 700
  headline:
    fontSize: "28px"
    fontWeight: 700
  title:
    fontSize: "20px"
    fontWeight: 700
  body:
    fontSize: "16px"
    fontWeight: 400
  label:
    fontSize: "14px"
    fontWeight: 400
rounded:
  photo: "10px"
  surface: "16px"
  action: "18px"
  pill: "999px"
spacing:
  compact: "8px"
  inset: "12px"
  gutter: "16px"
components:
  button-primary:
    backgroundColor: "{colors.leaf-action}"
    textColor: "{colors.forest-ink}"
    rounded: "{rounded.action}"
    height: "52px"
  chip-selected-filter:
    backgroundColor: "{colors.selected-forest}"
    textColor: "{colors.white-surface}"
    rounded: "{rounded.pill}"
  chip-crop:
    backgroundColor: "{colors.pale-leaf}"
    textColor: "{colors.forest-ink}"
    rounded: "{rounded.pill}"
  card-story:
    backgroundColor: "{colors.white-surface}"
    textColor: "{colors.forest-ink}"
    rounded: "{rounded.surface}"
  target-photo:
    backgroundColor: "{colors.pale-leaf}"
    textColor: "{colors.forest-ink}"
    rounded: "{rounded.surface}"
---

# Design System: ROOTS static mobile concepts

## Overview

**Creative North Star: "Village photo album"**

Welcoming farm photography, quiet ivory surfaces, forest lettering, and lime actions make the concepts approachable for farmers with limited literacy. The main layouts are English; Hindi companions preserve the same hierarchy.

Evidence: `mockups/03-home-english.png`, `04-share-english.png`, and `05-admin-english.png`; companions: `01-farmer-home.png` and `02-share-hindi.png`. These are static raster concepts. ROOTS is provisional; no implementation comp is approved. The HTML gallery is a presentation shell, not an app or Android build.

**All frontmatter values are visual concept estimates**, not implemented code tokens. Color swatches approximate recurring raster colors. Dimensions are normalized from the 853px-wide images to a 393px reference canvas, not Android dp or verified touch targets. Typography families, exact weights, and line heights remain unresolved.

**Key Characteristics:**
- Large natural farm photographs and visible human context.
- Deep green text, ivory ground, white cards, and lime actions.
- Generous rounded controls with familiar outline icons and explicit words.
- Matching English and Hindi hierarchy with room for text to reflow.

## Colors

### Primary
- **Leaf Action:** contribution, submission, approval, and active choices.
- **Forest Ink:** principal text and outline icons.
- **Selected Forest:** browsing and review filters with light text.

### Secondary
- **Review Amber / Review Cream:** the admin's awaiting-review badge.

### Neutral
- **Ivory Ground / White Surface:** page ground and story or voice panels.
- **Pale Leaf / Quiet Chip:** photo target, crop badges, and quiet capsules.
- **Quiet Text:** supporting instructions; other metadata grays vary in the rasters.

**The Action Leaf Rule.** Use the lime family for the major action and active choices, as the images do; keep descriptive story content on quiet surfaces.

## Typography

Readable humanist sans and compatible Devanagari are visible; exact font identities are unverified. The estimated ramp uses display for the share question, headline for hero and admin titles, title for sections and bold actions, body for instructions, and label for navigation and metadata. Sidecar browser sans-serif is a preview fallback, not a product font choice.

**The Words With Icons Rule.** Pair core photo, voice, listening, crop, navigation, and review actions with readable words; the images use both forms together.

## Layout

A single portrait column aligns headers, broad actions, large photographs, and cards to shared gutters. Home shows community content; sharing stacks photo, voice, crop, and submission choices; admin centers one review card and explicit decisions. Frontmatter spacing estimates recurring gaps and insets. No responsive breakpoints, scrolling behavior, keyboard layouts, or safe-area implementation are established.

## Elevation & Depth

White cards on ivory ground, pale tonal containers, thin outlines, and rounded photo clipping create quiet separation. The photo target has a dashed leaf outline. Mild raster gradients and diffuse edges do not establish exact shadow, gradient, or motion tokens.

## Shapes

Broad rounded containers, pill-shaped filters and language choices, circular avatars, and dark rounded outline icons recur. Photo corners are smaller than enclosing card corners. The frontmatter records approximate reference-scale radii rather than production geometry.

## Components

These are observed patterns, not implemented controls. Sidecar snippets are static visual reconstructions for documentation previews.

- **Buttons:** wide lime primary actions with dark bold text and outline icons; admin's secondary decision is white with a light outline.
- **Chips:** dark selected browsing/review filters; lime selected crop on share; pale crop badges on stories. These are distinct visible uses.
- **Cards:** white rounded story surfaces with portrait, name, metadata, agricultural photo, title, and supporting text. Admin adds status, translation context, and a voice strip.
- **Navigation:** icon-above-label bottom navigation with a pale lime selected capsule; four home destinations and three admin destinations. Share uses a back arrow and language choice.
- **Photo and voice entry:** a large dashed camera target and separate white microphone panel emphasize contribution without typing.

Hover, focus, pressed, disabled, error, recording, uploading, and moderation-result states are not evidenced and remain unspecified.

## Do's and Don'ts

### Do:
- **Do** keep natural farm photographs large and visually dominant.
- **Do** retain clear words beside the principal outline icons.
- **Do** preserve the same visual hierarchy across English and Hindi while allowing text to reflow.
- **Do** label review status in words as well as color.
- **Do** treat the recorded sizes and swatches as estimates until implementation verifies them.

### Don't:
- **Don't** substitute dense dashboard chrome for the observed photo-led content hierarchy.
- **Don't** present these previews as working controls or an Android build.
- **Don't** infer tested accessibility, interaction states, responsive rules, or approved implementation choices from raster images.

Not canonized or repaired: iOS-like status and home-indicator chrome despite the Android intent, raster type variations, and unverified contrast or touch dimensions. These remain concept limitations, not future production rules. The finish review's ship disposition covers static concepts only.
