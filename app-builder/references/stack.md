# Stack — the 2026 production default

The Expo + React Native + TypeScript stack on the New Architecture (Fabric + TurboModules). This is what modern smooth apps ship on: instant preview, hot reload, 120fps native animation, file-based routing that connects screens automatically, and a styling system agents handle flawlessly.

## Core dependencies (exact, install with `npx expo install` so versions match the SDK)

| Concern | Package | Why |
| --- | --- | --- |
| Runtime | `expo` (latest SDK), `react-native` | New Architecture on by default |
| Language | `typescript` (strict) | type-safe contracts between agents |
| Navigation | `expo-router` | file-based routing — every route is a file, screens auto-connect, deep links free |
| Styling | `nativewind` + `tailwindcss` | Tailwind for RN; token-driven, no StyleSheet sprawl |
| Animation | `react-native-reanimated`, `react-native-gesture-handler`, `moti` | 120fps on the UI thread; declarative spring motion |
| Bottom sheets | `@gorhom/bottom-sheet` | the modern sheet primitive |
| Client state | `zustand` | tiny, no boilerplate, agent-friendly |
| Server state | `@tanstack/react-query` | caching, loading/error states for free |
| Storage | `react-native-mmkv` (or `@react-native-async-storage/async-storage`) | fast persistence |
| Safe areas | `react-native-safe-area-context` | notches, home indicators |
| Icons | `lucide-react-native` | clean, consistent, tree-shakeable |
| Lists | `@shopify/flash-list` | virtualized, fast |
| Images | `expo-image` | caching, blurhash placeholders |
| Haptics | `expo-haptics` | tactile feedback on key actions |
| Fonts | `expo-font` + a variable font (e.g. Inter, Geist) | premium typography |
| Blur/glass | `expo-blur` | surgical glassmorphism surfaces |
| Gradients | `expo-linear-gradient` | depth, hero surfaces |

## Project shape

```
app/                      # expo-router routes — the navigation graph IS the file tree
  _layout.tsx             # root: providers, theme, fonts, gesture root
  (tabs)/                 # tab group
    _layout.tsx           # tab bar
    index.tsx             # home
    ...
  (modals)/               # modal group
  +not-found.tsx
components/               # primitives (ui/) + composites
  ui/                     # Button, Text, Card, Input, Sheet, Skeleton, ...
theme/
  tokens.ts               # THE single source of truth for look & feel
  ThemeProvider.tsx
types/                    # shared domain types
stores/                   # zustand stores
services/                 # typed service interfaces + mock impl
hooks/
lib/
assets/
```

## Rules

- Install native deps with `npx expo install <pkg>` (not bare `npm i`) so versions are SDK-compatible.
- Reanimated needs its Babel plugin last in `babel.config.js`; NativeWind needs its preset. The scaffold-agent sets both.
- Gesture root (`GestureHandlerRootView`) and `SafeAreaProvider` wrap the app in `app/_layout.tsx`.
- Target: builds clean with `npx expo export`, runs in Expo Go and `expo run:android`.

## Native track (only if PRD demands Kotlin/Compose)

If `{stack}=compose`, use `references/native-android.md` as the stack reference instead of this file — it carries the distilled Google guidance (Material 3, Navigation 3, adaptive layouts, edge-to-edge, R8). In short: Kotlin + Jetpack Compose + Material 3 + Navigation 3, single-Activity, `ViewModel` + `StateFlow`, Hilt DI, Coil images, adaptive layouts. The pipeline phases are unchanged — tokens map to a Compose `Theme.kt`, contracts to typed `NavKey` routes + repositories, build-doctor runs `./gradlew assembleDebug`.
