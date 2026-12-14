--!strict
-- Server-authoritative movement and two-phase combat.
-- The client submits attack intent first; a separate hit request resolves contact.
-- Damage, target selection, combo progression, and knockback remain server-owned.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local PlayerStats = require(script.Parent:WaitForChild("Services"):WaitForChild("PlayerStats"))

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
local BlockRequest = getOrCreateRemote("BlockRequest")
local DashRequest = getOrCreateRemote("DashRequest")
local CombatRequest = getOrCreateRemote("CombatRequest")
local CombatHitRequest = getOrCreateRemote("CombatHitRequest")
local CombatFeedback = getOrCreateRemote("CombatFeedback")

type CombatState = {
    combo: number,
    lastAttack: number,
    lastCombo: number,
    lastJumpAt: number,
    lastComboHitAt: number,
    lastRequestAt: number,
    lastRequestId: number,
    isBlocking: boolean,
    lastBlockRequestAt: number,
    lastDashAt: number,
}

type PendingAttack = {
    character: Model,
    mode: string,
    comboIndex: number,
    acceptedAt: number,
    hitRequestQueued: boolean,
}

local combatState: {[Player]: CombatState} = {}
local pendingAttacks: {[Player]: {[number]: PendingAttack}} = {}
local lastSprintRequest: {[Player]: number} = {}
local initializedPlayers: {[Player]: boolean} = {}
local humanoidStateConnections: {[Player]: RBXScriptConnection} = {}

local function newCombatState(): CombatState
    return {
        combo = 0,
        lastAttack = 0,
        lastCombo = 0,
        lastJumpAt = -math.huge,
        lastComboHitAt = 0,
        lastRequestAt = 0,
        lastRequestId = 0,
        isBlocking = false,
        lastBlockRequestAt = 0,
        lastDashAt = -math.huge,
    }
end

local function sendState(player: Player, state: CombatState, status: string, requestId: number)
    CombatFeedback:FireClient(
        player,
        "State",
        nil,
        state.combo,
        status,
        state.lastCombo,
        requestId
    )
end

local function rejectRequest(player: Player, state: CombatState, requestId: number)
    sendState(player, state, "Rejected", requestId)
end

local function applyWalkSpeed(player: Player, isSprinting: boolean)
    local character = player.Character
    if not character then return end

    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not humanoid or humanoid.Health <= 0 then return end

    local targetSpeed = if isSprinting
        then Config.Movement.SprintSpeed
        else Config.Movement.WalkSpeed
    if humanoid.WalkSpeed ~= targetSpeed then
        humanoid.WalkSpeed = targetSpeed
    end
end

SprintRequest.OnServerEvent:Connect(function(player: Player, isSprinting: any)
    if typeof(isSprinting) ~= "boolean" then return end

    local now = os.clock()
    -- Always process sprint release so a very short tap cannot leave sprint stuck.
    if isSprinting and now - (lastSprintRequest[player] or 0) < 0.08 then
        return
    end
    lastSprintRequest[player] = now
    applyWalkSpeed(player, isSprinting)
end)

BlockRequest.OnServerEvent:Connect(function(player: Player, enabled: any)
    if typeof(enabled) ~= "boolean" then return end

    local state = combatState[player]
    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if not state or not humanoid or humanoid.Health <= 0 then return end

    local now = workspace:GetServerTimeNow()
    -- Always accept block release so a quick tap or focus change cannot leave guard held.
    if enabled and now - state.lastBlockRequestAt < 0.06 then
        return
    end
    state.lastBlockRequestAt = now

    state.isBlocking = enabled
    CombatFeedback:FireClient(player, "BlockState", nil, 0, enabled)
end)

