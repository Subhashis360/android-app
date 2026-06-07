# camera-vision

Camera capture, scanning, and on-device ML.

## Stack

- **Expo:** `expo-camera` (preview, photo, video, `onBarcodeScanned`), `expo-image-picker`, `expo-image-manipulator` (crop/resize), `vision-camera` + `react-native-vision-camera` frame processors for high-FPS ML, `@react-native-ml-kit/*` or `expo-mlkit` for barcode/text/face.
- **Native (Compose):** CameraX (`androidx.camera:camera-core/camera2/lifecycle/view`), `PreviewView`, `ImageAnalysis` analyzer, ML Kit (`com.google.mlkit:barcode-scanning`, `text-recognition`, `face-detection`, `pose-detection`).

## Permissions

`app.json` → `expo-camera` plugin + `CAMERA`, `RECORD_AUDIO` (video). Manifest: `<uses-permission android:name="android.permission.CAMERA"/>`, `<uses-feature android:name="android.hardware.camera" android:required="false"/>`. Request at point of use; render an EmptyState with a "grant access" CTA on denial.

## Pattern

- A `CameraService` (contract) wraps capture; a `useCamera()` hook exposes `{ ready, capture(), torch, facing, scan$ }`. Mock returns canned images/QR payloads so the UI builds without a device.
- Barcode/QR: throttle `onBarcodeScanned` (debounce, ignore dupes within N ms), haptic on hit.
- Frame processors (vision-camera) run on a worklet thread — keep analysis cheap, downscale frames.

## Gotchas

- Release the camera on screen blur / app background (lifecycle) or you leak it.
- Match `ImageAnalysis` resolution to need (low res = fast ML); rotate frames by `imageInfo.rotationDegrees`.
- iOS needs `NSCameraUsageDescription`; Android 14 photo-picker preferred over full storage for picking.
