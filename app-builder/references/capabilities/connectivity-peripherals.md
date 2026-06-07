# connectivity-peripherals

Bluetooth (BLE + Classic), USB, NFC, Wi-Fi Direct, game controllers.

## Stack

- **BLE — Expo/RN:** `react-native-ble-plx` (central: scan, connect, GATT read/write/notify) — needs a config plugin / dev build (not Expo Go). Peripheral mode → native module.
- **NFC:** `react-native-nfc-manager` (NDEF read/write, tag tech). **USB:** `react-native-usb` / native `UsbManager` (host mode). **Wi-Fi:** `WifiManager`, Wi-Fi Aware/Direct (native).
- **Controllers/gamepad:** RN key/motion events from `InputDevice` (gamepad axes/buttons) — usually a small native module bridging `dispatchKeyEvent`/`onGenericMotionEvent`; or `react-native-game-controller`.
- **Native (Compose):** `BluetoothLeScanner`, `BluetoothGatt`, `BluetoothGattServer` (peripheral), `NfcAdapter`, `UsbManager`, `InputManager`.

## Permissions

`BLUETOOTH_SCAN` + `BLUETOOTH_CONNECT` + `BLUETOOTH_ADVERTISE` (Android 12+, runtime), legacy `BLUETOOTH`/`BLUETOOTH_ADMIN` + `ACCESS_FINE_LOCATION` (≤11 for scan). `NFC`, USB host `<uses-feature android:name="android.hardware.usb.host"/>`.

## Pattern

- A `PeripheralService` (contract) abstracts a device: `scan$`, `connect(id)`, `read(char)`, `write(char,bytes)`, `subscribe(char)`. Mock emits fake advertisements + characteristic values so the pairing/dashboard UI builds without hardware.
- BLE: scan with service-UUID filters, stop scan on connect (battery), MTU negotiate, queue GATT ops (one at a time), handle disconnect/reconnect with backoff.
- Controllers: map `KEYCODE_BUTTON_*` and `AXIS_*` to game actions; support hot-plug.

## Gotchas

- BLE needs a custom dev client / EAS build — not Expo Go. Android 12 split the permissions; request the new trio.
- GATT is asynchronous and serial — never fire concurrent writes. Always `close()` the GATT on teardown.
- NFC foreground dispatch must be registered/unregistered with lifecycle.
