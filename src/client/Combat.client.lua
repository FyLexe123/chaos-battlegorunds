--!strict
-- Mouse, controller, and mobile combat input with lightweight local impact presentation.
-- Gameplay state and damage remain server-authoritative.

local Players = game:GetService("Players")
local ContextActionService = game:GetService("ContextActionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local CombatRequest = Remotes:WaitForChild("CombatRequest") :: RemoteEvent
local CombatFeedback = Remotes:WaitForChild("CombatFeedback") :: RemoteEvent
local AnimationController = require(script.Parent:WaitForChild("Modules"):WaitForChild("AnimationController"))

local ACTION_NAME = "ChaosArenaAttack"
local lastLocalAttack = 0
local lastJumpAt = -math.huge
local localCombo = 0
local lastComboAt = 0
local LOCAL_COOLDOWN = Config.Combat.AttackCooldown
local shakeStrength = 0
local shakeUntil = 0

UserInputService.JumpRequest:Connect(function()
    lastJumpAt = workspace:GetServerTimeNow()
end)

local function tweenAndCleanup(part: BasePart, duration: number, goals: {[string]: any})
    local tween = TweenService:Create(
        part,
        TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        goals
    )
    tween:Play()
    Debris:AddItem(part, duration + 0.06)
end

local function newEffectPart(
    name: string,
    position: Vector3,
    color: Color3,
    material: Enum.Material
): Part
    local part = Instance.new("Part")
    part.Name = name
    part.Anchored = true
    part.CanCollide = false
    part.CanTouch = false
    part.CanQuery = false
    part.CastShadow = false
    part.Material = material
    part.Color = color
    part.Position = position
    part.Parent = workspace
    return part
end

local function createImpactEffect(position: Vector3, combo: number, mode: string)
    local color = if mode == "Uppercut"
        then Color3.fromRGB(90, 218, 255)
        elseif mode == "Downslam"
        then Color3.fromRGB(255, 145, 72)
        elseif combo == Config.Combat.ComboCount
        then Color3.fromRGB(255, 220, 125)
        else Color3.fromRGB(115, 205, 255)

    -- Main flash: one short-lived neon pulse.
    local flash = newEffectPart("ChaosImpactFlash", position, color, Enum.Material.Neon)
    flash.Shape = Enum.PartType.Ball
    flash.Size = Vector3.new(0.35, 0.35, 0.35)
    tweenAndCleanup(flash, 0.18, {
        Size = if mode == "Normal" then Vector3.new(2.1, 2.1, 2.1)
            else Vector3.new(3.1, 3.1, 3.1),
        Transparency = 1,
    })

    if mode == "Uppercut" then
        -- Three rising energy slashes make the launch direction readable.
        for index = -1, 1 do
            local slash = newEffectPart(
                "ChaosUppercutSlash",
                position + Vector3.new(index * 0.55, 0.8, 0),
                color,
                Enum.Material.Neon
            )
            slash.Size = Vector3.new(0.12, 1.5, 0.12)
            slash.CFrame = CFrame.new(slash.Position) * CFrame.Angles(0, 0, math.rad(index * 18))
            tweenAndCleanup(slash, 0.2, {
                Size = Vector3.new(0.2, 4.2, 0.2),
                Transparency = 1,
            })
        end
    elseif mode == "Downslam" then
        -- A compact ground burst with four outward spokes; intentionally low part count.
        local groundPosition = position + Vector3.new(0, -2.1, 0)
        for index = 0, 3 do
            local angle = math.rad(index * 45)
            local spoke = newEffectPart(
                "ChaosDownslamSpoke",
                groundPosition,
                color,
                Enum.Material.Neon
            )
            spoke.Size = Vector3.new(0.14, 0.08, 1.15)
            spoke.CFrame = CFrame.new(groundPosition) * CFrame.Angles(0, angle, 0)
            tweenAndCleanup(spoke, 0.24, {
                Size = Vector3.new(0.08, 0.04, 3.8),
                Transparency = 1,
            })
        end
    elseif combo == Config.Combat.ComboCount then
        -- The grounded M1 finisher receives a slightly wider cross-shaped flash.
        for index = 0, 1 do
            local slash = newEffectPart(
                "ChaosFinisherSlash",
                position,
                color,
                Enum.Material.Neon
            )
            slash.Size = Vector3.new(0.12, 0.12, 2.1)
            slash.CFrame = CFrame.new(position) * CFrame.Angles(0, math.rad(index * 90), 0)
            tweenAndCleanup(slash, 0.17, {
                Size = Vector3.new(0.08, 0.08, 3.6),
                Transparency = 1,
            })
        end
    end
end

local function requestCameraShake(strength: number, duration: number)
    shakeStrength = math.max(shakeStrength, strength)
    shakeUntil = math.max(shakeUntil, workspace:GetServerTimeNow() + duration)
end

RunService:BindToRenderStep(
    "ChaosArenaImpactShake",
    Enum.RenderPriority.Camera.Value + 1,
    function()
        local now = workspace:GetServerTimeNow()
        local remaining = shakeUntil - now
        if remaining <= 0 then
            shakeStrength = 0
            return
        end

        local camera = workspace.CurrentCamera
        if not camera then return end

        local fade = math.clamp(remaining / 0.18, 0, 1)
        local amplitude = shakeStrength * fade
        local noiseTime = os.clock() * 34
        local x = math.noise(noiseTime, 1, 0) * amplitude
        local y = math.noise(0, noiseTime, 1) * amplitude * 0.65
        camera.CFrame = camera.CFrame * CFrame.new(x, y, 0)
    end
)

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
    local requestedCombo = if mode == "Normal"
        then (localCombo % Config.Combat.ComboCount) + 1
        else Config.Combat.ComboCount

    -- Predict the next local animation immediately; the server acknowledgement below
    -- reconciles it if the request is rejected or the sequence has expired.
    localCombo = if mode == "Normal"
        then requestedCombo % Config.Combat.ComboCount
        else 0
    lastComboAt = now

    local animationStarted = AnimationController.PlayAttack(requestedCombo, mode, function()
        CombatRequest:FireServer(mode)
    end)

    -- Until animation IDs are published, keep the prototype playable with immediate input.
    if not animationStarted then
        CombatRequest:FireServer(mode)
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

CombatFeedback.OnClientEvent:Connect(function(
    kind: string,
    position: Vector3?,
    combo: number,
    mode: string?,
    attackerUserId: number?,
    targetUserId: number?,
    serverTime: number?
)
    if kind == "State" then
        localCombo = math.clamp(combo, 0, Config.Combat.ComboCount - 1)
        lastComboAt = if localCombo > 0
            then (serverTime or workspace:GetServerTimeNow())
            else 0
        return
    end

    if kind == "Hit" and position then
        local character = player.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if not root or not root:IsA("BasePart") then return end

        local distance = (root.Position - position).Magnitude
        if distance <= Config.Combat.EffectMaxDistance then
            createImpactEffect(position, combo, mode or "Normal")
        end

        if player.UserId == attackerUserId or player.UserId == targetUserId then
            local intensity = if mode == "Normal"
                then Config.Combat.NormalCameraShake
                else Config.Combat.FinisherCameraShake
            local duration = if mode == "Normal"
                then Config.Combat.NormalShakeDuration
                else Config.Combat.FinisherShakeDuration
            requestCameraShake(intensity, duration)
        end
    end
end)

player.CharacterAdded:Connect(function()
    AnimationController.StopAll()
    lastJumpAt = -math.huge
    lastLocalAttack = 0
    localCombo = 0
    lastComboAt = 0
end)

print("[CHAOS ARENA] Combat input, impact VFX, and local camera feedback initialized.")
