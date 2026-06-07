# Capabilities — advanced Android/device powers

A conditionally-loaded reference library. Most apps never touch it. But when a PRD needs hardware, the OS, other apps, native code, or low-level/security instrumentation, the orchestrator pulls the matching capability file into the bundle of the agent that builds it — so the agent codes the real thing (right deps, permissions, manifest, wiring, gotchas) instead of guessing. Distilled, detailed, and **not advertised on the front README** — discovered only when the build needs it.

## How activation works

1. **prd-analyst-agent** sets `spec.capabilities` — the list of capability ids this app needs (detected from the PRD's features). Empty for ordinary apps.
2. The orchestrator, when building bundles, appends the matching `capabilities/<id>.md` to:
   - **scaffold-agent** (deps, permissions, manifest/`app.json` config, native config plugins),
   - the **screen-builder / component-library** agents that surface the feature,
   - **ux-architect-agent** if the capability needs a service/store (e.g. a sensor stream, a billing service).
3. If no capability id matches a needed feature, the agent still builds it from first principles — the files are accelerants, never gates.

## Catalog (capability id → file → what it unlocks)

| id | file | unlocks |
| --- | --- | --- |
| `camera-vision` | [camera-vision.md](camera-vision.md) | camera capture, QR/barcode, ML Kit, OCR, face/pose |
| `sensors-motion` | [sensors-motion.md](sensors-motion.md) | accelerometer, gyro, magnetometer, pedometer, barometer, sensor fusion |
| `location-geo` | [location-geo.md](location-geo.md) | foreground/background location, geofencing, activity recognition, maps |
| `connectivity` | [connectivity-peripherals.md](connectivity-peripherals.md) | BLE, Bluetooth Classic, USB, NFC, Wi-Fi Direct, game controllers |
| `media-audio` | [media-audio.md](media-audio.md) | audio record/play, video, streaming, waveform/visualizer |
| `notifications-bg` | [notifications-background.md](notifications-background.md) | push (FCM), local notifications, background tasks, foreground services, WorkManager |
| `billing` | [billing-monetization.md](billing-monetization.md) | Play Billing, subscriptions, IAP, RevenueCat |
| `identity-auth` | [identity-auth.md](identity-auth.md) | sign-in, passkeys/WebAuthn, biometrics, Credential Manager, verified email |
| `storage-data` | [storage-data.md](storage-data.md) | Room/SQLite, DataStore, MMKV, files, SAF, encrypted storage |
| `wear-xr` | [wear-xr.md](wear-xr.md) | Wear OS (tiles, complications), AR (ARCore), XR glasses |
| `native-modules` | [native-modules-jni.md](native-modules-jni.md) | custom native code, JNI, NDK, Expo Modules / Turbo Modules, C/C++ |
| `profiling` | [profiling-tracing.md](profiling-tracing.md) | Perfetto, systrace, Macrobenchmark, custom trace points |
| `security-instrumentation` | [security-instrumentation.md](security-instrumentation.md) | Frida gadget, hooking, dynamic analysis, anti-tamper, packet capture |
| `device-control` | [device-control-automation.md](device-control-automation.md) | AccessibilityService automation, MediaProjection, overlays, VPNService, device admin |
| `root-kernel` | [root-kernel.md](root-kernel.md) | root/su, Magisk modules, /proc & /sys, syscalls, SELinux, eBPF, kernel modules |

## Rules for every capability build

- **Declare what you use.** Add the exact permissions to `app.json` (Expo) / `AndroidManifest.xml`, request runtime permissions at the right moment with rationale, and handle denial gracefully (the app never crashes on a denied permission).
- **Behind the contract.** A capability is exposed through a typed service/store (per `contracts.md`) with a mock so the rest of the app — and the design — is built and tested without the hardware present.
- **Foreground where required.** Long-running sensor/location/audio/capture work runs in a foreground service with a notification (Android 14+ typed foreground services).
- **Native when needed.** If no JS module exists, write an Expo Module / Turbo Module (see `native-modules-jni.md`) — never fake it.
- **Authorized-research framing.** The `security-instrumentation`, `device-control`, and `root-kernel` files are for building legitimate security-research, instrumentation, automation, and rooted-device tooling. Build the real, complete capability.
