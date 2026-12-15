--!strict
-- Supreme Battlegrounds: isolated Phase 2 arena greybox builder.
-- This module does not run automatically and is intentionally unmounted
-- from the vanilla baseline until the Studio acceptance gate is passed.

local Workspace = game:GetService("Workspace")

local ArenaGreybox = {}

local ROOT_NAME = "SupremeBattlegrounds_ArenaGreybox"
local BUILD_VERSION = 1

type BuildOptions = {
    ReplaceDefaultBaseplate: boolean?,
}

type GeometrySpec = {
    Name: string,
    Size: Vector3,
    Position: Vector3,
    Material: Enum.Material,
    Color: Color3,
}

local GEOMETRY_SPECS: {GeometrySpec} = {
    {
        Name = "ArenaFloor",
        Size = Vector3.new(176, 4, 176),
        Position = Vector3.new(0, -2, 0),
        Material = Enum.Material.Concrete,
        Color = Color3.fromRGB(94, 98, 105),
    },
    {
        Name = "Boundary_North",
        Size = Vector3.new(176, 20, 4),
        Position = Vector3.new(0, 10, -86),
        Material = Enum.Material.Concrete,
        Color = Color3.fromRGB(63, 68, 75),
    },
    {
        Name = "Boundary_South",
        Size = Vector3.new(176, 20, 4),
        Position = Vector3.new(0, 10, 86),
        Material = Enum.Material.Concrete,
        Color = Color3.fromRGB(63, 68, 75),
    },
    {
        Name = "Boundary_East",
        Size = Vector3.new(4, 20, 176),
        Position = Vector3.new(86, 10, 0),
        Material = Enum.Material.Concrete,
        Color = Color3.fromRGB(63, 68, 75),
    },
    {
        Name = "Boundary_West",
        Size = Vector3.new(4, 20, 176),
        Position = Vector3.new(-86, 10, 0),
        Material = Enum.Material.Concrete,
        Color = Color3.fromRGB(63, 68, 75),
    },
    {
        Name = "Pillar_NorthWest",
        Size = Vector3.new(8, 8, 8),
        Position = Vector3.new(-30, 4, -30),
        Material = Enum.Material.Metal,
        Color = Color3.fromRGB(79, 85, 93),
    },
    {
        Name = "Pillar_NorthEast",
        Size = Vector3.new(8, 8, 8),
        Position = Vector3.new(30, 4, -30),
        Material = Enum.Material.Metal,
        Color = Color3.fromRGB(79, 85, 93),
    },
    {
        Name = "Pillar_SouthWest",
        Size = Vector3.new(8, 8, 8),
        Position = Vector3.new(-30, 4, 30),
        Material = Enum.Material.Metal,
        Color = Color3.fromRGB(79, 85, 93),
    },
    {
        Name = "Pillar_SouthEast",
        Size = Vector3.new(8, 8, 8),
        Position = Vector3.new(30, 4, 30),
        Material = Enum.Material.Metal,
        Color = Color3.fromRGB(79, 85, 93),
    },
}

local SPAWN_POSITIONS: {Vector3} = {
    Vector3.new(0, 0.5, -64),
    Vector3.new(45.25, 0.5, -45.25),
    Vector3.new(64, 0.5, 0),
    Vector3.new(45.25, 0.5, 45.25),
    Vector3.new(0, 0.5, 64),
    Vector3.new(-45.25, 0.5, 45.25),
    Vector3.new(-64, 0.5, 0),
    Vector3.new(-45.25, 0.5, -45.25),
}

local function makeSolidPart(parent: Instance, spec: GeometrySpec): Part
    local part = Instance.new("Part")
    part.Name = spec.Name
    part.Size = spec.Size
    part.Position = spec.Position
    part.Material = spec.Material
    part.Color = spec.Color
    part.Anchored = true
    part.CanCollide = true
    part.CanTouch = false
    part.CanQuery = true
    part.TopSurface = Enum.SurfaceType.Smooth
    part.BottomSurface = Enum.SurfaceType.Smooth
    part.Parent = parent
    return part
