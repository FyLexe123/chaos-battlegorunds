# SUPREME BATTLEGROUNDS

An original Roblox battlegrounds experience designed for immediate arena entry, readable combat, expressive characters, and a high-quality PC/mobile experience.

## Current prototype

**Prototype 0.4 — Combat foundation + first HUD pass**

- Rojo project structure.
- Sprint input and camera FOV feedback.
- Four-hit M1 input sequence.
- Uppercut and Downslam request modes after the first three M1 inputs.
- Server-validated combat requests and hit timing.
- Hold-to-block input and directional damage reduction.
- Directional dash with a server-enforced cooldown.
- Session-only KO, Death, and Streak leaderstats.
- Studio-only greybox arena and training dummy.
- Responsive combat HUD foundation:
  - Three quick controls at the upper-right: Character, Settings, Emotes.
  - Four ability slots at the lower-right.
  - Ultimate charge meter directly above the ability slots.
  - Roblox's native health display remains enabled.
  - No custom health bar, combo popup, KO popup, or match-stat card.

> The source has passed automated Luau/project checks and now builds a `SupremeBattlegrounds.rbxl` artifact in GitHub Actions. The place has not yet been opened or play-tested in Roblox Studio, so this is not yet a verified playable build. Ability-slot cooldowns, the UltimateCharge gameplay attribute, character roster integration, settings, emote playback, animation IDs, and mobile/desktop runtime layouts still require implementation and Studio testing.

## Player experience decisions

- Players spawn directly into the arena; there is no main menu.
- Players spawn as their last-used character.
- Character, Settings, and Emotes are opened from compact upper-right controls.
- The central combat view stays clear.
- PC and mobile share the same gameplay and HUD hierarchy, with platform-aware sizing.

## Combat controls

- **Normal M1:** Punch → Kick → Punch → Punch.
- **Uppercut:** Three M1 inputs → jump → attack immediately.
- **Downslam:** Three M1 inputs → jump, wait briefly while airborne → attack.
- **Block:** F / controller L2 / mobile block control.
- **Dash:** Q / controller B / mobile dash control.
- **Sprint:** Left Shift / controller L3 / mobile sprint control.

Timing values are initial tuning values and must be adjusted through real playtests.

## Design direction

Supreme Battlegrounds uses familiar battlegrounds genre conventions while keeping its characters, abilities, animations, effects, arenas, audio, and UI presentation original. The target is a top-quality experience on both PC and mobile; neither platform should feel like a cut-down version.

## Project layout

- src/shared — shared configuration and modules.
- src/server — server-owned gameplay and validation.
- src/client — input, camera, UI, animation presentation, and local effects.
- docs — design specifications, technical audit, and build roadmap.

## Documentation

- [HUD specification](docs/SUPREME_BATTLEGROUNDS_UI_SPEC.md)
- [Combat reference video analysis](docs/REFERENCE_VIDEO_ANALYSIS.md)
- [The Ordinary — Character 01 design](docs/CHARACTER_01_THE_ORDINARY.md)
- [Master game design and technical plan](docs/MASTER_GAME_PLAN.md)
- [Studio test checklist](docs/STUDIO_TEST_CHECKLIST.md)
- [Animation asset guide](docs/ANIMATION_ASSET_GUIDE.md)
- [Technical audit and debugging record](docs/TECHNICAL_AUDIT.md)
- [Build and open the Roblox Studio place](docs/BUILD_AND_OPEN.md)

## Development

The project is organized for a Rojo-based Roblox workflow. Roblox Studio is required to build, run, animate, and visually test the experience.
