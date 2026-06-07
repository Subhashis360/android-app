# App Builder — Production Mobile Apps, Agent-Driven

> **Hand it a PRD. Get back a complete, premium, production-grade app that builds clean and has no dead or broken components.**

App Builder is an agent skill for serious app building. It runs a disciplined multi-agent pipeline with **self-correcting loops** — spec → design system → contracts → scaffold → parallel feature build → integration → build-fix loop → polish → tests/perf → QA — so the output feels like a 2026 product-studio app, not a pile of disconnected screens. When the PRD asks for something it doesn't already know, it **researches it online and learns it rather than skipping it**.

It exists to kill the exact failures you hit when you drop a PRD into a single agent:

| What goes wrong with one-shot generation | How App Builder fixes it |
| --- | --- |
| Components don't connect, dead screens | **Contracts-first** — nav graph, shared types, stores & service interfaces are built *before* any feature; every screen imports them, so disconnection becomes a compile error |
| Design doesn't match across screens | **Design-system-first** — one token file + theme + primitive components built first; agents consume tokens only, never hardcode |
| Buttons crash / nothing happens on tap | **Build-doctor loop** — typecheck + lint + bundle driven to zero errors; every CTA wired to a real handler |
| Looks like a generic AI app | **2026 premium design language** — spring motion, modern bottom sheets & drawers, surgical glass, soft depth, semantic dark mode |
| Janky, not responsive | **Polish phase** — safe areas, adaptive layouts, 120fps Reanimated, skeletons, every empty/loading/error state |
| Agent skips the hard/unknown feature | **Research & Learn loop** — if a library or technique isn't known, it searches the web/GitHub/npm, learns the real API, and builds it. It never silently drops what you asked for |

---

## How it works — the agent loop

App Builder isn't one prompt doing everything. It's an **orchestrator driving specialist agents through self-correcting loops** — every stage feeds the next, and the build-fix, quality-control, and research loops keep cycling until the gate is green. That's why the result actually works.

```mermaid
flowchart TD
    PRD(["📄 PRD / idea"]):::io --> SPEC["🧠 prd-analyst<br/>writes spec.json — single source of truth"]:::agent
    SPEC <-->|unknown lib or API?| LEARN[("🔎 Research + Learn<br/>web · GitHub · npm<br/>learn the real API — never skip")]:::learn

    SPEC --> FOUND
    subgraph FOUND ["⚙️ Foundation — once, before any feature"]
      direction LR
      DS["🎨 design-system<br/>tokens · theme · primitives"]:::agent
      UX["🔗 ux-architect<br/>types · stores · services · routes"]:::agent
      SC["📦 scaffold<br/>Expo · deps · config"]:::agent
    end

    FOUND --> FEAT
    subgraph FEAT ["🚀 Parallel feature build — one agent per screen"]
      direction LR
      S1[screen-builder]:::agent
      S2[screen-builder]:::agent
      S3[screen-builder]:::agent
      CL[component-library]:::agent
    end

    FEAT --> INT["🧵 integration<br/>wire every CTA · connect nav · kill orphans"]:::agent
    INT --> BD

    subgraph BD ["🩺 Build-doctor LOOP"]
      direction LR
      C{"tsc · lint · export"} -->|errors| FIX[fix at source] --> C
    end
    BD -->|zero errors| POL["✨ polish<br/>motion · responsive · a11y · states"]:::agent
    POL --> QC

    subgraph QC ["🔬 Quality-control LOOP"]
      direction LR
      T{"tests + perf budgets"} -->|red / over budget| FX2[fix] --> T
    end
    QC -->|green| QA{"✅ qa-verifier<br/>gates · wiring · flows"}:::agent
    QA -->|FIX needed| INT
    QA -->|SHIP| APP(["📱 Premium app<br/>builds clean · nothing dead · tested"]):::io

    LEARN -. any agent can call .-> FEAT
    LEARN -. any agent can call .-> INT

    classDef io fill:#6d28d9,color:#fff,stroke:#4c1d95,stroke-width:2px;
    classDef agent fill:#1e293b,color:#e2e8f0,stroke:#475569;
    classDef learn fill:#0e7490,color:#fff,stroke:#155e75,stroke-width:2px;
```

**The loops that make it production-grade:** the **build-doctor** loop re-runs `tsc · lint · export` and fixes at the source until zero errors (no crashing buttons); the **quality-control** loop re-runs tests + performance budgets until green; **qa-verifier** can bounce the whole thing back to integration if a gate fails; and the **Research + Learn** loop — reachable from *any* agent — means a feature is never skipped just because it's unfamiliar. Agents read only a **pre-built bundle** (the slice of context they need) and **write files** — no comments, no prose, low token cost by design.

---

## The stack it ships (2026 production default)

