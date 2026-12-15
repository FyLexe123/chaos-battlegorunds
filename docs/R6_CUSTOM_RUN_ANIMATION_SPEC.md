# Supreme Battlegrounds — Original R6 Run Animation Specification

> Status: Animation design approved for implementation; authored Roblox asset is not yet created or published.
> Scope: One original looping R6 run cycle for the shared player movement system.

## 1. Visual goal

The run must read immediately as a deliberate run, not a faster walk. It should feel athletic, grounded, responsive, and readable from the front, side, and rear. It must work with every player's own Roblox avatar appearance and must not add an aura, trails, or a character morph.

## 2. Movement states

- Idle: keep the standard R6 idle animation.
- Walk: keep the standard R6 walk animation.
- Run: replace only the default R6 run clip with this original animation.
- Jump, fall, climb, swim, seated, and tool states: keep Roblox's existing behavior unless a later phase explicitly designs replacements.
- Manual Sprint and forward-only AutoRun both use the exact same run clip. The server-confirmed sprint speed remains the trigger; the client must not infer a competitive state from animation playback.

## 3. R6 animation direction

- Rig: classic six-part R6, with the standard RootJoint, Neck, shoulders, and hips.
- Timeline: Roblox Animation Editor's documented default is 30 frames per second. Start with a 0.8-second cycle (24 frames), then adjust only after previewing at actual sprint speed.
- Body: modest forward lean from the torso/root joint, held consistently through the cycle. Do not translate the HumanoidRootPart or animate the character's world position.
- Arms: clear opposing arm swing. The forward arm bends visually through shoulder rotation while the opposite arm drives back; reverse on the next half-cycle. Keep hands away from the face and torso silhouette.
- Legs: strong alternating hip swing with a visible forward stride and rear push. R6 legs are rigid segments, so use hip rotation rather than pretending R6 has knee joints.
- Contact: one foot is clearly forward and the other trails; alternate the lead foot halfway through the loop.
- Passing: legs pass beneath the body with the arms crossing through their neutral swing.
- Vertical motion: only a subtle body bob. Avoid exaggerated bouncing that makes the character look weightless.
- Head: stable and facing generally forward, with no exaggerated nodding.
- Silhouette: readable at normal gameplay camera distance; avoid extreme limb rotations and accessory clipping.

## 4. Loop construction

Use mirrored left/right phases with matching timing. The final pose must transition cleanly into the first pose. Duplicate the opening key pose at the final frame before enabling looping, because Roblox's Animation Editor does not interpolate the final pose back to the first pose for a looping clip.

Recommended review views:
- Side view: stride length, foot contact, and forward lean.
- Front view: arm/leg opposition and silhouette.
- Rear view: symmetry and accessory clipping.
- Gameplay camera: readability at normal and mobile camera distances.

The detailed 0/6/12/18/24-frame pose sheet is in `docs/R6_RUN_ANIMATION_STUDIO_WORKSHEET.md`.

## 5. Roblox asset requirements

1. Create an R6 rig in Roblox Studio's Animation Editor.
2. Author and preview the cycle using the pose direction above.
3. Set the animation priority to Movement and enable looping.
4. Before publishing a default run replacement, rename the final keyframe `End` (case-sensitive).
5. Publish the animation to Roblox under the same creator identity as the experience (or ensure the experience has permission to use the asset).
6. Record the published numeric Animation ID in the project configuration. Never commit a made-up ID or leave a placeholder enabled.
7. Test on multiple player-owned R6 avatars with different accessories and clothing.

## 6. Runtime integration contract

- Keep Roblox's default Animate script as the sole locomotion state machine.
- Replace only the run.RunAnim.AnimationId reference with the published custom run asset.
- Do not create a second per-frame animation controller and do not continuously call Animator:LoadAnimation().
- Leave walk, idle, jump, fall, climb, swim, and other default animation references unchanged.
- The run clip uses Enum.AnimationPriority.Movement; combat actions can override it with their separately specified Action priorities.
- Apply the replacement before the default run track is first loaded. Confirm the exact initialization order in Studio; if the stock Animate script has already loaded the original track, restart/rebind its run track safely rather than layering a competing run animation.
- Verify that sprint speed changes and animation transitions remain smooth when sprint starts/stops, the player changes direction, jumps, dies, and respawns.

## 7. Acceptance checklist

- [ ] Published R6 animation ID is real, accessible to the experience, and stored in configuration.
- [ ] Walk remains the standard walk animation.
- [ ] Sprint uses the custom run animation and is visibly distinct from walking.
- [ ] Manual Sprint and AutoRun use the same custom run animation.
- [ ] Releasing sprint returns cleanly to walking without a stuck run track.
- [ ] Jump/fall/land interrupt and resume locomotion correctly.
- [ ] Animation replicates so other players see the custom run.
- [ ] Respawn does not duplicate tracks or connections.
- [ ] Different player-owned R6 avatars and accessories remain compatible.
- [ ] Studio two-client and real mobile tests pass.

## 8. Current limitation

The repository can hold the design and integration contract, but it cannot manufacture a valid Roblox animation asset ID. The actual keyframes must be authored and published in Roblox Studio. Until that happens, the custom run animation is **not implemented in the live game** and no placeholder ID should be used.

## 9. Runtime integration scaffold (implemented, disabled)

The isolated Phase 3 movement test project now includes:

- `src/server/RunAnimationConfig.lua`: the published asset ID configuration. It intentionally remains an empty string until the original animation is published.
- `src/server/RunAnimationOverride.server.lua`: server-side replacement of only `Animate.run.RunAnim.AnimationId`, after `CharacterAppearanceLoaded`. It checks for R6, validates that the configured ID is numeric, and leaves all defaults untouched when the ID is empty.
- The override stops currently playing tracks before changing the run reference, following Roblox's documented default-animation replacement pattern.
- Setup is idempotent: each Player receives one set of lifecycle connections, and each character can be configured only once.
- Character identity is rechecked after every yielding wait so a respawn cannot cause an old character to receive a late animation change.
- In-progress/applied character state is cleared on character removal and player departure; setup errors are caught and reported rather than silently terminating the server script.
- `tools/validate_movement.py` checks the Rojo mappings, empty-ID safety gate, R6 guard, run-only replacement, lifecycle/idempotence guards, and absence of a competing `Animator:LoadAnimation()` controller.
- `docs/R6_RUN_ANIMATION_STUDIO_WORKSHEET.md` provides the frame-by-frame authoring, publishing, and acceptance-test worksheet.
- `src/server/RunAnimationDiagnostics.server.lua` and `docs/R6_RUN_ANIMATION_DIAGNOSTICS.md` provide a read-only, test-place-only report of the R6 rig, default animation references, and active tracks.

The scaffold is mounted only in `movement-test.project.json`. The main `default.project.json` remains the vanilla baseline. Because the ID is empty, the test place currently keeps Roblox's default run animation. This is intentional.

Before activation, publish the authored R6 cycle under the experience's creator, enter its real numeric asset ID in the config, and run Studio multiplayer and mobile tests. CI compile/build success does not prove animation playback, asset permissions, or visual quality in Roblox Studio.
