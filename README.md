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

## Project layout

- src/server/StandardBaseline.server.lua — active Baseplate + SpawnLocation setup.
- src/shared, src/client, and the previous server modules — retained as inactive development material until the baseline is verified.
- docs — setup, design, audit, and roadmap documents.

## Documentation

- [Standard Roblox baseline setup](docs/ROBLOX_BASELINE_SETUP.md)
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
