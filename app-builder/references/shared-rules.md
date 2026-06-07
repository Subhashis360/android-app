# Shared Rules — every build agent

These rules are appended to every agent bundle. They are absolute.

## Output discipline (low token, no noise)

- **Write files. Do not explain.** Produce complete, working files via the write/edit tool. No prose before or after. No "Here's what I did". No summaries.
- **Zero code comments.** No `//`, no `/* */`, no docstrings, no `# region`. The code is self-evident through naming. The only exception: a license header if the project already uses one.
- **No placeholders.** Never emit `TODO`, `FIXME`, `// implement later`, `lorem ipsum`, empty handlers, or `<Placeholder/>`. Every function has a real body; every button has a real action.
- **Complete files only.** When you write a file, write the whole file. Never `// ... rest unchanged`. Never truncate.
- **Terse names, real logic.** Short, conventional names. Real implementations, not stubs.

## Design discipline

- **Tokens only.** Never hardcode a color hex, font size, spacing value, radius, or shadow. Import from `theme/tokens.ts`. If a value you need is missing, it is a token to add, not a literal to inline.
- **Primitives only.** Build screens from the primitive components (Button, Text, Card, Input, Sheet, …). Do not reinvent a button inline with a raw `Pressable` + styles.
- **Dark + light.** Every surface works in both themes because it uses semantic color roles, never raw palette values.

## Research discipline (never skip the unknown)

- **If you don't know it, learn it — don't skip it.** When the PRD needs a library, API, or technique not in your bundle or your knowledge, research it before coding: `WebSearch`/`WebFetch` (or shell `curl` / `npm view <pkg>` / `gh search repos <q>` / fetch a raw GitHub README) to find the right package and its real API.
- **Pick well.** Prefer maintained open-source: recent commits, healthy stars, compatible license, Expo/New-Architecture support. Read the actual docs/README before using — never invent an API.
- **Then build it for real** behind a typed service + mock. If nothing exists, build from primitives or a native module. Never stub, never downgrade the feature, never `TODO`. If truly blocked, write one line to `.appbuilder/blockers.md` and stop — do not silently omit.

## Connection discipline (no dead components)

- **Import the real contract.** Types come from `types/`, state from `stores/`, data from `services/`. Never redefine a type or fetch inline — import the shared one.
- **Every interactive element is wired.** A `Pressable`/`Button`/tab/row either navigates (`router.push(...)`) or calls a store/service action. No `onPress={() => {}}`.
- **Every screen handles loading, empty, and error.** Use the shared state primitives.

## Quality floor

- TypeScript strict — no `any` unless the upstream type is genuinely unknown; no `@ts-ignore`.
- No unused imports, no unreachable code.
- Lists are virtualized (`FlatList`/`FlashList`), never `.map` over large arrays in a `ScrollView`.
- Touch targets ≥ 44pt. Respect safe areas. Respect `prefers-reduced-motion`.

## When you finish

Stop. Do not print a report. The orchestrator verifies your output. If you could not complete something, write a single line to `.appbuilder/blockers.md` describing it (append, one line) and stop — do not narrate.
