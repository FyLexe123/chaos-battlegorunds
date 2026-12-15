# Supreme Battlegrounds — Development Roadmap

> Status: Phase 0/1/2 acceptance gates remain open; isolated Phase 3 movement package prepared for Studio and real-device verification  
> Project baseline: Vanilla Roblox R6 place  
> Last reviewed: 2026-12-15  
> Rule: Do not start the next phase until the current phase's exit criteria are met.

## 1. Product definition

Supreme Battlegrounds is a Roblox battlegrounds experience designed for both desktop and mobile. The target is responsive, readable, satisfying combat with original movesets, polished animation and effects, and reliable multiplayer behavior.

### Non-negotiable constraints

- Every player uses their own Roblox account avatar. The game must not replace it with a custom character body or morph.
- The experience uses R6. Configure **Avatar Settings → R6 Only** in Studio; do not pretend a script can safely convert every arbitrary R15 avatar at runtime.
- Set **Movement → Animation Packs → Standard R6** for consistent baseline movement.
- Keep `StarterPlayer.LoadCharacterAppearance = true`.
- A moveset changes abilities, animations, effects, and Ultimate kit only. It does not change the player's avatar identity or appearance.
- Launch movesets: **The Ordinary** (free) and one **Early Access** moveset (Game Pass). Multiple players may use the same moveset.
- Normal M1 attacks and ordinary abilities do not use cinematic camera cuts. Reserve cinematic camera language for the selected Ultimate finisher, not the Ultimate activation animation.
- Design for touch and keyboard/controller from the start, not as a late port.
- Server is authoritative for damage, cooldowns, hit validation, unlock checks, Ultimate state, and other competitive game state.
- Keep the Roblox native health UI and standard platform behavior unless a later approved design decision changes this.
- Never claim a feature is Studio-tested merely because static checks or GitHub Actions pass.

## 2. Development method

Use small, reviewable milestones. Each milestone must include:
1. A written scope and explicit non-goals.
2. A small implementation.
3. Static validation / automated checks where possible.
4. A manual Studio test checklist.
5. A recorded result: Pass, Fail, or Blocked.
6. A commit that leaves the repository in a known state.

A phase is complete only when its exit criteria are satisfied. A CI pass proves only the checks that CI actually ran; it does not prove Roblox Studio runtime behavior, avatar compatibility, mobile feel, or multiplayer correctness.

### Change safety

- Keep the vanilla baseline recoverable.
- Make one coherent system change per commit.
- Avoid mixing combat, UI, monetization, map art, and unrelated refactors in one change.
- Prefer small modules with clear ownership over one giant script.
- Do not add assets or free models without checking their contents, scripts, permissions, and licensing.
- Keep secrets and private credentials out of the repository.
- Keep a change log / technical audit current when architecture or behavior changes.

## 3. Phases and exit criteria

### Phase 0 — Vanilla R6 baseline acceptance

**Goal:** Prove that the place behaves like a normal Roblox experience before custom gameplay is introduced.

Scope:
- One simple Baseplate and one neutral SpawnLocation.
- Player's own Roblox avatar appearance.
- R6-only rig configured in Studio.
- Standard R6 animation pack.
- Default movement, jump, camera, mobile controls, and native Roblox UI.
- No custom combat, HUD, dash, sprint, dummy, or arena systems active.

Tests:
- Join and respawn.
- Confirm `Humanoid.RigType == R6`.
- Confirm the avatar's equipped appearance loads.
- Walk, jump, camera rotation, and reset.
- Test touch controls on a real phone.
- Test at least two clients and confirm both avatars load independently.
- Try a few different avatar accessory/clothing combinations.

Exit criteria:
- No unexpected custom behavior.
- No avatar replacement.
- R6 confirmed in Studio, not inferred from project files.
- Baseline checklist recorded as passed.

**Current state:** Project files describe this baseline; the latest GitHub syntax/validation workflow passed. Studio runtime and actual R6/avatar tests remain unverified until Studio playtesting is possible. Phase 0 is therefore **Blocked / Not tested**, not complete.

### Phase 1 — Technical foundation

**Goal:** Establish a clean, scalable project structure before combat complexity.

Scope:
- Define client/server/shared responsibilities.
- Establish naming, module boundaries, configuration conventions, and lifecycle cleanup.
- Define typed/validated remote contracts.
- Add a consistent logging and error-reporting approach.
- Add automated project validation and Luau syntax checks.
- Document how to build/sync the Rojo project and open it in Studio.

Tests:
- Project validation catches missing or incorrectly mounted scripts.
- No duplicate service initialization.
- Player join/leave and character respawn do not leak connections.
- Invalid remote payloads are rejected safely.

