--!strict
-- Isolated Phase 3 movement foundation. Server owns accepted sprint state.
-- Humanoid.WalkSpeed is not a complete anti-cheat boundary.

local Players = game:GetService("Players")

local WALK_SPEED = 16
local SPRINT_SPEED = 24
local START_RATE_LIMIT = 0.08
local HUMANOID_WAIT_TIMEOUT = 10

type State = {
	character: Model?,
	humanoid: Humanoid?,
	sprinting: boolean,
	lastStartedAt: number,
	playerConnections: { RBXScriptConnection },
	characterConnections: { RBXScriptConnection },
}

local MovementService = {}
local states: { [Player]: State } = {}
local requestRemote: RemoteEvent? = nil
local stateRemote: RemoteEvent? = nil
local requestConnection: RBXScriptConnection? = nil
local addedConnection: RBXScriptConnection? = nil
local removingConnection: RBXScriptConnection? = nil
local initialized = false
local started = false

local function disconnectAll(connections: { RBXScriptConnection })
	for _, connection in ipairs(connections) do
		connection:Disconnect()
	end
	table.clear(connections)
end

local function publishState(player: Player, sprinting: boolean)
	local remote = stateRemote
	if remote then
		remote:FireClient(player, sprinting)
	end
end

local function setSprint(player: Player, state: State, requested: boolean)
	local humanoid = state.humanoid
	if not humanoid or not humanoid.Parent then
		state.sprinting = false
		publishState(player, false)
		return
	end

	local accepted = requested
		and humanoid.Health > 0
		and not humanoid.Sit
		and not humanoid.PlatformStand

	state.sprinting = accepted
	humanoid.WalkSpeed = if accepted then SPRINT_SPEED else WALK_SPEED
	publishState(player, accepted)
end

local function characterAdded(player: Player, state: State, character: Model)
	disconnectAll(state.characterConnections)
	state.character = character
	state.humanoid = nil
	state.sprinting = false

	task.spawn(function()
		local instance = character:WaitForChild("Humanoid", HUMANOID_WAIT_TIMEOUT)
		if not instance or not instance:IsA("Humanoid") then
			warn("[Supreme Battlegrounds] MovementService: Humanoid was not found.")
			return
		end
		if states[player] ~= state or player.Character ~= character then
			return
		end

		local humanoid = instance :: Humanoid
		state.humanoid = humanoid
		humanoid.WalkSpeed = WALK_SPEED

		if humanoid.RigType ~= Enum.HumanoidRigType.R6 then
			warn("[Supreme Battlegrounds] Expected R6. Avatar was not replaced or converted.")
		end

		table.insert(state.characterConnections, humanoid.Died:Connect(function()
			if state.character == character then
				setSprint(player, state, false)
			end
		end))
		table.insert(state.characterConnections, humanoid.Seated:Connect(function(active: boolean)
			if active and state.character == character and state.sprinting then
				setSprint(player, state, false)
			end
		end))
		table.insert(state.characterConnections, humanoid.StateChanged:Connect(function(
			_old: Enum.HumanoidStateType,
			newState: Enum.HumanoidStateType
		)
			if state.character == character
				and (newState == Enum.HumanoidStateType.Dead
					or newState == Enum.HumanoidStateType.PlatformStanding) then
				setSprint(player, state, false)
			end
		end))
		publishState(player, false)
	end)
end

local function characterRemoving(player: Player, state: State, character: Model)
	if state.character ~= character then
		return
	end
	local humanoid = state.humanoid
	if humanoid and humanoid.Parent then
		humanoid.WalkSpeed = WALK_SPEED
	end
	state.sprinting = false
	state.character = nil
	state.humanoid = nil
	disconnectAll(state.characterConnections)
	publishState(player, false)
end

local function playerAdded(player: Player)
	if states[player] then
		return
	end
	local state: State = {
		character = nil,
		humanoid = nil,
		sprinting = false,
		lastStartedAt = -math.huge,
		playerConnections = {},
		characterConnections = {},
	}
	states[player] = state
	table.insert(state.playerConnections, player.CharacterAdded:Connect(function(character)
		characterAdded(player, state, character)
	end))
	table.insert(state.playerConnections, player.CharacterRemoving:Connect(function(character)
		characterRemoving(player, state, character)
	end))
	if player.Character then
		characterAdded(player, state, player.Character)
	end
end

local function playerRemoving(player: Player)
	local state = states[player]
	if not state then
		return
	end
	local humanoid = state.humanoid
	if humanoid and humanoid.Parent then
		humanoid.WalkSpeed = WALK_SPEED
	end
	disconnectAll(state.characterConnections)
	disconnectAll(state.playerConnections)
	states[player] = nil
end

local function sprintRequested(player: Player, requested: any)
	if typeof(requested) ~= "boolean" then
		return
	end
	local state = states[player]
	if not state then
		return
	end
	local character = state.character
	local humanoid = state.humanoid
	if not character or character ~= player.Character
		or not humanoid or not humanoid.Parent or humanoid.Health <= 0 then
		setSprint(player, state, false)
		return
	end
	if state.sprinting == requested then
		return
	end
	if requested then
		if humanoid.Sit or humanoid.PlatformStand then
			setSprint(player, state, false)
			return
		end
		local now = os.clock()
		if now - state.lastStartedAt < START_RATE_LIMIT then
			publishState(player, state.sprinting)
			return
		end
		state.lastStartedAt = now
	end
	-- A key/button release is not throttled while sprint is active.
	setSprint(player, state, requested)
end

function MovementService.Init(sprintRequest: RemoteEvent, sprintState: RemoteEvent)
	assert(not initialized, "MovementService.Init may only run once.")
	assert(sprintRequest:IsA("RemoteEvent"), "SprintRequest must be a RemoteEvent.")
	assert(sprintState:IsA("RemoteEvent"), "SprintState must be a RemoteEvent.")
	requestRemote = sprintRequest
	stateRemote = sprintState
	initialized = true
end

function MovementService.Start()
	assert(initialized, "MovementService.Init must run before Start.")
	if started then
		return
	end
	started = true
	assert(requestRemote, "SprintRequest is not configured.")
	requestConnection = requestRemote.OnServerEvent:Connect(sprintRequested)
	addedConnection = Players.PlayerAdded:Connect(playerAdded)
	removingConnection = Players.PlayerRemoving:Connect(playerRemoving)
	for _, player in ipairs(Players:GetPlayers()) do
		playerAdded(player)
	end
	print("[Supreme Battlegrounds] Phase 3 MovementService started.")
end

function MovementService.Destroy()
	if requestConnection then requestConnection:Disconnect(); requestConnection = nil end
	if addedConnection then addedConnection:Disconnect(); addedConnection = nil end
	if removingConnection then removingConnection:Disconnect(); removingConnection = nil end
	local playersToClean = {}
	for player in pairs(states) do
		table.insert(playersToClean, player)
	end
	for _, player in ipairs(playersToClean) do
		playerRemoving(player)
	end
	requestRemote = nil
	stateRemote = nil
	started = false
	initialized = false
end

return MovementService
