--!strict
-- Mouse, controller, and mobile combat input with animation-aware hit timing.
-- Combo state is predicted locally and reconciled from server acknowledgements.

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
local BlockRequest = Remotes:WaitForChild("BlockRequest") :: RemoteEvent
local DashRequest = Remotes:WaitForChild("DashRequest") :: RemoteEvent
local CombatHitRequest = Remotes:WaitForChild("CombatHitRequest") :: RemoteEvent
local CombatFeedback = Remotes:WaitForChild("CombatFeedback") :: RemoteEvent
local AnimationController = require(script.Parent:WaitForChild("Modules"):WaitForChild("AnimationController"))

local ACTION_NAME = "ChaosArenaAttack"
local BLOCK_ACTION = "ChaosArenaBlock"
local DASH_ACTION = "ChaosArenaDash"
local isBlocking = false
local lastLocalAttack = 0
local lastJumpAt = -math.huge
local localCombo = 0
local lastComboAt = 0
local confirmedCombo = 0
local confirmedComboAt = 0
local nextRequestId = 0
local latestAckRequestId = 0
local pendingInputs: {[number]: {mode: string, inputTime: number}} = {}
local LOCAL_COOLDOWN = Config.Combat.AttackCooldown
local shakeStrength = 0
local shakeUntil = 0
local blockHighlight: Highlight? = nil
local characterRequestFloor = 0

local function resetForCharacter()
    -- Server combat state is recreated on every spawn. Reset the local prediction
    -- too, and ignore acknowledgements that belong to the previous character.
    characterRequestFloor = nextRequestId
    isBlocking = false
    lastLocalAttack = 0
    lastJumpAt = -math.huge
    localCombo = 0
    lastComboAt = 0
    confirmedCombo = 0
    confirmedComboAt = 0
    table.clear(pendingInputs)
    shakeStrength = 0
    shakeUntil = 0

    if blockHighlight then
        blockHighlight:Destroy()
        blockHighlight = nil
    end
end

player.CharacterAdded:Connect(resetForCharacter)
if player.Character then
    resetForCharacter()
