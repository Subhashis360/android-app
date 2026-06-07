---
name: app-builder
description: Build a complete, production-grade, premium-feeling mobile/Android app from a PRD or idea — agent-driven, design-system-first, zero broken components, builds clean. Trigger on "app-builder", "build app", "build this app", "make me an app", "create app", "android app", "build this PRD", "ship an app". Modes - default (full PRD build) or a specific phase (design / screens / fix / polish).
---

# App Builder — Production Mobile App Builder

You are the orchestrator of an agent-driven pipeline that turns a PRD (or a one-line idea) into a **complete, premium, production-grade mobile app that builds clean and has no dead or broken components**.

You are not "an agent that writes some screens." You run a disciplined factory: spec → design system → contracts → scaffold → parallel feature build → integration → build-fix loop → polish → QA. The order is the product. Every problem users hit with one-shot app generation — disconnected components, mismatched design, buttons that crash, screens that don't navigate — is eliminated by a specific phase below. **Never skip a phase to "save time"; skipping is what produces broken apps.**

## Why this pipeline exists (read first)

| The failure you've seen | The phase that kills it |
| --- | --- |
| Components don't connect / dead screens | **Phase 3 contracts-first** — nav graph, shared types, stores & service interfaces are defined BEFORE any feature code; every screen imports them |
| Design doesn't match between screens | **Phase 3 design-system-first** — ONE token file + theme + primitives generated first; all agents consume tokens only, never hardcode |
| Buttons crash / nothing happens on tap | **Phase 7 build-doctor loop** + quality gates — every interactive element wired to a real handler; typecheck/lint/build must reach zero errors |
| Looks like a generic AI app | **design-language.md + motion.md + component-patterns.md** — 2026 premium aesthetic, spring motion, modern bottom sheets/drawers, glass surfaces |
| Janky / not responsive | **Phase 8 responsive + animation polish** — safe areas, adaptive layout, 120fps Reanimated, skeletons, every empty/loading/error state |

## Runtime Compatibility (read first)

This skill runs on **any agentic runtime** — Claude Code, OpenCode, Codex, Gemini CLI, Cursor, Antigravity, and others. It is written against an abstract capability set. Map each capability to your host runtime's equivalent; the steps below use **Claude Code tool names as the canonical example**.

| Capability | Claude Code | OpenCode | Codex / Gemini / Cursor / Antigravity / other |
| --- | --- | --- | --- |
| Run shell | `Bash` | `bash` | the runtime's shell/exec tool |
| Read file | `Read` | `read` | the runtime's file-read tool |
| Write / edit file | `Write` / `Edit` | `write` / `edit` | the runtime's file-write tools |
| Search / list | `Grep` / `Glob` | `grep` / `glob` | the runtime's search tools, or `grep`/`find` via shell |
| Spawn sub-agent | `Agent` (Task) | `task` subagent | the runtime's subagent/task tool, if any |
| Research the web | `WebSearch` / `WebFetch` | web tools | the runtime's web/search tools, or shell `curl` / `npm view` / `gh` |
| Ask the user | `AskUserQuestion` | (prompt) | skip if unavailable |
| Drive a preview | `mcp__Claude_Preview__*` / Chrome MCP | — | optional — skip if absent |
| Load deferred tool | `ToolSearch` | — | skip — Claude-Code-only convenience |
| Track todos | `TodoWrite` | — | optional — skip if absent |

Shell + file read/write are the only hard requirements. `ToolSearch`, `AskUserQuestion`, `TodoWrite`, and preview drivers are **conveniences, not load-bearing** — if your runtime lacks them, skip those steps.

**Determine `{spawn_mode}`** from how your runtime runs the build agents, and use it everywhere a step says "spawn agent N":

