# CHAOS ARENA

An original, mobile-first Roblox battlegrounds project built around responsive movement, readable combat, expressive characters, and high-impact but performance-conscious presentation.

## Current prototype

**Prototype 0.1 — First Impact**

- Rojo project structure.
- Sprint input and camera FOV feedback.
- Four-hit M1 input sequence.
- Initial Uppercut / Downslam input selection after three M1 hits.
- Server-side first-pass damage and knockback validation.
- Basic client hit feedback.

> The scripts are in the repository, but the project has not yet been playtested in Roblox Studio. Do not treat the current prototype as runtime-verified.

## Design direction

CHAOS ARENA will use original characters, abilities, animations, maps, VFX, and sound. The goal is a clear and responsive battlegrounds experience that works on phones as well as keyboard/mouse and controller.

## Project layout

- `src/shared` — shared configuration and modules.
- `src/server` — server-owned gameplay and validation.
- `src/client` — input, camera, UI, animation presentation, and local effects.
- `docs` — design specifications, technical audit, and build roadmap.

## Master plan

See [docs/MASTER_GAME_PLAN.md](docs/MASTER_GAME_PLAN.md) for the full game scope, combat specification, systems checklist, current audit, and phased roadmap.

## Development

The project is organized for a Rojo-based Roblox workflow. Roblox Studio is required to build, run, animate, and visually test the experience.
