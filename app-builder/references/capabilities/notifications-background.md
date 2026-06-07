# notifications-background

Push, local notifications, background work, foreground services.

## Stack

- **Expo:** `expo-notifications` (local + push via FCM/Expo push), `expo-task-manager` + `expo-background-task` (periodic bg), `expo-background-fetch`. Push tokens via Expo or raw FCM.
- **Native (Compose):** `NotificationManagerCompat`, notification channels, FCM (`firebase-messaging`), `WorkManager` (deferrable/periodic/constrained work), foreground `Service` (typed, Android 14).

## Permissions

`POST_NOTIFICATIONS` (Android 13+, runtime), `SCHEDULE_EXACT_ALARM`/`USE_EXACT_ALARM` (alarms), `FOREGROUND_SERVICE` + a typed subtype (`_DATA_SYNC`, `_LOCATION`, `_MEDIA_PLAYBACK`…), `RECEIVE_BOOT_COMPLETED` (reschedule on reboot), `WAKE_LOCK`.

## Pattern

- `NotificationService`: `requestPermission()`, `schedule(local)`, `onReceive$`, `registerPushToken()`. A `BackgroundService` registers tasks. Mock fires a fake notification + token so the UI/settings build offline.
- Channels: create per-category channels (importance, sound, vibration) once at startup. Deep-link notification taps into the right route.
- Background: prefer `WorkManager`/expo-background-task for deferrable work; foreground service only for user-visible ongoing work, with a persistent notification.

## Gotchas

- Android kills background aggressively (Doze, app standby, OEM battery managers) — never rely on exact timing for bg work; use WorkManager constraints.
- Android 14 requires declaring the foreground-service type or the service is killed.
- Always handle notification-permission denial; FCM tokens rotate — refresh + re-register.
