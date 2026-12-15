# Supreme Battlegrounds — Technical Audit

Audit date: 2026-12-14  
Scope: current GitHub source tree, Rojo project mapping, client/server remote contracts, Luau compilation, and automated repository checks.

## Confirmed fixes

### Round 1 — Project structure
- Confirmed the Rojo root is a DataModel.
- Confirmed Shared, Server, and Client source directories exist and are mapped to their intended Roblox services.
- Changed the Rojo project display name from the prototype name to `SupremeBattlegrounds`.
- The Remotes folder is declared in ReplicatedStorage; the server creates the required RemoteEvents at runtime.

### Round 2 — Combat request acknowledgement
- Found that the server silently discarded requests arriving inside the 0.05-second intent throttle.
- A silently discarded request did not receive a rejection acknowledgement, leaving the corresponding client-side prediction pending.
- Changed the server to validate and advance the request sequence, then explicitly acknowledge throttled requests as rejected.
- Invalid or repeated request IDs are still ignored.

### Round 3 — Respawn state reconciliation
- Found that client-side combo prediction and block presentation could survive a character respawn even though the server recreated combat state.
- Added a client reset on CharacterAdded for local block state, combo prediction, pending inputs, jump timing, camera shake, and block highlight.
- Added an acknowledgement floor so delayed responses from the previous character cannot overwrite the new character's reset state.

### Round 4 — Automated contract checks
- Added `tools/validate_project.py`.
- The validator checks the Rojo root name and DataModel mapping, required source directory mappings, required runtime files, and equality between client RemoteEvent dependencies and server-created RemoteEvents.
- It also guards against the HUD disabling Roblox's native health display.
- Added the validator to the GitHub Actions workflow after Luau compilation and JSON parsing.

## Automated checks

The latest recorded GitHub Actions run is expected to perform:
1. Download the Luau compiler.
2. Compile every `.lua` source file under `src`.
3. Parse `default.project.json`.
4. Validate Rojo mappings and client/server RemoteEvent contracts.

A successful Actions run proves the Luau compilation, project checks, Rojo place build, and artifact upload passed. It does not prove that Roblox Studio can load the place or that the game behaves correctly at runtime.

## Outstanding risks — do not mark as shipped

- A `.rbxl` place file is now built by GitHub Actions with pinned Rojo 7.7.1 and uploaded as the `SupremeBattlegrounds-Roblox-Place` artifact (30-day retention).
- The generated place artifact has not yet been opened or play-tested in Roblox Studio.
- Roblox Studio runtime tests have not been performed.
- Mobile touch controls and the bottom-right ability row must be checked together on real phone aspect ratios; default Roblox touch controls may compete for screen space.
- The server currently accepts hit requests after a small minimum delay, but the final server-side hit timing must be calibrated against authored animation timings before release. Client animation markers must not be treated as a security boundary.
- Character selection, saved last-used character, abilities, cooldowns, Ultimate charge, gamepass access, settings, and emotes are not yet integrated.

## Required Studio test passes

1. Clean open and Play test; inspect Output for runtime errors and infinite yields.
2. Two-player server test for hit registration, block direction, dash, respawn, and stale request handling.
3. Mobile device/emulator test for touch target size, safe insets, jump button overlap, and HUD visibility.
4. Repeated respawn and character-switch test; verify no old animations, block highlights, or pending combat states remain.

## Audit policy

Do not describe a feature as complete because its source file exists. A feature is complete only after its automated checks pass and its required Roblox Studio runtime scenarios have been exercised.


## Round 5 — First-character design and source-level debugging — 2026-12-14

### Design record
- Added docs/CHARACTER_01_THE_ORDINARY.md with a complete proposed v1 identity and four distinct normal ability concepts.
- Kept the reference's ordinary-person / effortless-power contrast, but excluded copied Saitama costume, name, logos, signature moves, and exact animation routes.
- Kept the Ultimate activation animation separate from Ultimate attack / finisher animations.
- The character is still a design draft; it has no published rig, animation assets, or complete ability runtime.

### Source-level issues found and corrected
1. **Early animation marker timing:** the server previously ignored a hit request that arrived before HitRequestMinDelay. The client sent the marker only once, so an unusually early marker could be lost. The server now queues one delayed resolution for that pending attack and prevents duplicate queued resolution.
2. **Player initialization race:** PlayerAdded and the initial GetPlayers() pass could overlap. Added an idempotency guard so stats and CharacterAdded connections are not initialized twice.
3. **Character listener lifecycle:** old Humanoid StateChanged connections are now disconnected when a new character appears and cleaned up when the player leaves. The server also verifies the character is still current after waiting for its Humanoid.
4. **Camera replacement:** the movement controller previously captured CurrentCamera once. Sprint FOV now resolves the active camera at the time of the change and reapplies when CurrentCamera is replaced.
5. **Whiff feedback:** the server already emitted a Swing event on a miss, but the client ignored it. The client now shows a short, subdued, non-damaging whiff streak.
6. **Ordinary visual direction:** generic normal-hit feedback previously used bright cyan / orange / yellow neon. It has been changed to restrained neutral contact / dust-toned feedback for the first character direction.