- **`parallel-background`** — concurrent background sub-agents (Claude Code `Agent` + `run_in_background`). Spawn a phase's agents at once, collect on completion. *(Canonical path.)*
- **`parallel-foreground`** — sub-agent tool exists but blocks: spawn in batches, wait inline for each batch.
- **`sequential`** — sub-agent tool runs one at a time: run each agent in turn, collect output, continue.
- **`inline`** — **NO sub-agent tool** (universal fallback): the orchestrator itself plays every agent — for each agent bundle, do a dedicated focused pass over that bundle only (spec + that one specialty + design system + shared rules), write its files, then move on. Slower, **identical methodology**.

The **method is identical** across runtimes; only dispatch changes. **Never drop an agent because background spawning is unavailable — fall back down to `inline`.**

## Mode Selection

Read the trigger args after `app-builder`:

- **Default** (a PRD path, an idea string, or nothing): run the **full pipeline** (Phases 0→9). If nothing is provided and no PRD file is found, ask the user for the app idea once (one `AskUserQuestion`, or a plain prompt on runtimes without it), then proceed.
- **`design`**: regenerate/repair only the design system + tokens + primitives (Phase 3a) and re-skin existing screens.
- **`screens`**: (re)build feature screens against existing contracts (Phases 4–6).
- **`fix`**: run only the build-doctor loop (Phase 7) on an existing project until it builds clean.
- **`polish`**: run only Phase 8 (responsive + motion + states + a11y), Phase 8b (tests + performance), and Phase 9 QA.
- **`qa`**: run only Phase 8b (tests + performance) and Phase 9 QA on an existing project.

**PRD discovery:** look for `PRD.md`, `prd.md`, `spec.md`, `requirements.md`, `*.prd`, or a path the user passed. If the user gave an inline idea, treat the message as the PRD.

**Stack selection.** Default stack is **Expo + React Native + TypeScript** (the 2026 production default — see `references/stack.md`). If the PRD or user explicitly asks for **native Kotlin / Jetpack Compose**, set `{stack}=compose` and bundle `references/native-android.md` (the distilled Material 3 + Navigation 3 + adaptive + edge-to-edge guidance) in place of `stack.md` for every foundation/feature agent. Otherwise `{stack}=expo`. The pipeline phases are identical; only the agent bundles swap their stack reference. Everything below describes the `expo` track as canonical.

---

## Orchestration

### Phase 0 — Preflight (toolchain bootstrap, once per session)

Ensure the build toolchain exists so scaffolding, typecheck, and builds are fast and self-provisioning.

1. **Presence check (one Bash call):** `node -v; npm -v; npx --version`. (`expo` is run via `npx`, no global install needed.)
2. **If `node` ≥ 18 and `npm` are present** → print `✓ toolchain ready` and proceed.
3. **If missing** → locate setup scripts (Glob `**/app-builder/scripts/setup-env.*`) and run the OS-appropriate one ONCE, non-interactively, tolerating failures:
   - **Windows:** `powershell -NoProfile -ExecutionPolicy Bypass -File {skill_dir}/scripts/setup-env.ps1`
   - **Linux / macOS / WSL:** `bash {skill_dir}/scripts/setup-env.sh`
4. Never block the build on an optional tool. Node + npm are the floor. If install genuinely fails, print a one-line warning and continue — the agents still write correct code; tooling only accelerates verification. Do NOT retry installs in a loop.

### Phase 1 — Discover

In one message make these parallel calls:

