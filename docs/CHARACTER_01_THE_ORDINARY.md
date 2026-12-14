# Character 01 — The Ordinary

**Document status:** Design draft v1 — proposed moves and values require Studio tuning  
**Role:** Launch moveset 01 / free — selected by the player; does not replace the player's Roblox avatar  
**Archetype:** Carefree, understated, overwhelming physical power  
**Design promise:** Looks like an ordinary person. Never announces power with a permanent aura. The result of a small, casual action is what surprises the opponent.

## 1. Core identity

**Avatar rule:** Every player keeps the Roblox avatar they personally created and equipped on their Roblox account. The game must not replace that appearance with a fixed custom character model. The Ordinary is a selectable **moveset / fighting style**, not a separate body or avatar. The second Early Access option is also a moveset unlock, not an avatar replacement. Players choose independently; multiple players may use the same moveset.

**Rig standard:** The entire experience uses **R6**. The player's own Roblox avatar appearance is loaded onto the standard six-part R6 character rig. All locomotion, hit reactions, M1s, abilities, Ultimate animations, emotes, and NPC test dummies must be authored and validated for R6. Do not create R15-only animation assets or assume R15 body parts / Motor6D joints. Preserve the player's Roblox appearance as far as the R6 avatar system supports it; R15-only body proportions, layered clothing, and accessories may have compatibility limits and must be checked in Studio. The selected moveset changes abilities and combat presentation, never the player's chosen avatar identity.

The first showcased character in the user-provided reference was identified by the user as Saitama. The useful inspiration is the contrast: an unremarkable everyday appearance paired with effortless, disproportionate impact.

**Supreme Battlegrounds must not reproduce Saitama's protected character design or signature presentation.** Do not use his name, bald head + yellow suit + red gloves / boots + cape combination, logos, signature moves, or copied animation routes. The reference informs the broad contrast only.

### Proposed visual direction

- Everyday civilian silhouette and proportions; no superhero body armour or exaggerated costume silhouette.
- Plain, slightly loose charcoal / stone-grey zip hoodie or crew-neck top.
- Muted off-white or faded neutral undershirt.
- Simple dark navy / slate trousers and ordinary low-profile sneakers.
- Natural short, slightly untidy hair; ordinary face and relaxed, almost neutral expression.
- No emblem, cape, mask, glowing eyes, floating particles, shoulder aura, or persistent energy effect.
- No distinctive costume accessory that becomes the character's visual trademark.
- Idle posture is relaxed and unceremonious. Movement should look economical: few unnecessary flourishes, compact steps, shoulders relaxed.

The palette is deliberately quiet: charcoal, faded grey, muted navy, and natural skin / hair tones. Use silhouette, timing, and environmental response—not bright costume colours—to make the character recognisable.

### Animation personality

- Idle: relaxed weight shift, hands resting naturally; no battle pose.
- Walk / run: ordinary human gait, not a superhero sprint pose.
- M1: clear, compact punches and a kick; no cinematic shots or large energy trails.
- Reactions: understated but readable. Opponent reactions may be stronger than the attacker's motion.
- Ability motion: the character often performs a small action while the target / environment communicates the impact.

## 2. Combat identity and balance boundaries

- Normal M1 is standard damage. It must not become a one-shot attack.
- Preserve the current four-hit grammar: punch → kick → punch → punch / grounded finisher.
- Existing Config damage values are prototype baselines only. Do not call them balanced until comparative multi-client tests exist.
- The character's special abilities can have unusual impact, but every one must expose a tell, a catch condition, a counterplay path, and a miss / recovery state.
- No cinematic camera cuts for normal M1 or the four normal abilities.
- A successful confirmed normal ability can use a brief, restrained impact shake for the attacker / affected player only. Never take away the player's normal camera control.
- No passive aura, looping power VFX, or constant screen effect at any time in normal mode.
- The four abilities must use different interaction verbs: **rush contact, aimed projectile, reactive counter, and ground-zone area catch**.

## 3. Normal ability kit — proposed v1

The move names below are working labels, not final marketing names. Damage, frame windows, ranges, cooldowns, and target caps are tunable design placeholders until Roblox Studio tests.

### Ability 1 — “Passing By” (working title)

**Gameplay verb:** Rush / physical contact catch  
**Purpose:** Close a short gap and catch one opponent through movement and steering—not through an invisible auto-target.

**Sequence**
1. Tell: the character casually shifts weight and takes one preparatory step.
2. Catch attempt: the character runs forward in a short, committed burst. The player can make limited steering corrections; it is not a full homing lock.
3. Confirm: server checks a narrow forward capsule / swept volume, range, facing, target state, and obstruction.
4. Follow-up: on a valid contact, the character bumps the target with a shoulder and sends them a short distance away.
5. Recovery: the character takes a brief step to regain stance.

