# Component Patterns — the premium primitive set

The `design-system-agent` builds these into `components/ui/`. Screens compose ONLY these (plus composites). Every one is token-driven, themed, animated, and accessible. No screen reinvents these inline.

## Primitives (build all of these)

- **Text** — variant prop (`display|h1|h2|title|body|callout|caption`), color role prop, weight. Wraps RN `Text`, applies font + token size/weight/color. The only text component used.
- **Button** — variants `primary | secondary | ghost | destructive`, sizes `sm|md|lg`, `loading` and `disabled` states, optional leading/trailing icon. Press = scale 0.97 spring + haptic. Full-width option. Never a raw `Pressable` in screens.
- **IconButton** — circular/rounded tappable icon, ≥44pt hit area, press feedback.
- **Card** — surface + radius.lg + elevation, optional pressable variant with press scale. The default content container.
- **Input / TextField** — label, value, focus state (border→primary + lift), error text, helper text, secure/clear/icon affordances, controlled.
- **Sheet** — wraps `@gorhom/bottom-sheet`: snap points, grabber, rounded top, blurred backdrop. The standard for secondary flows.
- **Skeleton** — shimmer placeholder; variants for line, block, circle, card.
- **Avatar** — image (expo-image, blurhash) with initials fallback, sizes, status dot.
- **Badge / Chip** — pill, color-role variants, selectable chip variant for filters.
- **ListRow** — leading icon/avatar, title + subtitle, trailing (chevron/switch/value), pressable with feedback. The unit of every list.
- **EmptyState** — icon/illustration + title + subtitle + optional CTA. Used by every empty screen.
- **ErrorState** — cause + Retry button. Used by every error screen.
- **Toast / Snackbar** — transient feedback, slides up, auto-dismiss, action option.
- **SegmentedControl / Tabs** — animated active indicator (spring), for in-screen switching.
- **Header** — large-title collapsing header; transparent→blur on scroll; back/action slots.
- **Divider, Spacer, ScreenContainer** (applies safe-area + screen padding + bg).

## Composite patterns (component-library-agent builds what the spec needs)

- **TabBar** — floating/blurred, animated indicator, icon+label.
- **AppDrawer** — gesture drawer with content scale/dim behind, rounded edge.
- **SearchBar** — filled, with debounce, clear, cancel animation.
- **StatCard / MetricCard** — number with animated count-up, trend chip, sparkline optional.
- **FormField group** — Input + label + validation wired to the form store.
- **FloatingActionButton** — single primary, shadow, spring+haptic.

## Contract every primitive follows

- Props are typed (`ComponentProps` exported). No `any`.
- Reads theme via `useTheme()`; styles via NativeWind classes mapped to roles + token values for dynamic bits.
- Handles `disabled`, `loading`, press feedback, and reduced-motion where relevant.
- Works in light + dark with zero extra props.
- Exposes `accessibilityRole` / `accessibilityLabel`.

## Loading/empty/error is a pattern, not an afterthought

Every data-driven screen uses this shape:

```tsx
if (query.isLoading) return <Skeleton.Screen variant="..."/>
if (query.error)     return <ErrorState onRetry={query.refetch}/>
if (isEmpty(data))   return <EmptyState .../>
return <RealContent .../>
```

This exact branching is required on every screen that loads data — it's why the app never shows a blank or a crash.
