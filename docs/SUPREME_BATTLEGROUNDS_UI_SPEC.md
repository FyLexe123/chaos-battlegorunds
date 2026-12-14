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

The Character panel is a real roster picker, not merely a last-used-character label. Every player independently selects their own playable character. The current selection is shown clearly; selecting another character applies through the character spawn / respawn flow. The launch roster starts with The Ordinary (free) and the second Early Access character. Server-side ownership checks govern locked characters.

They open lightweight panels without taking the player to a separate menu screen. The player's last selected character is restored on spawn. Each player has an independent selection; one player's choice never changes another player's avatar. Character selection is intended to apply on the next respawn.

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
- Character roster, settings values, and emote playback are not yet connected to their respective systems. The roster picker and server-validated R6 character spawn pipeline remain to be implemented.
- Roblox Studio runtime and device testing have not yet been performed.
