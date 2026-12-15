# Supreme Battlegrounds — Phase 3: Character and Movement Foundation

> Status: Isolated implementation package prepared; Roblox Studio, multi-client, and real-device acceptance are **Blocked / Not tested**.
> Date: 2026-12-15
> Main-place policy: the vanilla baseline remains unchanged.

## 1. Goal

Make each player's own Roblox R6 avatar feel consistent and responsive on desktop and mobile without replacing the avatar, fighting Roblox's default controls, or creating competing Humanoid/animation owners. This is a small movement foundation, not a custom character controller.

## 2. Avatar contract

- Each player keeps the Roblox avatar they designed and equipped on their account.
- In Studio, set Avatar Type to R6 Only and Movement > Animation Packs to Standard R6.
- Keep StarterPlayer.LoadCharacterAppearance = true.
- Do not add a StarterCharacter, morph, HumanoidDescription replacement, avatar clone, or custom body replacement.
- The server may inspect Humanoid.RigType and warn if it is not R6; it must not convert or replace the avatar.
- Test accessories, clothing, and body combinations. R15-only body, scaling, and layered-clothing features may not reproduce identically on R6.

## 3. Scope

### Roblox remains responsible for normal locomotion

- Normal WalkSpeed: 16 studs/second.
- Existing JumpPower mode and default jump remain unchanged.
- Roblox default PlayerModule / player controls remain enabled.
- Standard R6 Animate remains the sole owner of default idle, walk, run, jump, fall, climb, and other locomotion animations.
- Default Classic camera remains the sole camera owner.
- No custom jump, air control, wall movement, ragdoll, camera FOV tween, custom camera controller, custom animation pack, or animation track is added.
- Character body parts, collision, Humanoid state machine, and network ownership are not changed.

### Sprint and optional forward-only auto-run

- Manual Sprint remains hold-to-sprint: keyboard LeftShift, gamepad ButtonY, and the touch Sprint button.
- Settings includes an **Otomatik koşu** toggle. It is opt-in and defaults to Off.
- With keyboard/mouse preferred input, only holding W requests auto-run. A, S, and D alone never activate it.
- With gamepad or touch preferred input, the movement vector must point sufficiently toward the camera's horizontal forward direction. Pure left/right and backward movement do not activate auto-run.
- Forward-diagonal joystick movement is accepted only when its forward component clears the threshold; separate enter/exit thresholds prevent speed flicker near the boundary.
- Normal speed: 16 studs/second; sprint speed: 24 studs/second.
- Manual Sprint can still be held regardless of the auto-run setting.
- Disabling auto-run immediately removes its contribution; if manual Sprint is not held, the player returns to normal speed.
- Auto-run preference persists across respawns within the current client session. Cross-session saving is deferred until a real settings persistence system exists.
- The touch button follows UserInputService.PreferredInput and initially sits above the default jump area. Placement and safe-area behavior are not accepted until real-device tests.

### Deferred

- Dash is deferred to Phase 4 so its interaction with attack startup, hitstun, block, knockdown, cooldown, and server movement validation can be designed with the combat state model.
- Custom locomotion/combat animations are deferred until R6 assets are authored and verified in Studio.
- Stamina, speed upgrades, movement boosts, persistence, combat, abilities, movesets, monetization, and custom combat HUD are out of scope.

## 4. Ownership and networking

| Concern | Owner | Rule |
|---|---|---|
| Input mapping | Roblox Input Action System | One Sprint action maps keyboard, gamepad, touch |
| Sprint input, auto-run preference, and touch affordance | Client MovementController | Sends only a boolean intent; auto-run is opt-in and forward-only |
| Accepted sprint state | Server MovementService | Checks type, current character, living Humanoid, seated/platform-standing state, and rapid starts |
| Intended WalkSpeed | Server MovementService | Applies 16 or 24 and returns confirmed sprint state |
| Jump and Humanoid state machine | Roblox Humanoid | Not disabled, replaced, or manually driven |
| Base locomotion animations | Standard R6 Animate | Remains enabled without a competing controller |
| Camera/default controls | Roblox PlayerModule | Remain enabled and unmodified |

Server-applied WalkSpeed is **not a complete anti-cheat system**. Roblox documents that character physics are normally client-network-owned and a client may locally modify WalkSpeed and character physics. Phase 4 must define latency-aware movement validation only where competitive combat needs it. Avoid simplistic distance-over-time checks that punish network jitter and do not force server network ownership on every character without measurement.

The service is the only speed writer in this isolated test place. Future slows, knockback, launches, and other modifiers must use a single central movement-state owner rather than competing scripts overwriting WalkSpeed.

## 5. Animation priority policy

No custom animation tracks are loaded in Phase 3. Standard R6 Animate remains the sole owner of base locomotion.

For later authored animations:
- Default Roblox locomotion remains Core (engine-owned).
- An explicitly approved custom locomotion replacement would use Movement.
- Ordinary combat actions and short reactions use Action.
- Higher Action2–Action4 levels are reserved for deliberate overrides such as selected Ultimate presentation; final mapping must be reviewed with the actual R6 assets.

Do not add a second script that drives idle/walk/run on top of default Animate. Animation interruption, priority, and cleanup must have one owner when the combat animation controller is introduced.

## 6. Input setup

