# Contracts — what connects every component

The #1 cause of "components don't connect / buttons do nothing / screens are dead" is agents inventing their own types, state, and navigation instead of sharing one. Contracts fix this: a small set of shared files, written in Phase 3 *before* any feature, that every feature agent imports. No feature agent invents a type, a route name, or a data shape — it imports the contract.

## 1. The spec (`.appbuilder/spec.json`) — authored by prd-analyst-agent

```jsonc
{
  "app":   { "name": "", "slug": "", "tagline": "", "brandMood": "", "primaryColorHint": "", "platforms": ["android","ios"] },
  "capabilities": [],
  "navigation": { "type": "tabs|stack|drawer|tabs+stack", "tabs": [{ "name":"", "route":"/(tabs)/", "icon":"" }] },
  "screens": [
    {
      "id": "home",
      "route": "/(tabs)/index",
      "title": "Home",
      "purpose": "one line",
      "components": ["StatCard","ActivityList"],
      "data": ["activity","stats"],
      "actions": [
        { "trigger": "tap activity row", "effect": "navigate", "target": "/activity/[id]" },
        { "trigger": "tap FAB", "effect": "openSheet", "target": "CreateSheet" }
      ],
      "states": ["loading","empty","error"]
    }
  ],
  "models": [
    { "name": "Activity", "fields": { "id":"string", "title":"string", "createdAt":"string", "status":"'active'|'done'" } }
  ],
  "stores": [
    { "name": "useAuthStore", "state": ["user","status"], "actions": ["signIn","signOut"] }
  ],
  "services": [
    { "name": "ActivityService", "methods": ["list():Activity[]","get(id):Activity","create(input):Activity"] }
  ],
  "flows": [
    { "name": "create activity", "steps": ["home FAB","CreateSheet form","submit→service.create","optimistic list update","toast"] }
  ]
}
```

Every screen lists its `components`, `data`, `actions` (each with an explicit `effect` + `target`), and `states`. Every action's `target` MUST resolve to a real route or sheet — this is the wiring contract the integration-agent and qa-verifier check against.

`capabilities` is the list of advanced-power ids this app needs (e.g. `camera-vision`, `sensors-motion`, `connectivity`, `billing`, `native-modules`, `security-instrumentation`, `device-control`, `root-kernel`) — see `capabilities/index.md`. Empty for ordinary apps. When non-empty, the orchestrator appends each `capabilities/<id>.md` to the bundles of the agents that build that feature (scaffold for deps/permissions/config; the relevant screen/component agents; ux-architect if it needs a service+store). Each capability is exposed through a typed service with a mock, exactly like any other contract.

## 2. Types (`types/`) — authored by ux-architect-agent

One file per domain model from `spec.models`, exported. Feature agents import `import { Activity } from '@/types'`. Never redefine. IDs are typed (`type ActivityId = string`). API DTOs and view models distinguished if they differ.

## 3. Stores (`stores/`) — Zustand, authored by ux-architect-agent

One store per `spec.stores` entry. Each exposes typed state + actions. Async actions set `status: 'idle'|'loading'|'success'|'error'` so screens render the right state. Stores call services, never `fetch` directly. Example shape:

```ts
type AuthState = { user: User | null; status: Status; signIn(email,pw): Promise<void>; signOut(): void }
export const useAuthStore = create<AuthState>((set,get) => ({ ... }))
```

## 4. Services (`services/`) — typed interface + mock impl, authored by ux-architect-agent

Each `spec.services` entry is an **interface** plus a **mock implementation** returning realistic seed data with simulated latency. The app runs end-to-end with zero backend. Real impls later satisfy the same interface — screens never change.

```ts
export interface ActivityService { list(): Promise<Activity[]>; get(id: string): Promise<Activity>; create(i: NewActivity): Promise<Activity> }
export const activityService: ActivityService = mockActivityService   // swap to httpActivityService later
```

Server data goes through TanStack Query hooks (`useActivities()`) wrapping the service, so loading/error/empty states are free and consistent.

## 5. Routes (`app/`) — the navigation graph IS the file tree

ux-architect-agent creates a real file for every `spec.screens.route` (even if a stub that screen-builder fills), plus the `_layout.tsx` files defining tabs/stack/modal groups per `spec.navigation`. Because Expo Router derives navigation from files, screens are connected by construction — there is no central route registry to drift. `router.push('/activity/[id]')` works because the file exists.

## The connection guarantee

Because types, stores, services, and routes all exist before feature code:
- a screen agent `import`s real symbols — TypeScript fails the build if it invents a wrong one (caught in Phase 7);
- every `action.target` in the spec maps to a real route/sheet — integration-agent verifies each;
- data flows screen → store/query → service → mock, end to end, with no backend.

This is why the finished app has no dead components and no crashing buttons: the contracts make disconnection a compile error, not a runtime surprise.