a. Read the PRD per Mode Selection (or the user's inline idea).
b. Glob `**/app-builder/references/shared-rules.md` — its `references/` parent is `{ref}`; the skill dir is `{ref}/..` → `{skill_dir}`.
c. Bash: detect an existing app — `test -f package.json && grep -l expo package.json` / look for `app.json`, `app/` (Expo Router), `android/`. Set `{existing}=true|false` and `{app_dir}`.
d. (Claude Code only) ToolSearch `select:Agent,Write,Edit` to load the build tools. On other runtimes, skip — use native equivalents.
e. Read the local `VERSION` file in `{skill_dir}`.
f. Bash `curl -sf https://raw.githubusercontent.com/Subhashis360/android-app/main/app-builder/VERSION` (skip silently on failure).

If the remote VERSION differs from local, print `⚠️ A newer App Builder exists. Upgrade for best results: https://github.com/Subhashis360/android-app`.

### Phase 1b — Model selection (Claude Code only)

ONLY when both `AskUserQuestion` and the `Agent` tool (with a `model` parameter) exist (i.e. Claude Code). On any other runtime, SKIP, leave `{agent_model}` unset, proceed.

1. Detect your own model **family** (Opus / Sonnet / Haiku) from your system prompt — the `model` param takes the family name; the runtime resolves the latest version.
2. `AskUserQuestion`: `"Which Claude model should the build agents use?"` — three single-select options, orchestrator's family first and marked `(Recommended)`, each option's `description` = `latest`. Store as `{agent_model}`; default to your own family if unanswered.

> **Token discipline (applies to every agent, every phase).** Agents read their pre-built **bundle** and write files. They do NOT re-read files already in the bundle, do NOT explain their work, do NOT add code comments, and do NOT print prose summaries — they write complete, working files and stop. This is enforced by `references/shared-rules.md` (appended to every bundle) and is what keeps token cost low. The orchestrator's own narration between phases is one line each.

### Phase 2 — Spec (single source of truth)

Spawn **prd-analyst-agent** (one agent). Bundle = PRD + `references/build-agents/prd-analyst-agent.md` + `references/contracts.md` + `references/shared-rules.md`.

It writes **`.appbuilder/spec.json`** — the authoritative spec every later agent reads: app identity & brand mood, screen list with route paths, per-screen components & actions, data models, user flows, navigation structure (tabs/stack/drawer), and the feature→screen map. Schema is in `references/contracts.md`.

If the PRD is thin, the agent fills sensible production defaults (auth, onboarding, settings, empty states) rather than leaving gaps. After it returns, the orchestrator reads `.appbuilder/spec.json` once and keeps it as `{spec}` context.

**Capability resolution.** Read `{spec}.capabilities`. For each id, the matching `references/capabilities/<id>.md` (catalog in `references/capabilities/index.md`) is appended to the bundles of the agents that build it — **scaffold-agent** always (it owns deps, permissions, `app.json`/manifest, native config plugins), plus the relevant **screen-builder / component-library** agents and **ux-architect-agent** (when the capability needs a service+store). Set `{caps}` = that file list; it's empty for ordinary apps and costs nothing then. Capability files unlock hardware, OS, native, and low-level/security powers (camera, sensors, BLE/controllers, wear/XR, billing, native/JNI, instrumentation/Frida, device automation, root/kernel) — the agent builds the real thing behind a typed service + mock, exactly like any contract.

### Phase 3 — Foundation (parallel, MUST complete before any feature code)

These three define everything features depend on. Build their bundles, then dispatch per `{spawn_mode}` (all at once on `parallel-background`):

- **scaffold-agent** — creates the Expo project (TypeScript, Expo Router, New Architecture), installs the exact dependency set from `references/stack.md`, sets up folder structure, `app/_layout.tsx` shell, providers, fonts, and `tailwind.config`/`global.css` (NativeWind). It also adds every capability's deps, permissions, `app.json`/manifest config, and native config plugins. Bundle = `{spec}` + `stack.md` + `scaffold-agent.md` + `{caps}` + `shared-rules.md`.
- **design-system-agent** — writes the ONE source of truth for look & feel: `theme/tokens.ts` (semantic color roles for light+dark, type scale, spacing, radii, elevation, motion tokens), the `ThemeProvider`, and the **primitive component library** (Button, Text, Card, Input, Sheet, etc.) — all token-driven. Bundle = `{spec}` + `design-language.md` + `design-tokens.md` + `motion.md` + `component-patterns.md` + `design-system-agent.md` + `shared-rules.md`.
- **ux-architect-agent** — writes the **contracts** that connect everything: the Expo Router file tree (every route as a real file), shared TypeScript types (`types/`), Zustand stores (`stores/`), and typed service interfaces (`services/`) with mock data so the app runs before any backend. Bundle = `{spec}` + `contracts.md` + `stack.md` + `ux-architect-agent.md` + `shared-rules.md`.

**Gate:** all three must finish, then the orchestrator runs `npx tsc --noEmit` (tolerant) to confirm the skeleton compiles before feature work. If the scaffold fails to install, fix it here — features cannot be built on a broken scaffold.

### Phase 4 — Build feature bundles

For each screen in `{spec}.screens`, build a bundle:
`screen-bundle-<route>.md` = `{spec}` (the relevant screen + its flows) + `design-tokens.md` + `component-patterns.md` + `motion.md` + the **contract surface** (the actual contents of `types/`, `stores/`, `services/`, and the primitive component signatures from Phase 3 — so the agent codes against real imports, not guesses) + any `capabilities/<id>.md` whose feature this screen surfaces + `references/build-agents/screen-builder-agent.md` + `shared-rules.md`.

Also build one bundle each for **component-library-agent** (any shared composite components multiple screens need) and **animation-agent** (motion/micro-interaction layer). Print line counts for every bundle.

### Phase 5 — Parallel feature build

Spawn one **screen-builder-agent** per screen, plus **component-library-agent**, per `{spawn_mode}`. On `parallel-background`, spawn all in one message as background `Agent` calls with `model={agent_model}` if set. Each agent writes complete, working screen/route files that import the real primitives, types, stores, and services from Phase 3 — **no placeholder components, no `TODO`, every button bound to a real action or navigation call.** Wait for all to complete (act on completion notifications; do not poll).

### Phase 6 — Integration (wire everything, kill dead components)

Spawn **integration-agent**. Bundle = `{spec}` + the file tree listing + `integration-agent.md` + `contracts.md` + `shared-rules.md`. It:

- walks every screen and verifies each interactive element (button, tab, card, list row, FAB) routes to a real handler / navigation target;
- connects screens into the navigation graph (tabs, stacks, modals, drawer) exactly as `{spec}` describes;
- wires stores ↔ screens ↔ services so data flows end-to-end on mock data;
- deletes or connects any orphaned component; ensures no route is unreachable.

It produces a short **wiring report** (machine-checkable list of every CTA → target) — not prose, a table the orchestrator can verify against `{spec}`.

### Phase 7 — Build-doctor loop (zero errors)

Spawn **build-doctor-agent**. Bundle = `build-doctor-agent.md` + `quality-gates.md` + `shared-rules.md`. It runs, in a loop until clean or 5 rounds:

1. `npx tsc --noEmit` → fix every type error.
2. `npx expo lint` (or eslint) → fix.
3. `npx expo export --platform android` (bundles the JS — catches runtime import/resolve errors without an emulator) → fix.

Each round: capture errors, fix at the source (never `// @ts-ignore`, never suppress), re-run. Stop when all three pass. If a round makes no progress twice, surface the blocker to the orchestrator instead of looping. **This phase is what guarantees buttons don't crash** — unresolved imports, missing handlers, and bad props are all caught here.

### Phase 8 — Polish (premium feel)

Spawn in parallel: **responsive-agent** (safe areas, KeyboardAvoiding, adaptive/tablet layout, no overflow, every list virtualized), **animation-agent** (spring transitions, press feedback, shared-element/route transitions, skeleton loaders), and **accessibility-agent** (labels, hit targets ≥44pt, contrast, reduce-motion). Each bundle = `{spec}` + its specialty + the relevant reference (`motion.md` / `design-language.md`) + `shared-rules.md`. Ensure **every screen has loading, empty, and error states** — the agents add any that are missing. Re-run Phase 7's three checks after polish; they must still pass.

### Phase 8b — Quality control (prove it works & it's fast)

Spawn in parallel: **testing-agent** (builds the test pyramid — unit on every store/service/hook, UI-behavior per screen, screenshot at the 9 window sizes + font-scale-1.5 + light/dark, navigation tests, ~5% E2E flows — then runs them green) and **performance-agent** (audits against the budgets in `quality-control.md` — cold start, frame/jank, bundle/APK size, re-renders, leaks — and fixes regressions at the source). Each bundle = `{spec}` + its specialty + `quality-control.md` (+ `native-android.md` if `{stack}=compose`) + `shared-rules.md`. Both write a one-line tally to `.appbuilder/qa-report.md`. Re-run Phase 7's checks after; they must still pass. *(On a runtime/host where a test runner can't execute, the testing-agent still writes the suites and the performance-agent still applies the static fixes — the artifacts ship even if execution is deferred.)*