- ReplicatedStorage.Inputs.PlayContext is the gameplay InputContext.
- CharacterSprint is a Bool InputAction.
- Static InputBindings map LeftShift and ButtonY.
- Client creates one touch InputBinding and sets its UIButton to the Sprint TextButton in PlayerGui.
- The Settings gear opens a small panel with an AutoRunToggle; the preference defaults Off and is session-local.
- Keyboard auto-run checks W only. Gamepad/touch auto-run checks the planar movement vector against the camera's horizontal forward vector; left/right/backward directions are excluded.
- Auto-run samples at a low fixed interval and uses separate activation/release thresholds to avoid per-frame work and direction jitter.
- Manual Sprint and auto-run are combined into one desired sprint state; the client sends only state changes.
- Context Sink is false so default controls remain available.
- Client does not set WalkSpeed; it sends SprintRequest and displays SprintState confirmed by the server.
- Sprint remotes exist only in movement-test.project.json.

In Studio, set Workspace.PlayerScriptsUseInputActionSystem to Enabled. This property is not scriptable and must be set in Workspace Properties. Keep StarterPlayer.CreateDefaultPlayerModule enabled.

## 7. Project isolation

- movement-test.project.json combines Phase 2 greybox with Phase 3 service/controller.
- default.project.json stays the plain vanilla starting place.
- arena-test.project.json stays the separate Phase 2-only test place.
- This package is test material, not a promotion to the main place. Do not merge into the main baseline until Phase 0–2 acceptance gates and Phase 3 manual tests pass.

## 8. Automated validation

CI compiles every Luau file, validates the main/arena/movement project mappings, runs the baseline/arena/movement validators, and builds three places with pinned Rojo. These checks prove source syntax, project mappings, invariants, and buildability only. They do not execute Roblox physics, verify Input Action System settings, or prove runtime movement.

## 9. Roblox Studio acceptance checklist

### Studio setup
- [ ] Avatar Type is R6 Only.
- [ ] Movement > Animation Packs is Standard R6.
- [ ] Workspace.PlayerScriptsUseInputActionSystem is Enabled.
- [ ] StarterPlayer.LoadCharacterAppearance is true.
- [ ] StarterPlayer.CreateDefaultPlayerModule remains enabled.
- [ ] No StarterCharacter or custom Animate replacement exists.
- [ ] Output has no startup errors or missing InputAction warnings.

### Avatar and lifecycle
- [ ] Each test player's Humanoid.RigType is R6.
- [ ] Each account loads its own avatar appearance.
- [ ] Test accessory/clothing/body variants; record R6 compatibility limitations.
- [ ] Sprint, die/reset, and respawn at least ten times; no stuck sprint remains.
- [ ] Respawn creates no duplicate GUI or event connections.
- [ ] Sitting, death, and PlatformStanding end sprint safely.
- [ ] No script changes avatar parts, HumanoidDescription, character identity, or body proportions.

### Input and movement
- [ ] Settings gear opens and closes the settings panel.
- [ ] Auto-run defaults Off and the toggle visibly changes between Off and On.
- [ ] With auto-run On, W while moving requests 16 → 24; releasing W returns to 16.
- [ ] With auto-run On, A, S, or D alone never requests sprint.
- [ ] With auto-run On, joystick forward requests sprint; left, right, and backward do not.
- [ ] Forward-diagonal joystick input follows the forward threshold without flickering.
- [ ] Turning auto-run Off while moving immediately returns to normal speed unless manual Sprint is held.
- [ ] Hold LeftShift while moving: speed changes 16 → 24; release returns to 16.
- [ ] Manual Sprint still works with auto-run Off.
- [ ] Hold ButtonY on gamepad and verify the same behavior.
- [ ] Touch Sprint appears for touch-preferred input and works with the left thumbstick.
- [ ] Settings panel and toggle are reachable and do not overlap movement/jump controls.
- [ ] Default jump remains usable while Sprint is held.
- [ ] Sprint button does not overlap jump, camera controls, or device safe areas.
- [ ] PreferredInput changes update the visible control and select the correct auto-run input rule.
- [ ] Default camera, jump/fall, and locomotion animations remain intact.

### Multiplayer / robustness
- [ ] Test two clients in Studio Server & Clients mode.
- [ ] Other client observes sprint movement and unchanged avatar appearance.
- [ ] Test normal latency and simulated network delay.
- [ ] Malformed non-boolean remote payloads are ignored.
- [ ] Requests after death, while seated, or for a replaced character cannot activate sprint.
- [ ] Rapid repeated sprint-start requests do not toggle speed or leave a stuck state.
- [ ] Server and client Output contain no repeated errors.

### Real hardware
- [ ] Test on a real Android device. Studio emulation alone does not prove touch placement, input latency, frame rate, or memory behavior.

## 10. Acceptance status

Implementation, static validation, and Rojo place generation can be reported after CI completes. The manual checklist remains **Blocked / Not tested** until Roblox Studio multi-client tests and a real touch device have been used. Phase 0, Phase 1, and Phase 2 gates remain open and are not bypassed by this isolated Phase 3 package.


## 11. Original R6 run animation follow-up

The custom run animation design is documented in [R6_CUSTOM_RUN_ANIMATION_SPEC.md](R6_CUSTOM_RUN_ANIMATION_SPEC.md).

- The final run clip must be an original, authored R6 animation, visibly distinct from the standard walk cycle.
- Only the run reference is to be replaced; standard idle, walk, jump, fall, climb, swim, and other locomotion states remain unchanged.
- Manual Sprint and forward-only AutoRun use the same run clip.
- Keep the default Animate script as the sole locomotion state machine. Do not layer a second animation controller over it.
- The authored clip must be looped and use Movement priority.
- The actual animation asset has not yet been authored or published. There is no valid animation ID in the project, so this feature is not yet active.
- The custom animation is not accepted until its published asset ID is configured and Studio multiplayer + real mobile tests pass.

This does not change the main vanilla place or the current Phase 3 runtime package. Studio authoring and asset publishing are required before runtime integration.
