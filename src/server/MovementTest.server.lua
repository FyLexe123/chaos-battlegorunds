--!strict
-- Phase 3 test-only server entry. Never mount in the vanilla place.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local services = ServerScriptService:WaitForChild("Services")
local serviceModule = services:WaitForChild("MovementService")
assert(serviceModule:IsA("ModuleScript"), "MovementService ModuleScript missing.")

local remotes = ReplicatedStorage:WaitForChild("Remotes")
local sprintRequest = remotes:WaitForChild("SprintRequest")
local sprintState = remotes:WaitForChild("SprintState")
assert(sprintRequest:IsA("RemoteEvent"), "SprintRequest RemoteEvent missing.")
assert(sprintState:IsA("RemoteEvent"), "SprintState RemoteEvent missing.")

local MovementService = require(serviceModule)
MovementService.Init(sprintRequest, sprintState)
MovementService.Start()

print("[Supreme Battlegrounds] Phase 3 test place ready.")
