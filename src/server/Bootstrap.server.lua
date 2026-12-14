--!strict
-- Server-authoritative movement and prototype combat.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Remotes = ReplicatedStorage:WaitForChild("Remotes")

local function getOrCreateRemote(name: string): RemoteEvent
    local existing = Remotes:FindFirstChild(name)
    if existing and existing:IsA("RemoteEvent") then
        return existing
    end

    local remote = Instance.new("RemoteEvent")
    remote.Name = name
    remote.Parent = Remotes
    return remote
end

local SprintRequest = getOrCreateRemote("SprintRequest")
local CombatRequest = getOrCreateRemote("CombatRequest")
local CombatFeedback = getOrCreateRemote("CombatFeedback")

local lastSprintRequest: {[Player]: number} = {}
type CombatState = {combo: number, lastAttack: number, lastCombo: number}
local combatState: {[Player]: CombatState} = {}

local function applyWalkSpeed(player: Player, isSprinting: boolean)
    local character = player.Character
    if not character then return end

    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not humanoid then return end

    humanoid.WalkSpeed = if isSprinting
        then Config.Movement.SprintSpeed
        else Config.Movement.WalkSpeed
end

SprintRequest.OnServerEvent:Connect(function(player: Player, isSprinting: any)
    if typeof(isSprinting) ~= "boolean" then return end

    local now = os.clock()
    if now - (lastSprintRequest[player] or 0) < 0.08 then return end
    lastSprintRequest[player] = now
    applyWalkSpeed(player, isSprinting)
end)

local function findTarget(attacker: Player): (Humanoid?, BasePart?)
    local character = attacker.Character
    if not character then return nil, nil end

    local root = character:FindFirstChild("HumanoidRootPart") :: BasePart?
    local ownHumanoid = character:FindFirstChildOfClass("Humanoid")
    if not root or not ownHumanoid or ownHumanoid.Health <= 0 then
        return nil, nil
    end

    local boxCFrame = root.CFrame * CFrame.new(0, 0, -Config.Combat.HitboxForwardOffset)
    local params = OverlapParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {character}

    local parts = workspace:GetPartBoundsInBox(boxCFrame, Config.Combat.HitboxSize, params)
    local seen: {[Humanoid]: boolean} = {}

    for _, part in parts do
        local model = part:FindFirstAncestorOfClass("Model")
        if model then
            local humanoid = model:FindFirstChildOfClass("Humanoid")
            local targetRoot = model:FindFirstChild("HumanoidRootPart")
            if humanoid and targetRoot and humanoid.Health > 0 and not seen[humanoid] then
                seen[humanoid] = true
                return humanoid, targetRoot :: BasePart
            end
        end
    end

    return nil, nil
end

local function isAirborne(humanoid: Humanoid): boolean
    local state = humanoid:GetState()
    return humanoid.FloorMaterial == Enum.Material.Air
        or state == Enum.HumanoidStateType.Jumping
        or state == Enum.HumanoidStateType.Freefall
end

CombatRequest.OnServerEvent:Connect(function(player: Player, requestedMode: any)
    if requestedMode ~= "Normal" and requestedMode ~= "Uppercut" and requestedMode ~= "Downslam" then
        return
    end

    local now = os.clock()
    local state = combatState[player]
    if not state then
        state = {combo = 0, lastAttack = 0, lastCombo = 0}
        combatState[player] = state
    end

    if now - state.lastAttack < Config.Combat.AttackCooldown then
        return
    end

    if now - state.lastCombo > Config.Combat.ComboResetTime then
        state.combo = 0
    end

    local character = player.Character
    local ownHumanoid = character and character:FindFirstChildOfClass("Humanoid")
    if not ownHumanoid or ownHumanoid.Health <= 0 then return end

    local specialMode = requestedMode == "Uppercut" or requestedMode == "Downslam"
    if specialMode then
        -- Special finishers are only valid after the first three M1 hits and while airborne.
        if state.combo ~= 3 or not isAirborne(ownHumanoid) then
            return
        end
    end

    local comboIndex = state.combo + 1
    if specialMode then
        comboIndex = 4
        state.combo = 0
    else
        state.combo = comboIndex % Config.Combat.ComboCount
    end

    state.lastAttack = now
    state.lastCombo = now

    local targetHumanoid, targetRoot = findTarget(player)
    if targetHumanoid and targetRoot then
        local damage = Config.Combat.DamagePerHit[comboIndex]
        if requestedMode == "Uppercut" then
            damage = Config.Combat.UppercutDamage
        elseif requestedMode == "Downslam" then
            damage = Config.Combat.DownslamDamage
        end
        targetHumanoid:TakeDamage(damage)

        local attackerRoot = character and character:FindFirstChild("HumanoidRootPart")
        if attackerRoot and attackerRoot:IsA("BasePart") then
            local offset = targetRoot.Position - attackerRoot.Position
            local direction = if offset.Magnitude > 0.01 then offset.Unit else attackerRoot.CFrame.LookVector
            local impulse: Vector3

            if requestedMode == "Uppercut" then
                impulse = (direction * 12 + Vector3.new(0, Config.Combat.UppercutLaunch, 0)) * targetRoot.AssemblyMass
            elseif requestedMode == "Downslam" then
                impulse = (direction * 10 + Vector3.new(0, -Config.Combat.DownslamForce, 0)) * targetRoot.AssemblyMass
            else
                local force = if comboIndex == Config.Combat.ComboCount
                    then Config.Combat.FinisherKnockback
                    else Config.Combat.Knockback
                impulse = (direction * force + Vector3.new(0, force * 0.22, 0)) * targetRoot.AssemblyMass
            end

            targetRoot:ApplyImpulse(impulse)
        end

        CombatFeedback:FireAllClients("Hit", targetRoot.Position, comboIndex, requestedMode)
    else
        CombatFeedback:FireClient(player, "Swing", nil, comboIndex, requestedMode)
    end
end)

local function onPlayerAdded(player: Player)
    combatState[player] = {combo = 0, lastAttack = 0, lastCombo = 0}
    player.CharacterAdded:Connect(function()
        task.wait(0.1)
        applyWalkSpeed(player, false)
        combatState[player] = {combo = 0, lastAttack = 0, lastCombo = 0}
    end)
end

Players.PlayerAdded:Connect(onPlayerAdded)
for _, player in Players:GetPlayers() do
    onPlayerAdded(player)
end

Players.PlayerRemoving:Connect(function(player)
    lastSprintRequest[player] = nil
    combatState[player] = nil
end)

print("[CHAOS ARENA] Movement and combat systems initialized.")
