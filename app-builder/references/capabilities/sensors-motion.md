# sensors-motion

Motion and environmental sensors.

## Stack

- **Expo:** `expo-sensors` — `Accelerometer`, `Gyroscope`, `Magnetometer`, `Barometer`, `DeviceMotion` (fused orientation), `Pedometer` (step count). `expo-haptics` for feedback.
- **Native (Compose):** `SensorManager` + `SensorEventListener`; `Sensor.TYPE_ACCELEROMETER / GYROSCOPE / MAGNETIC_FIELD / ROTATION_VECTOR / STEP_COUNTER / PRESSURE / LIGHT / PROXIMITY`. Sensor fusion via `TYPE_ROTATION_VECTOR` + `getRotationMatrix`/`getOrientation`.

## Permissions

`ACTIVITY_RECOGNITION` (step counter, Android 10+) — runtime request. `HIGH_SAMPLING_RATE_SENSORS` for >200Hz. Body sensors (`BODY_SENSORS`) for heart rate.

## Pattern

- Expose each stream as an observable through a `SensorService` + `useSensor('accelerometer', { interval })` hook returning `{ x, y, z }` (or fused orientation). Mock emits a synthetic sine signal so charts/animations build without hardware.
- Set update interval explicitly (`Accelerometer.setUpdateInterval(ms)` / `SensorManager` delay constants). Unsubscribe on unmount — sensors drain battery.
- For continuous tracking (step counter, motion logging) run a foreground service; buffer + batch writes.

## Gotchas

- Not every device has every sensor — check availability (`isAvailableAsync` / `getDefaultSensor != null`) and degrade.
- Magnetometer needs calibration; combine with accelerometer for a stable compass. Smooth raw data (low-pass filter) before display.
- `STEP_COUNTER` is cumulative since boot — store a baseline.