**Rules**
- One primary target only.
- Side-step / dash can evade the line. A frontal block can reduce the hit and stop the strongest displacement.
- If it misses, the character continues a little past the intended contact point and has a punishable recovery.
- No cinematic camera. Use a soft shoe-scrape and a compact dust puff at contact.
- Do not allow the server to silently snap the character to a target.

**Animation needs:** PrepStep, Rush, ContactShoulder, MissRecovery. Markers: Tell, CatchStart, CatchEnd, Hit, Recover.

### Ability 2 — “Loose Change” (working title)

**Gameplay verb:** Aim / single projectile hit  
**Purpose:** Give the character one deliberate ranged option without changing the character into an energy-beam fighter.

**Sequence**
1. Tell: the character makes a small finger-flick preparation.
2. Aim: the player briefly aligns a reticle / direction.
3. Fire: the character flicks a small coin from a pocket; it travels along the selected direction with a short, restrained motion trail.
4. Confirm: the server simulates / validates the projectile and registers the first valid target hit once.
5. Recovery: the character returns to a relaxed stance.

**Rules**
- One projectile, one valid primary target; no automatic area explosion.
- A miss remains a miss. The projectile does not curve into a target.
- Opponents can move out of its path; block can mitigate a frontal hit where appropriate.
- PC uses mouse aim, controller uses right-stick aim, and mobile uses press-and-drag aim with a clear release-to-fire gesture.
- The projectile must be visually readable but small: no large glowing orb, no persistent trail, and no aura.
- Choose the final projectile prop only after environment / animation review. A plain coin is the current direction; it must be large / contrasted enough to read on a phone without becoming a glowing energy orb.

**Animation needs:** FlickPrep, FlickRelease, Recovery. Markers: Tell, ProjectileRelease, Recover.

### Ability 3 — “Not Now” (working title)

**Gameplay verb:** Reactive counter  
**Purpose:** Reward reading the opponent rather than pressing the ability at any time.

**Sequence**
1. Tell: the character goes still and slightly shifts their upper body, hands loose rather than in a dramatic guard pose.
2. Counter window: for a short, clearly tuned interval, a qualifying direct attack can be caught.
3. Confirm: the server checks that an eligible opponent attack actually connected with the counter window.
4. Counter response: the character slips just off-line and gives a short palm / shoulder check that pushes the attacker away.
5. Recovery: both players return to regular control after a short, tested reaction.

**Rules**
- The counter's ready pose and active visual cue are mandatory gameplay telegraphs, not optional polish. Opponents must be able to recognise that a counter is active and choose to bait it or disengage.
- It is not a universal reflect. Define eligible attack types explicitly.
- Recommended first pass: direct melee attacks can trigger it; large area attacks, lingering ground fields, and ordinary projectiles do not trigger it unless a move explicitly says otherwise.
- The opponent can bait the counter by delaying, feinting, or using a non-qualifying attack.
- If nobody attacks during the window, it expires and the user enters a short miss recovery.
- No cinematic camera and no invulnerability beyond the exact server-validated counter window.

**Animation needs:** CounterReady, CounterSlip, CounterContact, CounterMiss. Markers: CounterStart, CounterEnd, CounterCatch, Hit, Recover.

### Ability 4 — “Just a Step” (working title)

**Gameplay verb:** Ground-zone / radial area catch  
**Purpose:** A small foot movement produces a readable ground response that can affect several nearby players.

**Sequence**
1. Tell: the character raises a heel slightly and makes a compact downward step.
2. Telegraph: a small ground disturbance / dust ring shows the area about to be affected.
3. Resolve: a server-validated low ground pulse expands through the defined radius.
4. Impact: each eligible player inside the area is processed once, with the primary / closest target and nearby splash targets resolved under the move's explicit rules.
5. Recovery: dust settles and the character returns to idle.

**Rules**
- Use a radial ground-plane hit shape with a finite radius—not an infinite sphere through walls or vertical levels.
- Define the affected floor level / vertical tolerance so a player far above or below the ground is not hit just because their horizontal coordinates overlap.
- Every player is hit at most once by this attack instance.
- The centre / intended target may receive the full designed displacement; outer splash targets receive a separately tuned reduced result.
- Blocking should mitigate the pulse according to facing and the move's ground-impact rule. A clear jump / evade response should exist.
- The expanding dust ring must match the actual server hit radius. Do not display a larger fake hitbox.
- No cinematic camera. Use dust, small debris, and restrained floor marks; no persistent cracks or aura.

**Animation needs:** StepTell, HeelImpact, ReturnToIdle. Markers: Tell, Impact, AreaResolve, Recover.

## 4. Ability contrast matrix

| Move | Catch method | Target shape | Best player skill | Main counterplay |
|---|---|---|---|---|
| Passing By | Rush into contact | Forward swept capsule | Spacing and steering | Side-step, dash, frontal block |
| Loose Change | Aim and projectile | Thin projectile path | Aim and release timing | Move out of path, block |
| Not Now | Opponent-triggered counter | Timed reactive window | Reading attack timing | Bait, delay, use non-qualifying move |
| Just a Step | Ground-zone pulse | Finite radial ground disc | Positioning and timing | Jump, leave the ring, block as defined |

