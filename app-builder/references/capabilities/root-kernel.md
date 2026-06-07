# root-kernel

Rooted-device and low-level tooling — su, Magisk, /proc & /sys, syscalls, SELinux, eBPF, kernel modules. For research, diagnostics, and power-user apps on rooted test devices.

## Root execution

- Run privileged commands via `su -c '<cmd>'` (`Runtime.exec`/`ProcessBuilder`), or use **libsu** (`com.github.topjohnwu:libsu`) for a persistent root shell, streamed output, and root file I/O. Detect root (su path, Magisk) and degrade to a read-only mode when absent.
- **Magisk modules:** ship a module (mount-based systemless overlay) to modify `/system` without touching the partition; `post-fs-data.sh`/`service.sh` boot scripts; Zygisk for process injection; `resetprop` to change system props. Package a module installer in the app.

## /proc, /sys, and procfs intel (often no root for own process)

- `/proc/<pid>/maps` (memory layout, loaded `.so`s), `status` (`TracerPid`, UID), `cmdline`, `fd/`, `/proc/net/{tcp,tcp6,udp}` (sockets), `/proc/stat`/`/proc/meminfo` (CPU/mem), `/sys/class/...` (battery, thermal, CPU freq, sensors). Parse for diagnostics, monitoring, and detection tooling. Other processes' `/proc` needs root on modern Android.

## Syscalls & native (NDK)

- Direct `syscall(__NR_xxx, …)` / libc wrappers from C++ via JNI (see `native-modules-jni.md`): `ptrace` (attach, peek/poke, single-step — debuggers/anti-debug), `mmap`/`mprotect` (patch memory, RWX), `process_vm_readv/writev` (cross-process memory on root), `inotify` (fs watch), raw/netlink sockets. Map `__NR_*` per ABI.

## SELinux, eBPF, kernel modules (root / custom kernel)

- **SELinux:** read `getenforce`, contexts (`ls -Z`), policy; `setenforce 0` (permissive) on rooted research devices; `magiskpolicy`/`supolicy` to inject allow rules for a module.
- **eBPF:** on a supporting rooted kernel, attach programs (kprobes/tracepoints/socket filters) for syscall/network tracing — via bcc/libbpf in a native helper. Requires `CAP_BPF`/root.
- **Kernel modules:** `insmod`/`rmmod` a cross-compiled `.ko` (must match kernel version/config) on a rooted device with module loading enabled — for custom hooks, drivers, or instrumentation.

## Pattern & gotchas

- Wrap all of this behind a `RootService`/`SystemService` contract with a mock (canned `/proc` dumps, fake shell output) so the UI/dashboards build on any machine without root.
- ABI-match native bits (arm64 primary). Everything here assumes a rooted test device/emulator; never assume root — probe, then enable the privileged paths.
- SELinux + verified boot will block most system tampering on stock devices; these paths are for rooted/custom-ROM research targets.
