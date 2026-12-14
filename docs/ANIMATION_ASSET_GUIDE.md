# CHAOS ARENA — Animation Asset Guide

This document is the handoff for the first animation-production session in Roblox Studio.

## Rig and ownership

- **R6 only.** Each player uses their own Roblox account avatar appearance on the standard six-part R6 character rig. Moveset selection must not swap the player into a separate custom avatar model.
- Create and publish every animation on a standard R6 rig. R15 assets are incompatible with this project and must not be produced.
- Verify user-created avatar clothing, accessories, body proportions, and scaling against R6 compatibility in Studio; do not promise exact support for R15-only avatar features.
- Keep poses readable with R6's simpler joints; communicate action through silhouette, root movement, timing, and external effects.
- Publish animations under the experience owner's account or group that owns the game, so the experience can load them.
- Do not paste animation IDs from unrelated assets or another creator's private work.

## Required first-character animation list

The Ordinary is one selectable moveset, not a separate player avatar. Create these assets for a standard R6 player avatar using The Ordinary moveset. Each additional moveset receives its own R6-compatible combat animation set.

### Locomotion
- Idle
- Walk
- Run
- Jump
- Fall
- Land

### Basic combat
- M1_1 — Punch
- M1_2 — Kick
- M1_3 — Punch
- M1_4 — Punch finisher

### Aerial finishers
- Uppercut
- Downslam

### Reactions and defense (next pass)
- CounterTell — visible pre-window stance, readable to opponents
- CounterReady — active counter pose, with the forearm / open-hand cue visible to opponents
- HitLight
- HitHeavy
- Knockback
- Knockdown
- GetUp
- BlockStart
- BlockLoop
- BlockHit
- GuardBreak
- DashForward
- DashBack
- DashLeft
- DashRight

## Required animation event marker

Every attack animation must contain an event marker named **Hit** at the exact contact frame.

The client animation controller listens with AnimationTrack:GetMarkerReachedSignal("Hit"). The attack intent is registered with the server at the player's input time. When this marker fires, the separate hit request is sent to resolve contact on the server. If an animation ID is configured but its Hit marker is missing, the attack intentionally does not silently fall back to an arbitrary timing; Studio Output will show a warning when the track ends.

Suggested marker convention for later expansion:
- Tell — start of a visible pre-action tell.
- CounterStart — server-authorized active counter window begins; opponent-visible cue must be active.
- CounterEnd — active counter window ends; cue is removed.
- Hit — contact frame; sends the validated attack request.
- Whoosh — swing audio cue.
- ContactFX — optional local presentation cue.
- Footstep — locomotion audio cue.
- Land — landing feedback cue.

The server still owns combo state, target selection, damage, and knockback. A client animation marker is only a timing signal, not proof that an attack hit.

## Where to put published IDs

Open src/shared/Config.lua and replace the empty strings in Config.Animations:

- M1_1
- M1_2
- M1_3
- M1_4
- Uppercut
- Downslam

Use either a numeric asset ID or the full rbxassetid://ID form.

## Acceptance test

- [ ] Each animation loads on a standard R6 rig; no R15 asset is used.
- [ ] Two test clients can spawn different selected R6 roster characters.
- [ ] CounterTell and CounterReady are visible and readable from the opponent's client.
- [ ] Every attack animation has a Hit marker.
- [ ] The attack request is sent once per animation.
- [ ] An interrupted animation cannot send a second attack request.
- [ ] The marker frame matches visible contact in a two-client Studio test.
- [ ] The animation replicates correctly to another player.
- [ ] The client does not report false hits when an animation is interrupted.
