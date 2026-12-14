--!strict
-- Mouse, controller, and mobile combat input with lightweight feedback.

local ContextActionService = game:GetService("ContextActionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")

local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local CombatRequest = Remotes:WaitForChild("CombatRequest") :: RemoteEvent
local CombatFeedback = Remotes:WaitForChild("CombatFeedback") :: RemoteEvent

local ACTION_NAME = "ChaosArenaAttack"
local lastLocalAttack = 0
local LOCAL_COOLDOWN = 0.2

local function createHitFlash(position: Vector3, combo: number)
    local orb = Instance.new("Part")
    orb.Name = "ChaosHitFlash"
    orb.Shape = Enum.PartType.Ball
    orb.Material = Enum.Material.Neon
    orb.Color = if combo == 4
        then Color3.fromRGB(255, 220, 120)
        else Color3.fromRGB(110, 210, 255)
    orb.Size = Vector3.new(0.7, 0.7, 0.7)
    orb.Anchored = true
    orb.CanCollide = false
    orb.CanQuery = false
    orb.CFrame = CFrame.new(position)
    orb.Parent = workspace

    local tween = TweenService:Create(
        orb,
        TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        {Size = Vector3.new(2.4, 2.4, 2.4), Transparency = 1}
    )
    tween:Play()
    Debris:AddItem(orb, 0.22)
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
    if now - lastLocalAttack >= LOCAL_COOLDOWN then
        lastLocalAttack = now
        CombatRequest:FireServer()
    end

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

CombatFeedback.OnClientEvent:Connect(function(kind: string, position: Vector3?, combo: number)
    if kind == "Hit" and position then
        createHitFlash(position, combo)
    end
end)

print("[CHAOS ARENA] Combat input initialized.")
