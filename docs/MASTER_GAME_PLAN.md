# SUPREME BATTLEGROUNDS — Master Game Design & Technical Plan

Version: 0.1 planning baseline  
Platform: Roblox  
Platform target: high-quality PC and mobile as equal first-class experiences, with controller support  
Status: design and code audit; Studio playtest still pending

## 1. Product vision

Supreme Battlegrounds is an original, high-energy third-person Roblox battlegrounds experience. The goal is not to copy another game's characters, assets, maps, sounds, or exact move presentation. We will use the genre's readable combat conventions while building our own visual identity, roster, effects, arena language, and progression.

The game should feel:
- Immediate: a new player can move, attack, and understand the first fight quickly.
- Responsive: input, animation, hit confirmation, and camera feedback feel connected.
- Readable: players can distinguish a normal hit, a finisher, a special ability, and an ultimate in a crowded fight.
- Expressive: each character has a recognisable movement style, silhouette, effects, and moveset.
- Fair: important combat outcomes are validated by the server; cosmetics do not create combat advantages.
- Mobile-conscious: large visual moments must still be readable and performant on phones.

## 2. Scope rules

1. Core combat comes before a large roster.
2. Each ability needs a gameplay purpose, counterplay, animation plan, VFX plan, sound plan, cooldown, and mobile input.
3. Effects must communicate timing and direction, not merely fill the screen.
4. Every feature must have an owner: client presentation, server gameplay authority, or shared configuration.
5. Features are not marked complete until they have been tested in Roblox Studio with multiple clients and on a touch device.
6. Reference images are used to understand visual direction. Supreme Battlegrounds will use original assets and presentation rather than copying another game's exact work.

## 3. Core match loop

Recommended first public loop:
1. Player joins and enters the active arena directly; there is no main menu at launch.
2. Player spawns with their own Roblox avatar appearance on the R6 rig and their last-used moveset.
3. Player fights in the first free-for-all arena.
4. The game records session eliminations, deaths, and streaks.
5. Player respawns and can re-enter quickly.
6. Character, settings, and emote panels are opened from compact HUD controls; character changes apply at a safe respawn point.
7. A separate training space is available for practice once the core arena loop is stable.

Later options:
- Duels and small-team modes.
- Private matches and reserved servers.
- Spectating and party joining.
- Rotating arenas and limited-time rulesets.

Do not build all modes at once. First make one arena and one free-for-all loop feel excellent.

## 4. Combat specification

### 4.1 Basic M1 chain

Player-defined sequence:
1. Punch
2. Kick
3. Punch
4. Punch / finisher

The fourth hit is the normal finisher when the player stays grounded and does not choose an aerial finisher.

Each hit needs:
- A distinct animation and contact pose.
- A short active hit window aligned to an animation marker.
- A clear hit-confirm effect and sound.
- A controlled recovery window so attacks cannot be spammed.
- A server-side cooldown and state check.
- A miss response that is lighter than a confirmed hit.

### 4.2 Aerial finishers

Both finishers are alternatives after the first three M1 hits.

**Uppercut**
- Sequence: 3 M1 hits → jump → attack almost immediately.
- Intended result: a distinct rising strike that launches the target upward.
- Initial design window: approximately 0.22 seconds after jump input; tune only after playtesting.

**Downslam**
- Sequence: 3 M1 hits → jump → wait briefly while airborne → attack.
- Intended result: a downward finisher that drives the target toward the floor.
- Initial design window: after the Uppercut input window and within a short airborne window (currently planned up to 0.9 seconds after jump); tune after playtesting.
- It must not trigger merely because the player pressed jump. The player must issue the attack input while airborne.

**Normal fourth hit**
- If the player does not choose either aerial finisher, the fourth M1 remains the normal finisher.

### 4.3 Combat states

The full combat state model should eventually include:
- Idle
- Startup
- Active
- Recovery
- Hitstun
- Blocking
- GuardBroken
- Dashing
- Airborne
- Ragdolled
- Recovering
- AbilityCasting
- UltimateCasting

The server owns the authoritative state. The client can predict animation and visual response, but cannot award damage or force another player's state.

### 4.4 Defensive mechanics — planned

- **Block:** directional guard with a readable guard pose and guard impact feedback.
- **Perfect guard / parry:** optional later mechanic with a narrow timing window; do not add until ordinary block is balanced.
- **Dash / evade:** short movement burst with cooldown and clear start/end states.
- **Air recovery:** optional recovery action after being launched; it needs counterplay and should not erase every successful finisher.
- **Guard break:** a consequence for sustained pressure, with clear UI and animation.

### 4.5 Hit detection and knockback

- Start with server-authoritative spatial hit checks.
- Sort valid targets deterministically (distance and facing) rather than accepting the first arbitrary part returned by a spatial query.
- Validate target life state, distance, facing, and line of sight where appropriate.
- Decide whether basic M1 hits one target or multiple targets; default recommendation is one primary target for readable duels, with selected abilities allowed to hit an area.
- Keep hitbox size and active timing configurable per move.
- Do not apply damage every frame. A move should have a defined hit window and a per-target hit-once rule.
- Knockback direction and strength must be tuned against the map so players do not leave the arena accidentally.

### 4.6 Hit feel

A confirmed hit may combine:
- Animation hit marker.
- Short hit-stop or impact pause, kept brief and used selectively.
- Small camera impulse for the attacker and/or victim.
- Character impact flash or ring.
- Short contact sound with different layers for light and heavy hits.
- Controlled target reaction, stun, launch, or knockback.
- Optional ground dust or debris for heavy finishers.

The player must still be able to understand what happened. Avoid stacking maximum bloom, shake, blur, particles, and screen flashes on every M1.

## 5. Character and ability framework

### 5.1 Roster structure

