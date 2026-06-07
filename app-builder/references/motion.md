# Motion — premium feel through animation

Motion is what separates a smooth 2026 app from a static form. All motion runs on the UI thread via Reanimated (or Moti, which wraps it). 60–120fps, never blocks JS.

## Motion tokens (in `theme/tokens.ts` → `motion`)

```ts
motion = {
  spring: {
    default: { damping: 18, stiffness: 180, mass: 1 },   // most UI movement
    snappy:  { damping: 22, stiffness: 320, mass: 0.9 },  // toggles, taps
    gentle:  { damping: 26, stiffness: 120, mass: 1.1 },  // sheets, large surfaces
    bouncy:  { damping: 12, stiffness: 200, mass: 1 },    // playful overshoot, sparingly
  },
  duration: { fast: 150, base: 250, slow: 400 },
  easing:   { standard: Easing.bezier(0.2, 0, 0, 1) },    // Material standard
}
```

Prefer **spring** for anything that moves in space (position, scale, sheet height); use **duration+easing** for opacity/color fades.

## The motion vocabulary (apply these)

- **Press feedback:** every interactive surface scales to ~0.97 with `snappy` spring on press-in and back on release. Pair primary actions with `expo-haptics` (`impactAsync(Light)`).
- **Entrance:** lists and cards stagger in (fade + 8–12px rise), 30–50ms apart. Use Reanimated `entering={FadeInDown.delay(i*40)}` or Moti.
- **Screen/route transitions:** native stack transitions for stacks; shared-element or scale-fade for hero→detail. Modals slide up with `gentle` spring.
- **Bottom sheets:** spring to snap points with a draggable grabber; backdrop fades with the sheet position.
- **Tab switches:** the active indicator slides with `default` spring; icon does a subtle scale pop on activation.
- **Skeleton loaders:** a shimmer sweep (translateX gradient) on placeholder blocks shaped like the real content.
- **Pull-to-refresh, swipe actions, drag-to-reorder:** gesture-driven, follow the finger 1:1, settle with spring.
- **Number/value changes:** animate (count-up, progress fill) rather than snapping.
- **Layout changes:** `LayoutAnimation` / Reanimated `Layout` so additions/removals animate, never jump.

## Discipline

- Motion must be **interruptible** and **reversible** — never trap the user mid-animation.
- Respect `useReducedMotion()` — fall back to instant or opacity-only.
- Keep durations short (150–400ms). Long animations feel slow, not premium.
- Don't animate everything at once. One clear focal motion per interaction.
- Never animate on the JS thread (no `Animated` from `react-native` for gestures) — Reanimated worklets only.
