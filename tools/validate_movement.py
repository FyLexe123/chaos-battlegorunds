#!/usr/bin/env python3
"""Static checks for the isolated Phase 3 package; not a Roblox runtime test."""

from __future__ import annotations
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def read(path: str) -> str:
    file_path = ROOT / path
    if not file_path.is_file():
        raise SystemExit(f"FAIL: missing {path}")
    return file_path.read_text(encoding="utf-8")


def load(path: str) -> dict:
    try:
        return json.loads(read(path))
    except json.JSONDecodeError as exc:
        raise SystemExit(f"FAIL: invalid JSON in {path}: {exc}") from exc


def require(condition: bool, message: str) -> None:
    if not condition:
        raise SystemExit(f"FAIL: {message}")


def main() -> None:
    baseline = load("default.project.json")
    base_tree = baseline.get("tree", {})
    base_props = base_tree.get("StarterPlayer", {}).get("$properties", {})
    require(baseline.get("name") == "SupremeBattlegrounds", "vanilla place renamed")
    require(base_props.get("LoadCharacterAppearance") is True, "avatar appearance disabled in main place")
    require(base_props.get("CharacterWalkSpeed") == 16, "baseline WalkSpeed changed")
    require(base_props.get("CameraMode") == "Classic", "baseline camera mode changed")
    require("ReplicatedStorage" not in base_tree, "Phase 3 remotes leaked into main place")
    require("StarterPlayerScripts" not in base_tree.get("StarterPlayer", {}),
            "Phase 3 client scripts leaked into main place")
    require("StarterCharacter" not in json.dumps(base_tree), "custom character replacement found")

    project = load("movement-test.project.json")
    tree = project.get("tree", {})
    require(project.get("name") == "SupremeBattlegroundsPhase3MovementTest", "test project name mismatch")
    replicated = tree.get("ReplicatedStorage", {})
    remotes = replicated.get("Remotes", {})
    require(remotes.get("SprintRequest", {}).get("$className") == "RemoteEvent", "SprintRequest missing")
    require(remotes.get("SprintState", {}).get("$className") == "RemoteEvent", "SprintState missing")

    context = replicated.get("Inputs", {}).get("PlayContext", {})
    require(context.get("$className") == "InputContext", "PlayContext missing")
    require(context.get("$properties", {}).get("Sink") is False, "input context must not sink defaults")
    action = context.get("CharacterSprint", {})
    require(action.get("$className") == "InputAction", "CharacterSprint missing")
    require(action.get("$properties", {}).get("Type") == "Bool", "Sprint must be a Bool action")
    require(action.get("KeyboardBinding", {}).get("$properties", {}).get("KeyCode") == "LeftShift",
            "keyboard binding incorrect")
    require(action.get("GamepadBinding", {}).get("$properties", {}).get("KeyCode") == "ButtonY",
            "gamepad binding incorrect")

    server = tree.get("ServerScriptService", {})
    require(server.get("Services", {}).get("MovementService", {}).get("$path")
            == "src/server/Services/MovementService.lua", "MovementService mapping incorrect")
    require(server.get("MovementTest", {}).get("$path") == "src/server/MovementTest.server.lua",
            "server entry mapping incorrect")
    require(server.get("World", {}).get("ArenaGreybox", {}).get("$path")
            == "src/server/World/ArenaGreybox.lua", "Phase 2 arena test mapping incorrect")

    starter = tree.get("StarterPlayer", {})
    starter_props = starter.get("$properties", {})
    require(starter_props.get("LoadCharacterAppearance") is True, "test place must preserve avatar")
    require(starter_props.get("CharacterWalkSpeed") == 16, "test place baseline speed changed")
    require(starter_props.get("CameraMode") == "Classic", "test place camera changed")
    scripts = starter.get("StarterPlayerScripts", {})
    require(scripts.get("MovementTest", {}).get("$path") == "src/client/MovementTest.client.lua",
            "client entry mapping incorrect")
    require(scripts.get("Controllers", {}).get("MovementController", {}).get("$path")
            == "src/client/Controllers/MovementController.lua", "controller mapping incorrect")

    service = read("src/server/Services/MovementService.lua")
    controller = read("src/client/Controllers/MovementController.lua")
    phase_doc = read("docs/PHASE_3_MOVEMENT_FOUNDATION.md")
    for token in (
        "WALK_SPEED = 16", "SPRINT_SPEED = 24", 'typeof(requested) ~= "boolean"',
        "player.Character", "humanoid.Health <= 0", "CharacterAdded", "CharacterRemoving",
        "PlayerRemoving", "HumanoidStateType.PlatformStanding", "START_RATE_LIMIT",
        "function MovementService.Destroy()"
    ):
        require(token in service, f"server movement validation/lifecycle missing: {token}")
    require("SetNetworkOwner" not in service and "ChangeState(" not in service,
            "service must not seize network ownership or override Humanoid state machine")
    require("humanoid.WalkSpeed =" not in controller and "WalkSpeed =" not in controller,
            "client controller must not set speed")
    for token in ("Action.Pressed", "Action.Released", "PreferredInput", "RuntimeTouchBinding",
                  "UIButton", "CharacterAdded", "TextBoxFocused", "AutoRunToggle",
                  "Enum.KeyCode.W", "MoveDirection", "GAMEPAD_FORWARD_THRESHOLD",
                  "GAMEPAD_RELEASE_THRESHOLD", "RunService.Heartbeat"):
        require(token in controller, f"cross-platform input/lifecycle missing: {token}")
    require("not tested" in phase_doc.lower(), "manual test status must remain explicit")
    require("LoadCharacterAppearance" in phase_doc, "avatar preservation contract missing")
    require("PlayerScriptsUseInputActionSystem" in phase_doc, "Studio input setup missing")

    print("PASS: main vanilla place remains isolated and unchanged.")
    print("PASS: test place mappings, avatar preservation, and keyboard/gamepad/touch bindings.")
    print("PASS: server sprint validation, rate limiting, lifecycle reset, and cleanup.")
    require("auto-run" in phase_doc.lower(), "auto-run setting contract missing")
    require("A, S, or D" in phase_doc, "directional auto-run exclusions missing")
    print("PASS: client does not set speed or replace camera/locomotion ownership.")
    print("PASS: opt-in auto-run uses forward-only keyboard/gamepad/touch intent.")

    run_config = read("src/server/RunAnimationConfig.lua")
    run_override = read("src/server/RunAnimationOverride.server.lua")
    run_spec = read("docs/R6_CUSTOM_RUN_ANIMATION_SPEC.md")
    run_worksheet = read("docs/R6_RUN_ANIMATION_STUDIO_WORKSHEET.md")
    run_mapping = server.get("RunAnimationConfig", {})
    override_mapping = server.get("RunAnimationOverride", {})
    require(run_mapping.get("$path") == "src/server/RunAnimationConfig.lua",
            "run animation config mapping incorrect")
    require(override_mapping.get("$path") == "src/server/RunAnimationOverride.server.lua",
            "run animation override mapping incorrect")
    require('RUN_ANIMATION_ID = ""' in run_config,
            "custom run animation must remain disabled until a real asset ID is published")
    for token in (
        "CharacterAppearanceLoaded", "HasAppearanceLoaded", "HumanoidRigType.R6",
        'WaitForChild("run", 10)', 'WaitForChild("RunAnim", 10)',
        "runAnimation.AnimationId = animationId",
        "GetPlayingAnimationTracks()", 'track:Stop(0)',
        'string.match(rawAnimationId, "^%d+$")',
        "initializedPlayers", "applyingCharacters", "appliedCharacters",
        "CharacterRemoving", "PlayerRemoving", "isCurrentCharacter",
    ):
        require(token in run_override, f"safe run animation override missing: {token}")
    require("Animator:LoadAnimation" not in run_override and ":LoadAnimation(" not in run_override,
            "run override must not create a competing animation track")
    require("WalkAnim" not in run_override and "JumpAnim" not in run_override,
            "run override must not replace walk or jump animations")
    require(run_override.count("if not isCurrentCharacter(player, character) then") >= 5,
            "run override must re-check character identity after yielding waits")
    require("if initializedPlayers[player] then" in run_override,
            "run override must prevent duplicate player event connections")
    require("if applyingCharacters[character] or appliedCharacters[character] then" in run_override,
            "run override must prevent duplicate setup for the same character")
    require("applyingCharacters[character] = nil" in run_override,
            "run override must release the in-progress guard after setup")

    for token in ("30 frames per second", "0.8-second cycle (24 frames)",
                  "R6_RUN_ANIMATION_STUDIO_WORKSHEET.md"):
        require(token in run_spec, f"run animation specification missing: {token}")
    for token in ("default 30 FPS", "0.8 seconds (24 frames)",
                  "| 0 | 0.000 s |", "| 24 | 0.800 s |",
                  "Movement", "`End`", "two-client replication",
                  "real touch device", "Keep it empty until these checks are complete"):
        require(token in run_worksheet, f"Studio authoring worksheet missing: {token}")
    require("exact duplicate of frame 0" in run_worksheet.lower(),
            "run animation loop endpoint must duplicate its opening pose")
    print("PASS: custom run override is isolated, R6-only, and gated by a real published asset ID.")
    print("PASS: Studio worksheet matches the 30 FPS frame plan, loop, priority, publishing, and test gates.")
    diagnostics = read("src/server/RunAnimationDiagnostics.server.lua")
    diagnostics_doc = read("docs/R6_RUN_ANIMATION_DIAGNOSTICS.md")
    diagnostics_mapping = server.get("RunAnimationDiagnostics", {})
    require(diagnostics_mapping.get("$path") == "src/server/RunAnimationDiagnostics.server.lua",
            "read-only R6 diagnostics mapping incorrect")
    for token in (
        "CharacterAppearanceLoaded", "HasAppearanceLoaded", "CharacterRemoving",
        "PlayerRemoving", "HumanoidRigType.R6", "EXPECTED_R6_PARTS",
        "EXPECTED_R6_JOINTS", "GetPlayingAnimationTracks()",
        'getAnimationId(animateScript, "run", "RunAnim")',
        'getAnimationId(animateScript, "walk", "WalkAnim")',
        "Currently playing tracks", "STRUCTURE PASS", "Read-only report",
    ):
        require(token in diagnostics, f"R6 diagnostics coverage missing: {token}")
    for forbidden in (":Play(", ":Stop(", ":LoadAnimation(", "AnimationId =",
                      "WalkSpeed =", "LoadCharacter", "HumanoidDescription"):
        require(forbidden not in diagnostics,
                f"diagnostics must remain read-only; found forbidden operation: {forbidden}")
    for token in ("read-only", "does not", "two-client", "mobile", "r6"):
        require(token in diagnostics_doc.lower(), f"diagnostics guide missing: {token}")
    print("PASS: isolated R6 diagnostics report rig parts, joints, Animate references, and active tracks.")
    print("PASS: diagnostics contain no animation playback, movement mutation, or avatar replacement calls.")
    print("NOTE: Studio, two-client, and real-device tests remain manual.")

    # Phase 4 adaptive HUD: isolated place only; no combat actions are wired.
    ui_project = load("ui-test.project.json")
    ui_tree = ui_project.get("tree", {})
    require(ui_project.get("name") == "SupremeBattlegroundsHUDTest", "HUD test project name mismatch")
    ui_base = ui_tree.get("ServerScriptService", {}).get("StandardBaseline", {})
    require(ui_base.get("$path") == "src/server/StandardBaseline.server.lua",
            "HUD test must use the standard baseline")
    ui_starter = ui_tree.get("StarterPlayer", {})
    ui_props = ui_starter.get("$properties", {})
    require(ui_props.get("LoadCharacterAppearance") is True, "HUD test must preserve player avatar appearance")
    require(ui_props.get("CharacterWalkSpeed") == 16 and ui_props.get("CameraMode") == "Classic",
            "HUD test must preserve baseline movement/camera defaults")
    hud_mapping = ui_starter.get("StarterPlayerScripts", {}).get("SupremeBattlegroundsHUD", {})
    require(hud_mapping.get("$path") == "src/client/HUD.client.lua", "HUD test script mapping incorrect")
    hud = read("src/client/HUD.client.lua")
    hud_doc = read("docs/PHASE_4_ADAPTIVE_HUD_TEST.md")
    for token in (
        "Enum.ScreenInsets.CoreUISafeInsets", "UserInputService.PreferredInput",
        'GetPropertyChangedSignal("PreferredInput")', "ViewportSize",
        "isPortrait", "FillDirectionMaxCells", "Enum.PreferredInput.Touch",
        "closeButton.Activated", "button.Activated", "UltimateCharge",
        "math.clamp(rawValue, 0, 100)", "abilityNames",
    ):
        require(token in hud, f"adaptive HUD requirement missing: {token}")
    for forbidden in ("RemoteEvent", "Humanoid.Health =",
                      "LoadCharacter(", "HumanoidDescription", "WalkSpeed ="):
        require(forbidden not in hud, f"presentation HUD must not perform gameplay/avatar mutation: {forbidden}")
    require(hud.count(":FireServer(") == 2,
            "HUD may send only the two allow-listed moveset selection requests")
    require("FireServer(MovesetConfig.DEFAULT_MOVESET)" in hud
            and "FireServer(MovesetConfig.EARLY_ACCESS_MOVESET)" in hud,
            "HUD selection requests must use shared allow-listed identifiers")
    require("ResetOnSpawn = false" in hud, "HUD must persist across character respawns")
    require("Native health" in hud or "Native health" in hud_doc,
            "native health display preservation must be documented")
    for token in ("studio", "portrait", "landscape", "gamepad", "touch", "not completed"):
        require(token in hud_doc.lower(), f"HUD manual release gates missing: {token}")
    print("PASS: adaptive HUD test place is isolated and preserves the vanilla avatar/movement baseline.")
    print("PASS: HUD adapts to PreferredInput, viewport size, and orientation using Roblox safe insets.")
    print("PASS: HUD contains no ability RemoteEvent calls or avatar/movement mutation.")
    print("NOTE: Roblox Studio viewport, touch, and gamepad runtime tests remain manual.")

    # Phase 5 moveset selection: isolated server-authoritative entitlement test.
    moveset_project = load("moveset-test.project.json")
    moveset_tree = moveset_project.get("tree", {})
    require(moveset_project.get("name") == "SupremeBattlegroundsPhase5MovesetTest",
            "Phase 5 project name mismatch")
    moveset_base = moveset_tree.get("ServerScriptService", {}).get("StandardBaseline", {})
    require(moveset_base.get("$path") == "src/server/StandardBaseline.server.lua",
            "Phase 5 test must preserve the standard baseline world")
    moveset_starter = moveset_tree.get("StarterPlayer", {})
    moveset_props = moveset_starter.get("$properties", {})
    require(moveset_props.get("LoadCharacterAppearance") is True,
            "Phase 5 must preserve player avatar appearance")
    require(moveset_props.get("CharacterWalkSpeed") == 16 and moveset_props.get("CameraMode") == "Classic",
            "Phase 5 must preserve baseline movement/camera")
    replicated = moveset_tree.get("ReplicatedStorage", {})
    shared = replicated.get("Shared", {})
    require(shared.get("MovesetConfig", {}).get("$path") == "src/shared/MovesetConfig.lua",
            "shared moveset config mapping incorrect")
    remotes = replicated.get("Remotes", {})
    require(remotes.get("MovesetRequest", {}).get("$className") == "RemoteEvent",
            "MovesetRequest missing")
    require(remotes.get("MovesetState", {}).get("$className") == "RemoteEvent",
            "MovesetState missing")
    server_scripts = moveset_tree.get("ServerScriptService", {})
    require(server_scripts.get("MovesetTest", {}).get("$path") == "src/server/MovesetTest.server.lua",
            "Phase 5 server entry mapping incorrect")
    moveset_service_node = server_scripts.get("Services", {}).get("MovesetService", {})
    require(moveset_service_node.get("$path") == "src/server/Services/MovesetService.lua",
            "MovesetService mapping incorrect")
    moveset_hud_node = moveset_starter.get("StarterPlayerScripts", {}).get("SupremeBattlegroundsHUD", {})
    require(moveset_hud_node.get("$path") == "src/client/HUD.client.lua",
            "Phase 5 HUD mapping incorrect")

    moveset_config = read("src/shared/MovesetConfig.lua")
    moveset_service = read("src/server/Services/MovesetService.lua")
    moveset_entry = read("src/server/MovesetTest.server.lua")
    moveset_hud = read("src/client/HUD.client.lua")
    moveset_doc = read("docs/PHASE_5_MOVESET_SELECTION_TEST.md")
    require("DEFAULT_MOVESET = \"TheOrdinary\"" in moveset_config,
            "The Ordinary must be the free default")
    require("EARLY_ACCESS_MOVESET = \"EarlyAccess\"" in moveset_config,
            "Early Access moveset identifier missing")
    require("EARLY_ACCESS_GAME_PASS_ID = 0" in moveset_config,
            "Game Pass must remain disabled until a real experience pass ID is configured")
    for token in (
        "UserOwnsGamePassAsync", "PromptGamePassPurchaseFinished",
        "typeof(requested) ~= \"string\"", "#requested > 32",
        "REQUEST_INTERVAL", "UNKNOWN_MOVESET", "LOCKED",
        "player:SetAttribute(\"SelectedMoveset\"", "player:SetAttribute(\"HasEarlyAccessMoveset\"",
        "states[player] = nil", "pcall(function()",
    ):
        require(token in moveset_service, f"server moveset security/lifecycle missing: {token}")
    require("FireServer" not in moveset_service and "PromptGamePassPurchase(" not in moveset_service,
            "server service must not issue client purchase prompts or client-originated requests")
    require("LoadCharacter(" not in moveset_service and "HumanoidDescription" not in moveset_service,
            "moveset service must not replace or mutate player avatars")
    for token in ("FireServer(MovesetConfig.DEFAULT_MOVESET)",
                  "FireServer(MovesetConfig.EARLY_ACCESS_MOVESET)",
                  "PromptGamePassPurchase(player, passId)",
                  "HasEarlyAccessMoveset", "SelectedMoveset"):
        require(token in moveset_hud, f"moveset HUD integration missing: {token}")
    for forbidden in ("Humanoid.Health =", "WalkSpeed =", "LoadCharacter(",
                      "HumanoidDescription", "SetAttribute(\"SelectedMoveset\""):
        require(forbidden not in moveset_hud,
                f"client HUD must not own moveset/avatar/gameplay state: {forbidden}")
    require("moveset-test.project.json" in moveset_doc and "Studio" in moveset_doc,
            "Phase 5 manual test documentation incomplete")
    require("not been performed" in moveset_doc.lower(),
            "Phase 5 must disclose unperformed Studio tests")
    print("PASS: Phase 5 test place is isolated and preserves the vanilla R6/avatar/movement contract.")
    print("PASS: server validates exact moveset IDs, rate limits requests, and owns replicated selection attributes.")
    print("PASS: Early Access fails closed until server-side Game Pass ownership is verified.")
    print("PASS: HUD prompts purchase only with a configured ID and cannot grant entitlement or mutate avatars.")
    print("NOTE: Studio, multiplayer, and live Game Pass purchase tests remain manual.")


if __name__ == "__main__":
    main()