Each character should have:
- Original name, silhouette, colour language, and short identity.
- Idle, walk, run, jump, fall, land, dash, block, hit, and knockout animations.
- The shared M1 chain and its own move-specific variants where justified.
- Four signature abilities.
- One ultimate / awakening state.
- A clear strength, weakness, and intended playstyle.
- An effects palette that remains recognisable without hiding opponents.

Do not create a large roster until one complete character is fun and stable.

### 5.2 Ability slots

A future standard layout can use four ability slots:
- PC: four configurable keys.
- Controller: four face/shoulder bindings chosen after usability tests.
- Mobile: four large buttons around the attack controls, with cooldown indicators and enough spacing to avoid accidental presses.

Every ability design sheet must specify:
- Input and targeting.
- Startup, active, and recovery timings.- Cooldown.
- Range and area.
- Whether it can be blocked, interrupted, dodged, or punished.
- Damage / utility values.
- Animation markers.
- VFX, sound, camera, and UI feedback.
- Server validation rules.

### 5.3 Ultimate / awakening

Planned structure:
- Meter gained through meaningful combat participation, not simply idling.
- Clear meter UI and an unmistakable activation cue.
- A short activation animation that is separate from all Ultimate attack animations.
- Character-specific visual presentation; a transformation, aura, or power-up effect is optional and must be justified by that character's identity.
- A distinct temporary moveset or limited selection of Ultimate abilities.
- A defined duration and end state.
- Camera behaviour is character-specific. The Ordinary's activation has no cinematic camera and no aura; cinematic framing may occur only during a successfully confirmed Ultimate ability.
- Clear counterplay and no permanent stat advantage.

Balance the meter so it rewards play without encouraging farming or spawn camping.

## 6. Movement and camera

### Movement
- Walk, run/sprint, jump, fall, land, and air control.
- Dash in a later milestone.
- Optional short landing recovery only if it improves combat readability.
- Server-enforced movement limits for important states; client-only speed values are not authoritative.
- Movement animation blending based on actual movement speed and state.

### Camera
- Stable third-person follow camera as the baseline.
- Sprint FOV change, already represented in the prototype.
- Short, subtle camera impulse for heavy impacts.
- Optional brief finisher framing, never long enough to remove control.
- Camera collision and wall handling.
- Camera reset after respawn and character change.
- User options for shake and other high-intensity effects.

Do not replace the default camera with a fully Scriptable camera until the default camera's behaviour is insufficient; a custom camera has to handle focus, walls, respawns, and mobile thumb input correctly.

## 7. Animation production pipeline

Use a consistent character rig and naming convention. Create and publish animations through Roblox Studio's Animation Editor.

Suggested animation list for the first character:
- Idle, Walk, Run, Jump, Fall, Land.
- M1_1_Punch, M1_2_Kick, M1_3_Punch, M1_4_Finisher.
- Uppercut, Downslam.
- HitLight, HitHeavy, Knockback, Knockdown, GetUp.
- BlockStart, BlockLoop, BlockHit, GuardBreak.
- DashForward, DashBack, DashLeft, DashRight.
- Ability_01 through Ability_04.
- UltimateStart, UltimateLoop, UltimateEnd.

Use animation event markers such as:
- HitStart / HitEnd — active attack window.
- Whoosh — swing sound.
- Contact — impact sound and confirmed hit request timing.
- VFX — effect spawn cue.
- Footstep — footstep sound.
- Land — landing dust / sound.

Damage must still be validated on the server. An animation marker is a timing cue, not proof that a hit succeeded.

## 8. Visual identity and effects

### Art direction target
- High-contrast, stylised arena presentation.
- Strong character silhouettes and readable colour coding.
- Crisp outlines and controlled depth; avoid visual clutter.
- Signature VFX shapes per character rather than one generic neon explosion for everything.
- Large effects should have a clear origin, direction, peak, and fade.
- Original maps, props, logos, characters, animations, and effects.

### VFX library
Build reusable effect templates for:
- Light impact.
- Heavy impact.
- Punch trail.
- Kick arc.
- Uppercut launch burst.
- Downslam ground ring.
- Dash trail.
- Guard impact / guard break.
- Ability charge, projectile, area marker, and detonation.
- Character-specific Ultimate activation / ability presentation; aura only where explicitly approved for that character.
- Landing dust and small environmental debris.

### Effect rules
- Prefer Attachments, ParticleEmitters, Trails, Beams, and reusable templates over creating hundreds of independent parts.
- Clean temporary objects with Debris or a controlled pool.
- Use local camera effects only for the player who should see them.
- Keep important telegraphs visible to the opponent.
- Offer reduced camera shake / intensity options.
- Profile effects on a low-end phone before increasing particle counts or lights.

## 9. Audio design

Create a layered, original sound set:
- Light swing, heavy swing, kick, and finisher whooshes.
- Light hit, heavy hit, block, guard break, launch, slam, dash, jump, and landing.
- Character-specific ability cues.
- Ultimate activation and ambience.
- Lobby and arena music.

Use positional audio for nearby actions and global audio only for music or UI. Add independent music, effects, and interface volume settings. Do not use unlicensed commercial music or ripped sounds.

## 10. Arena and world design

### First arena
- Compact, readable combat space with a clear centre.
- Several elevations and routes, but no confusing maze.
- Safe spawn points with line-of-sight protection.
- Enough open floor to read aerial finishers.
- Map boundaries that do not create accidental infinite falls.
- A few visual landmarks for orientation.
- Low-cost props and materials that do not obstruct hit detection.

### Later arenas
- Distinct themes and silhouettes.
- Different verticality and cover patterns.
- Carefully tested breakable props, if added.
- Clear boundary and out-of-bounds handling.
- Rotating maps only after the core game loop is stable.

## 11. UI and input