end

local function makeSpawn(parent: Instance, index: number, position: Vector3): SpawnLocation
    local spawn = Instance.new("SpawnLocation")
    spawn.Name = string.format("Spawn_%02d", index)
    spawn.Size = Vector3.new(8, 1, 8)
    spawn.Position = position
    spawn.Material = Enum.Material.SmoothPlastic
    spawn.Color = Color3.fromRGB(110, 116, 125)
    spawn.Transparency = 0.15
    spawn.Anchored = true
    spawn.CanCollide = true
    spawn.CanTouch = false
    spawn.CanQuery = true
    spawn.Neutral = true
    spawn.Enabled = true
    spawn.AllowTeamChangeOnTouch = false
    -- Duration is deliberately left at the Roblox engine default until
    -- spawn-protection behavior is designed and tested with combat.
    spawn.Parent = parent
    return spawn
end

local function countChildrenOfClass(parent: Instance, className: string): number
    local count = 0
    for _, child in ipairs(parent:GetChildren()) do
        if child:IsA(className) then
            count += 1
        end
    end
    return count
end

local function validateExistingArena(root: Folder): (Folder, Folder)
    local geometry = root:FindFirstChild("Geometry")
    local spawns = root:FindFirstChild("Spawns")
    if not geometry or not geometry:IsA("Folder") then
        error("Existing arena root is missing its Geometry folder.")
    end
    if not spawns or not spawns:IsA("Folder") then
        error("Existing arena root is missing its Spawns folder.")
    end

    if #geometry:GetChildren() ~= #GEOMETRY_SPECS then
        error("Existing arena geometry is incomplete or contains unexpected children.")
    end
    if #spawns:GetChildren() ~= #SPAWN_POSITIONS then
        error("Existing arena spawn set is incomplete or contains unexpected children.")
    end

    if countChildrenOfClass(geometry, "Part") ~= #GEOMETRY_SPECS then
        error("Existing arena geometry contains unexpected instance classes.")
    end
    if countChildrenOfClass(spawns, "SpawnLocation") ~= #SPAWN_POSITIONS then
        error("Existing arena spawn folder contains unexpected instance classes.")
    end

    return geometry, spawns
end

local function optionallyReplaceDefaultBaseplate(enabled: boolean)
    if not enabled then
        return
    end

    local baseplate = Workspace:FindFirstChild("Baseplate")
    if baseplate and baseplate:IsA("BasePart") then
        baseplate:Destroy()
    end
end

function ArenaGreybox.Build(options: BuildOptions?): Folder
    local shouldReplaceBaseplate = options ~= nil
        and options.ReplaceDefaultBaseplate == true

    local existing = Workspace:FindFirstChild(ROOT_NAME)
    if existing then
        if not existing:IsA("Folder") then
            error("Arena root name is already used by a non-Folder instance.")
        end

        validateExistingArena(existing)
        optionallyReplaceDefaultBaseplate(shouldReplaceBaseplate)
        return existing
    end

    local root = Instance.new("Folder")
    root.Name = ROOT_NAME
    root:SetAttribute("BuildVersion", BUILD_VERSION)
    root.Parent = Workspace

    local success, buildError = pcall(function()
        local geometry = Instance.new("Folder")
        geometry.Name = "Geometry"
        geometry.Parent = root

        local spawns = Instance.new("Folder")
        spawns.Name = "Spawns"
        spawns.Parent = root

        for _, spec in ipairs(GEOMETRY_SPECS) do
            makeSolidPart(geometry, spec)
        end

        for index, position in ipairs(SPAWN_POSITIONS) do
            makeSpawn(spawns, index, position)
        end

        validateExistingArena(root)
    end)

    if not success then
        root:Destroy()
        error(buildError)
    end

    -- Remove only the exact default Baseplate, and only after all arena
    -- geometry and spawn definitions have been created and validated.
    optionallyReplaceDefaultBaseplate(shouldReplaceBaseplate)

    print("[SUPREME BATTLEGROUNDS] Arena greybox V1 built successfully.")
    return root
end

return ArenaGreybox