**Expo + React Native + TypeScript** on the New Architecture — the modern stack smooth apps ship on:

`expo-router` (file-based nav, screens auto-connect) · `nativewind` (Tailwind, token-driven) · `react-native-reanimated` + `moti` (120fps motion) · `@gorhom/bottom-sheet` · `zustand` (client state) · `@tanstack/react-query` (server state) · `expo-image` · `expo-blur` (glass) · `expo-haptics` · `@shopify/flash-list` · `lucide-react-native`.

Need native Kotlin instead? Pass "use Jetpack Compose" and App Builder runs the **Compose track** (Material 3 + Navigation 3 + ViewModel/StateFlow + adaptive layouts + edge-to-edge), distilled from Google's official Android guidance into [`app-builder/references/native-android.md`](./app-builder/references/native-android.md).

---

## The pipeline (every phase kills a class of bug)

```
0  Preflight      install Node/npm toolchain (self-provisioning, idempotent)
1  Discover       read PRD, detect existing project, version check
2  Spec           PRD → .appbuilder/spec.json  (single source of truth)
3  Foundation     ┌ design-system  → tokens + theme + primitive library
   (parallel)     ├ ux-architect   → types + stores + services(mock) + route tree   ← contracts
                  └ scaffold       → Expo project + deps + build config + app shell
4  Bundle         per-screen context packs (spec slice + contracts + design refs)
5  Feature build  one screen-builder agent per screen, in parallel, against contracts
6  Integration    wire every CTA, connect nav graph, kill orphans → wiring report
7  Build-doctor   tsc + lint + export → fix at source → repeat until zero errors
8  Polish         responsive · animation · accessibility · every loading/empty/error state
8b Quality ctrl   test pyramid (unit/ui/screenshot/nav/e2e) + performance budgets
9  QA verify      run gates, cross-check wiring vs spec, screenshot the primary flow
↻  Research+Learn  CROSS-CUTTING — unknown lib/API? search web · GitHub · npm, learn it, build it (never skip)
```

Agents read a **pre-built bundle** (only the context they need) and **write files** — no code comments, no prose explanations, low token cost by design.

---

## Why the apps are connected and don't crash

Phase 3 writes the **contracts** before any feature code:

- **Types** (`types/`) — every screen imports the same domain types; inventing a wrong one fails the build.
- **Stores** (`stores/`, Zustand) — one source of state; screens never hold private copies.
- **Services** (`services/`) — typed interfaces with **mock implementations**, so the app runs end-to-end with zero backend; real APIs swap in behind the same interface.
- **Routes** (`app/`) — a real file for every screen, so `router.push(target)` always resolves; the navigation graph *is* the file tree.

Then the **integration-agent** verifies every action in the spec maps to a real route/handler, and the **build-doctor** drives the whole thing to zero compile/lint/bundle errors. Disconnection and crashes become compile-time failures, not surprises on your phone.

---

## Why it beats a normal Android skill

A normal Android skill (or a one-shot agent) generates screens in one pass and hands you the wreckage. App Builder enforces order and closes loops — so what comes out actually runs.

```mermaid
flowchart LR
    subgraph N ["❌ Normal android skill / one-shot agent"]
      direction TB
      n1[PRD] --> n2[generate all screens at once]
      n2 --> n3["💥 disconnected components<br/>mismatched design<br/>buttons crash<br/>features quietly skipped<br/>no tests · no perf"]
    end
    subgraph B ["✅ App Builder"]
      direction TB
      b1[PRD] --> b2[contracts + design system FIRST]
      b2 --> b3[parallel build on shared contracts]
      b3 --> b4[wire everything + build-doctor loop]
      b4 --> b5[tests + perf + QA gates]
      b5 --> b6["🏆 premium app that ships<br/>nothing dead · nothing skipped"]
    end
    classDef bad fill:#7f1d1d,color:#fecaca,stroke:#991b1b;
    classDef good fill:#14532d,color:#bbf7d0,stroke:#166534;
    class n1,n2,n3 bad;
    class b1,b2,b3,b4,b5,b6 good;
```

| | Normal android skill | **App Builder** |
| --- | :---: | :---: |
| Approach | one-shot generation | orchestrated agents + self-correcting loops |
| Components connect | ✖ often dead/disconnected | ✅ contracts-first (compile-time guaranteed) |
| Design consistency | ✖ drifts per screen | ✅ one token system, all agents consume it |
| Buttons actually work | ✖ frequently crash | ✅ every CTA wired + build-doctor loop |
| Unknown feature in PRD | ✖ skipped or faked | ✅ **researched, learned, built** |
| Premium feel (motion/glass/dark) | ✖ generic | ✅ 2026 design language + spring motion |
| Tests & performance | ✖ none | ✅ test pyramid + perf budgets |
| Advanced powers (camera, BLE, native, root, Frida…) | ✖ out of scope | ✅ conditionally-loaded capability library |
| Cross-agent (Claude/Cursor/OpenCode/Codex/Gemini) | ✖ usually one tool | ✅ runs everywhere, inline fallback |