### Core HUD — accepted launch layout
- Keep Roblox's native health UI; do not duplicate it with a custom health bar.
- Upper-right quick controls, in order: Character, Settings, Emote wheel.
- Four ability buttons in one horizontal row at the lower-right.
- Ultimate charge meter immediately above the four ability buttons.
- Keep the centre of the screen clear.
- Do not add persistent combo popups, KO notifications, large stat cards, or a large logo panel.
- Cooldown state and remaining-time feedback belong inside the four ability slots when ability data is connected.
- Character selection, settings, and emote panels are compact overlays, not separate main-menu screens.

### Mobile
- Large attack input.
- Jump and movement controls remain unobstructed.
- Sprint, dash, block, and ability buttons need separate touch targets.
- Buttons adapt to portrait/landscape and safe areas.
- Customizable button layout and sensitivity are later quality-of-life improvements.
- Avoid making the UI depend on tiny labels or precise thumb placement.

### Accessibility and comfort
- Adjustable camera sensitivity.
- Toggle or slider for camera shake / visual intensity.
- Audio sliders.
- Legible text and colour contrast.
- Do not encode essential combat information by colour alone.

## 12. Player experience and progression

Planned:
- Quick tutorial that teaches movement, M1, Uppercut, and Downslam.
- Training dummy / practice area with optional damage readout.
- Character mastery and cosmetic rewards.
- Daily/weekly challenges only if they are lightweight and fair.- Match stats and personal records.
- Spectating after elimination.
- Emotes and non-combat social expression.

Progression should not sell damage, cooldown, range, or other competitive advantages. Avoid random paid reward mechanics.

## 13. Multiplayer and social systems

Later milestones:
- Free-for-all baseline.
- Duels and small-team modes.
- Party formation and party joining.
- Private servers / reserved matches.
- Spectator mode.
- Leaderboards and match history.
- Clear report and moderation pathways.
- Server shutdown / reconnect handling.

Use persistent data for long-term player records and temporary cross-server memory for short-lived queues or matchmaking state.

## 14. Data and services

Potential player data:
- Owned characters and cosmetics.
- Selected character.
- Settings and mobile control layout.
- Wins, eliminations, assists, deaths, streaks.
- Character mastery.
- Challenge progress.

Data rules:
- Load once on join and keep a server-side session copy.
- Save periodically, on leave, and during server shutdown.
- Use protected calls, retries, and data versioning.
- Never let clients write arbitrary player data.
- Use test data stores in a separate testing experience.

Do not add persistent data until the first combat loop is stable.

## 15. Security and anti-exploit checklist

Every client request must be treated as untrusted:
- Validate argument types and allowed action names.
- Enforce cooldowns on the server.
- Validate the player is alive and in a legal state.
- Validate combo order and combo timeout on the server.
- Track jump/airborne start on the server before accepting Uppercut or Downslam.
- Validate special-move time windows on the server, not only on the client.
- Validate range, facing, line of sight, and target state.
- Prevent duplicate hits from one attack.
- Rate-limit all remote-triggered work.
- Do not accept arbitrary asset IDs, arbitrary Instances, or arbitrary paths from clients.
- Log suspicious impossible request patterns without punishing normal network jitter.

## 16. Performance and mobile quality

Design for the target phone from the start:
- Keep replicated storage limited to assets and modules needed on join.
- Reuse assets and effect templates.
- Clean temporary instances and connections.
- Avoid unnecessary per-frame loops.
- Limit active particle emitters, dynamic lights, and transparent overlapping layers.
- Profile client frame rate, memory, and server heartbeat.
- Test at several graphics quality levels and network conditions.
- Use instance streaming for larger worlds when compatible.
- Maintain a reduced-effects mode if necessary.

The target is consistent responsiveness, not maximum particle count.

## 17. Testing and release gates

A feature is not done until it passes:
1. Studio solo test.
2. Server + at least two client test.
3. Mobile touch test.
4. Low graphics / low-end device test.
5. Latency and packet-delay test.
6. Respawn and character-reset test.
7. Exploit-minded remote validation review.
8. Regression check for existing movement and combat.

The first playable milestone is not a public launch. It is a private test with one arena, one complete character, the M1 chain, Uppercut, Downslam, movement, and a training target.

## 18. Current repository audit — 2026-12-14

### Present in the repository
- Rojo project mapping.
- Shared movement and combat configuration.
- Server script that creates remotes, applies sprint speed, runs a basic spatial hit check, applies damage, and applies knockback.
- Client movement and FOV sprint feedback.
- Client attack input and an initial four-hit / aerial-finisher input attempt.

### Not implemented yet
- Published character animations.
- Animation marker-driven attack windows.
- Complete movement state machine.
- Block, dash, parry, guard break, hitstun, ragdoll, recovery.
- Moveset selection and signature abilities.
- Ultimate / awakening.
- Arena geometry, spawn flow, lobby, training dummy.
- Full HUD, cooldown UI, kill feed, settings.
- Audio library and reusable VFX library.
- Persistent data, matchmaking, party, leaderboards, analytics.

### Known technical work before calling combat stable
- The README was out of date and must match the actual repository state.
- Client-side combo prediction and server-side combo state can desynchronise if a request is rejected or delayed. Add server acknowledgements / authoritative combo state.
- Server currently checks that special attacks are airborne, but does not independently validate the exact jump-to-attack timing window. Add server-tracked jump timestamps.
- The current target query returns the first eligible model found; choose targets deterministically and add range / facing / line-of-sight rules.
- Hit detection is currently a single instant query rather than a timed animation-aligned hit window.
- The current feedback effect is a simple impact orb; it is a placeholder, not the final visual style.
- No Roblox Studio playtest has been completed. Repository presence is not proof of runtime correctness.

## 19. Recommended build order

