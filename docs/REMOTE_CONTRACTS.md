# Supreme Battlegrounds — Remote Contracts

> Status: Design contract; remotes are not currently mounted or active.  
> Version: 1 (proposed)  
> Owner: Phase 1 technical foundation

This document defines the future network interface. It is a contract, not an instruction to create every remote now. Add a remote only when its owning feature is implemented and tested.

## 1. Trust boundary

Every client-to-server message is untrusted input. The server must validate all data before it affects gameplay, player state, another player, purchases, or saved data.

The client reports intent; the server decides the outcome.

Never accept client claims of:
- Target Humanoid / target player to damage.
- Damage, knockback, hit confirmation, blocked/countered state, or KO.
- Cooldown completion or ability readiness.
- Ultimate charge or finisher success.
- Moveset ownership or Game Pass ownership.
- Player statistics or saved progression.
- A character model as proof of the sender's current character.

The server obtains the sender from `OnServerEvent(player, ...)`, resolves `player.Character`, and uses server-observed state.

## 2. Common envelope

For request/acknowledgement pairs, use a small table:

| Field | Type | Rule |
|---|---|---|
| `v` | integer | Protocol version; must equal the server's supported version |
| `requestId` | integer | Positive bounded integer; used only to correlate a reply |
| `action` | string | Only where a remote intentionally multiplexes a small fixed set of actions |

Do not add a universal envelope to simple remotes when a fixed primitive payload is clearer. Do not accept arbitrary nested tables. Unknown keys and unsupported versions should be rejected according to the remote's declared strictness.

## 3. Proposed remote catalog

All entries below are **proposed**. The current baseline has no ReplicatedStorage remotes.

### Client → Server

| Remote | Purpose | Payload | Server validation |
|---|---|---|---|
| `CombatRequest` | Request a shared basic combat action | `{v, requestId, actionId}` | Supported action ID; current character is alive; legal state transition; server cooldown/rate limit; server schedules active window and hit checks |
| `BlockRequest` | Set or release guard intent | `{v, enabled}` | Boolean only; living character; legal state; server clears on death/respawn/leave and timeout |
| `DashRequest` | Request an approved movement burst | `{v, requestId, moveDirection?}` | Character/state eligibility; finite bounded direction; server uses server-observed movement and clamps/derives direction; cooldown and rate limit |
| `AbilityRequest` | Request one of the selected moveset's ability slots | `{v, requestId, slotId, aimHint?}` | Valid selected moveset and slot; ownership; alive/state; cooldown; bounded finite aim hint; server computes target/range/collision and outcome |
| `MovesetSelectRequest` | Request a moveset change | `{v, requestId, movesetId}` | ID is in server registry; ownership checked server-side; allowed selection state; per-player request limit |
| `UltimateActivateRequest` | Request Ultimate activation | `{v, requestId}` | Server charge threshold, character alive/state, cooldown/once-use rules, and any interruption restrictions |
| `UltimateFinisherRequest` | Request a chosen finisher option | `{v, requestId, finisherId, aimHint?}` | Current Ultimate state, selected valid finisher, server-side catch/target/range/timing checks, one-use state |

If sprint or other movement is not part of the approved game design, do not create a SprintRequest just because an old prototype contains one.

### Server → Client

| Remote | Purpose | Payload | Notes |
|---|---|---|---|
| `CombatState` | Acknowledge/reconcile a combat request | `{v, requestId, status, comboState?, cooldownEndsAt?}` | Send only state needed by the UI/controller |
| `CombatPresentation` | Confirm an outcome for visual presentation | `{v, eventId, effectId, position, sourceUserId?, targetUserId?, flags?}` | Event contains server-confirmed results; client never feeds it back as proof |
| `AbilityState` | Ability accepted/rejected and cooldown information | `{v, requestId, slotId, status, cooldownEndsAt?}` | Server owns readiness |
| `MovesetState` | Confirm selected moveset | `{v, movesetId, availableMovesets}` | Do not expose purchase or entitlement internals unnecessarily |
| `UltimateState` | Update charge/activation/finisher state | `{v, charge, state, availableFinishers?}` | Server-owned state mirrored to UI |
| `MovementState` | Confirm movement ability state when UI needs it | `{v, requestId, status, endsAt?}` | Avoid sending per-frame movement updates |

Names may be consolidated later if one unified state event remains simple and type-safe. The contract should optimize for clear ownership and bounded payloads, not minimizing the number of remote instances at all costs.

