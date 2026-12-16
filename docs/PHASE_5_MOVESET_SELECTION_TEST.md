# Phase 5 — Moveset Selection Test Package

Status: isolated implementation / static validation only. No Roblox Studio or live purchase test has been performed.

## Player-facing behavior

- The Character quick-control opens a real Moveset panel.
- The Ordinary is the default, free moveset.
- Early Access is displayed as locked until the server confirms Game Pass ownership.
- If a valid pass ID is configured, the client may open Roblox's native purchase prompt. A zero or invalid ID disables the prompt and displays a configuration notice.
- After a purchase prompt closes, the server checks ownership again. The client never grants itself access.
- Multiple players may select the same moveset; selection is stored per Player, not globally.
- The selected moveset is replicated through server-set Player attributes: SelectedMoveset and HasEarlyAccessMoveset.

## Authority and security

- Client sends only a bounded moveset key through MovesetRequest.
- Server accepts only exact configured identifiers.
- Server applies a per-player request interval and rejects unknown/malformed requests.
- Early Access is granted only after server-side MarketplaceService:UserOwnsGamePassAsync confirms ownership.
- Purchase completion signals trigger a fresh server ownership check; the prompt's wasPurchased value is not treated as proof by itself.
- Ownership lookup errors fail closed: Early Access remains locked.
- Server owns SelectedMoveset and entitlement attributes. Client-side attribute changes do not replicate back as authoritative state.
- No client-supplied asset IDs, module paths, prices, arbitrary Instances, or entitlement booleans are accepted.

## Avatar and gameplay boundaries

- The player's Roblox account avatar is never replaced, morphed, or edited.
- R6 configuration, LoadCharacterAppearance, default Animate, camera, native health, and movement remain unchanged.
- This phase records the selected moveset and entitlement only. It does not yet switch ability logic, Ultimate abilities, animations, effects, or cooldowns. Those systems must consume the server-owned SelectedMoveset attribute in their own later phases.
- No DataStore persistence is added. Selection is session-scoped and resets to The Ordinary on a new join.

## Configuration

Edit src/shared/MovesetConfig.lua only after creating the Early Access Game Pass for this exact Roblox experience. Set EARLY_ACCESS_GAME_PASS_ID to its numeric Game Pass ID (not an asset ID or Developer Product ID). Keep it at 0 until the pass exists. Verify the pass belongs to this experience before publishing.

## Test place

Rojo project: moveset-test.project.json. The main default.project.json remains a vanilla Baseplate and does not mount Phase 5 remotes, services, or HUD.

## Static validation

Run:

```bash
python tools/validate_movement.py
```

The validator checks project isolation, remote mappings, server-only service placement, shared configuration, exact selection allow-list, ownership checks, fail-closed behavior, rate limiting, server-owned attributes, and that the HUD does not alter avatar or movement state.

## Required Roblox Studio acceptance

1. Open the Phase 5 .rbxl test artifact in Roblox Studio.
2. Confirm the player's own R6 account avatar appears unchanged.
3. Select The Ordinary; verify SelectedMoveset becomes TheOrdinary on the server and client.
4. Attempt unknown identifiers from a test harness; verify the server rejects them.
5. Spam selection requests; verify server rate limiting and no repeated expensive ownership calls.
6. With pass ID set to 0, verify Early Access remains locked and no purchase prompt opens.
7. In a private test experience with the real pass ID configured, test a non-owner, cancel flow, successful purchase, rejoin, and ownership lookup failure.
8. Use Server & Clients with at least two clients. Confirm each player's selection is independent and both can select The Ordinary.
9. Confirm multiple entitled players can select Early Access simultaneously.
10. Respawn and leave/rejoin; confirm avatar appearance is preserved and selection returns to default on a fresh join.
11. Inspect Client and Server output for errors and verify the server remains authoritative.

CI/static success is not Studio runtime, multiplayer, or purchase verification.
