# Design Tokens — the single source of truth

`theme/tokens.ts` is the ONE file that defines look & feel. Every component imports from it. No component hardcodes a design value. This is what makes the whole app look like one app.

## Required token groups

```ts
export const palette = { /* raw hex, light & dark, never used directly in components */ }

export const light = {
  bg, surface, surfaceElevated, text, textMuted, border, overlay,
  primary, primaryFg, accent, success, warning, danger,
}
export const dark = { /* same keys, dark values */ }

export const radius   = { xs: 8, sm: 12, md: 16, lg: 20, xl: 24, pill: 999 }
export const spacing  = { 0:0, 1:4, 2:8, 3:12, 4:16, 5:20, 6:24, 8:32, 10:40, 12:48 }
export const fontSize = { caption:12, callout:14, body:16, title:18, h2:22, h1:28, display:34 }
export const fontWeight = { regular:'400', medium:'500', semibold:'600', bold:'700' }
export const elevation = { /* shadow presets sm/md/lg as RN shadow + elevation objects */ }
export const motion   = { /* spring + duration tokens — see motion.md */ }
```

## How components consume them

- Colors flow through a `useTheme()` hook that returns the active (`light`|`dark`) role map based on system scheme + user override. Components read `colors.primary`, never `palette.violet500`.
- With NativeWind, semantic roles are also mapped in `tailwind.config.js` so classes like `bg-surface text-text border-border` resolve to the theme — keep the TS tokens and tailwind config in sync (generate the tailwind colors from the same source).
- Spacing/radii/typography used via tokens (`spacing[4]`, `radius.lg`) or tailwind scale, never raw numbers.

## Rules

- Add a token before inlining a value. If a screen needs a new shade, it is added to the palette + roles, not hardcoded.
- Light and dark must define the SAME keys. A missing key in one theme is a bug.
- Contrast-checked: every `text*`/`primaryFg` role passes WCAG AA on its intended background in both themes.
- The primitive components (`components/ui/`) are the only place styling logic lives; screens compose primitives.
