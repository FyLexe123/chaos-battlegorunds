# Supreme Battlegrounds — Technical Architecture

> Status: Phase 1 architecture specification  
> Date: 2026-12-15  
> Scope: Architecture and contracts; does not activate prototype gameplay code.

## 1. Goals

The foundation must support:
- The player's own Roblox account avatar, with the experience configured for R6.
- Desktop and mobile clients using the same gameplay rules.
- Server-owned competitive state and validation.
- Small, independently testable services and controllers.
- Predictable player/character lifecycle cleanup.
- A vanilla Roblox baseline that remains recoverable until Phase 0 is verified in Studio.

This document defines the target architecture. The current active place remains the plain baseline. No prototype combat, UI, movement, or arena code is activated by this document.

## 2. Platform constraints

1. Player avatar identity is owned by Roblox and the player. A moveset never replaces the character model or avatar appearance.
2. Configure R6 Only and Standard R6 through Studio Avatar Settings. Keep `StarterPlayer.LoadCharacterAppearance = true`.
3. Client code is untrusted. It may present input and visual feedback, but it is never the authority for shared game outcomes.
4. Keep server-only logic and sensitive state in server-only containers.
5. Replicate only data clients need. Avoid placing every asset, module, and configuration object in ReplicatedStorage.
6. Use event-driven work by default. Avoid per-frame loops unless a feature truly requires frame-level updates.
7. All combat presentation must remain readable and usable on a real phone as well as desktop.

## 3. Target runtime tree

The proposed Rojo/DataModel layout is:

```text
DataModel
├── Workspace
│   └── ActiveMap
├── ReplicatedStorage
│   ├── Remotes
│   │   ├── ClientToServer
│   │   └── ServerToClient
│   ├── Shared
│   │   ├── Config
│   │   ├── Types
│   │   └── Contracts
│   ├── Client
│   │   ├── Controllers
│   │   └── UI
│   └── ClientBootstrap (Script, RunContext = Client)
├── ServerScriptService
│   ├── ServerBootstrap (Script, RunContext = Server)
│   └── Server
│       ├── Services
│       ├── Systems
│       └── Infrastructure
├── ServerStorage
│   ├── PrivateAssets
│   └── TestAssets
└── StarterPlayer
    └── [normal avatar settings; no replacement character]
```

### Placement rules

- `ServerScriptService/ServerBootstrap` is the only server entry point. It loads server modules and starts them in a documented order.
- `ReplicatedStorage/ClientBootstrap` is the only client entry point, using a Script whose RunContext is Client, following the current Creator Hub recommendation. It loads client controllers.
- `ServerScriptService/Server/**` contains server-only services, state, validation, and infrastructure.
- `ReplicatedStorage/Client/**` contains client controllers and UI code. Treat every byte here as visible to the client; never put secrets or trusted decisions here.
- `ReplicatedStorage/Shared/**` contains safe shared constants, type definitions, and protocol names/shapes only. Shared code is not a security boundary.
- `ReplicatedStorage/Remotes/**` contains only the network objects required by the active protocol.
- `ServerStorage` is for models/assets not required by clients until the server chooses to use them.
- `Workspace` contains the current world, not service logic or hidden authority.
- `StarterPlayer` retains Roblox default player behavior and the player's own avatar. Do not insert a custom StarterCharacter.

The exact Rojo mapping and RunContext properties must be verified in a Studio playtest before this target tree is treated as runtime-proven.

## 4. Entry points and module lifecycle

### Server startup

The server entry point should:
1. Load required modules without triggering gameplay side effects.
2. Initialize infrastructure and shared server state.
3. Create/verify the required RemoteEvent folders and instances.
4. Initialize services in dependency order.
5. Start services only after all dependencies are available.
6. Register player lifecycle handling exactly once.
7. Report startup success or a clear failure.

