#!/usr/bin/env python3
"""Semantic checks for the Supreme Battlegrounds Rojo project."""
from __future__ import annotations

import json
import re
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

mappings = {
    "shared modules": ("ReplicatedStorage", "Shared", "$path"),
    "server scripts": ("ServerScriptService", "Server", "$path"),
    "client scripts": ("StarterPlayer", "StarterPlayerScripts", "Client", "$path"),
}

for label, keys in mappings.items():
    node = tree
    for key in keys:
        node = node.get(key) if isinstance(node, dict) else None
    require(isinstance(node, str), f"missing Rojo path mapping for {label}")
    require((ROOT / node).is_dir(), f"mapped directory does not exist for {label}: {node}")

remotes_node = tree.get("ReplicatedStorage", {}).get("Remotes", {})
require(remotes_node.get("$className") == "Folder", "ReplicatedStorage.Remotes must be a Folder")

server_file = ROOT / "src/server/Bootstrap.server.lua"
combat_file = ROOT / "src/client/Combat.client.lua"
movement_file = ROOT / "src/client/Movement.client.lua"
hud_file = ROOT / "src/client/HUD.client.lua"
for path in (server_file, combat_file, movement_file, hud_file):
    require(path.is_file(), f"required runtime file is missing: {path.relative_to(ROOT)}")

server_source = server_file.read_text(encoding="utf-8")
client_sources = combat_file.read_text(encoding="utf-8") + "\n" + movement_file.read_text(encoding="utf-8")
hud_source = hud_file.read_text(encoding="utf-8")

server_remotes = set(re.findall(r'getOrCreateRemote\("([^"]+)"\)', server_source))
client_remotes = set(re.findall(r'Remotes:WaitForChild\("([^"]+)"\)', client_sources))
client_remotes.update(re.findall(r'WaitForChild\("Remotes"\):WaitForChild\("([^"]+)"\)', client_sources))

require(bool(client_remotes), "no client RemoteEvent dependencies were discovered")
require(client_remotes == server_remotes,
        f"client/server RemoteEvent mismatch; client-only={sorted(client_remotes - server_remotes)}, "
        f"server-only={sorted(server_remotes - client_remotes)}")

require("SetCoreGuiEnabled(Enum.CoreGuiType.Health, false)" not in hud_source,
        "HUD must not disable Roblox's native health display")

# Regression guards added during the source-level debugging pass.
require("hitRequestQueued" in server_source,
        "early animation hit markers must be queued, not silently discarded")
require("initializedPlayers" in server_source
        and "humanoidStateConnections" in server_source
        and "oldConnection:Disconnect()" in server_source
        and "stateConnection:Disconnect()" in server_source,
        "player/character lifecycle setup must be idempotent and clean up state listeners")
require('workspace:GetPropertyChangedSignal("CurrentCamera")' in client_sources,
        "sprint FOV must follow replacement CurrentCamera instances")
require("SupremeWhiffStreak" in client_sources,
        "accepted swings without a target must have a lightweight whiff response")
require("SupremeImpactDust" in client_sources
        and "Enum.Material.SmoothPlastic" in client_sources
        and '"ChaosFinisherSlash"' in client_sources,
        "ordinary-character impact and grounded finisher feedback must use subdued materials")

character_doc = ROOT / "docs/CHARACTER_01_THE_ORDINARY.md"
require(character_doc.is_file(), "The Ordinary character design sheet is missing")
character_source = character_doc.read_text(encoding="utf-8")
for required_phrase in ("No passive aura", "Passing By", "Loose Change", "Not Now", "Just a Step"):
    require(required_phrase in character_source,
            f"The Ordinary design sheet is missing required decision: {required_phrase}")

print("PROJECT VALIDATION PASSED")
print(f"Mapped directories: {len(mappings)}")
print(f"Client/server RemoteEvents match: {', '.join(sorted(client_remotes))}")
print("Native Roblox health display is not disabled by the HUD.")
