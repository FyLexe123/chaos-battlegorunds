--!strict
-- Phase 5: server-authoritative moveset selection. Mounted only in the Phase 5 test place.

local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")

local MovesetService = {}

type PlayerState = {
    ownsEarlyAccess: boolean,
    lastRequestAt: number,
    checkingOwnership: boolean,
}

local REQUEST_INTERVAL = 0.45
local states: { [Player]: PlayerState } = {}
local requestRemote: RemoteEvent? = nil
local stateRemote: RemoteEvent? = nil
local requestConnection: RBXScriptConnection? = nil
local purchaseConnection: RBXScriptConnection? = nil
local addedConnection: RBXScriptConnection? = nil
local removingConnection: RBXScriptConnection? = nil
local config: any = nil
local initialized = false
local started = false

local function ownsPass(player: Player): (boolean, boolean)
    local passId = config.EARLY_ACCESS_GAME_PASS_ID
    if typeof(passId) ~= "number" or passId <= 0 or passId % 1 ~= 0 then
        return false, true
    end

    local success, result = pcall(function()
        return MarketplaceService:UserOwnsGamePassAsync(player.UserId, passId)
    end)
    if not success then
        warn("[SB][MovesetService] Game Pass ownership check failed; access remains locked.")
        return false, false
    end
    return result == true, true
end

local function publish(player: Player, selectedMoveset: string, ownsEarlyAccess: boolean)
    player:SetAttribute("SelectedMoveset", selectedMoveset)
    player:SetAttribute("HasEarlyAccessMoveset", ownsEarlyAccess)
end

local function refreshOwnership(player: Player, state: PlayerState)
    if state.checkingOwnership then
        return
    end
    state.checkingOwnership = true
    local owns, checked = ownsPass(player)
    if states[player] == state and player.Parent == Players then
        if checked then
            state.ownsEarlyAccess = owns
            player:SetAttribute("HasEarlyAccessMoveset", owns)
        end
    end
    state.checkingOwnership = false
end

local function playerAdded(player: Player)
    if states[player] then
        return
    end

    local state: PlayerState = {
        ownsEarlyAccess = false,
        lastRequestAt = -math.huge,
        checkingOwnership = false,
    }
    states[player] = state
    publish(player, config.DEFAULT_MOVESET, false)

    task.spawn(function()
        refreshOwnership(player, state)
    end)
end

local function playerRemoving(player: Player)
    states[player] = nil
end

local function reject(player: Player, reason: string)
    local remote = stateRemote
    if remote then
        remote:FireClient(player, false, reason, player:GetAttribute("SelectedMoveset"))
    end
end

local function selectionRequested(player: Player, requested: any)
    if typeof(requested) ~= "string" or #requested > 32 then
        reject(player, "INVALID_REQUEST")
        return
    end

    local state = states[player]
    if not state then
        reject(player, "NOT_READY")
        return
    end

    local now = os.clock()
    if now - state.lastRequestAt < REQUEST_INTERVAL then
        reject(player, "RATE_LIMITED")
        return
    end
    state.lastRequestAt = now

    if requested == config.DEFAULT_MOVESET then
        publish(player, config.DEFAULT_MOVESET, state.ownsEarlyAccess)
        local remote = stateRemote
        if remote then remote:FireClient(player, true, "SELECTED", config.DEFAULT_MOVESET) end
        return
    end

    if requested ~= config.EARLY_ACCESS_MOVESET then
        reject(player, "UNKNOWN_MOVESET")
        return
    end

    if not state.ownsEarlyAccess then
        -- Recheck on the server before denying; never trust a client ownership claim.
        refreshOwnership(player, state)
    end
    if not state.ownsEarlyAccess then
        reject(player, "LOCKED")
        return
    end

    publish(player, config.EARLY_ACCESS_MOVESET, true)
    local remote = stateRemote
    if remote then remote:FireClient(player, true, "SELECTED", config.EARLY_ACCESS_MOVESET) end
end

local function purchaseFinished(player: Player, passId: number, wasPurchased: boolean)
    if not wasPurchased or passId ~= config.EARLY_ACCESS_GAME_PASS_ID then
        return
    end
    local state = states[player]
    if not state then
        return
    end
    -- The purchase prompt result is not itself the entitlement proof.
    task.spawn(function()
        refreshOwnership(player, state)
        if states[player] == state and state.ownsEarlyAccess then
            local remote = stateRemote
            if remote then
                remote:FireClient(player, true, "OWNERSHIP_UPDATED",
                    player:GetAttribute("SelectedMoveset"))
            end
        end
    end)
end

function MovesetService.Init(
    request: RemoteEvent,
    state: RemoteEvent,
    sharedConfig: any
)
    assert(not initialized, "MovesetService.Init may only run once.")
    assert(request:IsA("RemoteEvent"), "MovesetRequest must be a RemoteEvent.")
    assert(state:IsA("RemoteEvent"), "MovesetState must be a RemoteEvent.")
    assert(typeof(sharedConfig) == "table", "MovesetConfig must return a table.")
    assert(typeof(sharedConfig.DEFAULT_MOVESET) == "string", "Default moveset is missing.")
    assert(typeof(sharedConfig.EARLY_ACCESS_MOVESET) == "string", "Early Access moveset is missing.")
    requestRemote = request
    stateRemote = state
    config = sharedConfig
    initialized = true
end

function MovesetService.Start()
    assert(initialized, "MovesetService.Init must run before Start.")
    if started then return end
    started = true

    assert(requestRemote, "MovesetRequest is not configured.")
    requestConnection = requestRemote.OnServerEvent:Connect(selectionRequested)
    purchaseConnection = MarketplaceService.PromptGamePassPurchaseFinished:Connect(purchaseFinished)
    addedConnection = Players.PlayerAdded:Connect(playerAdded)
    removingConnection = Players.PlayerRemoving:Connect(playerRemoving)

    for _, player in ipairs(Players:GetPlayers()) do
        playerAdded(player)
    end

    print("[SB][MovesetService] Server-authoritative selection is ready.")
end

function MovesetService.Destroy()
    if requestConnection then requestConnection:Disconnect(); requestConnection = nil end
    if purchaseConnection then purchaseConnection:Disconnect(); purchaseConnection = nil end
    if addedConnection then addedConnection:Disconnect(); addedConnection = nil end
    if removingConnection then removingConnection:Disconnect(); removingConnection = nil end

    table.clear(states)
    requestRemote = nil
    stateRemote = nil
    config = nil
    started = false
    initialized = false
end

return MovesetService
