# device-control-automation

Apps that observe and control the device or other apps — UI automation, screen capture, overlays, traffic interception, device administration. Powerful, permission-gated capabilities for automation, accessibility, kiosk, parental-control, and research tooling.

## AccessibilityService (UI automation & inspection)

- Declare an `AccessibilityService` + `accessibility_service_config.xml` (`canRetrieveWindowContent`, event types). User enables it in Settings (guide them with a deep link to `ACTION_ACCESSIBILITY_SETTINGS`).
- Read the node tree (`getRootInActiveWindow`, `AccessibilityNodeInfo`), react to `TYPE_WINDOW_*`/`TYPE_VIEW_*` events, and act: `performAction`, `dispatchGesture` (taps/swipes/paths), global actions (back/home/recents). Enables cross-app automation, screen readers, auto-fill, macro/bot flows.

## Screen capture & recording (MediaProjection)

- `MediaProjectionManager.createScreenCaptureIntent()` → user consents → capture frames to a `VirtualDisplay` (`ImageReader` for stills, `MediaRecorder`/`MediaCodec` for video). Android 14 requires a `mediaProjection` foreground service. For screenshots, real-time analysis, or remote-view tooling.

## Overlays (draw over other apps)

- `SYSTEM_ALERT_WINDOW` + `TYPE_APPLICATION_OVERLAY` window via `WindowManager`. Floating controls, bubbles, HUDs, annotation layers over other apps. User grants via `ACTION_MANAGE_OVERLAY_PERMISSION`.

## VPNService (on-device packet capture / filtering, no root)

- Subclass `VpnService`, `Builder` a TUN interface, read/write IP packets on the fd. Parse/log/filter/forward traffic; pair with a userland TCP/IP stack. For firewalls, ad/tracker blockers, traffic analyzers, MITM research. Foreground service + persistent notification required.

## Device administration / management

- `DeviceAdminReceiver` / Device Policy Manager (lock, wipe, password policy, camera/feature disable), kiosk **lock task mode** (`startLockTask`) for single-app kiosks, Device Owner (provisioned) for full MDM. For enterprise, kiosk, parental-control apps.

## Input injection

- Within your app: `dispatchGesture` (AccessibilityService). System-wide synthetic input needs `INJECT_EVENTS` (signature perm) or root (`/dev/input` via `getevent`/`sendevent`, `input` binary) — rooted-device tooling.

## Pattern & gotchas

- Each goes behind a service contract with a mock (replay a captured node tree / sample frames / canned packets) so dashboards build without the grant.
- These permissions are special-access (user-toggled in Settings, not runtime dialogs) and Play-restricted — declare the use, guide enablement, handle "not granted" gracefully. Foreground service + notification for anything continuous (Android 14 typed).
- AccessibilityService and overlays are heavily policed by Play; fine for sideloaded/internal/research builds.
