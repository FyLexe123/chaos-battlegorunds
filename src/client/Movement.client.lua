--!strict
-- Prototype 0.1 movement input and camera feedback.

local Players = game:GetService("Players")
local ContextActionService = game:GetService("ContextActionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local SprintRequest = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("SprintRequest") :: RemoteEvent

local ACTION_NAME = "ChaosArenaSprint"
local isSprinting = false
local activeTween: Tween? = nil

local function setCameraFov(sprinting: boolean)
    local camera = workspace.CurrentCamera
    if not camera then
        return
    end

    if activeTween then
        activeTween:Cancel()
        activeTween = nil
    end

    local targetFov = if sprinting
        then Config.Movement.SprintFov
        else Config.Movement.DefaultFov

    activeTween = TweenService:Create(
        camera,
        TweenInfo.new(Config.Movement.FovTweenTime, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        { FieldOfView = targetFov }
    )
    activeTween:Play()
end

workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    setCameraFov(isSprinting)
end)

local function setSprinting(enabled: boolean)
    if isSprinting == enabled then
        return
    end

    isSprinting = enabled
    SprintRequest:FireServer(enabled)
    setCameraFov(enabled)
end

local function sprintAction(
    _actionName: string,
    inputState: Enum.UserInputState,
    _inputObject: InputObject
)
    if inputState == Enum.UserInputState.Begin then
        setSprinting(true)
    elseif inputState == Enum.UserInputState.End
        or inputState == Enum.UserInputState.Cancel then
        setSprinting(false)
    end

    return Enum.ContextActionResult.Sink
end

ContextActionService:BindAction(
    ACTION_NAME,
    sprintAction,
    true,
    Enum.KeyCode.LeftShift,
    Enum.KeyCode.ButtonL3
)

ContextActionService:SetTitle(ACTION_NAME, "SPRINT")
ContextActionService:SetPosition(ACTION_NAME, UDim2.new(0.82, 0, 0.68, 0))

player.CharacterAdded:Connect(function()
    isSprinting = false
    setCameraFov(false)
end)

print("[CHAOS ARENA] Movement controls initialized.")
