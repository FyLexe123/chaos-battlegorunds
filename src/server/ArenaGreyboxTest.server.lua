--!strict
-- Dedicated Phase 2 test-place entry point.
-- This script is mounted only by arena-test.project.json.
-- It must never be added to the main vanilla baseline project.

local ServerScriptService = game:GetService("ServerScriptService")

local worldFolder = ServerScriptService:WaitForChild("World")
local moduleInstance = worldFolder:WaitForChild("ArenaGreybox")
assert(moduleInstance:IsA("ModuleScript"), "ArenaGreybox ModuleScript is missing.")

local ArenaGreybox = require(moduleInstance)
local arenaRoot = ArenaGreybox.Build()

assert(arenaRoot:IsDescendantOf(workspace), "Arena greybox was not parented to Workspace.")

print("[SUPREME BATTLEGROUNDS] Phase 2 arena test place initialized.")