Each service should expose a small lifecycle surface, normally:
- `Init(dependencies)`: store validated dependencies and allocate internal state.
- `Start()`: connect events and begin work.
- `Destroy()`: disconnect connections and clear owned state when shutting down or being replaced in tests.

A module's `require()` should return its API. Avoid doing irreversible work merely because another module required it. This makes startup order and tests predictable.

### Client startup

The client entry point should:
1. Wait for the replicated remote contract to become available with bounded diagnostics.
2. Load shared safe configuration and client controllers.
3. Initialize controllers, then connect input and presentation.
4. Rebind character-specific controllers on each CharacterAdded.
5. clean up character-specific tracks, marker connections, and temporary effects on CharacterRemoving.

There must not be two independent client scripts competing for the same input, camera, animation layer, or UI ownership.

## 5. Responsibilities

### Server services

| Service | Owns |
|---|---|
| PlayerLifecycleService | Player join/leave, character add/remove, per-player cleanup |
| CombatService | Combat state, legal transitions, hit resolution, damage, block/counter outcomes |
| MovementService | Server-validated movement abilities and movement state that affects gameplay |
| MovesetService | Per-player moveset selection and server-side unlock validation |
| AbilityService | Ability request validation, cooldowns, active windows, and results |
| UltimateService | Charge, activation, finisher eligibility, and one-use state |
| StatsService | Session statistics and later persistence adapter boundary |
| WorldService | Active map/spawns and world lifecycle |
| RemoteService | Remote creation, protocol registration, validation helpers, and rate limiting |
| Match/Rules service (only if needed) | Shared match rules; do not create a service without an owner and use case |

A service should have one clear reason to change. Do not create abstractions that have no real consumer yet.

### Client controllers

| Controller | Owns |
|---|---|
| InputController | Keyboard, touch, and gamepad input translation |
| CombatController | Local action presentation and server acknowledgement reconciliation |
| MovementController | Client-side input/presentation for approved movement abilities |
| AnimationController | Animation loading, priority, interruption, and cleanup |
| EffectsController | Cosmetic effects driven by validated server outcomes |
| CameraController | Optional temporary camera effects with guaranteed restoration |
| HUDController | Responsive UI, cooldown/charge display, and settings/moveset panels |
| CharacterController | CharacterAdded/Removing hooks and character-scoped setup |

Avoid separate input listeners for the same action. InputController translates physical input into semantic intents; the owning controller handles local presentation and sends the corresponding server request.

## 6. Authority and replication model

The server is the source of truth for:
- Health and damage.
- Hit confirmation, target selection, and hit timing.
- Cooldowns, active windows, stun/guard/counter states.
- Player-selected moveset and entitlement checks.
- Ultimate charge, activation, finisher eligibility, and consumption.
- KO/death/streak statistics and any future saved progression.

The client may own:
- Reading physical input.
- Responsive UI layout and local display state.
- Immediate cosmetic anticipation that can be corrected by the server.
- Local animation/camera/effect presentation, provided it does not determine a competitive result.

### Combat intent pattern

1. Client sends a small action intent (for example, a basic attack input or an ability slot).
2. Server validates the sender, current character, alive/state eligibility, allowed action, cooldown, request rate, and any required entitlement.
3. Server establishes the authoritative action timeline and active window.
4. Server computes target eligibility using server-observed character/world state.
5. Server applies damage/forces/state changes and emits a compact confirmed presentation event.
6. Clients play or reconcile the matching visual presentation.

Do not let clients choose the Humanoid to damage, submit damage values, declare a hit, declare a block/counter success, award charge, or set cooldowns. Do not let a client animation marker decide when server damage is resolved. Animation markers may drive local cosmetic synchronization only.

Roblox character physics may involve client network ownership. This does not grant the client authority to award damage or other competitive results. Validate server-observed positions, movement state, range, timing, and line of sight before a result is accepted. Do not force server network ownership on every character as a blanket solution without measuring control latency and testing.

