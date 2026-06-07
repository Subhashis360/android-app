# profiling-tracing

Deep performance tracing and benchmarking (beyond the standard perf budgets in `quality-control.md`).

## Stack

- **Perfetto** — system-wide tracing. Capture with `record_android_trace` / on-device system tracing / `perfetto` CLI; analyze in the Perfetto UI or via **Trace Processor + PerfettoSQL** (query slices, counters, CPU/GPU, scheduling, frame timelines with SQL).
- **Custom trace points:** `androidx.tracing` (`trace("section") { … }` / `Trace.beginSection`/`endSection`) to name your own slices; React Native: `performance.mark/measure` + systrace markers.
- **Macrobenchmark** (`androidx.benchmark:benchmark-macro-junit4`) — startup (`StartupTimingMetric`), jank (`FrameTimingMetric`), with Baseline Profile generation. **Microbenchmark** for hot code.
- **JS side:** Flashlight (`flashlight test`) for FPS/CPU/RAM on real devices, Hermes sampling profiler, React DevTools profiler.

## Pattern

- Add named trace sections around suspect work (frame, list bind, image decode, JSON parse, navigation). Record a trace of the slow flow, load it into Trace Processor, and query: long slices on the main/UI thread, missed vsync, monitor contention, GC pauses, binder calls.
- Generate + ship a **Baseline Profile** for the critical user journey (cuts cold start materially) via `ProfileInstaller` + Macrobenchmark.
- Track regressions in CI (Macrobenchmark numbers; bundle/APK size) against the budgets.

## Gotchas

- Trace on a release/profileable build (debug skews numbers). Keep trace windows short (overhead + huge files).
- PerfettoSQL is the precise tool — don't eyeball the timeline for hard numbers; query slice durations and frame deadlines.
- Custom sections cost a little — strip or guard high-frequency ones in release.