---

## Install & use

Point your agent at this repo and trigger with natural language:

```
Install https://github.com/Subhashis360/android-app and run app-builder on my PRD
```

### Claude Code

```bash
# clone anywhere your skills live, e.g.
git clone https://github.com/Subhashis360/android-app ~/.claude/skills/android-app
```

Then in Claude Code:

```
/app-builder ./PRD.md
```

…or just say **"build this app from PRD.md with app-builder"**. The skill auto-loads. (No PRD? Say "app-builder: build me a habit tracker" — it'll spec the app for you.)

### OpenCode

Place the `app-builder/` folder under your skills/commands directory and invoke `app-builder`, or paste the trigger phrase with a PRD path.

### Cursor / Antigravity / Codex / Gemini CLI / any agent

Load [`app-builder/SKILL.md`](./app-builder/SKILL.md) as the task instructions and say **"run app-builder on PRD.md"**. The skill detects what your runtime offers and adapts:

- has parallel background sub-agents → fans out the build (fastest)
- has blocking/sequential sub-agents → runs phases in batches
- has no sub-agent tool → **inline mode**: the orchestrator plays every agent itself, one bundle at a time — same methodology, no agent skipped

Shell + file read/write are the only hard requirements. `ToolSearch`, the model picker, and `TodoWrite` are auto-skipped where absent.

| Runtime | Dispatch | Status |
| --- | --- | --- |
| **Claude Code** | parallel background agents + model picker | ✅ first-class |
| **OpenCode** | `task` sub-agents | ✅ supported |
| **Cursor** (agent) | sub-agent or inline | ✅ supported |
| **Antigravity** | sub-agent or inline | ✅ supported |
| **Codex CLI** | sequential / inline | ✅ supported |
| **Gemini CLI** | sequential / inline | ✅ supported |
| Any other (shell + files) | inline fallback | ✅ supported |

---

## Run the app it builds

```bash
cd <your-app>
npx expo start            # press a for Android, or scan the QR in Expo Go
npx expo run:android      # native build on a connected device/emulator
```

Expo Go on your phone needs **no Android Studio**. Native builds (`run:android`) need Android SDK + JDK 17.

---

## Modes

```
/app-builder ./PRD.md       # full build (phases 0–9)
/app-builder design         # regenerate design system + re-skin screens
/app-builder screens        # rebuild feature screens against existing contracts
/app-builder fix            # build-doctor loop only — drive an existing app to zero errors
/app-builder polish         # responsive + motion + states + a11y, then QA
/app-builder qa             # tests + performance + QA verify on an existing project
```

---

## What you get

| | App Builder |
|---|:---:|
| Complete, runnable Expo/RN app | ✅ |
| One design system, tokens, dark+light | ✅ |
| Premium motion (springs, sheets, skeletons) | ✅ |
| Contracts-first (no dead components) | ✅ |
| Every CTA wired, every route reachable | ✅ |
| Builds clean (tsc + lint + bundle) | ✅ |
| Loading / empty / error on every screen | ✅ |
| Test pyramid (unit · ui · screenshot · nav · e2e) | ✅ |
| Performance budgets (start · jank · bundle · memory) | ✅ |
| Researches + learns unknown features (never skips) | ✅ |
| Responsive + accessible | ✅ |
| Runs cross-agent (Claude Code, Cursor, OpenCode, Codex, Gemini, Antigravity) | ✅ |

---

## Repo layout

```
android-app/
├── app-builder/
│   ├── SKILL.md                  # the orchestrator (start here)
│   ├── VERSION
│   ├── references/
│   │   ├── stack.md              # 2026 Expo/RN stack + exact deps
│   │   ├── native-android.md     # Compose track (Material 3, Nav 3, adaptive, edge-to-edge)
│   │   ├── design-language.md    # premium aesthetic system
│   │   ├── design-tokens.md      # token schema (single source of truth)
│   │   ├── motion.md             # spring/motion tokens
│   │   ├── component-patterns.md # premium primitive set
│   │   ├── contracts.md          # what connects every component
│   │   ├── quality-gates.md      # definition of done (build: 7 gates)
│   │   ├── quality-control.md    # tests + performance budgets (QC: gates 8–9)
│   │   ├── shared-rules.md       # output discipline (no comments, low token)
│   │   └── build-agents/         # 14 specialty agents
│   └── scripts/                  # toolchain setup (win + nix)
```

---

## License

MIT — build freely.
