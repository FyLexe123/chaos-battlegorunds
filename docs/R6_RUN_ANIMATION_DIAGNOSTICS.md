# Supreme Battlegrounds — R6 Animation Diagnostics

> Status: Read-only diagnostic harness, mounted only in the isolated Phase 3 movement test place.
> It does not create, play, stop, or replace animations. It does not change movement or player avatars.

## Purpose

The script prints a one-time server-side report for each character appearance. It helps distinguish structural setup problems from visual/runtime problems before the original run animation is published.

## How to run it later in Roblox Studio

1. Open the isolated place built from `movement-test.project.json`, not the main vanilla place.
2. In Studio, confirm Avatar Type is **R6 Only** and the Animation Pack is **Standard R6**.
3. Start a server playtest with at least one client.
4. Open **View → Output**.
5. Find the report headed **SUPREME BATTLEGROUNDS / R6 ANIMATION DIAGNOSTICS**.
6. Repeat with a second client and after a character reset.

## What the report checks

- The character's actual `Humanoid.RigType`.
- The expected R6 body parts: Head, Torso, both arms, both legs, and HumanoidRootPart.
- The expected R6 Motor6D joints: RootJoint, Neck, both shoulders, and both hips.
- Presence of the character's default `Animate` script.
- The default run and walk AnimationId references.
- Presence of the Humanoid's Animator.
- A snapshot of tracks that are already playing, including asset ID, priority, loop flag, speed, and weight.

The script does not assume an idle character must have a playing run track. Zero active tracks at the instant of the snapshot is not, by itself, a failure.

## Interpreting results

- **STRUCTURE PASS** means the expected R6 body/joint structure and Animator were found. It does not prove the animation is visually correct or replicated.
- **FAIL — not R6** means the test character did not spawn as R6. Recheck the Studio Avatar settings; do not try to force-convert the player's avatar in this script.
- **WARN** lines identify missing parts, joints, Animate, or Animator. Investigate the specific missing item before proceeding.
- A blank or unexpected run asset ID means the default run reference is not what the project expected. The custom asset ID intentionally remains empty until a real animation has been authored and published.

## Release gates still required

- [ ] Confirm the player keeps their own equipped Roblox avatar appearance.
- [ ] Confirm R6 body parts and joints on more than one player avatar.
- [ ] Confirm the normal walk animation remains unchanged.
- [ ] After the original run asset is published, confirm manual Sprint and forward-only AutoRun both select it.
- [ ] Confirm run-to-walk, jump, fall, and landing transitions.
- [ ] Confirm a second client sees the animation.
- [ ] Confirm respawn does not duplicate setup or leave a stuck track.
- [ ] Repeat the relevant checks on a real mobile device.

## Scope and safety

This is a diagnostic-only Script. It is not mounted in `default.project.json`, does not replace the player's avatar, and does not modify WalkSpeed, AnimationId, animation tracks, or Humanoid state. The report is evidence for Studio debugging, not a substitute for Studio, two-client, and mobile acceptance tests.
