# Supreme Battlegrounds — Repository Audit

> Audit date: 2026-12-15  
> Branch reviewed: main  
> Audit scope: repository tree, active Rojo mapping, prototype source, CI workflow, and current project documentation.

## 1. Executive result

The repository has a safe minimal baseline active and a useful amount of prototype work retained, but it is not yet a clean Phase 1 architecture implementation.

- The active Rojo tree mounts only `src/server/StandardBaseline.server.lua` and normal StarterPlayer properties.
- Previous combat, HUD, movement, stats, and test-world code remains in the repository but is unmounted.
- The existing server prototype is a 661-line combined bootstrap with remote setup, movement, combat, character lifecycle, and session stats in one module.
- The existing client combat controller is a 562-line combined input, prediction, animation, remote, and presentation controller.
- CI parses all Lua files, validates both project JSON files, runs baseline and arena geometry/safety validators, and builds both the normal place and a separate arena test place.
- The baseline validator checks only the active vanilla project's mappings/properties; the arena validator checks geometry dimensions, spawn coordinates/clearances, builder safety, and test-project mappings.
- No Roblox Studio runtime, two-client, real mobile, or R6 appearance test can be inferred from CI.

## 2. Active runtime inventory

| Path | Current status | Decision |
|---|---|---|
| `default.project.json` | Active Rojo project | Keep baseline-only until Phase 0 is accepted |
| `src/server/StandardBaseline.server.lua` | Mounted | Keep as temporary baseline entry |
| `StarterPlayer` properties in Rojo project | Mounted | Keep normal Roblox behavior and appearance loading |
| `ReplicatedStorage` | Not mounted | Correct for vanilla baseline; add only when needed |
| `arena-test.project.json` | Separate test place configuration | Use only for isolated arena verification |
| `src/server/World/ArenaGreybox.lua` | Unmounted by main place; mounted by arena test project | Keep isolated until Phase 0/1 gates and Studio tests pass |
| `src/server/ArenaGreyboxTest.server.lua` | Mounted only in arena test place | Explicit test-only startup entry |
| Custom `StarterPlayerScripts` | Not mounted | Correct for vanilla baseline |
| Custom remotes | Not mounted | Correct for vanilla baseline |

## 3. Inactive prototype inventory

| Path | Observed responsibility | Decision |
|---|---|---|
| `src/server/Bootstrap.server.lua` | Remote creation, movement requests, combat, hit selection, player lifecycle, stat integration | Retain as reference only; split into services before activation |
| `src/server/Services/PlayerStats.lua` | Session KOs/deaths/streak and damage attribution | Retain; later rename/refactor to StatsService; no persistence yet |
| `src/server/World/StudioTestWorld.lua` | Studio greybox, spawn, and training dummy | Retain as test asset/reference; do not auto-run in normal Studio startup |
| `src/client/Combat.client.lua` | Input bindings, prediction, animation coordination, combat remote traffic, impact/camera feedback | Split input, combat, effects, and acknowledgement responsibilities |
| `src/client/Movement.client.lua` | Sprint/dash-style input and local movement presentation | Retain; reconcile with final movement design before activation |
| `src/client/HUD.client.lua` | Custom ability / Ultimate HUD | Keep inactive until UI phase and current specification review |
| `src/client/Modules/AnimationController.lua` | Local animation loading, marker signals, track cleanup | Retain; refactor as an AnimationController module |
| `src/shared/Config.lua` | Shared movement, animation, combat values | Split safe shared config from server-only tuning; remove stale naming |
| `tools/validate_project.py` | Baseline project semantic checks | Keep; expand only when target architecture is mounted |

## 4. Findings requiring action

### Finding A — Monolithic server bootstrap

The prototype server bootstrap currently combines:
- Remote creation and handlers.
- Sprint/block/dash state.
- Combat state and combo progression.
- Target discovery and line-of-sight checks.
- Damage and knockback.
- Player join/leave and character lifecycle.
- Session statistics integration.

