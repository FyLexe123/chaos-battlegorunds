# Reference Video Review — “Every Character One Shot Combo”

**Source:** User-provided video, *EVERY CHARACTER ONE SHOT COMBO | The Strongest Battlegrounds.mp4*  
**Runtime:** approximately 5 minutes 30.5 seconds  
**Format:** 1280×720, 30 fps  
**Review method:** The full timeline was reviewed using visual samples at approximately 0.5-second intervals. This is a structured visual review, not a claim that every 30-fps frame or the underlying game code was inspected.

## Executive summary

The strongest lesson is that a character’s identity comes from the *way an ability catches and carries an opponent through a sequence*, not just from its colour or particle effect. The showcase repeatedly changes the gameplay verb: close-contact pressure, directional launches, area catches, projectile-style attacks, sweeping arcs, tether-like captures, vortex control, and ice-like ground coverage.

The footage is a visual reference only. It does not expose reliable damage values, cooldowns, exact hitbox dimensions, server validation, defensive options, or whether every showcased route reliably removes a full-health player in a real PvP match. Those details must be designed and tested independently.

## Time-coded visual breakdown

| Approximate time | What is visibly presented | Design lesson for Supreme Battlegrounds |
|---|---|---|
| 00:00–00:32 | Close-range engagement with short movement transitions, circular ground indicators, repeated contacts, knockback / launch moments, dust and debris, followed by a brighter blue impact sequence. | A combo can change spacing several times. Use distinct contact poses and readable transition cues; do not make the whole route look like one repeated punch. |
| 00:33–01:11 | A darker red visual language accompanies close-range follow-ups, airborne movement, sharp directional red/white slashes, vertical impact moments, and ground-level bursts. | Direction and timing can make a move feel powerful without requiring a permanent aura. The important strike should have a clear wind-up, contact, and aftermath. |
| 01:12–01:29 | An orange / fire-themed sequence includes a brief close-up, upward movement, large explosive moments, and an aftermath that returns to the regular gameplay view. | A strong ability may briefly change framing, but the normal third-person camera should remain the default. Large explosions need a readable centre and a clear end. |
| 01:30–01:51 | Curved violet trails and crossing slash-like arcs sweep through the space, followed by quick repositioning and further close-range contacts. | Directional arcs and sweeping hit shapes are visually distinct from a single-target punch. Their active area must be visible and accurately represented by the server hit geometry. |
| 01:52–02:21 | A blade-like / narrow-trail sequence combines close-range follow-ups, short repositioning, launches, ground contact, and debris. | Weapon or limb trails should follow the actual animation path. Ground response should reinforce the hit rather than substitute for hit feedback. |
| 02:22–02:41 | Bright white-blue sweeping strikes and a sequence of short approaches, launches, and area-shaped impacts are shown. | A move can combine a clear approach with a directional sweep. Keep the attack direction legible to both the user and the opponent. |
| 02:42–03:09 | A green-tinted sequence builds into expanding circular wind / vortex effects. The target is lifted or displaced around the area, with a visible transition from the field to the final impact. | This is a useful reference for a *zone-catch* or *field-control* mechanic: the player must be in the defined area when the capture resolves. Show the ground footprint before the effect activates. |
| 03:10–03:37 | A purple-accented sequence uses repeated close-range transitions, upward movement, sweeping effects, and a larger aerial / vortex-like finish. | A multi-stage route needs a consistent motion path. Each stage should feel connected, and the target should remain visible enough for players to understand the sequence. |
| 03:38–04:05 | Mechanical, tether-like appendages or lines visibly connect around the target, pull / reposition it, and continue into an elevated sequence and a heavy landing effect. A brief low-angle close-up appears in this section. | A tether / pull is a distinct catch mechanic: it is not the same as a fast projectile hit. It creates a sustained connection with its own line-of-sight, range, break, and recovery rules. |
| 04:06–04:29 | A new weapon-themed sequence shows close contact, launches, ground impacts, and a large bright finishing burst. | A finisher should have one unmistakable peak moment. Avoid making every intermediate hit as bright as the final hit. |
| 04:30–04:55 | Red-black circular effects and spinning / sweeping ground patterns are mixed with close-range repositioning and a strong impact flash. | Ground fields and circular sweeps need precise boundaries and clear timing. A visual ring should communicate the actual gameplay area, not imply a larger hitbox than the server uses. |
| 04:56–05:09 | Blue energy spheres appear and move through the scene before a large purple energy detonation fills a broad part of the view. | Projectile sequences need readable travel and impact phases. The large area effect is impressive, but its brightness and screen coverage should be reduced enough to preserve opponent visibility. |
| 05:10–05:30 | An ice-blue sequence creates a strong vertical ice effect, a frozen / glowing ground trail, repeated sweeping movement, and a broad final burst. | Surface effects can communicate where an ability travelled and where it remains active. Give the field a finite lifetime and make its boundary readable on mobile. |

## Camera and presentation observations