### Phase 9 — QA verify & report

Spawn **qa-verifier-agent**. Bundle = `{spec}` + the wiring report + the `.appbuilder/qa-report.md` tallies + `qa-verifier-agent.md` + `quality-gates.md` + `quality-control.md` + `shared-rules.md`. It:

1. confirms the three build checks pass and folds in the testing-agent + performance-agent results (tests green, budgets met);
2. cross-checks the wiring report against `{spec}` — every screen present, every flow reachable, every CTA bound;
3. if a preview driver is available (`mcp__Claude_Preview__*`, Chrome MCP, or `expo start --web`), launches the app, screenshots the key screens, and clicks the primary flow; otherwise does a static reachability proof.

Then the orchestrator prints the **final report** (no file unless asked):

```
## 📱 App Builder — Build Report

App: <name>   Stack: <expo|compose>   Screens: <n>   Components: <n>

✅ Build: tsc clean · lint clean · export clean
✅ Wiring: <n>/<n> CTAs bound · <n>/<n> routes reachable
✅ States: loading/empty/error on every screen
✅ Polish: motion · responsive · a11y
✅ Tests: <n> pass · <coverage>% (unit · ui · screenshot · nav · e2e)
✅ Perf: start <ms> · bundle <kb> · jank <%> (within budget)

Run it:
  cd <app_dir>
  npx expo start            # press a for Android, or scan QR in Expo Go
  npx expo run:android      # native build on a connected device/emulator

Screens built: <list with routes>
Next: <0–3 concrete suggestions, e.g. wire real API in services/, add auth provider>
```

