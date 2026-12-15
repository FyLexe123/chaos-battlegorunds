# SUPREME BATTLEGROUNDS

An original Roblox battlegrounds experience designed for a high-quality PC/mobile experience.

## Current active place

**Baseline 0.1 — Standard Roblox starting point**

- Plain Roblox-style Baseplate and one neutral SpawnLocation.
- Players load their own Roblox account avatar appearance.
- StarterPlayer uses normal Roblox camera and movement choices.
- Default Roblox controls and CoreGui remain active.
- No custom combat, abilities, dash, sprint, HUD, training dummy, or custom arena is mounted yet.
- R6 Only and Standard R6 animation pack are the required Studio Avatar Settings selections.

> The active Rojo project has intentionally been reduced to a vanilla starting place. Automated project checks and a Rojo build do not replace opening and play-testing the place in Roblox Studio. The Studio Avatar Settings and actual R6 spawn still require verification there.

## Player identity and rig

Every player keeps the avatar they designed and equipped on their Roblox account. The game uses the R6 rig; it does not morph players into a fixed custom character. R6 compatibility for layered clothing, body proportions, and accessories must be checked with real avatars.

## Next steps

1. Apply **R6 Only** and **Standard R6** in Studio Avatar Settings.
2. Verify normal avatar appearance, spawn, camera, movement, reset, and mobile controls.
3. Only after the vanilla baseline is verified, reintroduce game systems one at a time.

## Phase 2 arena test package

The main `default.project.json` remains the plain Roblox baseline. The arena is built in a separate test place through `arena-test.project.json`; it does not replace or modify the main place.

- Greybox layout: 176 × 176 studs, four perimeter walls, four central pillars, and eight neutral perimeter spawns.
- Builder: `src/server/World/ArenaGreybox.lua` — an explicitly invoked, idempotent module.
- Test entry point: `src/server/ArenaGreyboxTest.server.lua` — mounted only by the arena test project.
- Test project: `arena-test.project.json`.
- CI artifact: `SupremeBattlegrounds-ArenaGreybox-Test`.

The geometry and project are statically validated and built in CI. Roblox Studio multiplayer and real-phone tests are still required before the arena is accepted as complete.

## Project layout

- `default.project.json` — main vanilla baseline project.
- `src/server/StandardBaseline.server.lua` — active Baseplate + SpawnLocation setup.
- `src/server/World/ArenaGreybox.lua` — isolated Phase 2 map builder; not mounted by the main project.
- `src/server/ArenaGreyboxTest.server.lua` and `arena-test.project.json` — dedicated arena test place only.
- `src/shared`, `src/client`, and previous combat modules — inactive development material.
- `docs` — setup, design, audit, and roadmap documents.

## Documentation

- [Standard Roblox baseline setup](docs/ROBLOX_BASELINE_SETUP.md)
- [Arena greybox specification and acceptance tests](docs/ARENA_GREYBOX_SPEC.md)
- [HUD specification](docs/SUPREME_BATTLEGROUNDS_UI_SPEC.md)
- [Master game design and technical plan](docs/MASTER_GAME_PLAN.md)
- [Studio test checklist](docs/STUDIO_TEST_CHECKLIST.md)
- [Animation asset guide](docs/ANIMATION_ASSET_GUIDE.md)
- [Technical architecture](docs/TECHNICAL_ARCHITECTURE.md)
- [Remote contracts and validation rules](docs/REMOTE_CONTRACTS.md)
- [Repository audit](docs/REPOSITORY_AUDIT.md)
- [Development roadmap](docs/DEVELOPMENT_ROADMAP.md)
- [Technical audit](docs/TECHNICAL_AUDIT.md)
- [Build and open the Roblox Studio place](docs/BUILD_AND_OPEN.md)


## Phase 3 movement test package

movement-test.project.json combines the isolated Phase 2 greybox with the Phase 3 server MovementService and cross-platform Sprint InputAction. The main default.project.json remains the vanilla Roblox baseline and does not mount Phase 3 scripts or remotes.

See:
- [Phase 3 movement foundation and Studio checklist](docs/PHASE_3_MOVEMENT_FOUNDATION.md)
- [Input Action and movement ownership architecture](docs/TECHNICAL_ARCHITECTURE.md)
- [Development roadmap](docs/DEVELOPMENT_ROADMAP.md)

The package is not Studio-accepted. Set Avatar Type to R6 Only, Movement > Animation Packs to Standard R6, and Workspace.PlayerScriptsUseInputActionSystem to Enabled in Studio. Complete two-client and real Android checks before promoting it to the main place.
