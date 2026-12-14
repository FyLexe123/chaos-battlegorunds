--!strict
-- Studio-only greybox arena and training target for combat verification.
-- This module never creates test geometry in a live server.

local Workspace = game:GetService("Workspace")

local StudioTestWorld = {}

local WORLD_NAME = "ChaosArena_StudioTestWorld"

local function makePart(
    parent: Instance,
    name: string,
    size: Vector3,
    position: Vector3,
    color: Color3,
    material: Enum.Material,
    anchored: boolean,
    canCollide: boolean
): Part
    local part = Instance.new("Part")
    part.Name = name
    part.Size = size
    part.Position = position
    part.Color = color
    part.Material = material
    part.Anchored = anchored
    part.CanCollide = canCollide
    part.CanTouch = false
    part.CanQuery = true
    part.TopSurface = Enum.SurfaceType.Smooth
    part.BottomSurface = Enum.SurfaceType.Smooth
    part.Parent = parent
    return part
end

local function weldToRoot(root: BasePart, part: BasePart)
    local weld = Instance.new("WeldConstraint")
    weld.Part0 = root
    weld.Part1 = part
    weld.Parent = root
end

local function createTrainingDummy(parent: Instance, position: Vector3)
    local model = Instance.new("Model")
    model.Name = "ChaosTrainingDummy"
    model.Parent = parent

    local root = makePart(
        model,
        "HumanoidRootPart",
        Vector3.new(2, 2, 1),
        position,
        Color3.fromRGB(25, 25, 30),
        Enum.Material.SmoothPlastic,
        false,
        false
    )
    root.Transparency = 1
    root.Massless = false

    local bodyParts = {
        {name = "Torso", size = Vector3.new(2, 2, 1), offset = Vector3.new(0, 0, 0), color = Color3.fromRGB(48, 58, 72), collide = true},
        {name = "Head", size = Vector3.new(1.25, 1.25, 1.25), offset = Vector3.new(0, 1.65, 0), color = Color3.fromRGB(100, 120, 140), collide = false},
        {name = "Left Arm", size = Vector3.new(0.9, 2, 0.9), offset = Vector3.new(-1.45, 0, 0), color = Color3.fromRGB(70, 90, 112), collide = false},
        {name = "Right Arm", size = Vector3.new(0.9, 2, 0.9), offset = Vector3.new(1.45, 0, 0), color = Color3.fromRGB(70, 90, 112), collide = false},
        {name = "Left Leg", size = Vector3.new(0.95, 2, 0.95), offset = Vector3.new(-0.5, -2, 0), color = Color3.fromRGB(38, 45, 58), collide = true},
        {name = "Right Leg", size = Vector3.new(0.95, 2, 0.95), offset = Vector3.new(0.5, -2, 0), color = Color3.fromRGB(38, 45, 58), collide = true},
    }

    for _, info in ipairs(bodyParts) do
        local part = makePart(
            model,
            info.name,
            info.size,
            position + info.offset,
            info.color,
            Enum.Material.SmoothPlastic,
            false,
            info.collide
        )
        part.Massless = true
        weldToRoot(root, part)
    end

    model.PrimaryPart = root

    local humanoid = Instance.new("Humanoid")
    humanoid.Name = "Humanoid"
    humanoid.DisplayName = "Training Dummy"
    humanoid.MaxHealth = 1000
    humanoid.Health = 1000
    humanoid.WalkSpeed = 0
    humanoid.JumpPower = 0
    humanoid.AutoRotate = false
    humanoid.BreakJointsOnDeath = false
    humanoid.RequiresNeck = false
    humanoid.Parent = model

    local head = model:FindFirstChild("Head") :: BasePart
    local billboard = Instance.new("BillboardGui")
    billboard.Name = "TrainingDummyLabel"
    billboard.Size = UDim2.fromOffset(170, 48)
    billboard.StudsOffset = Vector3.new(0, 1.25, 0)
    billboard.AlwaysOnTop = true
    billboard.Adornee = head
    billboard.Parent = head

    local label = Instance.new("TextLabel")
    label.Size = UDim2.fromScale(1, 1)
    label.BackgroundTransparency = 1
    label.TextColor3 = Color3.fromRGB(225, 240, 255)
    label.TextStrokeTransparency = 0.35
    label.Font = Enum.Font.GothamBold
    label.TextScaled = true
    label.Text = "TRAINING DUMMY  |  1000 HP"
    label.Parent = billboard

    humanoid.HealthChanged:Connect(function(health)
        label.Text = "TRAINING DUMMY  |  " .. tostring(math.max(0, math.floor(health))) .. " HP"
    end)

    humanoid.Died:Connect(function()
        task.delay(1.4, function()
            if not model.Parent then return end
            local replacementPosition = position
            model:Destroy()
            createTrainingDummy(parent, replacementPosition)
        end)
    end)

    task.defer(function()
        if root.Parent then
            pcall(function()
                root:SetNetworkOwner(nil)
            end)
        end
    end)
