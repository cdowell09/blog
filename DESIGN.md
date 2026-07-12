---
name: Christian Dowell
description: A warm working-paper system for engineering notes.
colors:
  paper: "oklch(0.965 0.016 86)"
  paper-deep: "oklch(0.925 0.025 80)"
  ink: "oklch(0.205 0.018 55)"
  soft-ink: "oklch(0.43 0.025 58)"
  rule: "oklch(0.69 0.035 72)"
  accent: "oklch(0.48 0.13 29)"
  accent-soft: "oklch(0.9 0.035 35)"
  focus: "oklch(0.52 0.15 29)"
typography:
  display:
    fontFamily: "Iowan Old Style, Palatino Linotype, Book Antiqua, Palatino, Georgia, serif"
    fontSize: "clamp(3rem, 7vw, 6.2rem)"
    fontWeight: 400
    lineHeight: 0.96
    letterSpacing: "-0.048em"
  headline:
    fontFamily: "Iowan Old Style, Palatino Linotype, Book Antiqua, Palatino, Georgia, serif"
    fontSize: "clamp(2.7rem, 6vw, 5.3rem)"
    fontWeight: 400
    lineHeight: 0.98
    letterSpacing: "-0.045em"
  title:
    fontFamily: "Iowan Old Style, Palatino Linotype, Book Antiqua, Palatino, Georgia, serif"
    fontSize: "clamp(1.55rem, 2.5vw, 2.15rem)"
    fontWeight: 600
    lineHeight: 1.12
    letterSpacing: "-0.018em"
  body:
    fontFamily: "Iowan Old Style, Palatino Linotype, Book Antiqua, Palatino, Georgia, serif"
    fontSize: "1.08rem"
    fontWeight: 400
    lineHeight: 1.7
  label:
    fontFamily: "ui-sans-serif, system-ui, -apple-system, BlinkMacSystemFont, Segoe UI, sans-serif"
    fontSize: "0.7rem"
    fontWeight: 800
    lineHeight: 1.2
    letterSpacing: "0.105em"
rounded:
  code: "3px"
spacing:
  page-gutter: "clamp(1.25rem, 5vw, 5rem)"
  section: "clamp(5rem, 11vw, 9rem)"
  row-y: "1.9rem 0 2.15rem"
components:
  navigation-link:
    textColor: "{colors.ink}"
    typography: "{typography.label}"
  writing-row:
    backgroundColor: "{colors.paper}"
    textColor: "{colors.ink}"
    padding: "{spacing.row-y}"
  inline-code:
    backgroundColor: "{colors.paper-deep}"
    textColor: "{colors.ink}"
    rounded: "{rounded.code}"
  reading-link:
    textColor: "{colors.ink}"
    typography: "{typography.body}"
  diagram-figure:
    backgroundColor: "{colors.paper}"
    textColor: "{colors.ink}"
    typography: "{typography.body}"
---

# Design System: Christian Dowell

## Overview

**Creative North Star: "The Working Paper"**

The site should feel like a careful set of working notes laid out on warm paper. It is serious without becoming institutional, personal without becoming casual, and designed without looking decorated. The writing is the evidence, so hierarchy comes from type, spacing, and rules.

The system serves experienced engineers and engineering managers who read long arguments on desktop and mobile. Reading comfort governs every choice. Pages remain flat, quiet, and predictable. The design rejects neon developer-terminal styling, generic SaaS dashboards, decorative glass effects, conspicuous animation, and treatments that compete with the argument.

**Key Characteristics:**

- Warm paper and near-black ink
- Classical book typography with restrained sans-serif labels
- Long, ruled rows instead of cards
- Generous pacing around dense, readable prose
- Muted red reserved for focus, selection, and rare annotations

## Colors

The palette resembles a marked-up working copy: warm stock, dark brown-black ink, quiet graphite, and a single pencil-red accent.

### Primary

- **Pencil Red:** The accent marks focus, selection, and rare high-value annotations. It never fills large surfaces.

### Neutral

- **Warm Paper:** The page background and dominant surface.
- **Pressed Paper:** Inline code, diagrams, and subtle tonal separation.
- **Brown-Black Ink:** Headlines, body copy, navigation, and primary rules.
- **Graphite:** Dates, summaries, metadata, and secondary copy.
- **Faded Rule:** Row separators and supporting structure.

### Named Rules

**The Markup Rule.** Accent color must occupy less than ten percent of a page. Its rarity gives it meaning.

**The Paper Rule.** The page stays warm and tinted. Pure white, pure black, and cool gray surfaces are forbidden.

## Typography

**Display Font:** Iowan Old Style with Palatino and Georgia fallbacks<br>
**Body Font:** Iowan Old Style with Palatino and Georgia fallbacks<br>
**Label Font:** System sans-serif

