# security-instrumentation

Building security-research and instrumentation apps — Frida integration, hooking, dynamic analysis, traffic capture, anti-tamper. For authorized research, CTF, and pentest tooling.

## Embedding Frida (in-app instrumentation)

- **Frida gadget:** bundle `frida-gadget-<ver>-android-<abi>.so` under `jniLibs/<abi>/` (as `libfrida-gadget.so`), load via `System.loadLibrary` or auto-load by naming it `libgadget.so` with a `libgadget.config.so` (Script/ListenInteraction modes). Drives a JS instrumentation script in-process — no root, no separate frida-server.
- **frida-server route:** ship `frida-server` binary as an asset, push to `/data/local/tmp`, `chmod +x`, run; the app (or a desktop) connects over USB/TCP. Needs root for system-wide attach.
- **Scripting:** `Interceptor.attach`, `Java.use`/`Java.perform` (ART hooks), `Module.findExportByName`, `Memory.scan`, `NativeFunction`/`NativeCallback`. Expose a script editor + log console in the app UI.

## Hooking without Frida

- **Java/ART:** an embedded hooking lib — Xposed/LSPosed (module app), or in-process libs like Pine/Dexposed/YAHFA/SandHook — to intercept methods at runtime.
- **Native (PLT/GOT + inline):** xHook / ByteHook / Dobby / And64InlineHook to hook libc/JNI/`.so` exports; `dlopen`/`dlsym` to resolve, patch the GOT entry or trampoline the prologue.
- **Syscall/JNI tracing:** `Interceptor` on `open/read/connect/ioctl`; map Java `native` signatures (`Java_pkg_Class_method`) to exports for JNI analysis.

## Traffic capture & TLS

- **VPNService** (see `device-control-automation.md`) to capture all device traffic in-app (no root): build a local TUN, parse IP/TCP, forward, log flows. Pair with a bundled CA for MITM (user-installed cert).
- **SSL pinning bypass for owned/test targets:** Frida script hooking `TrustManager`/`OkHttp CertificatePinner`/`SSLContext`, or native hooks on `SSL_CTX_set_verify` (BoringSSL). Surface toggles in the research app's UI.

## Anti-tamper / environment checks (for hardening or detection research)

- Root checks (`su` paths, Magisk, `which`, mount flags), emulator detection (`Build.FINGERPRINT`, sensors, telephony), debugger (`Debug.isDebuggerConnected`, `TracerPid` in `/proc/self/status`), Frida detection (named pipes, maps scan for `frida`/`gum`, default port 27042), integrity (signature/`PackageManager`, DEX checksum). Build these as a reusable `IntegrityService` — for either defensive hardening or measuring a target's defenses.

## Pattern & gotchas

- Wrap each engine behind an `InstrumentationService` (contract) with a mock that replays canned hook logs, so the analysis dashboards/log viewers build without a target attached.
- Match the gadget/server/`.so` ABI to the device; arm64 primarily. Frida-gadget forces a dev/EAS build (native asset).
- These apps run on a rooted test device/emulator; the app must degrade gracefully when root/permissions are absent.
