# Quality Control — tests, performance, and the full QC layer

Beyond "it builds" (`quality-gates.md`), a production app must be **proven** to work and **measured** to be fast. This is the QC layer the testing-agent and performance-agent run (Phase 8b), mapped to both stacks. Distilled from Google's official testing + performance guidance.

## The test pyramid (build bottom-heavy)

| Layer | Share | Expo / React Native | Native / Compose |
| --- | --- | --- | --- |
| **Unit** (logic) | ~70% | Jest | JUnit (+ Robolectric for platform fakes) |
| **UI behavior** | ~20% | React Native Testing Library | Compose UI test (`createComposeRule`) / Espresso |
| **Screenshot** | small | `jest-image-snapshot` / Storybook shots | Roborazzi / Paparazzi / Compose Preview Screenshot |
| **Navigation** | small | RNTL on the router | Nav3 back-stack tests |
| **E2E** (journeys) | ~5% | Maestro / Detox | UI Automator |

### What to test where

- **Unit** — every store action, service/repository, reducer, hook, validator, formatter, and pure helper. NOT screens, layout files, or DI config. Use **fakes first** (an interface + a default impl + a fake in the test sourceset); mock only when you can't fake. Fakes simulate the hard cases: bad credentials, server down, malformed JSON, no permission, no network, empty/huge datasets.
- **UI behavior** — each screen reacts correctly to injected state: loading → skeleton, error → ErrorState+retry, empty → EmptyState, data → content; user actions fire the right store/nav call. Prefer semantic/role/label matchers over testID/testTag (fall back to a tag only if a query needs >3 matchers). Verify state restoration.
- **Screenshot** — each screen at the **9 window sizes** (widths 400/610/900 × heights 400/500/1000) + a font-scale-1.5 variant + each theme (light/dark). Component-level shots for primitives across themes/scales. Inject loading/empty/error states to capture state UIs.
- **Navigation** — back handling, deep links, multi-back-stack tab switching ("exit through home"), conditional auth/onboarding routing.
- **E2E** — ~5% of tests, the 3–6 core `spec.flows` end to end on mock data. Use Maestro flows (Expo) / UI Automator (native) for system-UI interactions (permissions, notifications, edge-to-edge).

### Coverage

Wire coverage (`jest --coverage` / Jacoco). Target meaningful coverage of logic (stores/services/hooks), not 100% of UI. Coverage is a floor signal, never the goal.

## Performance budgets (measure, don't guess)

Every build is checked against budgets; a regression past budget is a QC failure.

| Metric | Budget (default) | Expo / RN tool | Native tool |
| --- | --- | --- | --- |
| Cold start (TTI) | < 2.0s mid-range | `react-native-performance`, Flashlight | Macrobenchmark startup |
| Frame / jank | < 1% dropped frames; 60→120fps scroll | Perf Monitor, Flashlight | Macrobenchmark `FrameTimingMetric`, Perfetto |
| JS bundle / APK | track + alert on regression | `npx expo export` size, `react-native-bundle-visualizer` | AAB size, R8 full mode + keep-rule audit |
| Memory | no leaks across nav cycles | Hermes profiler / Flashlight | Android Studio profiler / Perfetto |
| Over-render | no needless re-renders | React DevTools profiler, `why-did-you-render` | Layout Inspector recomposition counts |

### Performance rules (enforce in code)

- Lists virtualized (`FlashList`/`FlatList` with `estimatedItemSize`; LazyColumn) — never `.map` large arrays in a ScrollView.
- Memoize: `React.memo`/`useMemo`/`useCallback` for expensive children; stable keys. Native: `remember`, stable lambdas, `derivedStateOf`, defer reads.
- Images sized + cached (`expo-image` blurhash / Coil); no full-res in lists.
- Animations on the UI thread only (Reanimated worklets / Compose) — never block JS / main.
- Hermes engine on (Expo default). Native: Baseline Profiles + ProfileInstaller for startup; R8 full mode for release.
- No synchronous work on first paint; lazy-load heavy screens/routes; defer non-critical effects.

## Edge-to-edge & adaptive (final visual QC)

- Content draws edge-to-edge with insets handled — nothing under status bar, notch, home indicator, or keyboard, in both orientations.
- Layout holds at all window sizes (phone S/L, tablet, foldable) and font scale up to 1.5 without clipping or overlap.
- Light + dark both pass AA contrast on real content.

## How the agents report

The testing-agent scaffolds the harness + writes the tests and runs them green. The performance-agent measures against the budgets and fixes regressions at the source. qa-verifier folds their results into the final verdict — a gate is green only with the command output to prove it. No test is marked passing without running it; no budget is claimed met without a measurement.
