# Phase 4 — Adaptive HUD Test Package

Status: isolated implementation / static validation only.

## Scope

This test place mounts the presentation HUD on top of the clean standard baseline. It does not change `default.project.json`, the main place, avatar loading, R6 configuration, movement, combat authority, or ability services.

## Roblox platform requirements

- `ScreenGui.ScreenInsets = CoreUISafeInsets` keeps interactive HUD content clear of Roblox core controls and device cutouts.
- `UserInputService.PreferredInput` is used instead of a one-time `TouchEnabled` snapshot. The HUD recomputes its layout when the preferred input changes.
- `PreferredInput` is not treated as a complete device category. Viewport size and orientation also determine compact layout.
- `GuiButton.Activated` is used for quick-panel buttons so mouse, touch, and gamepad UI activation share one event.
- Native Roblox health, movement, camera, jump, and avatar presentation remain enabled.

## Layout rules

- Wide landscape / desktop: four ability placeholders in one horizontal row.
- Narrow viewport or portrait: four ability placeholders in a 2×2 cluster to preserve thumb reach and reduce width.
- Quick controls stay in the upper-right safe region.
- Ultimate charge meter remains directly above the ability cluster.
- Ultimate meter reads `player:GetAttribute("UltimateCharge")`, clamps display to 0–100, and defaults to 0 if no server attribute exists.
- Gold is reserved for the Ultimate fill; neutral charcoal panels and readable light text remain consistent with the HUD visual direction.

## Functional boundaries

- Character button opens a Moveset information panel. It does not change the Roblox avatar or claim to select a moveset.
- Settings and Emotes buttons open explanatory placeholder panels.
- Ability slots are Frames, not buttons, until the server-authoritative ability service, cooldown state, and request validation exist. No combat request is emitted by this HUD.
- No custom health bar, combo feed, KO popup, stats card, or main menu is added.

## Static verification

Run:

```bash
python tools/validate_movement.py
```

The validator checks the isolated project mapping, baseline avatar settings, safe insets, PreferredInput-driven layout, viewport/orientation adaptation, multi-platform Activated events, Ultimate attribute clamping, and that ability placeholders do not invoke RemoteEvents or create combat actions.

## Manual Roblox Studio release gates

These are NOT completed by static checks:

1. Build with `rojo build ui-test.project.json -o SupremeBattlegroundsHUDTest.rbxlx`.
2. Open the test place in Roblox Studio and verify no Luau runtime errors.
3. Test 16:9 desktop, narrow desktop window, landscape phone, portrait phone, and tablet.
4. Rotate a device / emulator and verify the HUD switches between 1×4 and 2×2 ability layouts.
5. Switch preferred input between touch, keyboard/mouse, and gamepad; verify button sizing and layout update.
6. Verify top-right buttons open/close panels on mouse and touch.
7. Verify Roblox top bar, native health display, thumbstick, jump button, and camera controls remain unobstructed.
8. Verify Ultimate meter stays at 0 without the server attribute and follows values 0, 25, 50, 100, and clamps out-of-range values.
9. Verify character respawn does not duplicate ScreenGuis (ResetOnSpawn=false).
10. Capture screenshots for each viewport and inspect clipping, contrast, text truncation, and touch reach.

Do not merge into the main place until these Studio/device gates are reviewed. Static validation is not a substitute for runtime testing. The static validator also checks that this test place remains separate from the main place and that the HUD contains no combat RemoteEvent calls.