### Phase A — Combat foundation and design contract
1. Keep the server-owned combat state and validated request architecture as the foundation.
2. Complete the design sheets for The Ordinary's normal kit and Ultimate kit before implementing move-specific logic.
3. Define the common ability state flow: Startup / Tell → Catch Attempt → Server Confirmation → Follow-up / Finisher → Recovery.
4. Define reusable server hit geometry for single-target contact, line / cone / arc, swept volume, projectile, radial area, ground field, and tether.
5. Add per-attack hit ledgers, target caps, falloff, interruption, cancellation, and miss recovery rules.
6. Add Studio debug visualisation for the exact server hit shapes and telegraphs.

### Phase B — The Ordinary: first complete character
1. Finalise the character identity, silhouette, movement language, strengths, and weaknesses.
2. Design four normal abilities with distinct gameplay purposes and counterplay.
3. Finalise the four Ultimate hit-confirm concepts and the separate activation animation.
4. Produce a connected animation storyboard for M1, aerial finishers, normal abilities, and Ultimate finishers.
5. Implement one ability at a time; validate each hit-confirm and area geometry on the server.
6. Integrate production VFX / SFX and tune camera feedback only after the move functions correctly.

### Phase C — First playable combat arena
1. Build the production-quality version of one compact arena using original art.
2. Add the final spawn / respawn flow and training space.
3. Test the complete first character in Studio with multiple clients.
4. Test the same moves with keyboard / mouse, controller, and touch controls.
5. Profile effects and input responsiveness on a baseline phone and low graphics settings.

### Phase D — Second character and launch systems
1. Design and implement the second character after The Ordinary is cohesive and stable.
2. Integrate the Early Access Gamepass with server-side ownership checks and clear purchase messaging.
3. Complete character selection, settings, emote wheel, cooldown UI, and saved last-used character.
4. Add persistent data only after the combat loop and respawn flow are stable.

### Phase E — Expansion
1. Duels, small-team modes, parties, private matches, and spectating.
2. Match history, leaderboards, moderation pathways, and analytics.
3. Additional arenas, characters, cosmetics, and live updates.

## 20. Definition of done

Supreme Battlegrounds is ready for a small public test only when:
- The first character has a complete, cohesive moveset.
- The combat loop is responsive and understandable on touch and keyboard.
- The server validates all meaningful combat outcomes.
- Effects and audio make hits readable without overwhelming the screen.
- The game runs acceptably on the agreed baseline phone.
- Respawn, score, and character selection work consistently.
- There are no known critical remote-validation or data-loss issues.
- A multi-client Studio test has passed.

## 21. Combat Core 0.2 implementation update — 2026-12-14

The following code changes have been committed to the repository:

- Client combo input is reconciled against server acknowledgements instead of independently deciding the authoritative combo count.
- The server tracks the time it observes the Humanoid enter the Jumping state.
- Uppercut and Downslam require three preceding M1 inputs and a new jump that occurred after the third M1 input.
- Uppercut and Downslam are validated against server-observed airborne state and configured timing windows.
- The client and server use workspace:GetServerTimeNow() for finisher timing comparisons.
- Combat remotes have a per-player request throttle, including malformed payloads.
- Target selection checks maximum range, forward-facing alignment, and line of sight; equal-score candidates receive a stable tie-break.

### Still not verified

- No Roblox Studio runtime test has been performed in this environment.
- Animation tracks, hit markers, attack startup/active/recovery windows, and final hit VFX/SFX remain unimplemented.
- The client still uses a simple placeholder impact orb.
- Target selection, floor-material timing, and impulse tuning must be checked with two or more Studio clients.
- The current sprint remote is a prototype and still needs state validation and mobile playtesting.

### Next acceptance gate

Follow docs/STUDIO_TEST_CHECKLIST.md. The combat core is not considered stable until the normal chain, aerial finishers, invalid-input rejection, line-of-sight checks, two-client replication, and touch controls pass in Studio.


## 22. Impact presentation pass

A first presentation pass has been added to the client:

- Normal hits create a compact impact pulse.
- Uppercut creates a short upward set of energy slashes.
- Downslam creates a low-part-count radial ground burst.
- The grounded fourth M1 receives a wider finishing flash.
- Confirmed hit feedback includes attacker and player-target identities.
- Impact effects are distance-culled on each client.
- Camera shake is limited to the attacker and player target, with separate normal/finisher tuning.
- Effect range and camera intensity/duration live in shared configuration.

This is deliberately a lightweight placeholder VFX pass, not the final art direction. It has not been measured in Studio or on a phone. Replace or refine it after profiling and after the reference-image art direction is available.


## 23. Animation integration scaffold

A reusable client animation loader has been added under src/client/Modules/AnimationController.lua.

- The shared Config now has empty slots for M1_1 through M1_4, Uppercut, and Downslam.
- When an animation ID is empty, the current prototype falls back to immediate server input, so the existing combat test path remains available.
- When an ID is present, the controller plays the animation and sends the attack request only when its configured Hit marker is reached.
- If an animation ends without a Hit marker, the client reports a warning instead of silently registering a hit at an arbitrary frame.
- Animation IDs are intentionally blank because no character animation assets have yet been authored and published in Roblox Studio.

See docs/ANIMATION_ASSET_GUIDE.md for the asset list and marker convention.


## 24. Studio greybox environment

A Studio-only test world has been added at src/server/World/StudioTestWorld.lua.

- It is only built when RunService:IsStudio() returns true; live servers do not create it.
- It creates a simple floor, perimeter barriers, low-cost orientation strips, a few pillars, and a dedicated spawn point.
- It creates a basic welded training dummy with a Humanoid and visible health label.
- The dummy is intended for initial hit detection, damage, and knockback checks, not as a final character model.
- This greybox is test infrastructure only. The production arena still needs original environmental art and a visual pass based on the user's supplied references.

The Bootstrap server script loads this module only in Studio.


