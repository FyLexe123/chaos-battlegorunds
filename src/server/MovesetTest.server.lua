--!strict
-- Phase 5 test-only entry point. Never mount in the vanilla main place.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local shared = ReplicatedStorage:WaitForChild("Shared")
local configModule = shared:WaitForChild("MovesetConfig")
assert(configModule:IsA("ModuleScript"), "MovesetConfig ModuleScript missing.")

local remotes = ReplicatedStorage:WaitForChild("Remotes")
local requestRemote = remotes:WaitForChild("MovesetRequest")
local stateRemote = remotes:WaitForChild("MovesetState")
assert(requestRemote:IsA("RemoteEvent"), "MovesetRequest RemoteEvent missing.")
assert(stateRemote:IsA("RemoteEvent"), "MovesetState RemoteEvent missing.")

local services = ServerScriptService:WaitForChild("Services")
local serviceModule = services:WaitForChild("MovesetService")
assert(serviceModule:IsA("ModuleScript"), "MovesetService ModuleScript missing.")

local MovesetConfig = require(configModule)
local MovesetService = require(serviceModule)
MovesetService.Init(requestRemote, stateRemote, MovesetConfig)
MovesetService.Start()

print("[SB] Phase 5 moveset selection test place ready.")