This is too much ownership for one entry point. Extract services with explicit Init/Start/Destroy lifecycle and explicit dependencies before reactivation.

### Finding B — Client-triggered hit timing

The prototype's `CombatRequest` creates a pending server attack, but a separate client-triggered `CombatHitRequest` determines when the server resolves the pending hit. Server-side target selection and damage are good foundations, but the client still controls the resolution request timing.

Do not reactivate this flow unchanged. Production combat must use server-owned active windows and server-scheduled hit checks. Client animation markers may drive local presentation only.

### Finding C — Client-side responsibility overlap

The combat client module owns several concerns at once: input bindings, local combo prediction, animation callbacks, camera/effect feedback, and remote communication. Split these into InputController, CombatController, AnimationController, EffectsController, and CameraController with clear ownership.

### Finding D — Studio test world startup side effect

The old server bootstrap automatically invokes `StudioTestWorld.Build()` whenever `RunService:IsStudio()` is true. This means any Studio session that mounts that bootstrap receives test geometry and a dummy. Future tests should enable a test world explicitly through a documented test configuration or dedicated test place, rather than making every Studio session mutate its world.

### Finding E — Configuration boundary

The existing shared Config combines movement values, combat damage/force values, and animation asset IDs. Shared modules replicate to clients when placed in ReplicatedStorage. Keep only safe values shared; move authoritative combat tuning and abuse-control thresholds to server-only modules.

### Finding F — CI coverage boundaries

The workflow label was corrected to “Validate baseline Rojo mappings and properties”. Remote contracts remain design documentation and are not yet machine-validated. The arena validator is a separate check and does not claim to prove Studio runtime behavior.

### Finding G — Runtime verification remains blocked

The repository can be syntax-checked and built, but R6 avatar appearance, camera, controls, touch input, two-client replication, and Studio lifecycle behavior remain unverified until tested in Studio and on a phone.

## 5. Target structure

See:
- [Technical architecture](TECHNICAL_ARCHITECTURE.md)
- [Remote contracts](REMOTE_CONTRACTS.md)

The intended target has one server bootstrap, one client bootstrap, server-only services, client controllers, and a narrowly scoped shared contract/config layer. This is a target design, not the current mounted tree.

## 6. Immediate priority

1. Keep the standard baseline active and do not mount prototype code.
2. Verify Phase 0 in Studio when access is available.
3. Use the architecture and remote contract documents as the acceptance criteria for Phase 1 implementation.
4. Correct CI step wording so it does not claim a test that is not being run.
5. Introduce one service/controller at a time and record the resulting test evidence.

## 7. Audit limitations

This audit is based on the GitHub main-branch file tree and the source/document files reviewed on the audit date. It is not a live Roblox Studio runtime inspection. Asset permissions, actual avatar appearance, published animation availability, in-game network behavior, and real-device performance have not been tested here.


## 8. Phase 2 arena package

- `docs/ARENA_GREYBOX_SPEC.md` defines the symmetrical 176 × 176 greybox, four perimeter walls, four central pillars, eight neutral spawn points, and explicit exit criteria.
- `src/server/World/ArenaGreybox.lua` builds the map as an idempotent module. It is not mounted in the main baseline place.
- `src/server/ArenaGreyboxTest.server.lua` is the only auto-running test entry point and is mounted only by `arena-test.project.json`.
- `tools/validate_arena.py` checks layout names, dimensions, positions, spawn ring, spawn clearances, physics flags, baseline isolation, and the dedicated test-project mapping.
- CI builds and uploads `SupremeBattlegrounds-ArenaGreybox-Test` separately from the baseline artifact.

The latest successful verification run is [49552659875](https://github.com/FyLexe123/chaos-battlegorunds/actions/runs/49552659875). This is source/CI evidence only. Studio multi-client, player avatar collision, actual spawn distribution, and real-phone movement remain untested; Phase 2 must not be marked complete yet.