end

function StudioTestWorld.Build()
    if not game:GetService("RunService"):IsStudio() then
        return
    end

    if Workspace:FindFirstChild(WORLD_NAME) then
        return
    end

    -- Disable template spawn points so Studio tests use this isolated test lane.
    for _, descendant in ipairs(Workspace:GetDescendants()) do
        if descendant:IsA("SpawnLocation") then
            descendant.Enabled = false
        end
    end

    local folder = Instance.new("Folder")
    folder.Name = WORLD_NAME
    folder.Parent = Workspace

    local dark = Color3.fromRGB(23, 27, 36)
    local accent = Color3.fromRGB(70, 190, 255)
    local metal = Color3.fromRGB(47, 56, 70)

    makePart(
        folder,
        "ArenaFloor",
        Vector3.new(112, 2, 112),
        Vector3.new(0, -1, 0),
        dark,
        Enum.Material.Slate,
        true,
        true
    )

    -- Simple boundary walls keep test knockback inside the greybox.
    makePart(folder, "NorthBoundary", Vector3.new(112, 16, 2), Vector3.new(0, 7, -57), metal, Enum.Material.Metal, true, true)
    makePart(folder, "SouthBoundary", Vector3.new(112, 16, 2), Vector3.new(0, 7, 57), metal, Enum.Material.Metal, true, true)
    makePart(folder, "EastBoundary", Vector3.new(2, 16, 112), Vector3.new(57, 7, 0), metal, Enum.Material.Metal, true, true)
    makePart(folder, "WestBoundary", Vector3.new(2, 16, 112), Vector3.new(-57, 7, 0), metal, Enum.Material.Metal, true, true)

    -- Low-cost luminous perimeter strips provide orientation without heavy particles.
    makePart(folder, "NorthAccent", Vector3.new(108, 0.12, 0.25), Vector3.new(0, 0.08, -55.5), accent, Enum.Material.Neon, true, false)
    makePart(folder, "SouthAccent", Vector3.new(108, 0.12, 0.25), Vector3.new(0, 0.08, 55.5), accent, Enum.Material.Neon, true, false)
    makePart(folder, "EastAccent", Vector3.new(0.25, 0.12, 108), Vector3.new(55.5, 0.08, 0), accent, Enum.Material.Neon, true, false)
    makePart(folder, "WestAccent", Vector3.new(0.25, 0.12, 108), Vector3.new(-55.5, 0.08, 0), accent, Enum.Material.Neon, true, false)

    local pillarPositions = {
        Vector3.new(-25, 6, -25),
        Vector3.new(25, 6, -25),
        Vector3.new(-25, 6, 25),
        Vector3.new(25, 6, 25),
    }

    for index, position in ipairs(pillarPositions) do
        makePart(
            folder,
            "TestPillar" .. tostring(index),
            Vector3.new(5, 12, 5),
            position,
            metal,
            Enum.Material.Metal,
            true,
            true
        )
    end

    local spawn = Instance.new("SpawnLocation")
    spawn.Name = "ChaosStudioSpawn"
    spawn.Size = Vector3.new(8, 1, 8)
    spawn.Position = Vector3.new(0, 0.5, 34)
    spawn.Anchored = true
    spawn.Neutral = true
    spawn.AllowTeamChangeOnTouch = false
    spawn.Duration = 0
    spawn.Color = accent
    spawn.Material = Enum.Material.Neon
    spawn.Parent = folder

    createTrainingDummy(folder, Vector3.new(0, 3, 0))

    print("[CHAOS ARENA] Studio greybox and training dummy created.")
end

return StudioTestWorld
