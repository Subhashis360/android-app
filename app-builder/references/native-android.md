# Native Android track (Kotlin + Jetpack Compose)

Used only when `{stack}=compose` (PRD asks for native Kotlin). The pipeline phases are identical to the Expo track — this file is the stack reference the foundation + feature agents bundle instead of `stack.md`. Distilled from Google's official Android guidance (developer.android.com) for app quality.

## Stack

- **Kotlin** + **Jetpack Compose** + **Material 3** (Material 3 Expressive where available). Single-Activity, `ComponentActivity`, `setContent {}`.
- **Navigation 3** (`androidx.navigation3`): `NavKey` typed destinations, `NavBackStack`, `NavDisplay`, `entryProvider` DSL.
- **State**: `ViewModel` + `StateFlow`/`MutableStateFlow`, unidirectional data flow (UI state in, events out). `collectAsStateWithLifecycle()`.
- **DI**: Hilt (`@HiltAndroidApp`, `@HiltViewModel`, `@Inject`).
- **Data**: Repository interface + mock implementation first (parity with the Expo mock-services rule), Retrofit/Ktor + Room behind the same interface later.
- **Images**: Coil. **Async**: Coroutines + Flow. **Persist**: DataStore.
- **Build**: AGP 9.0+ (enable app optimization / build perf), Kotlin DSL, version catalog (`libs.versions.toml`). R8 full mode on for release.

## Tokens → `Theme.kt` (design-system-agent maps `design-tokens.md` here)

- A Compose `ColorScheme` for light + dark built from the brand seed (Material 3 dynamic color optional, but ship a fixed brand scheme so it's consistent across devices). Semantic roles map to M3 roles (`primary`, `surface`, `surfaceContainer*`, `onSurface`, `outline`, …).
- `Typography` from the type scale; `Shapes` from the radius tokens; custom spacing/elevation via a `CompositionLocal` (`LocalSpacing`) so components read tokens, never literals.
- `MaterialTheme(colorScheme, typography, shapes)` at the root; everything reads `MaterialTheme.colorScheme.*` — no hardcoded `Color(0x...)` in composables.

## Contracts → Navigation 3 (ux-architect-agent)

- One `@Serializable NavKey` per screen (type-safe args, no string routes). A top-level `NavBackStack` per tab for **multiple back stacks** (state retained per tab, survives config change + process death via `rememberSaveable`/`rememberNavBackStack`).
- `NavDisplay` with an `entryProvider` mapping each `NavKey` to its screen composable → the nav graph is declared in one place; every `backStack.add(Key)` resolves by construction (the connection guarantee).
- **Scenes** for non-fullscreen destinations: `Dialog`, `BottomSheet`, and **adaptive list-detail / two-pane / supporting-pane** via Material 3 Adaptive.
- **Conditional navigation** for auth/onboarding (swap the start flow on an `isLoggedIn` state). **Deep links** parse `Intent` → `NavKey` with a correct synthetic back stack. Results returned as state via `CompositionLocal` or as events.
- ViewModels scoped per `NavEntry`; nav args passed into the `ViewModel` constructor.

## Responsive → adaptive layouts (responsive-agent)

- `WindowSizeClass` (compact / medium / expanded width + height) drives layout: compact = single pane + bottom bar; medium/expanded = list-detail / supporting-pane, navigation rail or drawer instead of bottom bar.
- Use `androidx.compose.material3.adaptive` (`NavigationSuiteScaffold`, `ListDetailPaneScaffold`, `SupportingPaneScaffold`) — don't hand-roll breakpoints.
- Test at the 9 standard window sizes (widths 400/610/900dp × heights 400/500/1000dp) + font scale 1.5 (see `quality-control.md`).

## Modern UI → edge-to-edge (responsive + design-system agents)

- `enableEdgeToEdge()` in the Activity; draw behind system bars. Handle insets with `WindowInsets` (`.safeDrawing`, `.systemBars`, `.ime`) — content padded, never clipped under status/navigation bars or the IME.
- Transparent system bars, correct icon contrast for light/dark, gesture-nav friendly. This is the native equivalent of the Expo safe-area rule.

## Motion (animation-agent)

- Compose animation APIs: `animate*AsState`, `updateTransition`, `AnimatedContent`, `Modifier.animateItem()` for lists, shared-element transitions (`SharedTransitionLayout`). Material motion spec for durations/easing; spring specs map to `motion.md` tokens. Predictive back supported.

## Build & release quality (build-doctor + performance agents)

- build-doctor runs `./gradlew :app:assembleDebug` + `./gradlew lint` + `./gradlew testDebugUnitTest` to zero errors (the Compose analogue of tsc/lint/export).
- Release: R8 full mode; audit keep rules for redundant/overly-broad rules (prefer minimal, library-consumer rules win); track APK/AAB size. Baseline Profiles + `androidx.profileinstaller` for startup. Macrobenchmark for startup/jank.
