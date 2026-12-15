--!strict
-- Read-only diagnostics for the isolated Phase 3 movement test place.
-- This script never plays/stops animations, changes movement, or alters avatars.

local Players = game:GetService("Players")

local initializedPlayers: {[Player]: boolean} = {}
local diagnosedCharacters: {[Model]: boolean} = {}

local EXPECTED_R6_PARTS = {
	"Head",
	"Torso",
	"Left Arm",
	"Right Arm",
	"Left Leg",
	"Right Leg",
	"HumanoidRootPart",
}

local EXPECTED_R6_JOINTS = {
	"RootJoint",
	"Neck",
	"Left Shoulder",
	"Right Shoulder",
	"Left Hip",
	"Right Hip",
}

local function getAnimationId(animateScript: Instance?, stateName: string, animationName: string): string
	if not animateScript then
		return "<Animate missing>"
	end

	local stateFolder = animateScript:FindFirstChild(stateName)
	if not stateFolder then
		return "<" .. stateName .. " folder missing>"
	end

	local animation = stateFolder:FindFirstChild(animationName)
	if not animation or not animation:IsA("Animation") then
		return "<" .. animationName .. " missing>"
	end

	return animation.AnimationId
end

local function diagnoseCharacter(player: Player, character: Model)
	if player.Character ~= character or diagnosedCharacters[character] then
		return
	end

	diagnosedCharacters[character] = true

	task.spawn(function()
		local humanoid = character:WaitForChild("Humanoid", 10)
		if player.Character ~= character then
			return
		end
		if not humanoid or not humanoid:IsA("Humanoid") then
			warn("[SB R6 DIAGNOSTICS] " .. player.Name .. ": Humanoid missing after 10 seconds.")
			return
		end

		local animateScript = character:WaitForChild("Animate", 10)
		if player.Character ~= character then
			return
		end

		local animator = humanoid:WaitForChild("Animator", 10)
		if player.Character ~= character then
			return
		end

		local lines = {
			"========== SUPREME BATTLEGROUNDS / R6 ANIMATION DIAGNOSTICS ==========",
			"Player: " .. player.Name,
			"Character: " .. character.Name,
			"Humanoid RigType: " .. humanoid.RigType.Name,
			"WalkSpeed: " .. tostring(humanoid.WalkSpeed),
			"Health: " .. tostring(humanoid.Health),
		}

		local missingParts = {}
		for _, partName in EXPECTED_R6_PARTS do
			local part = character:FindFirstChild(partName)
			if not part or not part:IsA("BasePart") then
				table.insert(missingParts, partName)
			end
		end

		local missingJoints = {}
		for _, jointName in EXPECTED_R6_JOINTS do
			local joint = character:FindFirstChild(jointName, true)
			if not joint or not joint:IsA("Motor6D") then
				table.insert(missingJoints, jointName)
			end
		end

		table.insert(lines, "R6 body parts: " .. (#missingParts == 0 and "PASS" or "MISSING: " .. table.concat(missingParts, ", ")))
		table.insert(lines, "R6 Motor6D joints: " .. (#missingJoints == 0 and "PASS" or "MISSING: " .. table.concat(missingJoints, ", ")))
		table.insert(lines, "Animate script: " .. (animateScript and animateScript.ClassName or "MISSING"))
		table.insert(lines, "Default run asset: " .. getAnimationId(animateScript, "run", "RunAnim"))
		table.insert(lines, "Default walk asset: " .. getAnimationId(animateScript, "walk", "WalkAnim"))

		if animator and animator:IsA("Animator") then
			table.insert(lines, "Animator: PRESENT")
			local tracks = animator:GetPlayingAnimationTracks()
			table.insert(lines, "Currently playing tracks: " .. tostring(#tracks))

			for index, track in tracks do
				local assetId = "<unknown>"
				if track.Animation then
					assetId = track.Animation.AnimationId
				end
				table.insert(lines, string.format(
					"Track %d: id=%s | priority=%s | looped=%s | speed=%.2f | weight=%.2f",
					index,
					assetId,
					track.Priority.Name,
					tostring(track.Looped),
					track.Speed,
					track.WeightCurrent
				))
			end
		else
			table.insert(lines, "Animator: MISSING")
		end

		if humanoid.RigType ~= Enum.HumanoidRigType.R6 then
			table.insert(lines, "RESULT: FAIL — this character is not R6.")
		elseif #missingParts > 0 or #missingJoints > 0 then
			table.insert(lines, "RESULT: WARN — one or more expected R6 parts/joints are missing.")
		elseif not animator or not animator:IsA("Animator") then
			table.insert(lines, "RESULT: WARN — Animator was not found.")
		elseif not animateScript then
			table.insert(lines, "RESULT: WARN — default Animate script was not found.")
		else
			table.insert(lines, "RESULT: STRUCTURE PASS — visual playback and replication still require Studio tests.")
		end

		table.insert(lines, "NOTE: Read-only report; no animation or movement properties were changed.")
		table.insert(lines, "======================================================================")
		print(table.concat(lines, "\n"))
	end)
end

local function onPlayerAdded(player: Player)
	if initializedPlayers[player] then
		return
	end
	initializedPlayers[player] = true

	player.CharacterAppearanceLoaded:Connect(function(character: Model)
		diagnoseCharacter(player, character)
	end)

	player.CharacterRemoving:Connect(function(character: Model)
		diagnosedCharacters[character] = nil
	end)

	if player.Character and player:HasAppearanceLoaded() then
		task.defer(diagnoseCharacter, player, player.Character)
	end
end

Players.PlayerAdded:Connect(onPlayerAdded)

Players.PlayerRemoving:Connect(function(player: Player)
	if player.Character then
		diagnosedCharacters[player.Character] = nil
	end
	initializedPlayers[player] = nil
end)

for _, player in Players:GetPlayers() do
	onPlayerAdded(player)
end
