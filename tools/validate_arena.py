#!/usr/bin/env python3
"""Static geometry and safety checks for the isolated Arena Greybox module."""
from __future__ import annotations

import json
import math
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SOURCE_PATH = ROOT / "src/server/World/ArenaGreybox.lua"
PROJECT_PATH = ROOT / "default.project.json"


def require(condition: bool, message: str) -> None:
    if not condition:
        raise SystemExit(f"ARENA VALIDATION FAILED: {message}")


source = SOURCE_PATH.read_text(encoding="utf-8")
project = json.loads(PROJECT_PATH.read_text(encoding="utf-8"))
tree = project.get("tree", {})

require("--!strict" in source, "arena builder must use --!strict")
require('local ROOT_NAME = "SupremeBattlegrounds_ArenaGreybox"' in source,
        "arena root name changed unexpectedly")

# Keep the normal Roblox baseline active; the arena must stay isolated for now.
server_scripts = tree.get("ServerScriptService", {})
require(set(server_scripts.keys()) == {"StandardBaseline"},
        "only StandardBaseline may be mounted in ServerScriptService")
require(server_scripts.get("StandardBaseline", {}).get("$path")
        == "src/server/StandardBaseline.server.lua",
        "the vanilla baseline server script must remain active")
require("ReplicatedStorage" not in tree,
        "custom remotes/client modules must remain unmounted")
require(not re.search(r"ArenaGreybox", json.dumps(tree)),
        "ArenaGreybox must not be mounted before Studio acceptance")

# Parse the authored geometry definitions from the Luau source.
geometry_match = re.search(
    r"local GEOMETRY_SPECS: \{GeometrySpec\} = \{(.*?)\n\}",
    source,
    re.DOTALL,
)
require(geometry_match is not None, "could not parse GEOMETRY_SPECS")

geometry_block = geometry_match.group(1)
geometry_names = re.findall(r'Name = "([^"]+)"', geometry_block)
expected_geometry_names = {
    "ArenaFloor",
    "Boundary_North",
    "Boundary_South",
    "Boundary_East",
    "Boundary_West",
    "Pillar_NorthWest",
    "Pillar_NorthEast",
    "Pillar_SouthWest",
    "Pillar_SouthEast",
}
require(len(geometry_names) == 9, "expected exactly nine geometry definitions")
require(set(geometry_names) == expected_geometry_names,
        "geometry names do not match the approved greybox layout")

# Verify exact world dimensions and placement, not only object counts.
expected_geometry_specs = {
    "ArenaFloor": ("Vector3.new(176, 4, 176)", "Vector3.new(0, -2, 0)"),
    "Boundary_North": ("Vector3.new(176, 20, 4)", "Vector3.new(0, 10, -86)"),
    "Boundary_South": ("Vector3.new(176, 20, 4)", "Vector3.new(0, 10, 86)"),
    "Boundary_East": ("Vector3.new(4, 20, 176)", "Vector3.new(86, 10, 0)"),
    "Boundary_West": ("Vector3.new(4, 20, 176)", "Vector3.new(-86, 10, 0)"),
    "Pillar_NorthWest": ("Vector3.new(8, 8, 8)", "Vector3.new(-30, 4, -30)"),
    "Pillar_NorthEast": ("Vector3.new(8, 8, 8)", "Vector3.new(30, 4, -30)"),
    "Pillar_SouthWest": ("Vector3.new(8, 8, 8)", "Vector3.new(-30, 4, 30)"),
    "Pillar_SouthEast": ("Vector3.new(8, 8, 8)", "Vector3.new(30, 4, 30)"),
}
for name, (expected_size, expected_position) in expected_geometry_specs.items():
    entry_match = re.search(
        r'\{\s*Name = "' + re.escape(name) + r'",(.*?)\n    \},',
        geometry_block,
        re.DOTALL,
    )
    require(entry_match is not None, f"missing geometry definition: {name}")
    entry = entry_match.group(1)
    require(f"Size = {expected_size}" in entry,
            f"{name} has an unexpected size")
    require(f"Position = {expected_position}" in entry,
            f"{name} has an unexpected position")

