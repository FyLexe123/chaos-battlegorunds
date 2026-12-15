# Supreme Battlegrounds — R6 Run Animation Studio Worksheet

> Status: Production worksheet only. No animation asset has been authored or published yet.
> Target: One original, looping R6 run cycle used by both manual Sprint and forward-only AutoRun.

## 1. Animation Editor setup

1. Open the Phase 3 movement test place in Roblox Studio.
2. Insert a classic R6 rig with Rig Builder. Do not use an R15 rig.
3. Select the rig and open Avatar > Animation Editor.
4. Name the animation `Supreme_Run_R6_v1`.
5. Use the Animation Editor's default 30 FPS timeline.
6. Set the target duration to 0.8 seconds (24 frames). Treat this as a starting point; adjust only after previewing at the actual in-game sprint speed.
7. Keep the rig planted in place. Animate joints only; do not create root motion.

## 2. Key-pose sheet

The cycle uses five checkpoints. Frame 24 must be an exact duplicate of frame 0.

| Frame | Time | Pose | Visual check |
|---:|---:|---|---|
| 0 | 0.000 s | Left leg leads; right leg trails. Right arm leads; left arm trails. | Clear contact pose; torso slightly forward. |
| 6 | 0.200 s | Legs pass under the hips; arms pass through the middle of their swing. | Compact passing pose; no limb crossing through the torso. |
| 12 | 0.400 s | Right leg leads; left leg trails. Left arm leads; right arm trails. | Mirror of frame 0; opposite foot contact. |
| 18 | 0.600 s | Legs pass under the hips again; arms pass through the middle. | Match frame 6's balance and timing. |
| 24 | 0.800 s | Exact copy of frame 0 across every animated joint. | Seamless loop boundary. |

## 3. Joint direction

Use only the standard R6 joints available on the rig:

- RootJoint: subtle forward lean and restrained vertical rhythm. Do not translate the HumanoidRootPart.
- LeftShoulder / RightShoulder: strong opposing swing. Keep hands clear of the face and torso.
- LeftHip / RightHip: clear alternating stride. R6 legs have no knee joints, so do not design knee bends.
- Neck: keep the head stable and generally forward-facing.

The first pass should be readable rather than exaggerated. Check the silhouette from the front, side, and rear, then preview from the normal gameplay camera distance. Avoid large torso twists, extreme limb rotations, and unnecessary bounce.

## 4. Loop and priority

1. Enable Looping in the Animation Editor.
2. Copy all frame-0 keyframes and paste them at frame 24. Roblox does not automatically interpolate the last pose back to the first pose for a loop.
3. Set Animation Priority to `Movement`.
4. Before publishing, rename the final keyframe to `End` (case-sensitive), as required for default character animation replacement.
5. Preview the complete loop several times. Watch the frame-24-to-frame-0 transition specifically.

## 5. Publish and permission checks

1. Use Publish to Roblox from the Animation Editor.
2. Choose the same creator identity as the experience. If the experience is group-owned, select that group as the animation creator.
3. Copy the real numeric asset ID from the published animation.
4. Confirm the experience has permission to use the asset.
5. Only then set `RUN_ANIMATION_ID` in `src/server/RunAnimationConfig.lua`. Keep it empty until these checks are complete.

Never put a guessed, example, or catalog ID into the project configuration.

## 6. In-experience acceptance tests

Run these tests in Studio after the real asset is configured:

- Standard walking still uses the default walk animation.
- Manual Sprint switches to the custom run cycle.
- Forward-only AutoRun switches to the same custom run cycle.
- Releasing Sprint/AutoRun returns smoothly to the standard walk cycle.
- Turning, stopping, jumping, falling, landing, climbing, swimming, and sitting do not leave the run animation stuck.
- Respawning reapplies the run reference once, with no duplicate animation tracks or event connections.
- A second test client sees the custom run animation on the first client.
- Test more than one player-owned R6 avatar with different accessories and clothing.
- Test on a real touch device; check camera distance and limb readability.

## 7. Test evidence and release gate

Record the following before enabling the animation in the main place:

- Published animation asset ID and creator identity.
- Studio test place commit/build used.
- Results for walk/run transitions, jump/land, respawn, and two-client replication.
- At least one front, side, and gameplay-camera visual review.
- Touch-device result.

The animation is not ready for the main place until all required checks pass. CI can validate source, configuration, and Rojo builds; it cannot validate the visual quality of the animation, asset permissions, or live replication.