## 25. Two-phase attack intent and hit resolution

Combat now uses two separate remotes:

1. CombatRequest — sent immediately when the player presses attack. The server validates combo order, cooldown, character state, and aerial finisher timing, then reserves one pending attack.
2. CombatHitRequest — sent at the animation Hit marker, or after a short prototype fallback when no animation asset is configured. The server consumes the pending attack once, revalidates the character, and performs target selection and damage.

Additional protections:
- Each input carries a monotonically increasing request ID.
- Server acknowledgements reconcile the locally predicted combo without allowing an older acknowledgement to overwrite a newer input.
- Pending hits are one-use and expire if no hit request arrives.
- Respawn resets pending server attacks while the client keeps request IDs monotonic, avoiding stale-response collisions.
- The Downslam effect position is resolved with a downward world ray that skips character models, so the burst can appear on the ground beneath the target.

This design keeps combo ordering tied to input order while allowing the contact moment to follow animation timing.


## 26. Defensive movement prototype

A first defensive movement layer has been added:

- Block is a hold action on F, controller L2, or the generated mobile BLOCK button.
- The server tracks each player's block state and prevents the blocking player from attacking.
- Frontal block checks the defender's facing direction toward the attacker and reduces damage and knockback.
- Attacks from behind are not covered by the frontal block.
- Dash is bound to Q, controller B, and the generated mobile DASH button.
- Dash direction is taken from the server-observed Humanoid.MoveDirection, falling back to character facing when stationary.
- Dash cooldown is checked on the server.
- The current block is damage mitigation, not a perfect parry or guard-break system. Those remain planned after playtesting and basic balance.
- Dash currently uses a server-applied impulse; distance and feel must be measured in Studio with actual network ownership and mobile input.


## 27. Session statistics and combat HUD

### Session statistics
- A server module creates the default Roblox leaderstats values KOs, Deaths, and Streak.
- Server-validated damage updates a short-lived creator tag on the target Humanoid.
- When a player dies, their Deaths count increases and their streak resets.
- If a valid player creator tag exists, that player's KO and Streak counts increase.
- These values are session-only. DataStore persistence is deliberately not enabled before the combat loop is stable.

### HUD
- A light, responsive ScreenGui displays health, match record, combo feedback, and block state.
- The layout moves health/status information into the upper-left safe area to avoid covering the standard mobile movement thumb zone.
- On touch devices, panel widths and text size are reduced.
- UI values are display-only; the server owns all combat and stat changes.
- The final HUD still needs a visual review on phone aspect ratios and safe-area layouts.


## 28. Input timing and guard polish

- Uppercut intent dispatch uses a small configurable delay after the local jump input to give the server time to observe the character's Jumping state before validating the immediate finisher.
- The server rechecks that the attacker is still airborne at the actual hit-marker request, not only when the attack intent was first accepted.
- The hit-marker resolution is cancelled if the attacker has entered block state before contact.
- The HUD hides Roblox's default health core UI so the custom health bar is the single health display.


## 29. Prototype 0.3 snapshot

The repository now has a first end-to-end code path for:
- M1 intent and marker/fallback hit resolution.
- Normal finisher, Uppercut, and Downslam.
- Directional block mitigation.
- Server-validated dash and short dash trail feedback.
- Sprint with camera FOV response.
- Session KOs, deaths, and streaks.
- Health / combo / guard / match stats HUD.
- Studio-only greybox and training dummy.

This remains a prototype implementation. It is not a finished Battlegrounds game, and no Studio runtime validation has been completed. Final ability kits, character designs, animations, sounds, production arena, progression, persistent data, match modes, and public release readiness remain open work.


## 30. Current product and UI decisions — 2026-12-14

These decisions supersede older generic recommendations in this document where they conflict:

- Product name: **Supreme Battlegrounds**. The repository slug remains unchanged.
- Platform goal: deliver a high-quality experience on both PC and mobile. Neither platform is a secondary afterthought; controls and layout should adapt to the device while preserving the same combat rules.
- No main menu at launch. Players enter the arena directly, retain their own Roblox avatar appearance on an R6 rig, and load their last-used moveset.
- Keep Roblox's default health UI. Do not add a duplicate custom health bar.
- Do not show persistent combo popups, KO notifications, large stat cards, or a large logo panel.
- Upper-right controls, in order: Character, Settings, Emote wheel.
- Four ability buttons sit in one horizontal row at the lower-right. The Ultimate meter sits immediately above them.
- Keep the centre of the screen clear and make mobile touch targets large enough without obscuring combat.
- Moveset quick panel, settings panel, and emote wheel are planned; their functional integrations are not complete.
- Normal M1 and regular abilities retain the normal third-person camera. No cinematic camera cuts for ordinary attacks.
- Cinematic camera framing is reserved for selected Ultimate-mode ability sequences / finishers, and must return control promptly.

## 31. The Ordinary — character and Ultimate design decisions

### Character identity and normal mode
- The Ordinary is the first free character and uses the carefree / absurd-power archetype.
- In normal mode the character looks ordinary and unremarkable: no persistent aura and no constant energy effects.
- The normal M1 chain deals standard damage. The character's exaggerated power is expressed through signature abilities, not inflated basic combo damage.
- Character name is still provisional; do not treat "The Ordinary" as the final in-game name.

### Ultimate activation versus Ultimate abilities

These are two separate animation systems and must not be conflated:

**Ultimate activation animation**
- This is only the short transition into Ultimate mode.
- It is a simple character animation (for example, a small gesture or head movement).
- It is not an attack and deals no damage.
- No cinematic camera sequence is used for activation.
- No aura is added as a persistent visual effect.