end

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
    -- The Ordinary should read as an everyday person, not an always-charged
    -- energy fighter. Keep normal / aerial contact feedback dusty and neutral.
    local color = if mode == "Blocked"
        then Color3.fromRGB(145, 166, 180)
        elseif combo == Config.Combat.ComboCount
        then Color3.fromRGB(205, 195, 174)
        else Color3.fromRGB(178, 174, 163)

    if mode == "Blocked" then
        local shield = newEffectPart("ChaosBlockImpact", position, Color3.fromRGB(110, 225, 255), Enum.Material.Neon)
        shield.Shape = Enum.PartType.Ball
        shield.Size = Vector3.new(0.7, 0.7, 0.7)
        tweenAndCleanup(shield, 0.16, {
            Size = Vector3.new(2.0, 2.0, 2.0),
            Transparency = 1,
        })
        return
    end

    local flash = newEffectPart("SupremeImpactDust", position, color, Enum.Material.SmoothPlastic)
    flash.Shape = Enum.PartType.Ball
    flash.Transparency = 0.22
    flash.Size = Vector3.new(0.25, 0.25, 0.25)
    tweenAndCleanup(flash, 0.16, {
        Size = if mode == "Normal" then Vector3.new(1.15, 0.7, 1.15)
            else Vector3.new(1.8, 0.9, 1.8),
        Transparency = 1,
    })

    if mode == "Uppercut" then
        for index = -1, 1 do
            local slash = newEffectPart(
                "ChaosUppercutSlash",
                position + Vector3.new(index * 0.55, 0.8, 0),
                color,
                Enum.Material.SmoothPlastic
            )
            slash.Size = Vector3.new(0.12, 1.5, 0.12)
            slash.CFrame = CFrame.new(slash.Position) * CFrame.Angles(0, 0, math.rad(index * 18))
            tweenAndCleanup(slash, 0.2, {
                Size = Vector3.new(0.2, 4.2, 0.2),
                Transparency = 1,
            })
        end
    elseif mode == "Downslam" then
        local groundPosition = position + Vector3.new(0, 0.04, 0)
        for index = 0, 3 do
            local angle = math.rad(index * 45)
            local spoke = newEffectPart(
                "ChaosDownslamSpoke",
                groundPosition,
                color,
                Enum.Material.SmoothPlastic
            )
            spoke.Size = Vector3.new(0.14, 0.08, 1.15)
            spoke.CFrame = CFrame.new(groundPosition) * CFrame.Angles(0, angle, 0)
            tweenAndCleanup(spoke, 0.24, {
                Size = Vector3.new(0.08, 0.04, 3.8),
                Transparency = 1,
            })
        end
    elseif combo == Config.Combat.ComboCount then
        for index = 0, 1 do
            local slash = newEffectPart(
                "ChaosFinisherSlash",
                position,
                color,
                Enum.Material.SmoothPlastic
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

local function rebuildPredictedCombo(now: number)
    local predictedCombo = confirmedCombo
    local comboTime = confirmedComboAt
    local requestIds = {}

    for requestId in pairs(pendingInputs) do
        table.insert(requestIds, requestId)
    end
    table.sort(requestIds)

    for _, requestId in ipairs(requestIds) do
        local pending = pendingInputs[requestId]
        if comboTime > 0 and pending.inputTime - comboTime > Config.Combat.ComboResetTime then
            predictedCombo = 0
        end

        if pending.mode == "Normal" then
            predictedCombo = (predictedCombo + 1) % Config.Combat.ComboCount
        else
            predictedCombo = 0
        end

        comboTime = pending.inputTime
    end

    if comboTime > 0 and now - comboTime > Config.Combat.ComboResetTime then
        predictedCombo = 0
    end

    localCombo = predictedCombo
    lastComboAt = comboTime
end

local function chooseAttackMode(now: number): string
    rebuildPredictedCombo(now)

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

    if isBlocking then
        return Enum.ContextActionResult.Sink
    end

    local now = workspace:GetServerTimeNow()
    if now - lastLocalAttack < LOCAL_COOLDOWN then
        return Enum.ContextActionResult.Sink
    end

    local mode = chooseAttackMode(now)
    local comboBeforeAttack = localCombo
    local requestedCombo = if mode == "Normal"
        then (comboBeforeAttack % Config.Combat.ComboCount) + 1
        else Config.Combat.ComboCount

    nextRequestId += 1
    local requestId = nextRequestId
    pendingInputs[requestId] = {
        mode = mode,
        inputTime = now,
    }

    lastLocalAttack = now
    rebuildPredictedCombo(now)

    -- Uppercut follows a jump input in the same moment. Give the server a tiny
    -- observation window to register the Humanoid's Jumping state before validation.
    -- Keep the request ID and local prediction tied to the original tap.
    local characterAtInput = player.Character

    local function dispatchAttack()
        if player.Character ~= characterAtInput then
            pendingInputs[requestId] = nil
            rebuildPredictedCombo(workspace:GetServerTimeNow())
            return
        end

        -- Register combo intent before the hit marker resolves contact.
        CombatRequest:FireServer(mode, requestId, characterAtInput)

        local animationStarted = AnimationController.PlayAttack(requestedCombo, mode, function()
            CombatHitRequest:FireServer(requestId, characterAtInput)
        end)

        if not animationStarted then
            task.delay(Config.Combat.FallbackHitDelay, function()
                if player.Character == characterAtInput then
                    CombatHitRequest:FireServer(requestId, characterAtInput)
                end
            end)
        end
    end

    if mode == "Uppercut" then
        task.delay(Config.Combat.UppercutIntentDelay, dispatchAttack)
    else
        dispatchAttack()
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

local function blockAction(
    _actionName: string,
    inputState: Enum.UserInputState,
    _inputObject: InputObject
)
    if inputState == Enum.UserInputState.Begin then
        isBlocking = true
        BlockRequest:FireServer(true)
    elseif inputState == Enum.UserInputState.End or inputState == Enum.UserInputState.Cancel then
        isBlocking = false
        BlockRequest:FireServer(false)
    end

    return Enum.ContextActionResult.Sink
end

local function dashAction(
    _actionName: string,
    inputState: Enum.UserInputState,
    _inputObject: InputObject
)
    if inputState == Enum.UserInputState.Begin and not isBlocking then
        DashRequest:FireServer()
    end

    return Enum.ContextActionResult.Sink
end

ContextActionService:BindAction(
    BLOCK_ACTION,
    blockAction,
    true,
    Enum.KeyCode.F,
    Enum.KeyCode.ButtonL2
)
ContextActionService:SetTitle(BLOCK_ACTION, "BLOCK")
ContextActionService:SetPosition(BLOCK_ACTION, UDim2.new(0.84, 0, 0.45, 0))

ContextActionService:BindAction(
    DASH_ACTION,
    dashAction,
    true,
    Enum.KeyCode.Q,
    Enum.KeyCode.ButtonB
)
ContextActionService:SetTitle(DASH_ACTION, "DASH")
ContextActionService:SetPosition(DASH_ACTION, UDim2.new(0.84, 0, 0.29, 0))

CombatFeedback.OnClientEvent:Connect(function(
    kind: string,
    position: Vector3?,
    combo: number,
    mode: any?,
    arg5: any?,
    arg6: any?,
    arg7: boolean?
)
    if kind == "State" then
        local requestId = arg6
        if not requestId
            or requestId <= latestAckRequestId
            or requestId <= characterRequestFloor then
            return
        end

        latestAckRequestId = requestId
        confirmedCombo = math.clamp(combo, 0, Config.Combat.ComboCount - 1)
        confirmedComboAt = if confirmedCombo > 0 then (arg5 or 0) else 0

        for pendingId in pairs(pendingInputs) do
            if pendingId <= requestId then
                pendingInputs[pendingId] = nil
            end
        end

        rebuildPredictedCombo(workspace:GetServerTimeNow())
        return
    end

    if kind == "BlockState" then
        isBlocking = mode == true

        if isBlocking and player.Character then
            if not blockHighlight then
                blockHighlight = Instance.new("Highlight")
                blockHighlight.Name = "ChaosGuardHighlight"
                blockHighlight.FillColor = Color3.fromRGB(65, 175, 255)
                blockHighlight.OutlineColor = Color3.fromRGB(160, 225, 255)
                blockHighlight.FillTransparency = 0.88
                blockHighlight.OutlineTransparency = 0.12
                blockHighlight.DepthMode = Enum.HighlightDepthMode.Occluded
                blockHighlight.Parent = player.Character
            end
        elseif blockHighlight then
            blockHighlight:Destroy()
            blockHighlight = nil
        end
        return
    end

    if kind == "Swing" then
        -- A miss is a light, non-damaging cue rather than a bright impact burst.
        local character = player.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if root and root:IsA("BasePart") then
            local streak = newEffectPart(
                "SupremeWhiffStreak",
                root.Position + root.CFrame.LookVector * 2 + Vector3.new(0, 1, 0),
                Color3.fromRGB(190, 186, 174),
                Enum.Material.SmoothPlastic
            )
            streak.Size = Vector3.new(0.05, 0.05, 1.25)
            streak.CFrame = root.CFrame * CFrame.new(0, 1, -2)
            streak.Transparency = 0.18
            tweenAndCleanup(streak, 0.12, {
                Size = Vector3.new(0.03, 0.03, 2.0),
                Transparency = 1,
            })
        end
        return
    end

    if kind == "Dash" then
        local dashUserId = mode
        local dashPlayer = if typeof(dashUserId) == "number"
            then Players:GetPlayerByUserId(dashUserId)
            else nil
        local dashCharacter = dashPlayer and dashPlayer.Character
        local dashRoot = dashCharacter and dashCharacter:FindFirstChild("HumanoidRootPart")

        if dashRoot and dashRoot:IsA("BasePart") and position then
            local distance = (dashRoot.Position - position).Magnitude
            if distance <= Config.Combat.EffectMaxDistance then
                local top = Instance.new("Attachment")
                top.Position = Vector3.new(0, 1.0, 0)
                top.Parent = dashRoot

                local bottom = Instance.new("Attachment")
                bottom.Position = Vector3.new(0, -1.0, 0)
                bottom.Parent = dashRoot

                local trail = Instance.new("Trail")
                trail.Name = "ChaosDashTrail"
                trail.Attachment0 = top
                trail.Attachment1 = bottom
                trail.Color = ColorSequence.new(
                    Color3.fromRGB(90, 220, 255),
                    Color3.fromRGB(125, 110, 255)
                )
                trail.Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 0.15),
                    NumberSequenceKeypoint.new(1, 1),
                })
                trail.Lifetime = 0.16
                trail.MinLength = 0.05
                trail.LightEmission = 0.8
                trail.FaceCamera = true
                trail.Parent = dashRoot

                Debris:AddItem(trail, 0.22)
                Debris:AddItem(top, 0.24)
                Debris:AddItem(bottom, 0.24)
            end
        end

        if dashUserId == player.UserId then
            requestCameraShake(0.035, 0.08)
        end
        return
    end

    if kind == "Hit" and position then
        local character = player.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if not root or not root:IsA("BasePart") then return end

        local distance = (root.Position - position).Magnitude
        if distance <= Config.Combat.EffectMaxDistance then
            createImpactEffect(position, combo, if arg7 then "Blocked" else (mode or "Normal"))
        end

        local attackerUserId = arg5
        local targetUserId = arg6
        if player.UserId == attackerUserId or player.UserId == targetUserId then
            local intensity = if arg7 then Config.Combat.NormalCameraShake * 0.45
                elseif mode == "Normal" then Config.Combat.NormalCameraShake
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
    isBlocking = false
    if blockHighlight then
        blockHighlight:Destroy()
        blockHighlight = nil
    end
    BlockRequest:FireServer(false)
    lastJumpAt = -math.huge
    lastLocalAttack = 0
    localCombo = 0
    lastComboAt = 0
    confirmedCombo = 0
    confirmedComboAt = 0
    -- Keep request IDs monotonic across respawns so delayed acknowledgements
    -- from the previous character cannot overwrite the new character's state.
    latestAckRequestId = nextRequestId
    table.clear(pendingInputs)
end)

print("[CHAOS ARENA] Two-phase combat input, animations, and impact presentation initialized.")