## 4. Payload validation checklist

Every server handler must validate:

1. **Type:** each field is the exact expected primitive/structure type.
2. **Shape:** required keys exist; unknown keys and nested values are restricted.
3. **Bounds:** strings, arrays, numbers, and vectors have explicit size/range limits.
4. **Finite numbers:** reject NaN and positive/negative infinity.
5. **Identity:** derive player and current character from the server event sender.
6. **Permission:** verify ownership / moveset eligibility using trusted server-side APIs.
7. **State:** verify alive, not stunned/locked, correct Ultimate phase, and other action prerequisites.
8. **World validity:** derive or verify range, facing, line-of-sight, collision, and proximity from server-observed state.
9. **Timing:** server owns cooldowns, active windows, and request sequencing.
10. **Rate:** apply per-player, per-action server-side rate limiting, in addition to platform throttling.
11. **Lifecycle:** clear pending request records and state on character removal, respawn, or player leave.
12. **Cost:** malformed requests must fail cheaply; never log an unlimited amount of attacker-controlled text.

### Numeric and vector rules

- Require finite numbers before arithmetic or vector construction.
- Use explicit lower/upper bounds for positions, magnitudes, angles, durations, and IDs.
- Normalize direction only after checking that magnitude is non-zero and within expected limits.
- Treat aim direction as an untrusted hint; the server performs raycasts/target checks and decides what it means.
- Do not accept client-provided CFrames or positions as authoritative character locations.

### Instance rules

- Avoid accepting target Instances from clients.
- If a feature genuinely needs an Instance reference, verify its class, ancestry, current parent, ownership, expected container, and relationship to the sender.
- Prefer a server-resolved identifier or player/character lookup over a client-supplied object reference.

## 5. Event type selection

- **RemoteEvent:** default for one-way intent and server acknowledgements. It does not yield waiting for a direct result.
- **RemoteFunction:** only for genuine request/return operations where yielding is acceptable and timeout/error handling is explicit. Do not use it for high-frequency combat input.
- **UnreliableRemoteEvent:** only for high-frequency, non-critical, disposable presentation data where losing or reordering messages is acceptable. Never use for damage, purchases, progression, cooldown authority, or finisher results.

Do not try to rely on Roblox's platform-level throttling as the only defense. Implement a per-player/per-action budget and keep messages small.

## 6. Combat timing requirement

The previous prototype used a client animation marker to send `CombatHitRequest`, after which the server resolved the hit. The server still selected the target and applied damage, but the client could influence the exact time at which a pending hit was resolved.

**Do not reactivate that flow unchanged.**

For the production design:
1. Client requests an action.
2. Server validates and records the action start time/state.
3. Server determines the active hit window from server-owned action data.
4. Server performs target queries during that window or at defined server-owned sample points.
5. Server records one hit per eligible target per attack unless the move's specification explicitly defines otherwise.
6. Client animation markers control local visuals only.
7. Server sends confirmed outcomes for presentation.

This maintains animation/gameplay alignment while keeping competitive results on the server.

## 7. Rate-limiting policy

Each request type needs an explicit policy before implementation:
- Maximum accepted frequency.
- Whether release/stop requests bypass a start-request throttle so states cannot become stuck.
- Whether duplicate request IDs are ignored.
- Whether accepted/rejected requests receive acknowledgements.
- How pending records expire.
- How character changes invalidate outstanding requests.

Rate-limit values must be tuned from game requirements and Studio tests. Do not copy arbitrary prototype numbers into production without testing.

## 8. Protocol test matrix

For every remote, test:

- Correct payload accepted in a valid state.
- Wrong primitive type.
- Missing field / extra unexpected field.
- Unknown action or moveset ID.
- Negative, huge, NaN, and infinite numbers.
- Zero-length and huge vectors.
- Dead character, stale character, respawn during pending request.
- Request outside range, facing, or timing constraints.
- Cooldown and repeated-request burst.
- Unauthorized Early Access moveset.
- Player leaves while an acknowledgement or delayed task is pending.

Expected result: reject safely, do not mutate shared gameplay state, and do not produce unbounded work/logging.

## 9. Roblox references

- [Securing the client-server boundary](https://create.roblox.com/docs/scripting/security/client-server-boundary)
- [Remote events and callbacks](https://create.roblox.com/docs/scripting/events/remote)
- [RemoteEvent reference](https://create.roblox.com/docs/reference/engine/classes/RemoteEvent)