**Ultimate-mode abilities**
- After activation, show four selectable Ultimate ability choices.
- The player may use only one of the four. Once that ability is used, Ultimate ends and the character returns to normal mode; the other three choices become unavailable.
- Each ability must have its own distinct way to confirm / catch a target. They must not be four cosmetic variations of the same click-to-hit attack.
- A successful Ultimate ability uses its own attack animation and may use cinematic camera framing. The cinematic belongs to the ability / finisher, not to the activation animation.
- Use restrained environmental presentation such as dust, debris, ground response, and impact effects rather than giving The Ordinary a constant aura.
- Preserve clear gameplay feedback and counterplay. Do not trap every nearby player in a long, unskippable cinematic.

### Distinct hit-confirm concepts

The following three gameplay concepts are explicitly established:

1. **Chase and catch:** the player commits to a forward run / leap and must physically reach or catch the opponent. Movement, steering, spacing, and target evasion determine success.
2. **Aim and hit:** the player aims a shot and must align it with the opponent. A miss must remain a miss; aiming should provide readable feedback and a fair opportunity to evade.
3. **Counter timing:** the player enters a brief counter-ready state. The opponent must attack during the valid window for the counter to catch and trigger its unique finisher. If the opponent does not attack in time, the opportunity expires.

A fourth Ultimate ability slot is required by the four-choice interface, but its actual hit-confirm mechanic and move concept are **not yet approved**. Do not silently lock the earlier area-attack suggestion as final.

### Ultimate hit and area-effect rules

- A successful Ultimate catch / hit is intended to be a decisive one-hit knockout against its valid primary target, as previously specified.
- Whether a missed, blocked, interrupted, or countered Ultimate consumes the entire Ultimate state still needs a deliberate design decision.
- Area effects must be authored per move. An explosion, ground shockwave, or physical launch can affect nearby players even when another player was the primary target.
- Direct single-target contact attacks should not automatically become area attacks.
- For area moves, distinguish the primary target from nearby splash targets. Define the shape and radius / range, target cap, damage and knockback falloff, obstruction rules, and block interaction per move.
- A player must not receive repeated damage from the same attack instance unless the move explicitly defines multiple hits.
- The server must validate target selection, hit geometry, timing, and per-target hit-once rules. Client visuals and camera effects never decide damage.

## 32. Current roadmap position and next work

### Verified foundation

- Project mapping and Luau syntax checks are automated in GitHub Actions.
- Rojo successfully builds and uploads a Roblox place artifact.
- The repository contains prototype movement, M1 / aerial-finisher input, block, dash, sprint, session stats, HUD shell, and a Studio-only greybox / training dummy.
- This is a successful source/build pipeline milestone, **not** proof of a working in-Studio multiplayer game. Studio runtime and mobile tests remain pending.

### Current phase

The project has completed its first-character design draft and source-level prototype debugging pass. It is now moving from **combat-foundation prototype** into **server-authoritative ability implementation**, one move at a time:

1. Build the reusable ability state / cooldown / request-validation framework without disturbing the existing M1, block, dash, and sprint paths.
2. Implement **Passing By** as the first complete ability slice: tell, steerable rush, swept contact validation, hit confirmation, whiff recovery, block / evade response, and debug hitbox view.
3. Add the projectile validation path for **Loose Change**, including PC / controller / mobile aim input and miss handling.
4. Add the counter state and eligibility rules for **Not Now**.
5. Add the ground-plane area query, vertical tolerance, hit-once ledger, and splash falloff for **Just a Step**.
6. Extend the animation marker contract and build the animation storyboards for the normal and Ultimate moves.
7. Integrate cooldown UI and the selected-character data only after the abilities have server-side acceptance tests.
8. Build / art-direct the production arena and run multi-client Studio and touch-device tests.
9. Only after The Ordinary passes its acceptance gates, complete the second character and its Early Access Gamepass integration.

### Explicitly not complete

- Final character models, rigs, and published animation assets.
- Final normal and Ultimate ability kits.
- The fourth Ultimate hit-confirm mechanic.
- Production VFX and SFX.
- Fully integrated final HUD and functional panels.
- Production arena and full multiplayer / mobile playtests.
- Roblox Studio runtime acceptance testing.


## 33. Combat showcase review — 2026-12-14

A full visual review of the user-provided 5:30.5 reference video was completed using approximately half-second samples across the timeline. The time-coded observations and limitations are documented in [docs/REFERENCE_VIDEO_ANALYSIS.md](REFERENCE_VIDEO_ANALYSIS.md).

### Adopted lessons
- The identity of a move must be its gameplay interaction, not only its colour or particles.
- Distinct move families observed include close-contact routes, directional sweeps, projectile-style attacks, field / vortex catches, tether-like captures, launch routes, and ground-surface effects.
- A clear route has a readable anticipation / tell, catch attempt, confirmed result, follow-up, peak impact, and recovery.
- Most of the reference maintains third-person gameplay framing; close-ups are occasional emphasis. Supreme Battlegrounds keeps ordinary attacks in the normal camera and reserves cinematic framing for confirmed Ultimate finishers.
- Dust, debris, ground response, trails, and rings should reinforce the actual hit geometry.
- Large flashes and full-screen effects must be toned down enough to preserve combat visibility, especially on phones.

### Limits of the reference
The video does not establish exact inputs, frames, hitboxes, damage, cooldowns, defensive interactions, networking, or mobile performance. None of those values are copied or inferred. The video is a visual / interaction reference, not a technical specification.

## 34. Ability and combo design standard

Every character must have a distinct set of gameplay verbs. Two abilities are not considered different merely because they use different colours, sounds, or particle textures.

### Required move flow