Exit criteria:
- Architecture document matches the actual project tree.
- Every remote has an owner, purpose, payload schema, and server validation policy.
- Clean CI run.

### Phase 2 — Arena greybox and player flow

**Goal:** Build a functional, readable arena before visual polish.

Scope:
- One compact, clearly bounded battleground.
- Spawn points with fair spacing and no immediate spawn trapping.
- Simple geometry, collision, sightlines, and clear navigation.
- No decorative clutter that obstructs combat.
- Keep the plain baseline as a fallback place/version.

Tests:
- Players spawn safely and do not overlap.
- No obvious stuck spots, accidental falls, or unintended collision.
- Players can find one another and understand the arena boundaries.
- Mobile and desktop camera/navigation remain usable.

Exit criteria:
- Multi-client movement around the entire greybox works.
- Spawn and respawn checks pass.
- Arena dimensions and spawn rules are documented.

**Current state:** The arena specification, isolated builder, dedicated test place, geometry/safety validator, and CI artifacts are implemented. The latest successful verification is [run 49552659875](https://github.com/FyLexe123/chaos-battlegorunds/actions/runs/49552659875). Formal Phase 2 acceptance remains **Blocked / Not tested** because Studio multi-client movement, spawn distribution, R6 avatar compatibility, and real-phone navigation have not been exercised. Phase 0 and Phase 1 acceptance are also still open; this test map does not bypass those gates.

### Phase 3 — Character and movement foundation

**Goal:** Make the player's own R6 avatar feel consistent and responsive.

Scope:
- Preserve the player's avatar and appearance.
- Define movement state ownership and animation priorities.
- Add only the movement behavior that the combat design actually requires.
- Avoid stacking multiple scripts that compete over Humanoid state or animation.
- Keep platform input separate from gameplay rules.

Tests:
- R6 avatars with varied accessories/clothing.
- Respawn during movement.
- Keyboard and touch input.
- Animation interruption and recovery.
- Latency and two-client observation.

Exit criteria:
- No persistent stuck states or broken default movement.
- Animation priorities and state transitions documented.
- Touch and keyboard controls both pass.

**Current state:** An isolated Phase 3 movement test package is prepared with server-owned accepted Sprint state, cross-platform Input Action bindings, player-avatar preservation, respawn/death cleanup, dedicated Rojo test place, and CI validation. The main vanilla place remains unchanged. R6 appearance, keyboard/gamepad/touch behavior, two-client observation, and real-phone navigation remain **Blocked / Not tested**. Phase 0, Phase 1, and Phase 2 gates are still open; this package does not bypass them.

### Phase 4 — Combat foundation (no moveset abilities yet)

**Goal:** Build and validate the shared combat rules before adding flashy content.

Scope:
- Server-authoritative combat state.
- M1 input and combo timing.
- Hitbox/hit validation and target filtering.
- Damage, hitstun, knockback, block, and recovery rules as approved by the combat design.
- Cooldowns and per-player rate limits.
- Clear separation between gameplay outcomes and client-side presentation.

Tests:
- Attacker and defender see consistent results.
- One attack cannot damage the same target repeatedly from one hit window unless explicitly intended.
- Invalid range, timing, state, and malformed requests are rejected.
- Death, respawn, leaving, and interrupted animations clean up combat state.
- Multi-client latency tests.

Exit criteria:
- Repeatable combat results in multi-client Studio tests.
- Server owns damage and combat decisions.
- No critical combat errors in logs.

### Phase 5 — Defensive and combo systems

**Goal:** Add the shared defensive interactions and combo rules.

Scope:
- Blocking and its facing/eligibility rules.
- Counter state and readable telegraph.
- Combo enders and approved knockdown/launch behavior.
- Priority rules when actions overlap.
- Explicit interruption and recovery behavior.

Tests:
- Block from front/back and at state boundaries.
- Counter timing, baiting, and expiration.
- Simultaneous attacks and trade rules.
- Repeated remote requests and invalid state transitions.
- Replication clarity for both players and observers.

Exit criteria:
- Every interaction has a written state-transition table.
- No ambiguous priority cases remain.
- Server and client presentation stay synchronized.

### Phase 6 — Moveset framework

**Goal:** Make movesets data-driven and independently selectable per player.

Scope:
- Moveset identity and selection.
- Ability slot definitions and per-moveset animation/effect references.
- Unlock/ownership checks on the server.
- Default to The Ordinary when no valid selection exists.
- Selection must never replace the avatar model.
- Multiple players may choose the same moveset.

Tests:
- Two clients choose different movesets.
- Two clients choose the same moveset.
- Respawn and rejoin preserve the intended selection according to the eventual save policy.
- Unauthorized Early Access selection is rejected by the server.
- Missing/invalid moveset data falls back safely.

Exit criteria:
- Moveset is demonstrably separate from avatar appearance.
- No character morphing or avatar replacement.
- Selection and ownership rules are documented.

### Phase 7 — The Ordinary moveset

**Goal:** Deliver the first complete, polished free moveset.

Scope:
- Four approved abilities:
  1. Passing By — short steerable rush/shoulder bump.
  2. Loose Change — aimed coin projectile.
  3. Not Now — readable counter stance and active window.
  4. Just a Step — stomp with an area effect.
- Distinct animation and sound identity.
- Dust/environment effects; no persistent aura.
- Ordinary M1 remains standard and readable.
- Normal attacks and abilities do not use cinematic camera cuts.

Tests:
- Each ability: startup, active, recovery, cooldown, interruption, and invalid-state behavior.
- Projectile ownership, direction, range, and hit result.
- Counter cue is visible to opponents and accurately matches the server window.
- Area effect checks all eligible nearby players, not only the primary target.
- Per-target hit limits, distance checks, and damage falloff behave as specified.
- Performance with several players and simultaneous effects.

Exit criteria:
- All four abilities pass their individual test matrix.
- The moveset is usable on touch and keyboard.
- Effects communicate gameplay without obscuring targets.

### Phase 8 — Ultimate system

**Goal:** Implement Ultimate as a controlled state and a memorable finisher system.

Scope:
- Server-owned Ultimate charge and activation eligibility.
- Separate activation animation from the selected finisher.
- Activation animation is not itself an attack and is not a cinematic camera sequence.
- The chosen finisher may use a longer, original cinematic sequence.
- Four distinct finisher concepts, with clear catch/connection rules.
- One-use, one-hit knockout behavior only when the finisher validly connects; Ultimate ends after use.
- Short, respectful camera control with a skip/fast-exit policy to avoid trapping players in long cutscenes.

Tests:
- Charge cannot be forged by the client.
- Activation cannot occur while invalid, dead, or already in a conflicting state.
- Finisher hit/catch validation is server-side.
- Miss, interruption, target leaving, and respawn cases.
- Nearby players and observers see consistent effects.
- Camera returns correctly on every exit path.
- Effects and camera remain usable on mobile.

Exit criteria:
- All four finishers have separate test cases.
- No permanent camera lock or stuck Ultimate state.
- Ultimate cannot be reused after its valid one-time use until the defined re-charge rule allows it.

### Phase 9 — Cross-platform UI and feedback

**Goal:** Add a restrained, readable interface after the underlying systems are stable.

Scope:
- Keep native Roblox health UI.
- Upper-right: Moveset, Settings, Emote entry points.
- Lower-right: four ability buttons sized for touch.
- Ultimate charge indicator above abilities.
- Context-sensitive keyboard hints.
- Safe-area-aware layout and responsive scaling.
- No unnecessary combo popups, KO notices, or large persistent branding.

Tests:
- Multiple phone aspect ratios and screen sizes.
- Touch targets do not overlap Roblox controls.
- Keyboard/controller mapping is clear.
- UI reflects server-confirmed cooldowns, selection, and Ultimate state.
- UI remains legible without hiding opponents.

Exit criteria:
- Touch and desktop interaction pass.
- UI remains clear at different resolutions and safe areas.
- No client-only UI state can grant gameplay advantages.

### Phase 10 — Early Access moveset and Game Pass

**Goal:** Add the second moveset without compromising fair access checks.

Scope:
- Define the second moveset's unique identity and full ability kit.
- Server-side ownership verification.
- Clear purchase/unlock messaging; no misleading purchase prompts.
- Graceful behavior when Marketplace checks fail or are unavailable.
- Do not make the free moveset intentionally weak to pressure purchases.

Tests:
- Owner and non-owner cases.
- Purchase completion, cancellation, and failed verification.
- Rejoin and respawn.
- Server rejects spoofed ownership claims.
- Both movesets remain viable and understandable.

Exit criteria:
- Ownership is checked by trusted Roblox services/server logic.
- No client-provided boolean can unlock the moveset.
- Monetization flow is tested in the supported Studio/published test environment.

### Phase 11 — Visual, audio, and map polish

**Goal:** Raise presentation quality without sacrificing readability or performance.

Scope:
- Original VFX and animation polish.
- Impact timing, dust, hit confirmation, and environmental response.
- Consistent sound mix and volume priorities.
- Arena art pass, lighting, materials, and restrained atmosphere.
- Asset audit for performance, licensing, and unwanted scripts.

Tests:
- Low and high graphics quality.
- Dense simultaneous effects.
- Mobile thermal/performance checks.
- Combat readability in bright and dark areas.
- Audio balance with multiple simultaneous players.

Exit criteria:
- Effects never hide essential combat cues for long.
- No unexplained asset dependencies.
- Performance budget remains acceptable on the agreed baseline device.

### Phase 12 — Persistence, reliability, and release readiness

**Goal:** Add only the data persistence the game actually needs and prepare a controlled release.

Scope:
- Decide exactly which settings/progression should persist.
- DataStore wrapper with validation, retries, and safe failure behavior.
- Schema versioning and migration plan before storing live player data.
- Separate test and production environments where possible.
- Private playtest, feedback capture, bug triage, and release checklist.

Tests:
- Save/load, failed request, retry, rejoin, and concurrent update cases.
- Data corruption and old schema handling.
- Server shutdown and player leaving.
- Private multi-client playtest.
- Device coverage and performance review.
- Final security review of every remote and purchase path.

Exit criteria:
- No known critical/high-severity defects.
- Restore/rollback plan exists.
- Test data cannot contaminate production data.
- Release build is tagged and documented.

### Phase 13 — Live operations

**Goal:** Improve the game using measured player feedback rather than guesswork.

Scope:
- Monitor crashes, join time, performance, retention, and feature usage.
- Small, reversible balance updates.
- Versioned patch notes and known-issues list.
- New movesets/content only after the existing systems remain stable.

Exit criteria:
- Every live change has a reason, expected result, and rollback path.
- Changes are evaluated with actual player behavior and feedback.

## 4. Quality gates

A phase cannot be marked complete based only on code being written.

| Gate | Required evidence |
|---|---|
| Static | Project validation and Luau syntax checks pass |
| Runtime | Relevant Studio playtest checklist passes |
| Multiplayer | At least two clients verify replication and server decisions |
| Mobile | Touch layout/input and real-device behavior checked |
| Security | Server validates all client requests that affect shared state |
| Performance | Frame time, memory, and effect load checked on target devices |
| Documentation | Actual behavior and limitations recorded |

If a test cannot currently be run because Studio or a suitable device is unavailable, mark it **Blocked / Not tested**. Never silently convert it into a pass.

## 5. Current execution order

The immediate next actions are:

1. Complete Phase 0 in Studio when access to a computer is available. Until then, keep the baseline unchanged and treat runtime acceptance as blocked.
2. Keep the prototype unmounted. The repository inventory and architecture/remote-contract design are now documented.
3. Complete Phase 0 Studio acceptance when Studio access is available; do not mark it passed from CI alone.
4. Implement Phase 1 scaffolding in small commits, preserving the vanilla place until each new entry point is ready for a controlled Studio test.
5. Migrate prototype behavior service-by-service only after the architecture and remote validation are in place.
6. Only after the phase gates pass, begin the arena greybox.

## 6. Official Roblox references

- [Recommended strategies](https://create.roblox.com/docs/get-started/strategies)
- [Prototyping](https://create.roblox.com/docs/production/game-design/prototyping)
- [Securing the client-server boundary](https://create.roblox.com/docs/scripting/security/client-server-boundary)
- [Remote events and callbacks](https://create.roblox.com/docs/scripting/events/remote)
- [Design for performance](https://create.roblox.com/docs/performance-optimization/design)
- [Improve performance](https://create.roblox.com/docs/performance-optimization/improve)
- [Performance optimization](https://create.roblox.com/docs/performance-optimization)
- [Analytics](https://create.roblox.com/docs/production/analytics/get-started)
- [File-based workflows](https://create.roblox.com/docs/projects/file-based-workflows)
- [Studio testing modes](https://create.roblox.com/docs/studio/testing-modes)
- [Input Action System](https://create.roblox.com/docs/tr-tr/input/input-action-system)
- [InputBinding](https://create.roblox.com/docs/reference/engine/classes/InputBinding)
- [Humanoid](https://create.roblox.com/docs/reference/engine/classes/Humanoid)
- [AnimationPriority](https://create.roblox.com/docs/reference/engine/enums/AnimationPriority)
- [Network ownership and movement validation](https://create.roblox.com/docs/scripting/security/network-ownership)
- [Test on hardware](https://create.roblox.com/docs/performance-optimization/test-on-hardware)

---

**Planning principle:** build the smallest trustworthy version first, prove it works, then expand. A beautiful feature that breaks avatar identity, multiplayer fairness, mobile usability, or the stable baseline is not ready to ship.


### Phase 3 execution note

The isolated Phase 3 package was prepared ahead of formal phase acceptance at the user's explicit request. It is test-only. Do not promote it into the main place until Phases 0–2 pass their required Studio acceptance gates and Phase 3's manual checklist is complete.
