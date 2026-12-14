# CHAOS ARENA — Animation Asset Guide

This document is the handoff for the first animation-production session in Roblox Studio.

## Rig and ownership

- Use one consistent character rig type for the first character. R15 is the planned baseline.
- Create animations on a rig that matches the in-game character.
- Publish animations under the experience owner's account or group that owns the game, so the experience can load them.
- Do not paste animation IDs from unrelated assets or another creator's private work.

## Required first-character animation list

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

- [ ] Each animation loads on the correct rig.
- [ ] Every attack animation has a Hit marker.
- [ ] The attack request is sent once per animation.
- [ ] An interrupted animation cannot send a second attack request.
- [ ] The marker frame matches visible contact in a two-client Studio test.
- [ ] The animation replicates correctly to another player.
- [ ] The client does not report false hits when an animation is interrupted.