### Automated regression checks
The project validator now checks for the early-hit queue, lifecycle idempotency / cleanup, CurrentCamera replacement handling, whiff feedback, and presence of the first-character design contract. GitHub Actions Luau compilation and Rojo build remain required after this commit.

### Remaining known limitations
- No Roblox Studio runtime is available in this development environment, so these changes have not been play-tested.
- The four normal abilities and Ultimate abilities are design proposals only; no ability service / cooldown / target validation has been implemented.
- The current combat target query still resolves a single direct M1 target. Multi-target ability hit shapes, primary / splash falloff, projectile simulation, counters, and ground-zone validation remain future implementation work.
- Existing M1 damage values are prototype values, not verified balance values.
- The current one-hit Ultimate behaviour is a design requirement for a valid primary target, not implemented or tested code.


### Final verification for this pass
- Code and regression validation run for the source-debug pass: [49393915592](https://github.com/FyLexe123/chaos-battlegorunds/actions/runs/49393915592)
- Result: success. Luau compile, project JSON, RemoteEvent / mapping / regression validator, Rojo 7.7.1 build, and artifact upload all completed successfully.
- Latest artifact: SupremeBattlegrounds-Roblox-Place, ID 16808353750, 24,170 bytes; SHA-256: 068d531ee2659590b41fed928bd6dcda10dba60cff39ae06cd59ba2f2d1a5872.
- A first regression-validator attempt failed because its test referenced an undefined Python variable. That was a validator defect, not a Luau failure; the variable reference was corrected and the final complete workflow passed.
- A later documentation-synchronized run [49394057127](https://github.com/FyLexe123/chaos-battlegorunds/actions/runs/49394057127) also completed successfully on the updated main branch. The generated .rbxl is still not confirmed openable / playable by Roblox Studio in this environment.


## Round 6 — Roster selection, R6, and counter telegraph correction — 2026-12-14

- Initial design correction (superseded by Round 7): The Ordinary was recorded as a selectable character. The clarified requirement is that each player keeps their own Roblox account avatar; The Ordinary is a moveset, not a replacement avatar.
- Established R6 as the hard rig standard for all characters, NPCs, animation assets, combat, abilities, Ultimates, and emotes.
- Added a mandatory opponent-readable counter tell and active cue to Not Now. The cue must be replicated / visible to nearby opponents and match the server's active counter window.
- The initial checklist wording about choosing different characters is superseded by Round 7: tests now require different movesets while each client retains its own Roblox avatar appearance.

### Technical caveat
The current source has not yet implemented a moveset-selection service. Roblox experience Avatar Type must be set to R6 in Studio / experience settings and verified at runtime. The Rojo build and Luau compile do not establish this. The player-avatar appearance loading path must be tested with the R6 rig; do not replace the player's Roblox avatar with a separate custom model.


## Round 7 — Player-owned Roblox avatars; movesets, not replacement characters — 2026-12-15

### Corrected product contract
- Each player uses the Roblox avatar they personally designed and equipped on their Roblox account.
- The Ordinary and the second Early Access option are **movesets / fighting styles**, not separate character bodies or avatar morphs.
- Moveset selection changes abilities, Ultimate kit, combat animations, and effects only. It must not replace the player's avatar appearance.
- Multiple players may select the same moveset; selection is independent per player.
- The experience remains R6-only. The player's own avatar appearance must load on the R6 rig, with compatibility limitations for R15-only body proportions, layered clothing, and accessories explicitly tested.

### Documentation updated
- `docs/MASTER_GAME_PLAN.md`: added the authoritative avatar-ownership and moveset-selection contract; removed custom character spawning from the next-step engineering path.
- `docs/CHARACTER_01_THE_ORDINARY.md`: The Ordinary is now explicitly a moveset, not a separate avatar.
- `docs/SUPREME_BATTLEGROUNDS_UI_SPEC.md`: the Character panel is defined as a moveset picker.
- `docs/ANIMATION_ASSET_GUIDE.md`: animation production is based on each player's R6 avatar using a selected moveset.
- `docs/STUDIO_TEST_CHECKLIST.md`: two-client tests now verify different movesets while preserving both players' own Roblox avatars.

### Implementation status
The current source still has no moveset-selection service or connected picker. No custom avatar replacement pipeline should be built. Next code work is a server-authoritative, allowlisted moveset selection layer that leaves Roblox's normal player-character appearance pipeline intact. Roblox experience Avatar Type must still be set to R6 in Studio and verified on actual spawned avatars. No Studio runtime test has been performed.


## Round 8 — Phase 1 architecture and repository review — 2026-12-15

### Official platform research
Reviewed the current Roblox Creator Hub guidance for:
- Script types and script locations / RunContext.
- Developer onboarding and DataModel placement.
- Securing the client-server boundary.
- RemoteEvents, RemoteFunctions, and UnreliableRemoteEvents.
- Luau strict type checking.
- Event-driven performance and task scheduling.
- Studio solo and multi-client testing.
- Mobile performance baselines and device limitations.

### Design artifacts created
- `docs/TECHNICAL_ARCHITECTURE.md` defines the proposed server/client/shared structure, entry points, service/controller ownership, state authority, lifecycle cleanup, performance, diagnostics, and test strategy.
- `docs/REMOTE_CONTRACTS.md` defines proposed request/response contracts, trust boundaries, validation rules, and a security test matrix.
- `docs/REPOSITORY_AUDIT.md` inventories active baseline mappings and inactive prototype files, including design and security debt.
- `docs/DEVELOPMENT_ROADMAP.md` now records that the architecture design package is prepared but Phase 1 implementation has not passed its exit criteria.
- `README.md` links the new documents.

### Important source-level findings
1. The 661-line prototype server bootstrap mixes remote setup, movement, combat, player lifecycle, and stats. It must be decomposed before being mounted again.
2. The prototype's client-triggered `CombatHitRequest` still influences the moment the server resolves a pending hit. Production hit windows must be server-owned; animation markers are cosmetic synchronization only.
3. The Studio test-world builder currently runs automatically whenever its old bootstrap is mounted in Studio. Future test geometry must require an explicit test mode/place.
4. Shared Config mixes generally safe movement/animation values with authoritative combat tuning. Server-only thresholds and state must not be replicated.
5. The workflow previously labeled its baseline validator as also checking RemoteEvent contracts, but the current validator only checks baseline properties and mappings. The workflow step label was corrected to match actual coverage.

### Verification boundaries
- This round changes documentation and the workflow step description; it does not mount or activate custom gameplay.
- The vanilla baseline remains the only active runtime behavior.
- No Roblox Studio playtest, R6 appearance test, two-client test, or real-phone test has been performed.
- Phase 0 remains Blocked / Not tested until manual Studio acceptance.
- Phase 1 is design-prepared but not implementation-complete.


## Round 9 — Phase 2 arena greybox implementation — 2026-12-15

### Research basis
Reviewed current Roblox Creator Hub guidance for:
- SpawnLocation neutrality, enabled state, team behavior, and spawn selection.
- Anchored BaseParts and collision/query/touch properties.
- Performance considerations for static parts and unnecessary high-frequency work.
- Instance streaming behavior and Studio-only configuration.
- Solo and Server & Clients playtest modes.

Official references are linked in `docs/ARENA_GREYBOX_SPEC.md`.

### Implemented artifacts
- `docs/ARENA_GREYBOX_SPEC.md`: fixed layout, dimensions, spawn ring, physics policy, rollback policy, and acceptance checklist.
- `src/server/World/ArenaGreybox.lua`: isolated, idempotent map builder.
- `src/server/ArenaGreyboxTest.server.lua`: test-only startup entry point.
- `arena-test.project.json`: separate Rojo project that mounts the arena builder without changing the main baseline project.
- `tools/validate_arena.py`: exact geometry, coordinate, spawn clearance, physics, test-project, and safety checks.
- `.github/workflows/luau-syntax.yml`: validates the arena and builds a second `.rbxl` artifact named `SupremeBattlegrounds-ArenaGreybox-Test`.
- README, roadmap, build instructions, and repository audit updated to document the separate test place.

### Automated verification
- Final successful run after adding the explicit Rojo `Folder` mapping: [49552435972](https://github.com/FyLexe123/chaos-battlegorunds/actions/runs/49552435972).
- Follow-up validator hardening run: [49552659875](https://github.com/FyLexe123/chaos-battlegorunds/actions/runs/49552659875).
- Luau compilation passed for all source files.
- Both project JSON files passed parsing/semantic checks.
- Baseline and arena validators passed.
- Rojo 7.7.1 built both the vanilla baseline place and the isolated arena test place.
- Both Roblox place artifacts were uploaded successfully.

### Debugging note
The first attempt to build the separate arena project failed because its `World` folder mapping did not declare `$className: "Folder"`. The Rojo error was inspected, the mapping was fixed, and subsequent full CI runs passed. The validator now explicitly checks the folder class mapping so the same omission is caught earlier.

### Verification boundaries
- The main `default.project.json` still mounts only the vanilla baseline.
- The arena builder is intentionally mounted only by `arena-test.project.json`.
- The arena module compiles and the place file builds, but the generated place has not been opened in Roblox Studio here.
- No one-player or two-client Studio test has been performed.
- No real R6 player avatar, avatar-accessory variation, spawn/respawn distribution, or real-phone navigation has been tested.
- Phase 2 is **implementation-ready / CI-verified**, but **not formally complete** until the Studio exit criteria in `docs/ARENA_GREYBOX_SPEC.md` pass.
