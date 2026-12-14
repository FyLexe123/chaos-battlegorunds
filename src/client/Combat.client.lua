--!strict
-- Mouse, controller, and mobile combat input with timed aerial finishers.

local ContextActionService = game:GetService("ContextActionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local CombatRequest = Remotes:WaitForChild("CombatRequest") :: RemoteEvent
local CombatFeedback = Remotes:WaitForChild("CombatFeedback") :: RemoteEvent

local ACTION_NAME = "ChaosArenaAttack"
local lastLocalAttack = 0
local lastJumpAt = -math.huge
local localCombo = 0
local lastComboAt = 0
local LOCAL_COOLDOWN = Config.Combat.AttackCooldown

UserInputService.JumpRequest:Connect(function()
    lastJumpAt = os.clock()
end)

local function createHitFlash(position: Vector3, combo: number, mode: string)
    local orb = Instance.new("Part")
    orb.Name = "ChaosHitFlash"
    orb.Shape = Enum.PartType.Ball
    orb.Material = Enum.Material.Neon

    if mode == "Uppercut" then
        orb.Color = Color3.fromRGB(100, 220, 255)
    elseif mode == "Downslam" then
        orb.Color = Color3.fromRGB(255, 160, 75)
    else
        orb.Color = if combo == 4
            then Color3.fromRGB(255, 220, 120)
            else Color3.fromRGB(110, 210, 255)
    end

    orb.Size = Vector3.new(0.7, 0.7, 0.7)
    orb.Anchored = true
    orb.CanCollide = false
    orb.CanQuery = false
    orb.CFrame = CFrame.new(position)
    orb.Parent = workspace

    local endSize = if mode == "Normal" then 2.4 else 3.2
    local tween = TweenService:Create(
        orb,
        TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        {Size = Vector3.new(endSize, endSize, endSize), Transparency = 1}
    )
    tween:Play()
    Debris:AddItem(orb, 0.24)
end

local function attackAction(
    _actionName: string,
    inputState: Enum.UserInputState,
    _inputObject: InputObject
)
    if inputState ~= Enum.UserInputState.Begin then
        return Enum.ContextActionResult.Sink
    end

    local now = os.clock()
    if now - lastLocalAttack < LOCAL_COOLDOWN then
        return Enum.ContextActionResult.Sink
    end

    if now - lastComboAt > Config.Combat.ComboResetTime then
        localCombo = 0
    end

    local mode = "Normal"
    local timeSinceJump = now - lastJumpAt

    if localCombo == 3 then
        if timeSinceJump >= 0 and timeSinceJump <= Config.Combat.UppercutInputWindow then
            mode = "Uppercut"
        elseif timeSinceJump > Config.Combat.UppercutInputWindow
            and timeSinceJump <= Config.Combat.DownslamInputWindow then
            mode = "Downslam"
        end
    end

    lastLocalAttack = now
    lastComboAt = now
    if mode == "Uppercut" or mode == "Downslam" then
        localCombo = 0
    else
        localCombo = (localCombo % Config.Combat.ComboCount) + 1
        if localCombo == 0 then
            localCombo = 0
        end
    end

    CombatRequest:FireServer(mode)
    return Enum.ContextActionResult.Sink
end

ContextActionService:BindAction(
    ACTION_NAME,
    attackAction,
    true,
    Enum.UserInputType.MouseButton1,
    Enum.KeyCode.ButtonR2
)

ContextActionService:SetTitle(ACTION_NAME, "ATTACK")
ContextActionService:SetPosition(ACTION_NAME, UDim2.new(0.68, 0, 0.58, 0))

CombatFeedback.OnClientEvent:Connect(function(kind: string, position: Vector3?, combo: number, mode: string)
    if kind == "Hit" and position then
        createHitFlash(position, combo, mode)
    end
end)

print("[CHAOS ARENA] Combo, uppercut, and downslam inputs initialized.")
