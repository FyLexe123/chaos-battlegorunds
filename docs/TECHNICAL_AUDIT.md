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
