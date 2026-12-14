# CHAOS ARENA — Roblox Studio Test Checklist

This checklist is for the first real runtime verification. Passing a code review or seeing files on GitHub does not count as a passing Studio test.

## Before starting

### R6 avatar and moveset tests
- [ ] In Roblox experience settings, Avatar Type is set to R6.
- [ ] Every spawned player has Humanoid.RigType == Enum.HumanoidRigType.R6.
- [ ] Each player spawns with the Roblox avatar they created and equipped on their own account; the game does not replace it with a fixed character model.
- [ ] Test several avatar outfits, accessories, body proportions, and scaling options for R6 compatibility; document any unsupported R15-only appearance features.
- [ ] The Ordinary is selectable as a moveset; it does not replace the player's avatar appearance.
- [ ] Two clients can use different movesets while both retain their own Roblox avatar appearance.
- [ ] A player's selected moveset persists through respawn and is revalidated by the server.
- [ ] Multiple players can select the same moveset unless a later game rule explicitly says otherwise.
- [ ] No moveset selection request can bypass the roster / gamepass entitlement rules.

- [ ] Open the Rojo project in Roblox Studio.
- [ ] Confirm ReplicatedStorage/Shared/Config exists.
- [ ] Confirm ReplicatedStorage/Remotes exists.
- [ ] Confirm ServerScriptService/Server/Bootstrap.server.lua runs without output errors.
- [ ] Confirm StarterPlayer/StarterPlayerScripts/Client/Combat.client.lua runs without output errors.
- [ ] Confirm a character spawns and its default WalkSpeed is 16.
- [ ] Confirm sprint changes server WalkSpeed to 24 and returns it to 16 when released.

## Test world setup

- [ ] In Studio, confirm the ChaosArena_StudioTestWorld folder appears under Workspace.
- [ ] Confirm the greybox floor, boundary walls, accent strips, pillars, and spawn point are created.
- [ ] Confirm the ChaosTrainingDummy appears with a health label.
- [ ] Confirm the test world is not generated in a live published server.
- [ ] Confirm the player can reach the dummy without boundary geometry blocking the test lane.

## Combat sequence tests

Run each test with a reset character and a training target placed in front of the player.

### Normal combo

- [ ] M1 #1 is accepted and server combo state becomes 1.
- [ ] M1 #2 is accepted and server combo state becomes 2.
- [ ] M1 #3 is accepted and server combo state becomes 3.
- [ ] M1 #4 while grounded is accepted as the normal finisher and resets combo state to 0.
- [ ] Waiting longer than ComboResetTime resets the next attack to M1 #1.
- [ ] Attacking faster than AttackCooldown does not create extra hits.

### Two-phase request integrity

- [ ] Each attack intent receives one sequence ID.
- [ ] A valid intent updates combo state before the hit marker is reached.
- [ ] The matching CombatHitRequest can resolve that pending attack only once.
- [ ] Repeated hit requests for an already-consumed ID do not cause extra damage.
- [ ] A pending attack expires when no hit request arrives within the configured window.
- [ ] A stale acknowledgement from before respawn cannot overwrite the new character's combo.
- [ ] A delayed CombatRequest from an old character is rejected after respawn.
- [ ] A delayed CombatHitRequest from an old character is rejected after respawn.

### Uppercut

- [ ] Complete three M1 inputs.
- [ ] Jump after the third M1.
- [ ] Press M1 immediately after the jump input.
- [ ] Confirm the server accepts Uppercut only while the character is airborne and within the configured window.
- [ ] Confirm the target receives the configured upward impulse.
- [ ] Confirm the combo resets to 0.

### Downslam

- [ ] Complete three M1 inputs.
- [ ] Jump after the third M1.
- [ ] Wait until the Uppercut input window has passed while still airborne.
- [ ] Press M1 before DownslamInputWindow expires.
- [ ] Confirm the server accepts Downslam and applies the downward finisher impulse.
- [ ] Confirm the combo resets to 0.

### Rejection cases

- [ ] Uppercut on the ground is rejected.
- [ ] Downslam on the ground is rejected.
- [ ] A special finisher before three M1 inputs is rejected.
- [ ] Jumping before the third M1 does not unlock a finisher for that combo.
- [ ] A finisher request after the allowed timing window is rejected.
- [ ] A dead or missing character cannot attack.
- [ ] Malformed remote arguments do not produce errors or gameplay effects.

## Target selection tests

