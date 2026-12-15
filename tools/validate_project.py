#!/usr/bin/env python3
"""Semantic checks for the clean Roblox baseline Rojo project."""
from __future__ import annotations
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
PROJECT_FILE = ROOT / "default.project.json"

def require(condition: bool, message: str) -> None:
    if not condition:
        raise SystemExit(f"PROJECT VALIDATION FAILED: {message}")

project = json.loads(PROJECT_FILE.read_text(encoding="utf-8"))
tree = project.get("tree", {})
require(project.get("name") == "SupremeBattlegrounds", "Rojo project name must be SupremeBattlegrounds")
require(tree.get("$className") == "DataModel", "root must map to DataModel")

baseline_node = tree.get("ServerScriptService", {}).get("StandardBaseline", {})
require(baseline_node.get("$path") == "src/server/StandardBaseline.server.lua",
        "only the standard baseline server script should be mounted")
require((ROOT / baseline_node["$path"]).is_file(), "standard baseline server script is missing")

starter_properties = tree.get("StarterPlayer", {}).get("$properties", {})
expected_properties = {
    "CameraMode": "Classic",
    "CharacterUseJumpPower": True,
    "CharacterWalkSpeed": 16,
    "DevComputerCameraMovementMode": "UserChoice",
    "DevComputerMovementMode": "UserChoice",
    "DevTouchCameraMovementMode": "UserChoice",
    "DevTouchMovementMode": "UserChoice",
    "LoadCharacterAppearance": True,
}
for key, value in expected_properties.items():
    require(starter_properties.get(key) == value, f"StarterPlayer.{key} must be {value!r}")

require("StarterPlayerScripts" not in tree.get("StarterPlayer", {}),
        "custom client scripts must stay unmounted in the vanilla baseline")
require("ReplicatedStorage" not in tree,
        "custom remotes/modules must stay unmounted in the vanilla baseline")

source = (ROOT / "src/server/StandardBaseline.server.lua").read_text(encoding="utf-8")
for required in (
    'Instance.new("Part")', 'baseplate.Name = "Baseplate"',
    'Vector3.new(512, 20, 512)', 'Instance.new("SpawnLocation")',
    'spawn.Neutral = true', 'spawn.AllowTeamChangeOnTouch = false',
):
    require(required in source, f"baseline world is missing {required}")

for forbidden in ("TrainingDummy", "Neon", "DashRequest", "CombatRequest", "ScreenGui"):
    require(forbidden not in source, f"baseline world must not include custom gameplay element: {forbidden}")

print("PROJECT VALIDATION PASSED")
print("Active place: standard Baseplate + neutral SpawnLocation.")
print("StarterPlayer: default appearance, Classic camera, normal movement modes.")
print("Custom combat, HUD, movement, remotes, and prototype arena are not mounted.")
print("R6 Only + Standard R6 animation pack must be selected in Studio Avatar Settings.")
