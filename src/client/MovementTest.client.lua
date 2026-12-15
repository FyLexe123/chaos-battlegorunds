--!strict
-- Phase 3 test-only client entry. Keeps the standard PlayerModule and camera.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local inputs = ReplicatedStorage:WaitForChild("Inputs")
local context = inputs:WaitForChild("PlayContext")
local action = context:WaitForChild("CharacterSprint")
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local request = remotes:WaitForChild("SprintRequest")
local state = remotes:WaitForChild("SprintState")

assert(context:IsA("InputContext"), "PlayContext InputContext missing.")
assert(action:IsA("InputAction"), "CharacterSprint InputAction missing.")
assert(request:IsA("RemoteEvent"), "SprintRequest RemoteEvent missing.")
assert(state:IsA("RemoteEvent"), "SprintState RemoteEvent missing.")

local controllers = script.Parent:WaitForChild("Controllers")
local module = controllers:WaitForChild("MovementController")
assert(module:IsA("ModuleScript"), "MovementController ModuleScript missing.")

local MovementController = require(module)
MovementController.Init({
	Player = player,
	Context = context,
	Action = action,
	Request = request,
	State = state,
})
MovementController.Start()
