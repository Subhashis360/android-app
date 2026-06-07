# location-geo

Location, geofencing, activity recognition, maps.

## Stack

- **Expo:** `expo-location` (foreground + background `startLocationUpdatesAsync`, geofencing `startGeofencingAsync`, `expo-task-manager` for the bg task), `react-native-maps` (Google/Apple) or `@rnmapbox/maps`.
- **Native (Compose):** `FusedLocationProviderClient` (`com.google.android.gms:play-services-location`), `Geofencing`, Activity Recognition API (`ActivityRecognitionClient`), Maps Compose (`com.google.maps.android:maps-compose`).

## Permissions

`ACCESS_FINE_LOCATION` / `ACCESS_COARSE_LOCATION` (runtime), `ACCESS_BACKGROUND_LOCATION` (separate grant, Android 10+ — request only after foreground granted, with clear rationale), `ACTIVITY_RECOGNITION`, `FOREGROUND_SERVICE_LOCATION` (Android 14). Add the `expo-location` plugin.

## Pattern

- `LocationService` (contract) exposes `getCurrent()`, `watch(opts)`, `geofence(regions)`; `useLocation()` hook. Mock streams a scripted route (lat/lng waypoints) so map screens build without GPS.
- Background tracking → `expo-task-manager` task + a typed foreground service notification ("tracking your run"). Batch + persist points; respect a min distance/interval to save battery.
- Geofencing: register regions, handle enter/exit in the task; debounce flapping.

## Gotchas

- Background location is heavily restricted — get foreground first, then escalate. Play Store requires a justification.
- Use balanced power accuracy unless precision is essential. Handle "location off" and mock-location.
- Map API keys go in `app.json`/manifest, never in JS source.
