# wear-xr

Wear OS wearables, AR, and XR glasses.

## Wear OS

- **Stack:** Compose for Wear OS Material 3 (`androidx.wear.compose:compose-material3`), `ScalingLazyColumn`, `Tiles` (`androidx.wear.tiles`), `Complications` (`androidx.wear.watchface.complications`), Health Services (`androidx.health.services` — heart rate, steps, exercise), Horologist helpers.
- **Pairing:** Wearable Data Layer (`play-services-wearable`) — `MessageClient`/`DataClient` to sync with the phone app.
- **Pattern:** a separate `wear` module/app. Round-screen-aware layouts (`ScalingLazyColumn`, edge curvature), rotary input (`onRotaryScrollEvent`), always-on/ambient mode, battery-frugal. Tiles + complications for glanceable data.
- **Gotchas:** tiny screens — one action per view; test round + square; ambient mode must dim. Health data needs `BODY_SENSORS`/`ACTIVITY_RECOGNITION`.

## AR (phones/tablets)

- **Stack:** ARCore (`com.google.ar:core`), SceneView / Filament for rendering, ML Kit for tracking; RN via `react-native-arkit`-style modules or a native Expo Module + ARCore.
- **Pattern:** plane detection, hit-test placement, anchors, light estimation. `ARService` mock returns a static scene so non-AR screens build.
- **Permissions:** `CAMERA`; `<uses-feature android:name="android.hardware.camera.ar"/>`; Play AR availability check + install flow.

## XR glasses / headsets

- **Stack:** Android XR (Jetpack XR — `androidx.xr.compose`, `androidx.xr.scenecore`) for headsets; for smart-glasses HUDs, a Compose Glimmer-style minimal UI (high-contrast, glanceable, voice/gesture input).
- **Pattern:** spatial panels, 3D models, hand/eye/controller input. Design for low text density, peripheral glanceability, and motion comfort.
- **Gotchas:** XR tooling is fast-moving — pin versions; provide a 2D fallback UI; mind thermal/battery and motion sickness (stable horizons, no forced camera motion).