For each ability, define the applicable stages:
1. **Tell / anticipation:** the attacker communicates intent; the opponent can read the threat.
2. **Catch attempt:** the player performs the specific interaction (approach, aim, counter, zone placement, tether connection, directional sweep, or another defined method).
3. **Server confirmation:** the server validates timing, range, facing, line of sight, character state, and the move's hit geometry.
4. **Follow-up:** the move's animation and target reaction continue only after a valid catch.
5. **Peak impact:** the main hit / area response occurs once, with the move's explicit damage and knockback rules.
6. **Recovery:** the attacker returns to a controllable state; misses and interruptions have defined recovery behaviour.

Not every move needs every stage, but every move must clearly define what counts as success and failure.

### Hit-confirm and area archetypes

The design catalogue may use:
- Direct contact / close-range catch.
- Chase / rush / leap catch.
- Aim / projectile hit.
- Reactive counter catch.
- Ground-zone / delayed-field catch.
- Tether / pull / sustained connection.
- Directional line, cone, arc, or swept-volume hit.
- Launch / aerial follow-up.
- Radial ground impact or persistent surface field.

A character's four normal abilities should not all use the same catch method. The selection should create tactical variety while preserving a coherent character identity.

### The Ordinary — four Ultimate slots

The following three hit-confirm concepts are established:
1. **Chase and catch:** movement, steering, spacing, and timing determine success.
2. **Aim and hit:** a reticle-supported shot must actually connect; a miss is a miss.
3. **Counter timing:** the opponent must attack during the valid counter window.

**Recommended fourth concept, pending user approval: Zone Catch.** The player marks a short-lived ground area; opponents inside the server-validated footprint when the catch resolves are captured for the unique finisher. This adds a field-control mechanic rather than another instant projectile. The visual should use a restrained ground ring, dust, and environmental response—not a persistent aura.

The tether / pull concept seen in the reference is a strong option for The Ordinary's normal kit or a future character. It should be treated as a sustained connection with range, line-of-sight, duration, and escape rules, not as an instant projectile.

The Ultimate activation remains a separate, non-damaging character animation with no cinematic camera and no aura. Each of the four Ultimate abilities has its own attack / finisher animation. Only one Ultimate ability may be used per activation; after use, the Ultimate state ends. The successful primary target receives the previously approved decisive one-hit knockout result. The miss / block / interruption cost still needs a deliberate final decision.

### One-shot route rule

A “one-shot combo” is designed as a high-impact route that must be earned through its opener / catch condition and follow-up. It must not be an unavoidable one-button elimination. The normal kit should remain balanced through startup visibility, evade / block / counter options, miss recovery, cooldown, and server-side validation. The previously approved one-hit knockout rule is specific to a successful The Ordinary Ultimate catch against its valid primary target.

### Per-move design sheet — mandatory fields

Before implementation, every move must document:
- Purpose, unique gameplay verb, range, and intended target count.
- PC, controller, and mobile input.
- Startup tell, active / catch window, follow-up, finisher, and recovery.
- Hit shape and target acquisition.
- Primary-target and nearby splash-target behaviour.
- Damage / displacement intent, falloff, target cap, and hit-once policy.
- Block, evade, interrupt, counter, line-of-sight, and obstruction rules.
- Miss, cancellation, and cooldown / Ultimate-consumption rules.
- Animation list and event-marker timeline.
- VFX, SFX, camera, and UI feedback.
- Server validation and exploit / latency considerations.
- Studio acceptance tests and low-end mobile readability checks.

## 35. Current next steps

The first-character design draft and source-level prototype debugging pass are complete. The project is now moving from combat-foundation prototype into ability implementation; the next work is a controlled, testable engineering phase, not a roster expansion:

1. Treat docs/CHARACTER_01_THE_ORDINARY.md as the proposed v1 design baseline; do not silently change its identity or move verbs during implementation.
2. Finalise the still-open Ultimate fourth catch choice and failure / consumption rules before Ultimate code begins.
3. Implement the reusable server-authoritative ability service.
4. Complete Passing By as the first end-to-end ability with Studio debug geometry and hit / miss / block / evade acceptance tests.
5. Implement Loose Change, Not Now, and Just a Step as separate, testable slices.
6. Extend animation markers and author original animation assets after the hit timing contract is stable.
7. Test the complete character with a training dummy, two Studio clients, mobile touch, and low graphics before starting the second character.



## 36. Character 01 design pass — The Ordinary — 2026-12-14

A full design draft is now documented in [docs/CHARACTER_01_THE_ORDINARY.md](CHARACTER_01_THE_ORDINARY.md).

### Identity direction
- The first reference character was identified by the user as Saitama. The adopted lesson is the contrast between an ordinary everyday appearance and unexpectedly powerful results.
- The Ordinary will be an original civilian-looking character, not a Saitama recreation. Do not copy the recognizable bald / yellow suit / red glove / cape combination, name, logos, signature moves, or exact animation routes.
- Proposed look: muted everyday clothing, ordinary proportions, natural hair, neutral expression, relaxed posture; no superhero costume, aura, glowing body parts, or persistent power particles.
- Normal M1 remains standard damage and ordinary third-person camera behaviour.

### Proposed normal kit v1
The four working concepts deliberately use four different gameplay verbs:
1. **Passing By:** short, steerable rush into a single-target shoulder contact; miss has a punishable recovery.
2. **Loose Change:** deliberate aim and a small projectile / debris flick; one target, no automatic explosion, and a real miss.
3. **Not Now:** short reactive counter against explicitly eligible direct attacks; can be baited and does not universally reflect every attack.
4. **Just a Step:** finite radial ground-plane pulse; nearby players can be affected, each target is processed once, and the displayed ground ring must match server hit geometry.

Names and tunable values remain draft labels until animation, balance, and Studio testing. These moves are proposals for review, not a claim that the code already implements them.

### Animation and implementation requirements
- Normal abilities use no cinematic camera; presentation is restrained and character-led.
- Expand the current single Hit animation marker contract with move-specific tell / catch / release / impact / recovery markers where needed.
- Implement a server-owned ability state, per-move hit geometry, projectile validation, counter windows, ground-plane area checks, and per-attack hit ledgers.
- Test each ability independently before connecting the full kit.

