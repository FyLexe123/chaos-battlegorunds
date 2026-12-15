# Supreme Battlegrounds — Arena Greybox V1 Specification

> Phase: 2 — Arena greybox and player flow  
> Status: Builder and isolated test place implemented; static/CI checks pass; Studio acceptance pending  
> Revision: 1  
> Date: 2026-12-15

Implementation notes:
- Builder module: `src/server/World/ArenaGreybox.lua`.
- Dedicated test project: `arena-test.project.json`.
- Dedicated test entry point: `src/server/ArenaGreyboxTest.server.lua`.
- The main baseline project remains unchanged and does not mount the arena.
- Latest successful CI verification: [49552659875](https://github.com/FyLexe123/chaos-battlegorunds/actions/runs/49552659875).
- The CI job built both the normal place and the arena test place. No Roblox Studio runtime test has been performed.

## 1. Purpose

Create a compact, readable, symmetrical battleground that lets us validate movement, sightlines, collision, spawning, and multiplayer flow before spending time on visual art.

This is a greybox, not the final art direction. Its geometry should be simple, deliberate, inexpensive to render, and easy to replace.

## 2. Design principles

- Players should understand the arena layout immediately.
- The central combat area stays mostly open.
- Obstacles provide limited sightline variation without creating narrow corridors or spawn traps.
- The arena is symmetrical so no spawn side receives a built-in layout advantage.
- Spawn points sit around the perimeter, away from the center obstacles and outer walls.
- Keep the map small enough that all players can orient themselves without streaming-dependent gameplay.
- No decorative props, particles, NPCs, training dummies, interactive doors, moving platforms, or scripted hazards in this phase.
- Do not change the player's Roblox avatar, R6 rig, camera, movement, or native UI.
- Do not add combat, abilities, teams, a custom spawn-selection system, or spawn-protection rules as part of the map-only milestone.

## 3. Greybox geometry

All dimensions are in studs.

### Arena footprint

- Playable floor: **176 × 176**.
- Floor thickness: **4**.
- Floor top surface: Y = 0.
- Arena boundary: four continuous perimeter walls.
- Boundary wall height: **20**.
- Boundary wall thickness: **4**.
- All static geometry is anchored.
- All walkable/collidable geometry uses simple Part collision; no high-fidelity mesh collision is introduced.

### Central obstacles

Four identical square pillars are placed symmetrically:

| Pillar | X | Z | Size |
|---|---:|---:|---|
| North-West | -30 | -30 | 8 × 8 × 8 |
| North-East | 30 | -30 | 8 × 8 × 8 |
| South-West | -30 | 30 | 8 × 8 × 8 |
| South-East | 30 | 30 | 8 × 8 × 8 |

Each pillar rests directly on the floor. The central region remains open; pillars do not form closed rooms or a maze.

### Spawn ring

Create **8 neutral SpawnLocations**, evenly distributed around the perimeter. Coordinates are mirrored and all pads have the same dimensions.

| Spawn | X | Z |
|---|---:|---:|
| North | 0 | -64 |
| North-East | 45.25 | -45.25 |
| East | 64 | 0 |
| South-East | 45.25 | 45.25 |
| South | 0 | 64 |
| South-West | -45.25 | 45.25 |
| West | -64 | 0 |
| North-West | -45.25 | -45.25 |

Spawn pad dimensions: **8 × 1 × 8**, with the pad resting on the floor.

Every spawn:
- `Neutral = true`
- `Enabled = true`
- `AllowTeamChangeOnTouch = false`
- Uses the same visual treatment.
- Leaves `Duration` at the engine default during greybox testing. Spawn protection duration is a gameplay/balance decision and is not silently chosen by the map builder.

The engine chooses among eligible neutral spawn locations. Studio testing must confirm actual spawn distribution and ensure test players do not overlap. This phase does not claim to provide enemy-distance-aware spawn selection.

## 4. Part and physics policy

For each static floor, wall, and pillar:
- `Anchored = true`
- `CanCollide = true`
- `CanTouch = false` because map geometry has no touch-triggered behavior in this phase.
- `CanQuery = true` so future raycasts and spatial queries can detect solid map geometry.
- Use ordinary `Part` instances and simple block collision.

For each SpawnLocation:
- `Anchored = true`
- `CanCollide = true`
- `CanTouch = false` unless a later gameplay feature explicitly needs touch events.
- `CanQuery = true`.

Do not change Workspace.Gravity, collision groups, global physics settings, or streaming settings in the builder.

## 5. Runtime and rollback safety

- The greybox builder is a ModuleScript-style module and is not an auto-running Script.
- It remains unmounted from the current vanilla baseline Rojo project.
- Building requires an explicit call by a future, approved server bootstrap or a deliberate Studio test command.
- The builder creates one clearly named root folder: `SupremeBattlegrounds_ArenaGreybox`.
- A second build call must not create duplicate geometry.
- If the root name is already occupied by an unexpected instance or incomplete content, fail clearly; do not delete unrelated Workspace content.
- By default, the builder does not delete or modify the existing Baseplate.
- An explicit `ReplaceDefaultBaseplate = true` option may remove only the exact `Workspace.Baseplate` after the full arena has been created and validated. It must not remove any other object.
- If construction fails, remove only the partially created arena folder and rethrow the error.
- The existing vanilla baseline remains restorable from the current project configuration and Git history.

## 6. Excluded scope

Not part of Phase 2:
- Final materials, textures, lighting, sky, terrain, landmarks, and environmental storytelling.
- Animated map objects, destructible structures, hazards, or interactive props.
- Spawn protection design or team assignment.
- Spawn scoring/selection algorithms.
- Combat hitboxes, ability targeting, or damage occlusion.
- UI, music, sound design, VFX, or camera work.
- Workspace streaming changes.
- Player cap or matchmaking changes.

## 7. Verification matrix

### Static / CI

- The builder compiles with the pinned Luau compiler.
- The project remains baseline-only; no arena module is mounted in the active Rojo tree.
- The validator finds exactly one floor, four boundary walls, four pillars, and eight spawn definitions.
- Spawn coordinates are unique, symmetric, and inside the boundary.
- Every spawn is outside the pillars and has a safe margin from the outer walls.
- All static map pieces are anchored, collidable, non-touch-triggering, and queryable.
- The builder is idempotent and has a bounded rollback path.
- No scripts, NPCs, or effects are generated by the builder.

### Roblox Studio runtime — required before Phase 2 can pass

1. Download `SupremeBattlegrounds-ArenaGreybox-Test` from the successful [GitHub Actions run](https://github.com/FyLexe123/chaos-battlegorunds/actions/runs/49552659875), extract it, and open the `.rbxl` in Studio. The dedicated test entry point already invokes the builder; do not add it to the main baseline project.
2. Inspect from above and at player height; verify wall continuity and pillar symmetry.
3. Run a one-player Test and walk the entire perimeter.
4. Jump and walk around each pillar; check collisions and snagging.
5. Start Server & Clients with at least two clients; repeat spawn/respawn several times.
6. Confirm players do not spawn inside one another, inside obstacles, or outside the arena.
7. Confirm all players can leave the spawn area and reach the central open area.
8. Test a full respawn cycle and check Output for errors.
9. Repeat movement on a real phone; verify camera, thumbstick, jump button, and arena visibility.
10. Confirm the arena test session is isolated and the main vanilla baseline place remains unchanged.

### Result recording

Every test is marked **Pass**, **Fail**, or **Blocked / Not tested**, with the Studio version, device, client count, and notes. CI success is not a substitute for Studio runtime acceptance.

## 8. Current implementation status

The design, builder, isolated test project, automated geometry validator, and CI artifact build are implemented. The latest successful CI run compiled all Luau files, passed the baseline and arena validators, built the standard place, built the arena test place, and uploaded both artifacts.

This is **implementation-ready, not runtime-accepted**. Multi-client spawn distribution, real character collision behavior, full navigation, avatar appearance, and real-phone checks remain Blocked / Not tested until Roblox Studio and a phone are used.

## 9. Exit criteria

Phase 2 is complete only when:
- Greybox geometry matches this specification.
- Spawn distribution, collision, and navigation pass multi-client Studio testing.
- No map part causes obvious movement traps.
- The map works with the player's own R6 avatar.
- Real-phone navigation and camera checks pass.
- The automated checks pass and the audit records the evidence.

## 10. Official references

- [SpawnLocation](https://create.roblox.com/docs/reference/engine/classes/SpawnLocation)
- [BasePart](https://create.roblox.com/docs/reference/engine/classes/BasePart)
- [Improve performance](https://create.roblox.com/docs/performance-optimization/improve)
- [Instance streaming](https://create.roblox.com/docs/workspace/streaming)
- [Studio testing modes](https://create.roblox.com/docs/studio/testing-modes)