These are intentionally different interactions. Different colours or particle effects alone do not count as different mechanics.

## 5. Ultimate — separate system

Ultimate activation and Ultimate attacks are different animation systems.

### Activation
- A short, non-damaging character animation; proposed gesture: a small head movement / almost indifferent nod.
- No cinematic camera, no attack hitbox, no damage, and no persistent aura.
- The four Ultimate choices become available after activation.

### Four Ultimate choices
1. **Chase and catch:** player runs / leaps and must physically reach the opponent.
2. **Aim and hit:** player aims and must land a real shot; a miss remains a miss.
3. **Counter timing:** an opponent must attack during the valid counter window.
4. **Zone Catch — recommended, pending final approval:** opponents inside a short-lived, telegraphed ground area are caught when it resolves.

Each Ultimate choice needs its own attack animation and unique finisher presentation. The cinematic camera belongs only to the selected, successfully confirmed Ultimate attack—not to activation. Only one of the four may be used; after use, Ultimate ends. The approved successful primary-target result is a decisive one-hit knockout.

The cost of a missed, blocked, or interrupted Ultimate attempt is not locked yet. It must be specified before implementation. Avoid long unskippable scenes that pull every nearby player into one shared cutscene.

## 6. Visual effects, sound, and camera

### Normal mode
- No aura, no ambient energy particles, no glowing body parts, and no constant animation loop suggesting power.
- M1 effects are compact contact feedback, not energy slashes.
- Prefer shoe scuff, cloth movement, a dry impact, dust, and small environmental response.
- Use restrained camera impulse only after a confirmed hit, and only for directly involved players.
- A missed attack gets a much lighter whoosh / recovery cue.

### Ultimate mode
- The activation itself remains understated.
- The selected attack may create stronger environmental response: dust lift, debris, ground deformation / cracks, and a decisive impact cue.
- Do not use a persistent aura for this character.
- Keep target silhouettes and escape cues visible on phone screens.

### Sound palette
- Ordinary footsteps, cloth shifts, shoe scrape, short air-swish, dry palm / body impact, pebble flick, low ground thump.
- Avoid a continuous power hum or a large magical charging sound.
- Reserve the strongest layered impact for the confirmed Ultimate finisher.

## 7. Animation and implementation handoff

### R6 production rule

- R6 is the only supported character rig for the experience.
- Build all animation assets on the standard R6 six-part rig and verify shoulder / hip / neck movement limits.
- Do not rely on R15-only limb segments, waist joints, fingers, or layered body-part animation.
- Keep every ability silhouette readable with R6's simpler body articulation; use pose, timing, root movement, and external VFX to communicate intent.
- Counter telegraph must be readable from the opponent's third-person camera and at mobile screen scale.
- The character-selection service must spawn a selected R6 character model, not replace all players with The Ordinary.

### Core animations
- Idle, Walk, Run, Jump, Fall, Land.
- M1_1 through M1_4.
- Uppercut and Downslam.
- Light / heavy hit, knockback, knockdown, get-up.
- Block, block reaction, dash directions.
- PassingBy prep / rush / contact / miss.
- LooseChange prep / release / recovery.
- NotNow ready / catch / miss.
- JustAStep tell / impact / recovery.
- UltimateActivate.
- Four distinct Ultimate attack / finisher sets.

### Event marker contract

The current animation scaffold listens for a single Hit marker. The production ability system should extend this with explicit markers where needed:
- Tell
- CatchStart / CatchEnd
- ProjectileRelease
- CounterStart / CounterEnd
- Impact / AreaResolve
- Recover

Markers schedule presentation and hit attempts only. The server independently validates requests, timing windows, hit geometry, target state, and hit-once rules. A client marker is never proof that a target was hit.

### Required implementation modules

- Ability configuration per character and move.
- Server-owned ability state / cooldown service.
- Swept contact / capsule validation for rushes.
- Server-owned projectile or validated projectile simulation.
- Counter eligibility and timing validation.
- Radial ground-plane query with vertical tolerance and obstruction policy.
- Per-attack target ledger to prevent duplicate damage.
- Client presentation layer for animation, VFX, SFX, UI, and restrained camera feedback.
- Studio-only debug drawing that displays the exact server hit shape and timing window.

## 8. Definition of ready for implementation

Do not implement the four abilities as one large unreviewed script. Each move must pass the following design checks first:
- Its interaction is mechanically different from the other three.
- Tell, success, failure, counterplay, and recovery are documented.
- PC, controller, and mobile input are all feasible.
- Primary and splash target rules are explicit.
- Server hit geometry matches the telegraph.
- The move has an animation storyboard and marker timeline.
- It has a Studio test case for hit, miss, block / evade, respawn, and two-player replication.
- Effects remain readable at low graphics quality on a phone.

**Current status:** design v1 completed as a proposal. It is not code-complete, animation-complete, balanced, or Studio-verified.