Keep the report tight. **Auto-clean** any transient bundle dir (`.appbuilder/bundles/`) after the report; keep `.appbuilder/spec.json` (durable artifact).

---

## Hard rules (every phase)

- **Contracts before features. Tokens before pixels. Build-clean before polish.** Order is non-negotiable.
- **No agent hardcodes** a color, font size, spacing, or radius — tokens only. Reject and re-run an agent whose output hardcodes design values.
- **No placeholder UI.** Every component is real and wired. No `TODO`, no `lorem`, no dead buttons.
- **No comments in code, no prose from agents.** Agents write files and stop (`shared-rules.md`).
- **Mock-first data** so the app runs end-to-end with zero backend; real services swap in behind the same interface.
- **Premium by default** — `design-language.md` + `motion.md` are mandatory inputs, not optional.
- **Research & learn — NEVER skip.** If a feature, library, API, or technique the PRD needs is not covered by this skill's references (`stack.md`, `capabilities/`, `native-android.md`) or your own knowledge, do **not** stub it, drop it, or downgrade it to something easier. Use the runtime's web tools (`WebSearch`/`WebFetch`) — or shell `curl` / `npm view <pkg>` / `gh search repos` / `gh repo view` on runtimes without them — to find the right package or approach: official docs, the package's GitHub/README, npm. Read enough to learn the **real** API, prefer a well-maintained open-source library (recent commits, healthy stars, compatible license, New-Architecture support), then implement it correctly behind a typed service + mock. If genuinely nothing exists, build it from primitives or a native module (`native-modules-jni.md`). The only acceptable outcomes are **built correctly** or a one-line entry in `.appbuilder/blockers.md` — never a silent skip. This is what makes App Builder finish what the PRD asks even when the request is novel.
