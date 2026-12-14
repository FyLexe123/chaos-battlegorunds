# SUPREME BATTLEGROUNDS — Master Game Design & Technical Plan

Version: 0.1 planning baseline  
Platform: Roblox  
Primary target: mobile first, with keyboard/mouse and controller support  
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
1. Player joins a compact lobby or enters the active arena.
2. Player selects an available character.
3. Player spawns with a short, visible spawn-protection window.
4. Player fights in a free-for-all arena.
5. The game records eliminations, assists, deaths, and streaks.
6. Player respawns and can re-enter quickly.
7. Player can practice in a separate training space and change characters between lives or at a safe selection point.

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
- Startup, active, and recovery timings.
- Cooldown.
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
- A short activation animation with controlled camera emphasis.
- Temporary character transformation or power-up presentation.
- A distinct temporary moveset.
- A defined duration and end state.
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
- Ultimate activation and aura.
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

### Core HUD
- Health.
- Character name / portrait.
- Ability buttons and cooldowns.
- Ultimate meter.
- Combo or hit-confirm cue where useful.
- Kill feed and score display.
- Match / arena status.
- Settings and control help.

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
- Daily/weekly challenges only if they are lightweight and fair.
- Match stats and personal records.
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
- Character selection and signature abilities.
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

### Phase A — Combat foundation
1. Refactor combat into server-owned state and validated requests.
2. Add authoritative combo acknowledgements.
3. Add server-tracked jump timing for Uppercut and Downslam.
4. Make hit selection deterministic.
5. Add a training dummy and visible debug hitbox mode for Studio only.
6. Test two clients and mobile inputs.

### Phase B — First character feel
1. Create the first original character.
2. Produce the full movement and M1 animation set.
3. Add Uppercut and Downslam animations.
4. Connect animation markers to hit windows, VFX, and SFX.
5. Tune hitstun, knockback, recovery, and camera impulses.

### Phase C — Playable arena
1. Build one compact arena.
2. Add spawns, respawn flow, scoreboard, and kill feed.
3. Add a training room.
4. Run mobile performance and multiplayer tests.

### Phase D — Character identity
1. Add four signature abilities for the first character.
2. Add cooldown UI and counterplay.
3. Add ultimate / awakening.
4. Balance and test before creating a second character.

### Phase E — Game-wide systems
1. Character select and progression.
2. Data saving.
3. Duels, parties, private matches, and spectating.
4. Analytics and moderation tools.
5. Additional arenas, characters, cosmetics, and live updates.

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
- No main menu at launch. Players enter the arena directly and spawn as their last-used character.
- Keep Roblox's default health UI. Do not add a duplicate custom health bar.
- Do not show persistent combo popups, KO notifications, large stat cards, or a large logo panel.
- Upper-right controls, in order: Character, Settings, Emote wheel.
- Four ability buttons sit in one horizontal row at the lower-right. The Ultimate meter sits immediately above them.
- Keep the centre of the screen clear and make mobile touch targets large enough without obscuring combat.
- Character quick panel, settings panel, and emote wheel are planned; their functional integrations are not complete.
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

The project is between **combat-foundation prototype** and **first-character production**. The next work should be design-led and then implemented in small, testable slices:

1. Reconcile the HUD prototype with the accepted minimal HUD decisions in Section 30.
2. Complete The Ordinary's character sheet and normal-mode moveset.
3. Design all four normal signature abilities, including distinct purpose, hit-confirm, counterplay, animation, VFX, SFX, cooldown, and server validation.
4. Fully design the four Ultimate ability concepts. Three hit-confirm concepts are established in Section 31; the fourth remains open.
5. Specify Ultimate activation separately from the four Ultimate attack / finisher animations.
6. Implement and test the first complete character, including server-authoritative direct-hit and per-move area-hit handling.
7. Build and art-direct the production arena, then perform multi-client Studio and touch-device tests.
8. Only after the first character is cohesive and stable, complete the second character and its Early Access Gamepass integration.

### Explicitly not complete

- Final character models, rigs, and published animation assets.
- Final normal and Ultimate ability kits.
- The fourth Ultimate hit-confirm mechanic.
- Production VFX and SFX.
- Fully integrated final HUD and functional panels.
- Production arena and full multiplayer / mobile playtests.
- Roblox Studio runtime acceptance testing.

