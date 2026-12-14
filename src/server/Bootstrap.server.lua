--!strict
-- Server-authoritative movement and combat.
-- Clients request an action; this script validates and resolves its gameplay result.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Remotes = ReplicatedStorage:WaitForChild("Remotes")

if RunService:IsStudio() then
    local StudioTestWorld = require(script.Parent:WaitForChild("World"):WaitForChild("StudioTestWorld"))
    StudioTestWorld.Build()
end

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

type CombatState = {
    combo: number,
    lastAttack: number,
    lastCombo: number,
    lastJumpAt: number,
    lastComboHitAt: number,
    lastRequestAt: number,
}

local combatState: {[Player]: CombatState} = {}
local lastSprintRequest: {[Player]: number} = {}

local function newCombatState(): CombatState
    return {
        combo = 0,
        lastAttack = 0,
        lastCombo = 0,
        lastJumpAt = -math.huge,
        lastComboHitAt = 0,
        lastRequestAt = 0,
    }
end

local function sendState(player: Player, state: CombatState, status: string)
    CombatFeedback:FireClient(
        player,
        "State",
        nil,
        state.combo,
        status,
        workspace:GetServerTimeNow()
    )
end

local function rejectRequest(player: Player, state: CombatState)
    sendState(player, state, "Rejected")
end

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

local function isAirborne(humanoid: Humanoid): boolean
    local currentState = humanoid:GetState()
    return humanoid.FloorMaterial == Enum.Material.Air
        and (currentState == Enum.HumanoidStateType.Jumping
            or currentState == Enum.HumanoidStateType.Freefall)
end

local function hasLineOfSight(
    attackerCharacter: Model,
    targetCharacter: Model,
    origin: Vector3,
    destination: Vector3
): boolean
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {attackerCharacter}

    local result = workspace:Raycast(origin, destination - origin, params)
    return result == nil or result.Instance:IsDescendantOf(targetCharacter)
end

local function findTarget(attacker: Player): (Humanoid?, BasePart?)
    local character = attacker.Character
    if not character then return nil, nil end

    local root = character:FindFirstChild("HumanoidRootPart") :: BasePart?
    local ownHumanoid = character:FindFirstChildOfClass("Humanoid")
    if not root or not ownHumanoid or ownHumanoid.Health <= 0 then
        return nil, nil
    end

    local boxCFrame = root.CFrame * CFrame.new(0, 0, -Config.Combat.HitboxForwardOffset)
    local overlapParams = OverlapParams.new()
    overlapParams.FilterType = Enum.RaycastFilterType.Exclude
    overlapParams.FilterDescendantsInstances = {character}

    local parts = workspace:GetPartBoundsInBox(
        boxCFrame,
        Config.Combat.HitboxSize,
        overlapParams
    )

    -- Spatial-query result order is not deterministic. Score every valid target
    -- and select the best candidate instead of accepting the first returned part.
    local candidates: {[Model]: {humanoid: Humanoid, root: BasePart, score: number, tieKey: string}} = {}

    for _, part in parts do
        local model = part:FindFirstAncestorOfClass("Model")
        if model and model ~= character then
            local humanoid = model:FindFirstChildOfClass("Humanoid")
            local targetRoot = model:FindFirstChild("HumanoidRootPart")

            if humanoid and targetRoot and targetRoot:IsA("BasePart")
                and humanoid.Health > 0 and not candidates[model] then

                local offset = targetRoot.Position - root.Position
                local distance = offset.Magnitude

                if distance > 0.01 and distance <= Config.Combat.MaxTargetDistance then
                    local facingDot = root.CFrame.LookVector:Dot(offset.Unit)

                    if facingDot >= Config.Combat.MinimumFacingDot
                        and hasLineOfSight(character, model, root.Position, targetRoot.Position) then

                        local score = distance - (facingDot * 2.5)
                        candidates[model] = {
                            humanoid = humanoid,
                            root = targetRoot,
                            score = score,
                            tieKey = model:GetFullName(),
                        }
                    end
                end
            end
        end
    end

    local bestHumanoid: Humanoid? = nil
    local bestRoot: BasePart? = nil
    local bestScore = math.huge
    local bestTieKey = ""

    for _, candidate in pairs(candidates) do
        local isBetter = candidate.score < bestScore - 0.001
        local isStableTie = math.abs(candidate.score - bestScore) <= 0.001
            and (bestTieKey == "" or candidate.tieKey < bestTieKey)

        if isBetter or isStableTie then
            bestScore = candidate.score
            bestTieKey = candidate.tieKey
            bestHumanoid = candidate.humanoid
            bestRoot = candidate.root
        end
    end

    return bestHumanoid, bestRoot
end

