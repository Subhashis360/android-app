# native-modules-jni

Custom native code: Kotlin/Java modules, C/C++ via JNI/NDK, exposed to JS.

## When

A capability has no JS package, needs native SDKs, raw performance, or direct OS/hardware access. Don't fake it in JS — write a module.

## Stack

- **Expo Modules API** (preferred for Expo): `npx create-expo-module --local` → a `Module` class in Kotlin exposing `Function`/`AsyncFunction`/`Events`/`Property` + a config plugin for manifest/gradle changes. Builds with the app via prebuild; works with the managed workflow + dev client.
- **Turbo Modules / Fabric** (bare RN, New Architecture): codegen-typed spec (`NativeXSpec`), JSI for synchronous + zero-copy calls, C++ TurboModule for shared logic across platforms.
- **NDK / C++:** `externalNativeBuild` + CMake, `.so` per ABI (arm64-v8a, armeabi-v7a, x86_64), JNI bridge (`extern "C" JNIEXPORT … Java_pkg_Class_method`) or JSI host functions. `System.loadLibrary`.

## Pattern

- Expose a typed JS surface that the rest of the app consumes through a normal `Service` contract — the native module is the real impl, a JS mock is the build-time stand-in.
- Long/blocking native work off the JS thread (coroutines / `AsyncFunction` / background executor); emit events for progress.
- Bundle prebuilt `.so`s under `jniLibs/<abi>/` when wrapping an existing native library; map Java `native` method signatures to the exported symbols.

## Gotchas

- New Architecture is default in 2026 — write Turbo/Fabric, not legacy bridge modules.
- Match ABIs to target devices; arm64 is mandatory on Play. JNI local refs leak — delete them; check exceptions after JNI calls.
- A native module forces a dev/EAS build (no Expo Go). Version-pin the NDK/CMake.
