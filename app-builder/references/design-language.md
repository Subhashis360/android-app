# Design Language — 2026 premium aesthetic

This is the look that makes an app feel built by a top product studio, not generated. Every design decision below is mandatory unless the PRD's brand contradicts it.

## The feeling to hit

Calm, confident, spacious, tactile. Content-first. Motion that informs, never decorates. The user should feel the app is *fast and considered* — generous whitespace, one clear focal point per screen, soft depth instead of hard borders.

## Color

- **Semantic, role-based — never raw hex in components.** Define roles: `bg`, `surface`, `surfaceElevated`, `text`, `textMuted`, `border`, `primary`, `primaryFg`, `accent`, `success`, `warning`, `danger`, and `overlay`. Components reference roles; the token file maps roles → hex per theme.
- **Dark mode is a first-class twin, not an inversion.** Dark surfaces are near-black with a slight warm/cool tint (`#0B0B0F`–`#121216`), elevation shown by *lightening* surfaces, not by shadow. Light mode uses off-white (`#FAFAFB`), never pure `#FFFFFF` flat fields.
- **One brand color, used sparingly.** A single saturated `primary` for the main CTA and active states. Everything else is neutral. Resist rainbow UIs.
- **Gradients = analogous pairs** (violet→indigo, teal→emerald, amber→rose) on hero/empty surfaces only, low angle, subtle. Never on body text backgrounds.
- **Contrast is law.** Body text ≥ 4.5:1, large text ≥ 3:1, in BOTH themes. Muted text is muted by *opacity of the text role*, not a random gray.

## Typography

- One variable font (Inter, Geist, or the brand font). A tight modular scale: `display`, `h1`, `h2`, `title`, `body`, `callout`, `caption`. Don't use more than 4 sizes per screen.
- Weights carry hierarchy more than size: 600/700 for titles, 400/500 for body. Letter-spacing slightly negative on large headings.
- Line-height generous (1.4–1.5 body). Numbers tabular where they align (prices, stats).

## Space & shape

- 4pt spacing grid. Screens breathe: ≥20pt screen padding, ≥16pt between cards.
- Radii: cards 16–24, buttons 12–16, sheets 24–28 top corners, pills fully round. Consistent radius family — don't mix sharp and round.
- **Soft depth:** shadows are large, soft, low-opacity (y-offset 8–24, blur 24–48, opacity 0.06–0.12) — or in dark mode, elevation via surface lightening + a 1px hairline `border` at ~8% opacity. No hard 1px black borders everywhere.

## Surfaces & components (the modern vocabulary)

- **Cards** float on the background with soft shadow + generous radius. The primary content container.
- **Bottom sheets** (`@gorhom/bottom-sheet`) for secondary actions, filters, detail peeks — snap points, a grabber, rounded top, backdrop blur. This replaces old full-screen modals for most flows.
- **Drawers / side panels:** when needed, a modern gesture-driven drawer that slides with the content scaling/dimming behind it (not a flat overlay). Rounded outer edge on the revealed content. Use for account/nav switching, never for primary navigation if tabs suffice.
- **Tab bar:** floating or edge-to-edge, with an animated active indicator (spring), icon + label, subtle blur background over content. Active tab uses `primary`; inactive uses `textMuted`.
- **Glassmorphism — surgical only.** Use `expo-blur` on floating controls, media bars, sticky headers, the tab bar — surfaces that sit *above* scrolling content. Never on a full screen, never under body text. Always pair with a semi-opaque tint so text stays legible.
- **Inputs:** filled or soft-outline fields with a clear focus state (border → `primary`, subtle lift), inline validation, never raw default styling.
- **Headers:** large-title style that collapses on scroll; transparent → blurred as content scrolls under.
- **FAB / primary CTA:** one per screen max, `primary` fill, soft shadow, haptic + spring on press.

## States (a screen is not done without these)

Every screen ships **loading** (skeletons that match the real layout, never a centered spinner alone), **empty** (illustration or icon + one line + a CTA), and **error** (cause + retry). These use shared primitives so they're consistent everywhere.

## What to avoid (the "generic AI app" tells)

- Pure white cards on pure white bg with a 1px gray border.
- Centered `ActivityIndicator` as the only loading state.
- Hardcoded `#hex` and magic numbers scattered in components.
- Five accent colors competing. Emoji used as iconography. Default system fonts at default sizes.
- Hard instant transitions, no press feedback, no haptics.
- Everything the same elevation — a flat, depthless screen.