# Parse and check the eight spawn coordinates.
spawn_match = re.search(
    r"local SPAWN_POSITIONS: \{Vector3\} = \{(.*?)\n\}",
    source,
    re.DOTALL,
)
require(spawn_match is not None, "could not parse SPAWN_POSITIONS")
spawn_vectors = re.findall(
    r"Vector3\.new\(\s*(-?\d+(?:\.\d+)?)\s*,\s*"
    r"(-?\d+(?:\.\d+)?)\s*,\s*(-?\d+(?:\.\d+)?)\s*\)",
    spawn_match.group(1),
)
spawns = [(float(x), float(y), float(z)) for x, y, z in spawn_vectors]
expected_spawns = [
    (0.0, 0.5, -64.0),
    (45.25, 0.5, -45.25),
    (64.0, 0.5, 0.0),
    (45.25, 0.5, 45.25),
    (0.0, 0.5, 64.0),
    (-45.25, 0.5, 45.25),
    (-64.0, 0.5, 0.0),
    (-45.25, 0.5, -45.25),
]
require(len(spawns) == 8, "expected exactly eight spawn positions")
require(spawns == expected_spawns, "spawn coordinates differ from the approved spec")
require(len(set(spawns)) == 8, "spawn positions must be unique")

# All pads must sit on the floor and form a ring of approximately 64 studs.
for index, (x, y, z) in enumerate(spawns, start=1):
    require(math.isclose(y, 0.5, abs_tol=1e-6),
            f"spawn {index} is not at the approved floor height")
    radius = math.hypot(x, z)
    require(63.9 <= radius <= 64.1,
            f"spawn {index} is outside the approved spawn ring")

# Check the spawn-pad edges remain comfortably inside the inner wall face.
# Floor half-extent is 88; wall inner face is at 84; spawn half-size is 4.
inner_wall_face = 84.0
spawn_half_size = 4.0
for index, (x, _y, z) in enumerate(spawns, start=1):
    wall_margin = min(inner_wall_face - abs(x), inner_wall_face - abs(z)) - spawn_half_size
    require(wall_margin >= 15.0,
            f"spawn {index} is too close to the arena boundary")

# Check clearance between each spawn pad and every pillar footprint.
pillar_centres = [(-30.0, -30.0), (30.0, -30.0), (-30.0, 30.0), (30.0, 30.0)]
pillar_half_extent = 4.0
for index, (sx, _sy, sz) in enumerate(spawns, start=1):
    for px, pz in pillar_centres:
        dx = max(abs(sx - px) - pillar_half_extent - spawn_half_size, 0.0)
        dz = max(abs(sz - pz) - pillar_half_extent - spawn_half_size, 0.0)
        clearance = math.hypot(dx, dz)
        require(clearance >= 10.0,
                f"spawn {index} is too close to a central pillar")

# Geometry must be static and queryable; touch behavior is intentionally absent.
solid_builder = source.split("local function makeSolidPart", 1)[1].split(
    "local function makeSpawn", 1
)[0]
spawn_builder = source.split("local function makeSpawn", 1)[1].split(
    "local function countChildrenOfClass", 1
)[0]
for block_name, block in (("solid geometry", solid_builder), ("spawn pads", spawn_builder)):
    require("Anchored = true" in block, f"{block_name} must be anchored")
    require("CanCollide = true" in block, f"{block_name} must remain collidable")
    require("CanTouch = false" in block, f"{block_name} must not create touch behavior")
    require("CanQuery = true" in block, f"{block_name} must remain queryable")

for required in (
    "spawn.Neutral = true",
    "spawn.Enabled = true",
    "spawn.AllowTeamChangeOnTouch = false",
    'local geometry = Instance.new("Folder")',
    'local spawns = Instance.new("Folder")',
    "validateExistingArena(root)",
    'local baseplate = Workspace:FindFirstChild("Baseplate")',
    "baseplate:Destroy()",
    "root:Destroy()",
):
    require(required in source, f"builder is missing required safety behavior: {required}")