DashRequest.OnServerEvent:Connect(function(player: Player)
    local state = combatState[player]
    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local root = character and character:FindFirstChild("HumanoidRootPart")

    if not state or not humanoid or humanoid.Health <= 0
        or not root or not root:IsA("BasePart") or state.isBlocking then
        return
    end

    local now = workspace:GetServerTimeNow()
    if now - state.lastDashAt < Config.Movement.DashCooldown then
        return
    end
    state.lastDashAt = now

    local moveDirection = humanoid.MoveDirection
    local horizontal = Vector3.new(moveDirection.X, 0, moveDirection.Z)

    if horizontal.Magnitude < 0.05 then
        local look = root.CFrame.LookVector
        horizontal = Vector3.new(look.X, 0, look.Z)
    end

    if horizontal.Magnitude < 0.05 then return end
    local direction = horizontal.Unit

    root:ApplyImpulse(direction * root.AssemblyMass * Config.Movement.DashImpulse)
    CombatFeedback:FireAllClients("Dash", root.Position, 0, player.UserId)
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

    -- Query order is not deterministic. Score valid targets and use a stable tie-break.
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

                        candidates[model] = {
                            humanoid = humanoid,
                            root = targetRoot,
                            score = distance - (facingDot * 2.5),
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

local function isValidRequestId(requestId: any): boolean
    return typeof(requestId) == "number"
        and requestId == math.floor(requestId)
        and requestId >= 1
        and requestId <= 2147483647
end

local function onCombatRequest(
    player: Player,
    requestedMode: any,
    requestId: any,
    requestedCharacter: any
)
    local state = combatState[player]
    if not state then
        state = newCombatState()
        combatState[player] = state
    end

    local now = workspace:GetServerTimeNow()

    -- Validate and advance the request sequence before throttling. A throttled
    -- but otherwise well-formed request must receive a rejection acknowledgement;
    -- otherwise the client can keep a permanently pending prediction.
    if not isValidRequestId(requestId) or requestId <= state.lastRequestId then
        return
    end
    state.lastRequestId = requestId

    if now - state.lastRequestAt < 0.05 then
        rejectRequest(player, state, requestId)
        return
    end
    state.lastRequestAt = now

    -- A delayed packet from a previous life must never affect a fresh character.
    if typeof(requestedCharacter) ~= "Instance"
        or requestedCharacter ~= player.Character then
        rejectRequest(player, state, requestId)
        return
    end

    if requestedMode ~= "Normal" and requestedMode ~= "Uppercut" and requestedMode ~= "Downslam" then
        rejectRequest(player, state, requestId)
        return
    end

    if state.isBlocking then
        rejectRequest(player, state, requestId)
        return
    end

    if now - state.lastAttack < Config.Combat.AttackCooldown then
        rejectRequest(player, state, requestId)
        return
    end

    if now - state.lastCombo > Config.Combat.ComboResetTime then
        state.combo = 0
        state.lastComboHitAt = 0
    end

    local character = player.Character
    local ownHumanoid = character and character:FindFirstChildOfClass("Humanoid")
    if not character or not ownHumanoid or ownHumanoid.Health <= 0 then
        rejectRequest(player, state, requestId)
        return
    end

    local comboIndex: number

    if requestedMode == "Uppercut" or requestedMode == "Downslam" then
        if state.combo ~= Config.Combat.ComboCount - 1
            or not isAirborne(ownHumanoid)
            or state.lastJumpAt <= state.lastComboHitAt then
            rejectRequest(player, state, requestId)
            return
        end

        local jumpAge = now - state.lastJumpAt
        local tolerance = Config.Combat.InputTimingTolerance

        if requestedMode == "Uppercut" then
            if jumpAge < -tolerance
                or jumpAge > Config.Combat.UppercutInputWindow + tolerance then
                rejectRequest(player, state, requestId)
                return
            end
        else
            if jumpAge < Config.Combat.UppercutInputWindow - tolerance
                or jumpAge > Config.Combat.DownslamInputWindow + tolerance then
                rejectRequest(player, state, requestId)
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

    local playerPending = pendingAttacks[player]
    if not playerPending then
        playerPending = {}
        pendingAttacks[player] = playerPending
    end

    local pendingAttack: PendingAttack = {
        character = character,
        mode = requestedMode,
        comboIndex = comboIndex,
        acceptedAt = now,
        hitRequestQueued = false,
    }
    playerPending[requestId] = pendingAttack

    task.delay(Config.Combat.HitRequestMaxDelay + 0.15, function()
        local currentPending = pendingAttacks[player]
        if currentPending and currentPending[requestId] == pendingAttack then
            currentPending[requestId] = nil
        end
    end)

    sendState(player, state, "Accepted", requestId)
end

local function onCombatHitRequest(player: Player, requestId: any, requestedCharacter: any)
    if not isValidRequestId(requestId) then return end

    local state = combatState[player]
    local playerPending = pendingAttacks[player]
    local pending = playerPending and playerPending[requestId]
    if not state or not pending then return end
    if typeof(requestedCharacter) ~= "Instance"
        or requestedCharacter ~= pending.character
        or requestedCharacter ~= player.Character then
        return
    end

    local now = workspace:GetServerTimeNow()
    local elapsed = now - pending.acceptedAt
    if elapsed < Config.Combat.HitRequestMinDelay then
        -- An animation can place its Hit marker very close to the start of the
        -- track. Queue one resolution instead of silently dropping that hit.
        if pending.hitRequestQueued then
            return
        end

        pending.hitRequestQueued = true
        task.delay(Config.Combat.HitRequestMinDelay - elapsed, function()
            local currentSet = pendingAttacks[player]
            local current = currentSet and currentSet[requestId]
            if current ~= pending or player.Character ~= requestedCharacter then
                return
            end

            current.hitRequestQueued = false
            onCombatHitRequest(player, requestId, requestedCharacter)
        end)
        return
    end

    playerPending[requestId] = nil
    if elapsed > Config.Combat.HitRequestMaxDelay then
        CombatFeedback:FireClient(player, "Swing", nil, pending.comboIndex, pending.mode)
        return
    end

    local character = player.Character
    if not character or character ~= pending.character then return end

    local ownHumanoid = character:FindFirstChildOfClass("Humanoid")
    if not ownHumanoid or ownHumanoid.Health <= 0 or state.isBlocking then
        return
    end

    if (pending.mode == "Uppercut" or pending.mode == "Downslam")
        and not isAirborne(ownHumanoid) then
        return
    end

    local targetHumanoid, targetRoot = findTarget(player)
    if not targetHumanoid or not targetRoot then
        CombatFeedback:FireClient(player, "Swing", nil, pending.comboIndex, pending.mode)
        return
    end

    local damage = Config.Combat.DamagePerHit[pending.comboIndex]
    if pending.mode == "Uppercut" then
        damage = Config.Combat.UppercutDamage
    elseif pending.mode == "Downslam" then
        damage = Config.Combat.DownslamDamage
    end

    local targetModel = targetHumanoid.Parent
    local targetPlayer = if targetModel and targetModel:IsA("Model")
        then Players:GetPlayerFromCharacter(targetModel)
        else nil
    local targetState = targetPlayer and combatState[targetPlayer]
    local attackerRoot = character:FindFirstChild("HumanoidRootPart")
    local wasBlocked = false

    if targetState and targetState.isBlocking and targetRoot and attackerRoot
        and attackerRoot:IsA("BasePart") then
        local towardAttacker = attackerRoot.Position - targetRoot.Position
        if towardAttacker.Magnitude > 0.01
            and targetRoot.CFrame.LookVector:Dot(towardAttacker.Unit) >= Config.Combat.MinimumBlockFacingDot then
            wasBlocked = true
            damage = math.max(1, math.floor(damage * Config.Combat.BlockedDamageMultiplier))
        end
    end

    PlayerStats.TagDamage(player, targetHumanoid)
    targetHumanoid:TakeDamage(damage)

    attackerRoot = character:FindFirstChild("HumanoidRootPart")
    if attackerRoot and attackerRoot:IsA("BasePart") then
        local offset = targetRoot.Position - attackerRoot.Position
        local direction = if offset.Magnitude > 0.01
            then offset.Unit
            else attackerRoot.CFrame.LookVector

        local impulse: Vector3

        if pending.mode == "Uppercut" then
            impulse = (
                direction * 12
                + Vector3.new(0, Config.Combat.UppercutLaunch, 0)
            ) * targetRoot.AssemblyMass
        elseif pending.mode == "Downslam" then
            impulse = (
                direction * 10
                + Vector3.new(0, -Config.Combat.DownslamForce, 0)
            ) * targetRoot.AssemblyMass
        else
            local force = if pending.comboIndex == Config.Combat.ComboCount
                then Config.Combat.FinisherKnockback
                else Config.Combat.Knockback

            impulse = (
                direction * force
                + Vector3.new(0, force * 0.22, 0)
            ) * targetRoot.AssemblyMass
        end

        if wasBlocked then
            impulse *= Config.Combat.BlockedKnockbackMultiplier
        end
        targetRoot:ApplyImpulse(impulse)
    end

    local impactPosition = targetRoot.Position
    if pending.mode == "Downslam" and targetModel and targetModel:IsA("Model") then
        local groundParams = RaycastParams.new()
        groundParams.FilterType = Enum.RaycastFilterType.Exclude
        groundParams.FilterDescendantsInstances = {character, targetModel}

        local groundHit: RaycastResult? = nil
        local rayOrigin = targetRoot.Position
        local ignoredModels = {character, targetModel}

        -- Skip other character models so the slam effect lands on the floor,
        -- not on a nearby player's body.
        for _ = 1, 8 do
            groundParams.FilterDescendantsInstances = ignoredModels
            local result = workspace:Raycast(
                rayOrigin,
                Vector3.new(0, -120, 0),
                groundParams
            )

            if not result then
                break
            end

            local hitModel = result.Instance:FindFirstAncestorOfClass("Model")
            local hitHumanoid = hitModel and hitModel:FindFirstChildOfClass("Humanoid")

            if hitModel and hitHumanoid then
                table.insert(ignoredModels, hitModel)
            else
                groundHit = result
                break
            end
        end

        if groundHit then
            impactPosition = groundHit.Position + Vector3.new(0, 0.08, 0)
        end
    end

    CombatFeedback:FireAllClients(
        "Hit",
        impactPosition,
        pending.comboIndex,
        pending.mode,
        player.UserId,
        if targetPlayer then targetPlayer.UserId else 0,
        wasBlocked
    )
end

CombatRequest.OnServerEvent:Connect(onCombatRequest)
CombatHitRequest.OnServerEvent:Connect(onCombatHitRequest)

local function onCharacterAdded(player: Player, character: Model)
    if player.Character ~= character then
        return
    end

    local oldConnection = humanoidStateConnections[player]
    if oldConnection then
        oldConnection:Disconnect()
        humanoidStateConnections[player] = nil
    end

    combatState[player] = newCombatState()
    pendingAttacks[player] = {}
    PlayerStats.AttachCharacter(player, character)

    local humanoid = character:WaitForChild("Humanoid", 10)
    if not humanoid or not humanoid:IsA("Humanoid") or player.Character ~= character then
        return
    end

    humanoid.WalkSpeed = Config.Movement.WalkSpeed
    humanoidStateConnections[player] = humanoid.StateChanged:Connect(function(_, newState)
        if newState == Enum.HumanoidStateType.Jumping and player.Character == character then
            local currentState = combatState[player]
            if currentState then
                currentState.lastJumpAt = workspace:GetServerTimeNow()
            end
        end
    end)
end

local function onPlayerAdded(player: Player)
    -- PlayerAdded and the initial GetPlayers() pass can overlap at startup.
    -- This guard keeps stats and CharacterAdded / Humanoid listeners idempotent.
    if initializedPlayers[player] then
        return
    end
    initializedPlayers[player] = true

    combatState[player] = newCombatState()
    pendingAttacks[player] = {}
    PlayerStats.Initialize(player)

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
    pendingAttacks[player] = nil
    initializedPlayers[player] = nil

    local stateConnection = humanoidStateConnections[player]
    if stateConnection then
        stateConnection:Disconnect()
        humanoidStateConnections[player] = nil
    end

    PlayerStats.Remove(player)
end)

print("[CHAOS ARENA] Two-phase server-authoritative combat initialized.")
