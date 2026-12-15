--!strict
-- Replaces only the default R6 run animation when a real asset ID is configured.
-- This is isolated to the Phase 3 movement test place until Studio verification.

local Players = game:GetService("Players")
local Config = require(script.Parent:WaitForChild("RunAnimationConfig"))

local rawAnimationId = Config.RUN_ANIMATION_ID

if rawAnimationId == "" then
	warn("[Supreme Battlegrounds] Custom run animation disabled: publish the original R6 animation and set RUN_ANIMATION_ID.")
	return
end

if not string.match(rawAnimationId, "^%d+$") or (tonumber(rawAnimationId) or 0) <= 0 then
	error("[Supreme Battlegrounds] RUN_ANIMATION_ID must contain only a positive numeric Roblox asset ID.")
end

local animationId = "rbxassetid://" .. rawAnimationId

local function applyRunAnimation(player: Player, character: Model)
	if player.Character ~= character then
		return
	end

	local humanoid = character:WaitForChild("Humanoid", 10)
	if not humanoid or not humanoid:IsA("Humanoid") then
		warn("[Supreme Battlegrounds] Humanoid missing; custom run animation skipped.")
		return
	end

	if humanoid.RigType ~= Enum.HumanoidRigType.R6 then
		warn("[Supreme Battlegrounds] Custom run animation requires an R6 character; this avatar was skipped.")
		return
	end

	local animateScript = character:WaitForChild("Animate", 10)
	if not animateScript then
		warn("[Supreme Battlegrounds] Default Animate script missing; custom run animation skipped.")
		return
	end

	local runFolder = animateScript:FindFirstChild("run")
	local runAnimation = runFolder and runFolder:FindFirstChild("RunAnim")
	if not runAnimation or not runAnimation:IsA("Animation") then
		warn("[Supreme Battlegrounds] Default run animation reference missing; custom run animation skipped.")
		return
	end

	local animator = humanoid:WaitForChild("Animator", 10)
	if not animator or not animator:IsA("Animator") then
		warn("[Supreme Battlegrounds] Animator missing; custom run animation skipped.")
		return
	end

	-- Follow Roblox's documented default-animation replacement pattern:
	-- stop existing tracks, then replace only the run asset reference.
	for _, track in animator:GetPlayingAnimationTracks() do
		track:Stop(0)
	end

	runAnimation.AnimationId = animationId
	print("[Supreme Battlegrounds] Custom R6 run animation configured for " .. player.Name)
end

local function onPlayerAdded(player: Player)
	player.CharacterAppearanceLoaded:Connect(function(character: Model)
		applyRunAnimation(player, character)
	end)

	-- Covers a character that already finished loading before this script connected.
	if player.Character and player:HasAppearanceLoaded() then
		task.defer(applyRunAnimation, player, player.Character)
	end
end

Players.PlayerAdded:Connect(onPlayerAdded)

for _, player in Players:GetPlayers() do
	onPlayerAdded(player)
end
