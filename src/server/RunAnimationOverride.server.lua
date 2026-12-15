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

local initializedPlayers: {[Player]: boolean} = {}
local applyingCharacters: {[Model]: boolean} = {}
local appliedCharacters: {[Model]: boolean} = {}

local function isCurrentCharacter(player: Player, character: Model): boolean
	return player.Parent == Players and player.Character == character
end

local function applyRunAnimation(player: Player, character: Model)
	if not isCurrentCharacter(player, character) then
		return
	end

	if applyingCharacters[character] or appliedCharacters[character] then
		return
	end

	applyingCharacters[character] = true

	local ok, failure = pcall(function()
		local humanoid = character:WaitForChild("Humanoid", 10)
		if not isCurrentCharacter(player, character) then
			return
		end
		if not humanoid or not humanoid:IsA("Humanoid") then
			warn("[Supreme Battlegrounds] Humanoid missing; custom run animation skipped.")
			return
		end

		if humanoid.RigType ~= Enum.HumanoidRigType.R6 then
			warn("[Supreme Battlegrounds] Custom run animation requires an R6 character; this avatar was skipped.")
			return
		end

		local animateScript = character:WaitForChild("Animate", 10)
		if not isCurrentCharacter(player, character) then
			return
		end
		if not animateScript then
			warn("[Supreme Battlegrounds] Default Animate script missing; custom run animation skipped.")
			return
		end

		local runFolder = animateScript:WaitForChild("run", 10)
		if not isCurrentCharacter(player, character) then
			return
		end
		if not runFolder then
			warn("[Supreme Battlegrounds] Default run folder missing; custom run animation skipped.")
			return
		end

		local runAnimation = runFolder:WaitForChild("RunAnim", 10)
		if not isCurrentCharacter(player, character) then
			return
		end
		if not runAnimation or not runAnimation:IsA("Animation") then
			warn("[Supreme Battlegrounds] Default run animation reference missing; custom run animation skipped.")
			return
		end

		local animator = humanoid:WaitForChild("Animator", 10)
		if not isCurrentCharacter(player, character) then
			return
		end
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
		appliedCharacters[character] = true
		print("[Supreme Battlegrounds] Custom R6 run animation configured for " .. player.Name)
	end)

	applyingCharacters[character] = nil

	if not ok then
		warn("[Supreme Battlegrounds] Run animation setup failed: " .. tostring(failure))
	end
end

local function onPlayerAdded(player: Player)
	-- PlayerAdded and the initial GetPlayers() sweep can overlap during startup.
	-- Guard initialization so each player receives exactly one set of connections.
	if initializedPlayers[player] then
		return
	end
	initializedPlayers[player] = true

	player.CharacterAppearanceLoaded:Connect(function(character: Model)
		applyRunAnimation(player, character)
	end)

	player.CharacterRemoving:Connect(function(character: Model)
		applyingCharacters[character] = nil
		appliedCharacters[character] = nil
	end)

	-- Covers a character that finished loading before this script connected.
	if player.Character and player:HasAppearanceLoaded() then
		task.defer(applyRunAnimation, player, player.Character)
	end
end

Players.PlayerAdded:Connect(onPlayerAdded)

Players.PlayerRemoving:Connect(function(player: Player)
	local character = player.Character
	if character then
		applyingCharacters[character] = nil
		appliedCharacters[character] = nil
	end
	initializedPlayers[player] = nil
end)

for _, player in Players:GetPlayers() do
	onPlayerAdded(player)
end