- Most of the showcase stays in a familiar third-person gameplay view. A small number of moments use a closer or lower angle for emphasis; these are exceptions, not the default presentation.
- The camera generally preserves the relationship between the attacker, target, and impact area. This is important for a competitive battlegrounds game.
- The brightest white and purple effects sometimes occupy a large portion of the screen. Supreme Battlegrounds should keep the visual peak but reduce full-screen washout, especially on phone displays.
- Dust, debris, floor marks, rings, trails, and directional streaks help communicate weight and motion. They should be short-lived, pooled / reused where possible, and attached to meaningful impact moments.
- The repeated simple test opponent makes the attack routes easy to study. Our own animation and hitbox tests should use a similarly consistent dummy before moving to varied player rigs.

## What the footage does not establish

The video does **not** reliably establish:
- exact character or move names from the visible footage alone;
- the exact inputs, startup frames, active frames, recovery frames, or cooldowns;
- whether every move can be blocked, parried, interrupted, or escaped;
- whether an effect hits one target or every nearby target;
- exact damage, target caps, range, falloff, or whether the “one shot” result applies to a full-health player in normal PvP;
- server authority, latency handling, replication quality, or mobile performance.

We must not infer those values from visual effects. They are explicit design and testing tasks for our own game.

## Design principles adopted for Supreme Battlegrounds

1. **Different gameplay verbs, not reskinned VFX.** Every character ability must have a clear interaction type: contact, chase, aim / projectile, counter, zone catch, tether, directional sweep, launch, or another distinct mechanic.
2. **A readable attack route.** Design each special route as: anticipation / tell → catch attempt → server-confirmed catch → follow-up sequence → final impact → recovery. A move may omit stages when its concept requires it, but the player and opponent must be able to read what is happening.
3. **A miss is meaningful.** If the catch condition fails, the ability must not silently transition into the full finisher. Define whiff recovery, cooldown treatment, and whether the Ultimate state is consumed as an explicit design decision.
4. **Defence remains possible.** Each route must define its valid response: evade, block, interrupt, counter, leave the marked area, break line of sight, or avoid the approach. Do not make the opponent a passive prop in the actual PvP implementation.
5. **Area effects have real geometry.** Choose the correct shape per move (single-target contact, line, cone, arc, swept volume, radius, ground field, or tether path). The server uses the same geometry that the visual telegraph communicates.
6. **Primary target and splash targets are different.** A move may give the primary target its full designed result while nearby players receive separately tuned splash damage / displacement. Apply per-target hit-once rules and explicit falloff.
7. **Cinematic moments are selective.** Keep normal M1 and regular abilities in the standard third-person camera. For The Ordinary, Ultimate activation is a non-cinematic character animation; any cinematic framing belongs only to a successfully confirmed Ultimate attack / finisher.
8. **Effects must not hide the fight.** Preserve the hit’s visual peak while limiting bloom, screen coverage, shake, and particle overlap. Provide reduced-intensity settings and test on a phone.
9. **Animation continuity matters.** A route should be authored as connected motion with planned target reactions, not a set of unrelated clips. Use event markers for presentation timing while keeping all hit decisions server-authoritative.
10. **“One-shot combo” is a conditional route, not an unavoidable button.** The showcase is inspiration for a high-impact completed route. Our game must still expose startup, counterplay, and a meaningful failure state. Outside the specifically approved Ultimate rule for The Ordinary, do not assume every ability or every combo should instantly eliminate a full-health opponent.

## Implications for The Ordinary

The three previously agreed Ultimate catch concepts remain:
- **Chase and catch:** movement, steering, distance, and timing determine whether the player reaches the target.
- **Aim and hit:** a visible reticle / aim phase, then a server-confirmed shot; a miss remains a miss.
- **Counter timing:** a short counter-ready window; an opponent action during that window is required to confirm the catch.

**Recommended fourth concept for discussion — Zone Catch:** place a brief, clearly telegraphed ground zone; opponents inside its actual server-validated footprint when it resolves are caught. The visual inspiration is the field / vortex presentation around 02:42–03:09 and the circular ground patterns later in the video. This is a recommendation, not a user-approved final move. It should use dust, floor response, and a restrained ground marker rather than giving The Ordinary a permanent aura.

A tether / pull mechanic is also a strong candidate for a standard ability or a future character because it provides a different interaction from a single instant shot: a sustained link, range limit, line-of-sight requirement, and a break / escape rule.

## Production checklist derived from the review

For every move sheet, record:
- gameplay purpose and unique gameplay verb;
- input and PC / controller / mobile interaction;
- target acquisition and catch condition;
- tell / startup, active window, follow-up, finisher, and recovery;
- hit geometry and server validation;
- primary-target and splash-target behaviour;
- block / evade / interrupt / counter interactions;
- miss and cancellation behaviour;
- animation list and event markers;
- VFX / SFX phases and camera policy;
- cooldown, meter cost, balance role, and acceptance tests.

A move is not ready for implementation until this sheet is complete. A move is not considered finished until it passes multi-client Studio tests and touch-device readability / performance checks.
