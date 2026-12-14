--!strict
-- Server-owned movement values. Clients may request sprint, but the
-- server decides the Humanoid WalkSpeed.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))

local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local SprintRequest = Remotes:FindFirstChild("SprintRequest")

if not SprintRequest then
    SprintRequest = Instance.new("RemoteEvent")
    SprintRequest.Name = "SprintRequest"
    SprintRequest.Parent = Remotes
end

local lastRequest: {[Player]: number} = {}

local function applyWalkSpeed(player: Player, isSprinting: boolean)
    local character = player.Character
    if not character then
        return
    end

    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not humanoid then
        return
    end

    humanoid.WalkSpeed = if isSprinting
        then Config.Movement.SprintSpeed
        else Config.Movement.WalkSpeed
end

SprintRequest.OnServerEvent:Connect(function(player: Player, isSprinting: any)
    if typeof(isSprinting) ~= "boolean" then
        return
    end

    local now = os.clock()
    local previous = lastRequest[player] or 0
    if now - previous < 0.08 then
        return
    end
    lastRequest[player] = now

    applyWalkSpeed(player, isSprinting)
end)

local function onPlayerAdded(player: Player)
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
    lastRequest[player] = nil
end)

print("[CHAOS ARENA] Server systems initialized.")