### Current phase update
The Ordinary's design v1 sheet exists. The first source-level debugging pass is complete and its CI checks pass. The next implementation gate is to build the reusable, server-authoritative ability framework and implement Passing By as the first end-to-end move. Do not claim the character is playable until animation assets, move logic, and Studio multiplayer / mobile acceptance tests pass.


## 37. First source-level debugging pass — 2026-12-14

The first character design pass was followed by a source-level debugging round. Changes and their limitations are recorded in [docs/TECHNICAL_AUDIT.md](TECHNICAL_AUDIT.md).

- Early animation hit markers are queued once when they arrive before the server's minimum accepted delay; they are no longer silently discarded.
- Player initialization is idempotent across PlayerAdded and the startup GetPlayers pass.
- Previous Humanoid StateChanged connections are disconnected, and the active character is rechecked after waiting for its Humanoid.
- Sprint FOV follows the current Workspace camera and reapplies after CurrentCamera replacement.
- A server-reported whiff now produces a light, non-damaging client cue.
- The Ordinary's prototype normal / aerial impact feedback has been changed from bright neon energy flashes to neutral dust-toned effects.

### Verification boundary

The latest automated workflow run (49393654895) passed Luau compilation, project JSON validation, client/server RemoteEvent checks, Rojo place build, and artifact upload. This does not replace Roblox Studio runtime, multi-client, or touch-device testing.


## 38. Critical design correction — player-selected roster and R6 — 2026-12-14

The Ordinary is **not** a universal default avatar. It is one character in the roster. Every player chooses and spawns their own character independently. Preserve the two-character launch plan: The Ordinary is free, and the second character is Early Access.

**R6 is now a hard project-wide requirement.** All playable models, NPCs, animation assets, locomotion, M1s, abilities, Ultimates, reactions, and emotes must use the standard six-part R6 rig. No R15-only animation assets or R15 body-joint assumptions are allowed.

### Counter readability correction

Not Now must visibly announce its counter state to opponents. It now requires:
- A clear R6-compatible ready pose: feet planted, centre lowered, shoulders turned toward the opponent, one forearm across the torso and the other hand open and visible.
- A restrained but unmistakable active-window cue on the guarding forearm / hand, visible to nearby opponents as well as the user (for example, a brief cool-white edge pulse / glint).
- A distinct pre-window tell and active-window state, with server-timed start / end markers. The visual cue must match the actual server counter window and must not be a client-only illusion.
- A baitable window and punishable miss recovery remain essential counterplay.

### Required plan changes
1. Establish R6 as the Studio experience avatar setting and verify it on spawned players. Runtime code must not assume it can safely convert an existing R15 rig into R6.
2. Define the roster data contract and selected-character persistence / server validation before implementing character-specific ability state.
3. Implement selected-character spawn and respawn with two test clients choosing different characters.
4. Audit the current prototype for R15-specific part / joint / animation assumptions before animation production.
5. Re-author animation guides and all future assets for R6 only.
6. Update the test checklist: R6 spawn, two players with different selected characters, respawn persistence, counter tell visible from opponent client, and mobile readability.

The current Rojo place build passing does **not** prove the experience is configured for R6 in Roblox Studio. The place's Avatar Type setting and actual spawned rig still require Studio verification.


## 39. Player-owned Roblox avatars and moveset selection — clarified 2026-12-15

This section supersedes earlier wording in this plan that described The Ordinary and the second option as selectable character models.

### Non-negotiable player identity rule
- Every player uses the Roblox avatar they personally designed and equipped on their Roblox account.
- Do not replace the player's appearance with The Ordinary, a second custom fighter model, or any other fixed body.
- The game uses the standard **R6** character rig. Roblox avatar appearance is loaded onto that R6 character; the R6 requirement does not mean all players share one avatar.
- R6 compatibility has limits. Test user-created outfits, accessories, body proportions, and scaling in Studio. Do not promise exact reproduction of appearance features that require R15-only body parts or joints.
- Each player has an independent moveset selection. Multiple players may choose the same moveset.

### What the selection UI actually selects
- The Character button is a **moveset picker**, not an avatar / body selector.
- Launch option 1: **The Ordinary** — free moveset.
- Launch option 2: second moveset — Early Access Gamepass.
- Selecting an option changes the player's four abilities, Ultimate kit, move animations / effects, and combat identity. It does not change their Roblox avatar, clothes, accessories, face, or body into a different character model.
- The server validates the selected moveset and Gamepass entitlement. Clients cannot submit arbitrary move IDs, animation IDs, or locked movesets.
- The selected moveset is stored independently from the Roblox avatar appearance and restored on respawn / rejoin when persistence is implemented.

### Correct engineering path
1. Keep Roblox's normal player-character appearance loading; set the experience Avatar Type to R6 in Studio and verify `Humanoid.RigType == Enum.HumanoidRigType.R6`.
2. Do not build a custom character replacement / morph pipeline for roster selection.
3. Add a server-owned `SelectedMoveset` player attribute or session record with an allowlisted moveset ID.
4. Bind combat ability requests to the server-validated selected moveset; resolve ability definitions from server-owned configuration.
5. Apply a moveset change at the next safe respawn without replacing the player's avatar model.
6. Test two or more clients with visibly different Roblox avatars and different movesets; verify both avatar appearances remain unchanged through selection and respawn.
7. Test R6 appearance compatibility with varied user avatars, accessories, and clothing before approving production.

### Next implementation priority
The next foundation task is the **server-authoritative moveset selection layer over the existing Roblox avatar spawn**, not custom character spawning. After this is in place, connect the visible counter tell / active cue to its server-authoritative state, then continue with the reusable ability framework and Passing By.
