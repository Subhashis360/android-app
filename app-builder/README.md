# app-builder (skill)

The orchestrator skill. Read [`SKILL.md`](./SKILL.md) — it drives the full pipeline.

**Trigger:** `app-builder`, `build app`, `build this app`, `make me an app`, `create app`, `android app`, `build this PRD`, `ship an app`.

**Modes:** default (full build) · `design` · `screens` · `fix` · `polish` · `qa`.

## How it works (one paragraph)

Turns a PRD into a complete, premium Expo/React Native app (or native Kotlin/Compose) via a phased agent pipeline. It builds the **design system** (tokens, theme, primitives) and the **contracts** (types, stores, mock services, route tree) *before* any feature, so every screen imports a shared source of truth — disconnection becomes a compile error. Feature agents build screens in parallel against those contracts, an integration pass wires every CTA and connects the nav graph, a build-doctor loop drives `tsc`/`lint`/`export` to zero errors, then polish + a quality-control layer (test pyramid + performance budgets) + QA verify the result against the spec. Agents read pre-built bundles and write files only — no comments, no prose, low token cost.

## Files

- `references/stack.md` — the 2026 Expo/RN stack + exact dependency set.
- `references/native-android.md` — the Compose track (Material 3, Navigation 3, adaptive layouts, edge-to-edge), used when `{stack}=compose`.
- `references/design-language.md` — the premium aesthetic (color, type, depth, surfaces, what to avoid).
- `references/design-tokens.md` — token schema; the single styling source of truth.
- `references/motion.md` — spring/motion tokens and the motion vocabulary.
- `references/component-patterns.md` — the premium primitive + composite set.
- `references/contracts.md` — the spec schema + the contracts that connect everything.
- `references/quality-gates.md` — definition of done, build gates 1–7.
- `references/quality-control.md` — the test pyramid + performance budgets, QC gates 8–9.
- `references/shared-rules.md` — output discipline appended to every agent.
- `references/build-agents/` — the 14 specialty agents (prd-analyst, scaffold, design-system, ux-architect, screen-builder, component-library, integration, build-doctor, responsive, animation, accessibility, testing, performance, qa-verifier).
- `references/capabilities/` — conditionally-loaded advanced-power guides, pulled into a bundle only when the PRD needs them (so they cost nothing on ordinary apps). Covers camera/vision, sensors/motion, location, BLE & controllers, media/audio, notifications & background work, billing, identity/biometrics/passkeys, storage/DB, wear/AR/XR, native modules/JNI/NDK, deep profiling (Perfetto), and the low-level research track — Frida instrumentation & hooking, device automation (AccessibilityService/MediaProjection/VPNService), and root/kernel (su, Magisk, /proc, syscalls, SELinux, eBPF). If you can describe it, the agent can build it.
- `scripts/setup-env.{sh,ps1}` — Node/npm bootstrap.

## Run

```
/app-builder ./PRD.md
```

See the [repo README](../README.md) for cross-agent install (Claude Code, Cursor, OpenCode, Codex, Gemini, Antigravity) and how to launch the built app.
