# Supreme Battlegrounds — HUD Specification

Version: 1.0  
Status: first implementation pass  
Reference: The Strongest Battlegrounds' familiar battlegrounds HUD conventions; all visual assets and presentation remain original.

## Design goals

- Spawn directly into the arena. No main menu or Play screen.
- Keep the combat space visually clear.
- Use the same information architecture on PC and mobile, with platform-aware sizing.
- Keep Roblox's native health display enabled. Do not create a second health bar.
- Do not show combo popups, KO notifications, or a custom match-stat card.

## HUD layout

### Top-right quick controls

Three compact icon buttons in this order:
1. Character
2. Settings
3. Emotes

The Character panel is a real **moveset picker**, not an avatar / body selector. Every player keeps the Roblox avatar they created and equipped on their Roblox account. Choosing The Ordinary or the second Early Access option changes the player's ability kit and combat style only; it must never replace their avatar with a separate custom character model. Each player selects independently, and multiple players may use the same moveset. The launch options are The Ordinary (free) and the second Early Access moveset. Server-side ownership checks govern the locked moveset.

The panels open as lightweight overlays without taking the player to a separate menu screen. Settings includes an opt-in **Otomatik koşu** toggle, Off by default. Keyboard auto-run is W-only; touch/gamepad auto-run requires forward joystick direction and excludes left/right/backward movement. The preference lasts for the current client session; persistent settings storage is a later task. The last selected moveset is restored on spawn and applies at the next safe respawn. The player's Roblox avatar appearance remains their own, subject to R6 compatibility.

### Bottom-right combat controls

- Four ability slots in one horizontal row.
- Ultimate charge meter directly above the four slots.
- Cooldown overlays and ability icons will be connected when the ability data/service is implemented.
- The HUD must not cover the centre of the arena.

### Excluded elements

- Custom health bar or health number.
- Combo counter / combo toast.
- KO feed or KO popup.
- Match-stat card.
- Persistent large branding panel.

## Visual direction

- Matte charcoal panels with restrained borders.
- High-contrast light text.
- Warm gold reserved for Ultimate charge.
- Rounded corners, compact spacing, short transitions.
- Avoid heavy blur, large gradients, excessive glow, and decorative clutter.

## Responsive rules

- Respect Roblox Core UI safe insets.
- Keep quick controls near the upper-right safe area.
- Keep ability slots and Ultimate meter aligned as one unit at the lower-right.
- Use touch-aware sizing for mobile; preserve the same order and hierarchy on PC.
- Test narrow phones, wide phones, tablets, and desktop aspect ratios in Roblox Studio.

## Integration status

- HUD layout and quick-panel open/close interactions are implemented in src/client/HUD.client.lua.
- The Ultimate meter reads the player attribute UltimateCharge (0–100). The gameplay service still needs to publish/update this attribute.
- Ability slots are visual placeholders until the ability service and cooldown data exist.
- The Phase 3 movement test includes a Settings gear and session-local forward-only auto-run toggle. The full HUD's settings panel will absorb this control during HUD integration.
- Moveset selection and emote playback are not yet connected to their respective systems. The moveset picker and server-validated moveset entitlement / selection pipeline remain to be implemented. The game must retain each player's Roblox avatar appearance while using R6.
- Roblox Studio runtime and device testing have not yet been performed.
