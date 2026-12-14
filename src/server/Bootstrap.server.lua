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
local combatState: {[Player]: {combo: number, lastAttack: number, lastCombo: number}} = {}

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

CombatRequest.OnServerEvent:Connect(function(player: Player)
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

    state.combo = (state.combo % Config.Combat.ComboCount) + 1
    state.lastAttack = now
    state.lastCombo = now

    local comboIndex = state.combo
    local targetHumanoid, targetRoot = findTarget(player)

    if targetHumanoid and targetRoot then
        local damage = Config.Combat.DamagePerHit[comboIndex]
        targetHumanoid:TakeDamage(damage)

        local attackerRoot = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        if attackerRoot and attackerRoot:IsA("BasePart") then
            local direction = (targetRoot.Position - attackerRoot.Position).Unit
            local force = if comboIndex == Config.Combat.ComboCount
                then Config.Combat.FinisherKnockback
                else Config.Combat.Knockback

            targetRoot:ApplyImpulse((direction * force + Vector3.new(0, force * 0.22, 0)) * targetRoot.AssemblyMass)
        end

        CombatFeedback:FireAllClients("Hit", targetRoot.Position, comboIndex)
    else
        CombatFeedback:FireClient(player, "Swing", nil, comboIndex)
    end
end)

local function onPlayerAdded(player: Player)
    combatState[player] = {combo = 0, lastAttack = 0, lastCombo = 0}
    player.CharacterAdded:Connect(function()
        task.wait(0.1)
        applyWalkSpeed(player, false)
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
