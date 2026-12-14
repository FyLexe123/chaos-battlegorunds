--!strict
-- Mouse, controller, and mobile combat input.
-- Combo state is reconciled from the server; client input never applies damage.

local Players = game:GetService("Players")
local ContextActionService = game:GetService("ContextActionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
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
    lastJumpAt = workspace:GetServerTimeNow()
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
        orb.Color = if combo == Config.Combat.ComboCount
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

local function chooseAttackMode(now: number): string
    if now - lastComboAt > Config.Combat.ComboResetTime then
        localCombo = 0
    end

    if localCombo ~= Config.Combat.ComboCount - 1 then
        return "Normal"
    end

    local timeSinceJump = now - lastJumpAt
    if timeSinceJump >= 0 and timeSinceJump <= Config.Combat.UppercutInputWindow then
        return "Uppercut"
    end

    if timeSinceJump > Config.Combat.UppercutInputWindow
        and timeSinceJump <= Config.Combat.DownslamInputWindow then
        return "Downslam"
    end

    return "Normal"
end

local function attackAction(
    _actionName: string,
    inputState: Enum.UserInputState,
    _inputObject: InputObject
)
    if inputState ~= Enum.UserInputState.Begin then
        return Enum.ContextActionResult.Sink
    end

    local now = workspace:GetServerTimeNow()
    if now - lastLocalAttack < LOCAL_COOLDOWN then
        return Enum.ContextActionResult.Sink
    end

    lastLocalAttack = now
    local mode = chooseAttackMode(now)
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

CombatFeedback.OnClientEvent:Connect(function(
    kind: string,
    position: Vector3?,
    combo: number,
    mode: string?,
    serverTime: number?
)
    if kind == "State" then
        -- Keep the client combo display/input decision aligned with the server.
        localCombo = math.clamp(combo, 0, Config.Combat.ComboCount - 1)
        lastComboAt = if localCombo > 0
            then (serverTime or workspace:GetServerTimeNow())
            else 0
        return
    end

    if kind == "Hit" and position then
        createHitFlash(position, combo, mode or "Normal")
    end
end)

player.CharacterAdded:Connect(function()
    lastJumpAt = -math.huge
    lastLocalAttack = 0
    localCombo = 0
    lastComboAt = 0
end)

print("[CHAOS ARENA] Reconciled combat input initialized.")
