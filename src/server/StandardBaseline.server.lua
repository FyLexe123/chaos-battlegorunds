--!strict
-- Supreme Battlegrounds: clean Roblox Baseplate starting world.
-- This intentionally contains no custom arena, dummy, combat, HUD, or effects.
-- Roblox supplies the player's normal R6 avatar, camera, controls, and CoreGui.

local Workspace = game:GetService("Workspace")

local function ensureBaseplate()
    local existing = Workspace:FindFirstChild("Baseplate")
    if existing and existing:IsA("BasePart") then
        return existing
    end

    local baseplate = Instance.new("Part")
    baseplate.Name = "Baseplate"
    baseplate.Anchored = true
    baseplate.Size = Vector3.new(512, 20, 512)
    baseplate.Position = Vector3.new(0, -10, 0)
    baseplate.Material = Enum.Material.Plastic
    baseplate.Color = Color3.fromRGB(99, 95, 98)
    baseplate.TopSurface = Enum.SurfaceType.Studs
    baseplate.BottomSurface = Enum.SurfaceType.Inlet
    baseplate.Parent = Workspace
    return baseplate
end

local function ensureSpawn()
    local existing = Workspace:FindFirstChild("SpawnLocation")
    if existing and existing:IsA("SpawnLocation") then
        return existing
    end

    local spawn = Instance.new("SpawnLocation")
    spawn.Name = "SpawnLocation"
    spawn.Anchored = true
    spawn.Size = Vector3.new(6, 1, 6)
    spawn.Position = Vector3.new(0, 0.5, 0)
    spawn.Neutral = true
    spawn.AllowTeamChangeOnTouch = false
    spawn.Parent = Workspace
    return spawn
end

ensureBaseplate()
ensureSpawn()

print("[SUPREME BATTLEGROUNDS] Standard Roblox Baseplate world ready.")