**Character:** The serif stack feels like a well-made technical book, not a magazine cover. The sans-serif appears only where compact labeling or metadata benefits from a change in texture.

### Hierarchy

- **Display** (400, fluid 3rem to 6.2rem, 0.96): Homepage thesis only.
- **Headline** (400, fluid 2.7rem to 5.3rem, 0.98): Article, list, About, and error-page titles.
- **Title** (600, fluid 1.55rem to 2.15rem, 1.12): Writing-index entries.
- **Body** (400, 1.08rem, 1.7): Sustained reading with a maximum measure of 43rem.
- **Label** (800, 0.7rem, 0.105em tracking): Navigation and short section labels only.

### Named Rules

**The Reading Measure Rule.** Prose never exceeds 43rem. Large viewports add margin, not longer lines.

**The One Serif Rule.** Display, headings, and prose share the same reading family. Hierarchy comes from scale, weight, and space.

## Elevation

The system is flat. It uses no shadows, floating surfaces, blur, or simulated depth. A one-pixel rule, tonal paper shift, or additional space provides every necessary boundary.

### Named Rules

**The Flat Page Rule.** If an element needs a shadow to feel separate, its structure is wrong. Use a rule, a paper tone, or more space.

## Components

### Navigation

The author name uses small caps and acts as the home link. Supporting links use compact sans-serif labels. The header sits on a single dark rule and never becomes sticky or translucent.

### Writing Index

Each entry spans the reading area as a ruled row. The title and summary form the primary column; the date sits at the far edge on wide screens and drops below the summary on narrow screens. Entries have no numbering, cards, icons, or containers.

### Article Header

The title is large, sentence case, and may span the full article width across the prose and margin columns. Date and reading time sit beneath it in quiet sans-serif metadata. A full-width rule closes the header.

### Prose

Body copy stays within the reading measure. Section headings gain space before they gain ornament. Blockquotes use horizontal rules and italic type. Code blocks use a light GitHub-derived Chroma palette on pressed paper; inline code uses the same tonal surface.

Syntax highlighting is class-based. Light mode owns the unscoped Chroma palette. A future dark mode must add a separately scoped dark palette rather than replace or invert these tokens.

Links inherit the surrounding reading color and use a fine underline. Hover changes only the underline to pencil red. External links gain no icon, badge, or button treatment. Root-relative links pass through the shared Hugo renderer so the GitHub Pages base path remains correct.

### Diagrams

Every diagram is a borderless, captioned margin figure beside the prose it supports. On small screens it returns to the main column. Dense flows run vertically to preserve readable labels in the narrow column. Long labels wrap inside their nodes at the standard text size; they never shrink to fit. Mermaid definitions contain structure only. The shared theme owns paper, ink, typography, wrapping width, and line treatment.

### Sidenotes

Standard Markdown footnotes become numbered sidenotes beside their reference on wide screens. On small screens, the number toggles the note inline. The endnote list remains as the no-script fallback and disappears only after enhancement succeeds.

### Tags

Tags are plain uppercase labels separated by space. They never become pills or colorful chips.

### Footer

The footer mirrors the header with one dark rule, small metadata, and an RSS link. It carries no platform credit or promotional copy.

## Do's and Don'ts

### Do:

- **Do** keep body copy within the 43rem reading measure.
- **Do** use warm paper, dark ink, and restrained rules as the default structure.
- **Do** let empty space separate ideas and create pace.
- **Do** use the accent only for focus, selection, and rare annotations.
- **Do** make mobile layouts linear and keep every route free of horizontal overflow.
- **Do** give every diagram a caption that states its claim.
- **Do** use descriptive Markdown link text and let the shared renderer style it.
- **Do** place every diagram and footnote in the right margin beside the text it supports.
- **Do** use light syntax highlighting on pressed paper while the site is light-only.

### Don't:

- **Don't** use neon developer-terminal styling.
- **Don't** use generic SaaS dashboards, repeated cards, or pill-heavy interfaces.
- **Don't** use decorative glass effects, backdrop blur, or glassmorphism.
- **Don't** use conspicuous animation or treatments that compete with the writing.
- **Don't** add faux-publication language such as issue numbers, handout numbers, or editorial folios.
- **Don't** number writing-index entries.
- **Don't** use side-stripe borders, gradient text, or pure black and white.
- **Don't** reintroduce the old casual joke as the site's positioning.
- **Don't** add inline Mermaid colors, fonts, or one-off themes.
- **Don't** turn links into colored badges, buttons, or external-link icons.
- **Don't** use full-width or main-column Mermaid diagrams on desktop.
- **Don't** reduce Mermaid label size to fit a node; wrap the label instead.
- **Don't** use a dark syntax palette until the site has an explicit dark mode and separately scoped Chroma rules.
