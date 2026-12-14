# CHAOS ARENA

An original, mobile-first Roblox battlegrounds project focused on responsive movement, readable combat, expressive characters, and high-impact but performance-conscious presentation.

## Current prototype

**Prototype 0.3 — First Combat Loop**

- Rojo project structure.
- Sprint input and camera FOV feedback.
- Four-hit M1 input sequence.
- Uppercut and Downslam request modes after the first three M1 inputs.
- Two-phase attacks: server-validated combo intent followed by a separate, animation-timed hit request.
- Server-owned combo state with sequence-numbered client acknowledgements.
- Server-observed jump timing and chronology checks for aerial finishers.
- Server-side attack cooldown and request throttling.
- Requests bound to the originating character so delayed packets from a previous life are rejected.
- Target selection validated by range, facing, line of sight, and stable scoring.
- Lightweight hit effects with finisher-specific visual language.
- Small camera feedback for the attacker and target.
- Hold-to-block input with server-side frontal damage and knockback reduction.
- Directional dash with a server-enforced cooldown, broadcast dash trail, and mobile button.
- Session-only KO, Death, and Streak leaderstats.
- Studio-only greybox arena with a health-labeled, automatically respawning training dummy.
- Responsive health / combo / block / match-stat HUD.
- Compact responsive HUD with health, combo status, block status, and match stats.
- Studio-only greybox arena with a basic training dummy.
- Animation loader scaffold for M1_1–M1_4, Uppercut, and Downslam; published IDs are still blank.

> The repository scripts have not yet been run in Roblox Studio. This is a code milestone, not a verified playable build. Animation IDs are blank until assets are authored and published; actual animation-marker timing, mobile layout, and physics values remain untested.

## Combat controls

- **Normal M1:** Punch → Kick → Punch → Punch.
- **Uppercut:** Three M1 inputs → jump → attack immediately.
- **Downslam:** Three M1 inputs → jump → wait briefly while airborne → attack.
- If neither aerial finisher is selected, the fourth M1 remains the normal finisher.

Timing values are initial tuning values and must be adjusted through real playtests.

## Design direction

CHAOS ARENA will use original characters, abilities, animations, maps, visual effects, and sound. The target is a clear and responsive battlegrounds experience that works on phones as well as keyboard/mouse and controller.

## Project layout

- src/shared — shared configuration and modules.
- src/server — server-owned gameplay and validation.
- src/client — input, camera, UI, animation presentation, and local effects.
- docs — design specifications, technical audit, and build roadmap.
- src/server/Services — server-side stat and gameplay services.

## Current controls

- **M1:** Mouse 1 / controller R2 / generated mobile ATTACK button.
- **Jump:** default Roblox jump input.
- **Uppercut:** after 3 M1s, jump and attack immediately.
- **Downslam:** after 3 M1s, jump, wait briefly while airborne, then attack.
- **Block:** F / controller L2 / generated mobile BLOCK hold button.
- **Dash:** Q / controller B / generated mobile DASH button.
- **Sprint:** Left Shift / controller L3 / generated mobile SPRINT hold button.

## Documentation

- [Master game design and technical plan](docs/MASTER_GAME_PLAN.md)
- [Studio test checklist](docs/STUDIO_TEST_CHECKLIST.md)
- [Animation asset guide](docs/ANIMATION_ASSET_GUIDE.md)

## Development

The project is organized for a Rojo-based Roblox workflow. Roblox Studio is required to build, run, animate, and visually test the experience.