require("spawn.Duration =" not in source,
        "spawn protection duration must remain at the engine default in Phase 2")
require('Instance.new("Humanoid")' not in source,
        "the map builder must not create custom characters or NPCs")
require('Instance.new("Script")' not in source,
        "the map builder must not inject scripts into Workspace")
require("ParticleEmitter" not in source and "Trail" not in source,
        "Phase 2 map must not add effects")
require("Workspace.Gravity =" not in source,
        "the arena builder must not modify global gravity")

require(source.count("baseplate:Destroy()") == 1,
        "only the exact default Baseplate may be destroyed")
require(source.count("root:Destroy()") == 1,
        "rollback may destroy only the partial arena root")
require("Workspace:ClearAllChildren()" not in source,
        "builder must not clear Workspace")
require("validateExistingArena(existing)" in source,
        "repeated builds must validate the existing arena before reuse")
require("options.ReplaceDefaultBaseplate == true" in source,
        "Baseplate replacement must require an explicit true option")

# Baseplate replacement is opt-in and must happen only after successful validation.
validation_index = source.index("validateExistingArena(root)", source.index("function ArenaGreybox.Build"))
replacement_index = source.index("optionallyReplaceDefaultBaseplate(shouldReplaceBaseplate)", validation_index)
require(replacement_index > validation_index,
        "default Baseplate may only be replaced after arena geometry validation")


# Validate the dedicated test project without changing the main place.
arena_project_path = ROOT / "arena-test.project.json"
require(arena_project_path.is_file(), "dedicated arena test project is missing")
arena_project = json.loads(arena_project_path.read_text(encoding="utf-8"))
require(arena_project.get("name") == "SupremeBattlegroundsArenaGreyboxTest",
        "arena test project name is incorrect")
arena_tree = arena_project.get("tree", {})
arena_server = arena_tree.get("ServerScriptService", {})
require(set(arena_server.keys()) == {"World", "ArenaGreyboxTest"},
        "arena test project must mount only the builder module and test entry point")
require(arena_server.get("World", {}).get("$className") == "Folder",
        "arena test World container must explicitly map to Folder")
require(arena_server.get("World", {}).get("ArenaGreybox", {}).get("$path")
        == "src/server/World/ArenaGreybox.lua",
        "arena test project does not mount the expected builder module")
require(arena_server.get("ArenaGreyboxTest", {}).get("$path")
        == "src/server/ArenaGreyboxTest.server.lua",
        "arena test project does not mount the expected test bootstrap")
require((ROOT / "src/server/ArenaGreyboxTest.server.lua").is_file(),
        "arena test bootstrap source is missing")
require("ArenaGreybox.Build()" in (ROOT / "src/server/ArenaGreyboxTest.server.lua").read_text(encoding="utf-8"),
        "dedicated test bootstrap must explicitly build the arena")
require("ReplicatedStorage" not in arena_tree,
        "the arena-only test project must not mount unrelated shared/client code")
require("StarterCharacter" not in json.dumps(arena_tree),
        "the test place must not replace player avatars")

expected_starter_properties = {
    "CameraMode": "Classic",
    "CharacterUseJumpPower": True,
    "CharacterWalkSpeed": 16,
    "DevComputerCameraMovementMode": "UserChoice",
    "DevComputerMovementMode": "UserChoice",
    "DevTouchCameraMovementMode": "UserChoice",
    "DevTouchMovementMode": "UserChoice",
    "LoadCharacterAppearance": True,
}
arena_starter_properties = arena_tree.get("StarterPlayer", {}).get("$properties", {})
for key, value in expected_starter_properties.items():
    require(arena_starter_properties.get(key) == value,
            f"arena test StarterPlayer.{key} must be {value!r}")

print("ARENA VALIDATION PASSED")
print("Geometry: 1 floor, 4 perimeter walls, 4 central pillars.")
print("Spawns: 8 unique, symmetric positions with verified margins.")
print("Physics: anchored, collidable, non-touch, queryable static parts.")
print("Safety: module remains unmounted; Baseplate replacement is opt-in.")
