# Quality Gates — what "done" means

A build passes only when ALL gates below are green. The build-doctor-agent and qa-verifier-agent enforce these. No gate is waived to "ship faster."

## Gate 1 — Compiles

- `npx tsc --noEmit` → zero errors. No `any` papering over a real type. No `@ts-ignore`.

## Gate 2 — Lints

- `npx expo lint` (eslint) → zero errors. No unused imports/vars, no unreachable code, no console noise left in.

## Gate 3 — Bundles / runs

- `npx expo export --platform android` → succeeds. This resolves every import and bundles the JS, catching the runtime "red screen" causes (missing module, bad default export, circular import) without needing an emulator.
- If an emulator/device is available: `npx expo run:android` launches without a redbox on first paint.

## Gate 4 — Wired (no dead components)

- Every `action` in `spec.screens[].actions` maps to a real handler/route/sheet. Verified by cross-referencing the integration-agent wiring report against the spec.
- Zero `onPress={() => {}}`, zero unreachable routes, zero orphaned components (defined but never rendered).
- Every navigation target file exists.

## Gate 5 — Complete states

- Every data-driven screen renders **loading** (skeleton), **empty** (EmptyState), and **error** (ErrorState + retry). No blank screens, no lone spinners.

## Gate 6 — Design integrity

- Zero hardcoded colors/sizes/spacing/radii in components — tokens only (`grep` for hex literals and magic numbers in `components/`/`app/` should be clean except `theme/`).
- Light and dark both render correctly. Contrast AA.
- All UI built from primitives; no ad-hoc restyled buttons.

## Gate 7 — Feel

- Press feedback + haptics on primary actions. Spring transitions. Skeletons on load.
- Safe areas respected; no content under notches/home indicator. Lists virtualized. Keyboard avoided on forms.
- Reduced-motion respected.

## How agents report against gates

The build-doctor loop drives Gates 1–3 to green. The integration-agent's wiring report feeds Gate 4. qa-verifier confirms 4–7 and, if a preview driver exists, visually checks the primary flow. The orchestrator's final report states each gate's status — never claim a gate passed without running its check.