local function onCombatRequest(player: Player, requestedMode: any)
    local state = combatState[player]
    if not state then
        state = newCombatState()
        combatState[player] = state
    end

    local now = workspace:GetServerTimeNow()

    -- Throttle every request before inspecting its payload, including malformed ones.
    if now - state.lastRequestAt < 0.05 then
        return
    end
    state.lastRequestAt = now

    if requestedMode ~= "Normal" and requestedMode ~= "Uppercut" and requestedMode ~= "Downslam" then
        rejectRequest(player, state)
        return
    end

    if now - state.lastAttack < Config.Combat.AttackCooldown then
        return
    end

    if now - state.lastCombo > Config.Combat.ComboResetTime then
        state.combo = 0
        state.lastComboHitAt = 0
    end

    local character = player.Character
    local ownHumanoid = character and character:FindFirstChildOfClass("Humanoid")
    if not ownHumanoid or ownHumanoid.Health <= 0 then
        rejectRequest(player, state)
        return
    end

    local comboIndex: number

    if requestedMode == "Uppercut" or requestedMode == "Downslam" then
        if state.combo ~= Config.Combat.ComboCount - 1
            or not isAirborne(ownHumanoid)
            or state.lastJumpAt <= state.lastComboHitAt then
            rejectRequest(player, state)
            return
        end

        local jumpAge = now - state.lastJumpAt
        local tolerance = Config.Combat.InputTimingTolerance

        if requestedMode == "Uppercut" then
            if jumpAge < -tolerance
                or jumpAge > Config.Combat.UppercutInputWindow + tolerance then
                rejectRequest(player, state)
                return
            end
        else
            if jumpAge < Config.Combat.UppercutInputWindow - tolerance
                or jumpAge > Config.Combat.DownslamInputWindow + tolerance then
                rejectRequest(player, state)
                return
            end
        end

        comboIndex = Config.Combat.ComboCount
        state.combo = 0
        state.lastComboHitAt = 0
    else
        comboIndex = state.combo + 1
        if comboIndex >= Config.Combat.ComboCount then
            state.combo = 0
            state.lastComboHitAt = 0
        else
            state.combo = comboIndex
            state.lastComboHitAt = now
        end
    end

    state.lastAttack = now
    state.lastCombo = now

    -- Acknowledge the authoritative combo state. The client does not decide hits,
    -- damage, target selection, or the server's real combo count.
    sendState(player, state, "Accepted")

    local targetHumanoid, targetRoot = findTarget(player)
    if not targetHumanoid or not targetRoot then
        CombatFeedback:FireClient(player, "Swing", nil, comboIndex, requestedMode)
        return
    end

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
        local direction = if offset.Magnitude > 0.01
            then offset.Unit
            else attackerRoot.CFrame.LookVector

        local impulse: Vector3

        if requestedMode == "Uppercut" then
            impulse = (
                direction * 12
                + Vector3.new(0, Config.Combat.UppercutLaunch, 0)
            ) * targetRoot.AssemblyMass
        elseif requestedMode == "Downslam" then
            impulse = (
                direction * 10
                + Vector3.new(0, -Config.Combat.DownslamForce, 0)
            ) * targetRoot.AssemblyMass
        else
            local force = if comboIndex == Config.Combat.ComboCount
                then Config.Combat.FinisherKnockback
                else Config.Combat.Knockback

            impulse = (
                direction * force
                + Vector3.new(0, force * 0.22, 0)
            ) * targetRoot.AssemblyMass
        end

        targetRoot:ApplyImpulse(impulse)
    end

    local targetModel = targetHumanoid.Parent
    local targetPlayer = if targetModel and targetModel:IsA("Model")
        then Players:GetPlayerFromCharacter(targetModel)
        else nil

    CombatFeedback:FireAllClients(
        "Hit",
        targetRoot.Position,
        comboIndex,
        requestedMode,
        player.UserId,
        if targetPlayer then targetPlayer.UserId else 0
    )
end

CombatRequest.OnServerEvent:Connect(onCombatRequest)

local function onCharacterAdded(player: Player, character: Model)
    local state = newCombatState()
    combatState[player] = state

    local humanoid = character:WaitForChild("Humanoid", 10)
    if not humanoid or not humanoid:IsA("Humanoid") then return end

    humanoid.WalkSpeed = Config.Movement.WalkSpeed
    humanoid.StateChanged:Connect(function(_, newState)
        if newState == Enum.HumanoidStateType.Jumping then
            local currentState = combatState[player]
            if currentState then
                currentState.lastJumpAt = workspace:GetServerTimeNow()
            end
        end
    end)
end

local function onPlayerAdded(player: Player)
    combatState[player] = newCombatState()
    player.CharacterAdded:Connect(function(character)
        onCharacterAdded(player, character)
    end)

    if player.Character then
        onCharacterAdded(player, player.Character)
    end
end

Players.PlayerAdded:Connect(onPlayerAdded)
for _, player in Players:GetPlayers() do
    onPlayerAdded(player)
end

Players.PlayerRemoving:Connect(function(player)
    lastSprintRequest[player] = nil
    combatState[player] = nil
end)

print("[CHAOS ARENA] Server-authoritative combat core initialized.")