## 7. Configuration and state ownership

- Shared `Config` contains only non-secret constants that both sides legitimately need.
- Server-only tuning or anti-abuse thresholds belong in server modules.
- Do not mutate shared configuration at runtime to store player state.
- Per-player state is held by the owning server service, keyed by Player/UserId as appropriate.
- Character-scoped state is reset on CharacterRemoving/CharacterAdded and cannot leak into the next life.
- Session state and persistent data are separate. DataStore work belongs to the later persistence phase, not this foundation phase.
- Prefer monotonic request IDs only for correlating request/acknowledgement pairs. They do not prove that a request is valid.

Use `--!strict` for new modules where practical. Existing prototype code should be brought under stricter checking incrementally after dependencies and annotations are clear. A successful syntax compile is not a type-check pass.

## 8. Remote protocol principles

The authoritative event catalog and payload validation rules are in [REMOTE_CONTRACTS.md](REMOTE_CONTRACTS.md).

Rules:
- One RemoteEvent represents one documented direction and purpose.
- Prefer RemoteEvent for non-blocking requests and acknowledgements.
- Use RemoteFunction only when a true synchronous return is necessary and yielding is acceptable.
- Consider UnreliableRemoteEvent only for high-frequency, non-critical, disposable cosmetic data. Never use it for damage, purchases, unlocks, or state transitions.
- Keep payloads small, bounded, versioned when a breaking contract change is likely, and composed of primitive values / approved structures.
- Validate type, shape, finite numbers, string length, range, sender permission, game state, and per-action rate on the server.
- Do not trust an Instance merely because it arrived over a remote. Resolve player characters and targets from server-owned state.
- Avoid sending every frame of input or aim data. Send only the minimum samples needed by a feature and validate them.
- Reject malformed requests without expensive logging or unbounded work.
- Keep remotes disabled/unmounted until the feature that owns them is active.

## 9. Lifecycle and cleanup

Every service/controller must document what it creates and who cleans it up.

At minimum:
- Disconnect RBXScriptConnections on player leave, character removal, or controller destruction.
- Clear pending requests, timers, animation tracks, and temporary references on respawn.
- Make PlayerAdded + existing-player initialization idempotent.
- Guard delayed callbacks against stale character references and destroyed state.
- Use Debris or explicit cleanup for short-lived effects.
- Do not create unbounded recursive respawn loops or one connection per frame when an event is sufficient.
- Do not rely on a client to send a final "release" message as the only way to clear server-held state; server lifecycle and timeouts must also clear it.

## 10. Performance principles

- Use event-driven logic; avoid frequent polling and per-frame loops for ordinary gameplay.
- Reuse assets instead of duplicating equivalent meshes/textures.
- Keep replicated content minimal; place server-only assets in ServerStorage.
- Pool or carefully cap frequently spawned cosmetic effects when measurement shows it is useful.
- Keep effect lifetime and replication distance bounded.
- Test the lowest supported graphics quality and a declared baseline phone throughout development.
- The Studio device emulator helps validate layout and controls but does not provide reliable real-device memory measurements.
- Use MicroProfiler / Developer Console during later performance passes; do not optimize based only on intuition.

## 11. Observability and diagnostics

Use consistent prefixes and structured messages:
- `[SB][ServerBootstrap]`
- `[SB][CombatService]`
- `[SB][RemoteService]`
- `[SB][ClientBootstrap]`

Log startup, shutdown, rejected protocol categories, and unexpected failures. Avoid logging on every normal input or flooding output from malicious requests. Never log private credentials or sensitive player data.

A rejected request should have a reason category suitable for diagnostics, but clients should receive only the minimum information needed to recover UI state. Do not expose internal security thresholds to clients.

## 12. Testing strategy