- [ ] A target inside range and in front can be selected.
- [ ] A target behind the attacker is not selected.
- [ ] A target outside maximum range is not selected.
- [ ] A solid wall between attacker and target blocks the hit.
- [ ] When two targets overlap the hitbox, selection is stable and favours the best score.
- [ ] A single attack cannot damage the same target multiple times.

## Multiplayer tests

Use Studio's server-and-clients test mode with at least two clients.

- [ ] Every client sees the same confirmed hit effect.
- [ ] Only the attacking player receives their combo-state acknowledgement.
- [ ] Each player's combo state remains independent.
- [ ] A player's respawn resets their combo and jump timing.
- [ ] One player's finisher does not alter another player's combo state.
- [ ] Latency does not cause routine Uppercut/Downslam rejection.

### Counter telegraph tests
- [ ] Not Now displays its pre-counter tell before the active window.
- [ ] During the active window, the R6 counter pose and forearm / hand cue are visible from the opponent's client.
- [ ] The cue starts and ends on the server-authoritative counter window, not on an untrusted client timer.
- [ ] An opponent can recognise the counter, bait it by delaying, and punish the miss recovery.
- [ ] Counter pose and cue remain readable on a phone at normal combat camera distance.

## Mobile tests

- [ ] The ATTACK touch button appears and can be tapped repeatedly.
- [ ] Default jump input remains usable.
- [ ] Jump + attack reliably selects Uppercut.
- [ ] Uppercut still validates when the Jumping state replication arrives slightly after the mobile jump input.
- [ ] Jump, brief airborne pause, then attack reliably selects Downslam.
- [ ] Attack and jump buttons do not overlap important movement controls.
- [ ] The interface remains usable in supported screen aspect ratios.

## Block and dash tests

- [ ] F / controller L2 / mobile BLOCK holds the server block state while pressed.
- [ ] Releasing BLOCK clears the server block state.
- [ ] A player cannot send attacks while blocking.
- [ ] A frontal block reduces incoming damage and knockback.
- [ ] An attack from behind is not reduced by frontal block.
- [ ] Q / controller B / mobile DASH triggers a short directional burst.
- [ ] DASH follows the movement direction, or character facing when stationary.
- [ ] DASH trail is visible to nearby players and cleaned up quickly.
- [ ] DASH cooldown is enforced by the server.
- [ ] DASH cannot be started while blocking.
- [ ] Respawn clears block state and dash cooldown state.

## Session stats and HUD

- [ ] Leaderstats appear with KOs, Deaths, and Streak.
- [ ] A KO increments only after the victim Humanoid dies.
- [ ] The victim's Deaths increments once per life.
- [ ] The victim's streak resets on death.
- [ ] The Studio training dummy respawns automatically after it is defeated.
- [ ] A player who contributed the latest damage receives the KO when the target dies within the creator-tag window.
- [ ] Health HUD follows the current Humanoid and refreshes after respawn.
- [ ] Combo HUD reflects server acknowledgements, not unconfirmed damage.
- [ ] Block status appears while guard is held and disappears when released.
- [ ] HUD panels do not overlap default mobile jump, movement, or attack controls.

## Animation and impact presentation

- [ ] Confirm each configured attack animation loads on a standard R6 rig.
- [ ] Confirm its Hit event marker sends exactly one attack request.
- [ ] Confirm an animation with an Animation ID but no Hit marker is reported in Output and does not silently create an arbitrary hit.
- [ ] Confirm M1, Uppercut, and Downslam hit effects use their separate visual treatment.
- [ ] Confirm distant clients do not create impact effects beyond EffectMaxDistance.
- [ ] Confirm camera shake is limited to the attacker and player target.
- [ ] Confirm temporary effect parts are removed after their tweens.

## Performance and regression

- [ ] Test at low graphics quality.
- [ ] Check client frame rate during repeated hits.
- [ ] Check server performance with several players.
- [ ] Confirm temporary impact parts are cleaned up.
- [ ] Confirm the greybox and training dummy create no recurring per-frame server work.
- [ ] Respawn repeatedly and confirm no duplicate input connections are created.
- [ ] Check the Output window for script errors and warnings.

## Known limitations before these tests

- Combat hit detection is still an instant server query, not an animation-marker-driven active window.
- There are no published animation assets wired into the client.
- Current hit feedback is a simple placeholder orb, not final VFX.
- No training dummy or finished arena has been authored yet.
- Knockback values and timing windows are provisional.
- Mobile layout needs visual review on a real touchscreen device.

Do not mark Prototype 0.2 as playable until the critical combat, multiplayer, and mobile tests pass in Studio.
