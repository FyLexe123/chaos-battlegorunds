# Standard Roblox baseline setup

This is the deliberately plain starting point for Supreme Battlegrounds. It is not the battlegrounds arena yet.

## Baseline target

- One standard Roblox Baseplate floor.
- One neutral SpawnLocation.
- Each player loads their own Roblox account avatar appearance.
- R6-only avatar rig.
- Standard Roblox camera, keyboard/touch/gamepad controls, reset behavior, and native CoreGui.
- No custom combat, movement abilities, HUD, effects, training dummy, teams, or custom arena geometry in this baseline.

## Studio settings that must be applied

Some avatar options are experience-level settings managed by Roblox Studio and are not safely represented by ordinary runtime scripts. In Studio:

1. Open **File → Avatar Settings** (or the Avatar tab → Avatar Settings).
2. In the avatar-type selector at the top, choose **R6 Only**.
3. Open the **Movement** tab and set **Animation Packs** to **Standard R6** for a consistent default R6 locomotion set.
4. Keep player appearance loading enabled. In the place properties this corresponds to `StarterPlayer.LoadCharacterAppearance = true`; this preserves the player's equipped Roblox avatar appearance.
5. Use the preview lineup to inspect representative avatars. Then run a Studio playtest and confirm the spawned Humanoid has `RigType == Enum.HumanoidRigType.R6`.

R6 is a rig constraint, not a promise that every R15-only body proportion or layered-clothing feature will look identical. Test varied avatar outfits and accessories.

## Normal movement and camera

Keep Roblox defaults:

- WalkSpeed: 16 studs/second.
- UseJumpPower: true; default JumpPower.
- CameraMode: Classic (third person with normal zoom).
- Computer movement and camera: UserChoice.
- Touch movement and camera: UserChoice.
- Default PlayerModule / controls enabled.
- Native health display, player list, reset menu, and other default CoreGui remain enabled.

These are intentionally left at platform defaults where possible. Do not add a custom LocalScript to replace Roblox controls or camera at this stage.

## World

The Rojo project starts with a plain Baseplate and a single neutral SpawnLocation. There are no walls, pillars, dummy NPCs, spawn effects, team spawns, or decorative elements. This gives us a clean baseline to validate character spawning, camera, movement, and mobile controls before designing the actual arena.

## Current project mode

The active Rojo mapping includes only the clean baseline world script. Existing combat, HUD, movement, and prototype modules remain in the repository as development material, but are intentionally not mounted into the running place yet.

## Manual verification checklist

- [ ] Studio Avatar Settings says **R6 Only**.
- [ ] Animation Packs says **Standard R6**.
- [ ] A player joins using their own Roblox avatar appearance.
- [ ] The spawned Humanoid reports R6.
- [ ] Default walk, jump, fall, idle, camera, and reset behavior work.
- [ ] Native health bar and player list are visible.
- [ ] Mobile thumbstick, jump button, and camera drag work normally.
- [ ] Player respawns at the neutral SpawnLocation.
- [ ] No custom combat HUD, abilities, dash, sprint, or training dummy appears.

## Official Roblox references

- [Avatar Settings](https://create.roblox.com/docs/studio/avatar-settings)
- [Character appearance](https://create.roblox.com/docs/characters/appearance)
- [StarterPlayer](https://create.roblox.com/docs/reference/engine/classes/StarterPlayer)
- [Baseplate template](https://create.roblox.com/docs/resources/templates)
- [Create and publish games and places](https://create.roblox.com/docs/production/publishing/publish-games-and-places)