### Static checks (CI)
- Validate project JSON and expected Rojo mount paths.
- Compile all Luau files for syntax, including inactive prototype files.
- Validate the declared remote catalog against the contract document once automated checks are implemented.
- Validate no secret configuration is checked into source.
- Build the .rbxl artifact with a pinned Rojo release.
- Label each check accurately; syntax compilation is not runtime or strict type checking.

### Studio tests (required before phase acceptance)
- Solo Test and inspect both Client and Server views.
- Server & Clients with at least two simulated clients.
- Join/leave and respawn during active states.
- Invalid remote payloads and request bursts.
- Different player avatars and simultaneous moveset selections.
- Touch device simulator for layout; real phone for input, performance, and memory.

### Test reporting
Each test result is Pass, Fail, or Blocked / Not tested, with environment, date, and evidence. CI success must never be represented as Studio runtime success.

## 13. Migration sequence

1. Preserve the current standard baseline as the active place.
2. Complete Phase 0 Studio/avatar/mobile acceptance when Studio access is available.
3. Keep the old prototype files unmounted while the target folder structure is established.
4. Extract shared types/config and remote definitions only when an active feature needs them.
5. Build the server bootstrap and one small service first; verify startup and cleanup.
6. Add the client bootstrap and one controller after server startup is stable.
7. Migrate the existing prototype incrementally; do not copy its 661-line server bootstrap wholesale.
8. Rework client-triggered hit timing so the server owns the active hit window before combat code is activated.
9. Add tests and update the audit after each migrated service.

## 14. Official references

- [Onboarding for developers](https://create.roblox.com/docs/onboarding/developers)
- [Script types and locations](https://create.roblox.com/docs/scripting/locations)
- [Securing the client-server boundary](https://create.roblox.com/docs/scripting/security/client-server-boundary)
- [Remote events and callbacks](https://create.roblox.com/docs/scripting/events/remote)
- [Luau type checking](https://create.roblox.com/docs/luau/type-checking)
- [Design for performance](https://create.roblox.com/docs/performance-optimization/design)
- [Improve performance](https://create.roblox.com/docs/performance-optimization/improve)
- [Task scheduler](https://create.roblox.com/docs/performance-optimization/microprofiler/task-scheduler)
- [Studio testing modes](https://create.roblox.com/docs/studio/testing-modes)


## Phase 3 movement ownership

- Roblox default PlayerModule remains responsible for normal camera, character controls, and default movement.
- Input Action System maps one Bool CharacterSprint action to LeftShift, ButtonY, and a runtime UIButton binding for touch.
- MovementController owns only sprint input, touch affordance, and display of server-confirmed sprint state.
- MovementService owns accepted sprint state and applies intended WalkSpeed values (16 normal, 24 sprint) in the isolated test place.
- CharacterAdded/CharacterRemoving, death, seated state, and PlatformStanding reset sprint. Player- and character-scoped connections are disconnected on removal.
- No custom script replaces the avatar, changes the Humanoid state machine, owns the camera, overrides default Animate, or writes WalkSpeed from the client.
- This is not a complete anti-cheat system: Roblox character physics normally involve client network ownership and local WalkSpeed may be modified by a client. Competitive movement validation must be latency-aware and designed alongside Phase 4 combat rules.

The Phase 3 code is mounted only by movement-test.project.json. The main vanilla project remains unchanged until Phases 0–2 and the Phase 3 manual acceptance tests are complete.


### Phase 3 opt-in forward-only auto-run

- Settings owns a session-local autoRunEnabled preference (Off by default) in the isolated movement controller.
- Keyboard/mouse preferred input checks W only; A/S/D alone cannot activate auto-run.
- Gamepad/touch checks the horizontal movement vector against the camera's horizontal forward vector, with separate activation/release thresholds. Pure lateral/backward movement is excluded.
- Manual Sprint remains an independent override. Both inputs are combined into one desired sprint boolean, and only state changes are sent to the server.
- The full HUD settings panel will absorb this setting when the HUD is integrated; do not create a second settings state owner.
