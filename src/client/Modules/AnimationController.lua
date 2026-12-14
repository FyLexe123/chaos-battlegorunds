--!strict
-- Local combat animation loader.
-- Empty IDs are intentionally supported until animations are authored and published in Studio.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))

local AnimationController = {}

local tracks: {[string]: AnimationTrack} = {}
local activeMarkers: {[AnimationTrack]: RBXScriptConnection} = {}
local activeEnded: {[AnimationTrack]: RBXScriptConnection} = {}
local playTokens: {[AnimationTrack]: number} = {}
local nextPlayToken = 0
local loadedCharacter: Model? = nil

local function normalizeAnimationId(value: string): string?
    if value == "" then
        return nil
    end

    if string.match(value, "^rbxassetid://%d+$") then
        return value
    end

    if string.match(value, "^%d+$") then
        return "rbxassetid://" .. value
    end

    warn("[CHAOS ARENA] Invalid animation ID format.")
    return nil
end

local function disconnectTrackSignals(track: AnimationTrack)
    local marker = activeMarkers[track]
    if marker then
        marker:Disconnect()
        activeMarkers[track] = nil
    end

    local ended = activeEnded[track]
    if ended then
        ended:Disconnect()
        activeEnded[track] = nil
    end
end

local function loadCharacter(character: Model)
    for _, track in pairs(tracks) do
        disconnectTrackSignals(track)
        if track.IsPlaying then
            track:Stop(0)
        end
    end
    table.clear(tracks)
    table.clear(playTokens)
    loadedCharacter = character

    local humanoid = character:WaitForChild("Humanoid", 10)
    if not humanoid or not humanoid:IsA("Humanoid") then
        return
    end

    local animator = humanoid:WaitForChild("Animator", 10)
    if not animator or not animator:IsA("Animator") then
        warn("[CHAOS ARENA] Character Animator was not found.")
        return
    end

    for name, id in pairs(Config.Animations) do
        if name ~= "HitMarker" and typeof(id) == "string" then
            local animationId = normalizeAnimationId(id)
            if animationId then
                local animation = Instance.new("Animation")
                animation.Name = "Chaos_" .. name
                animation.AnimationId = animationId

                local success, trackOrError = pcall(function()
                    return animator:LoadAnimation(animation)
                end)

                if success and trackOrError then
                    local track = trackOrError :: AnimationTrack
                    track.Priority = Enum.AnimationPriority.Action
                    track.Looped = false
                    tracks[name] = track
                else
                    warn("[CHAOS ARENA] Could not load animation " .. name .. ": " .. tostring(trackOrError))
                end
            end
        end
    end
end

player.CharacterAdded:Connect(loadCharacter)
if player.Character then
    task.spawn(loadCharacter, player.Character)
end

function AnimationController.PlayAttack(
    comboIndex: number,
    mode: string,
    onHitMarker: () -> ()
): boolean
    local animationName = if mode == "Uppercut"
        then "Uppercut"
        elseif mode == "Downslam"
        then "Downslam"
        else "M1_" .. tostring(comboIndex)

    local track = tracks[animationName]
    if not track or not loadedCharacter or loadedCharacter ~= player.Character then
        return false
    end

    -- One attack animation owns the action layer at a time. Disconnect the old
    -- marker before stopping tracks so an interrupted move cannot fire a stale hit.
    for _, activeTrack in pairs(tracks) do
        if activeTrack.IsPlaying then
            disconnectTrackSignals(activeTrack)
            activeTrack:Stop(0.035)
        end
    end

    disconnectTrackSignals(track)
    nextPlayToken += 1
    local token = nextPlayToken
    playTokens[track] = token

    local hitSent = false

    local function fireHitOnce()
        if hitSent or playTokens[track] ~= token then return end
        hitSent = true

        local marker = activeMarkers[track]
        if marker then
            marker:Disconnect()
            activeMarkers[track] = nil
        end

        onHitMarker()
    end

    activeMarkers[track] = track:GetMarkerReachedSignal(Config.Animations.HitMarker):Connect(fireHitOnce)
    activeEnded[track] = track.Ended:Connect(function()
        if playTokens[track] ~= token then return end

        if not hitSent then
            warn("[CHAOS ARENA] Animation " .. animationName .. " ended without its Hit marker.")
        end

        disconnectTrackSignals(track)
        playTokens[track] = nil
    end)

    track:Play(0.06, 1, 1)
    return true
end

function AnimationController.StopAll()
    for _, track in pairs(tracks) do
        disconnectTrackSignals(track)
        playTokens[track] = nil
        if track.IsPlaying then
            track:Stop(0.08)
        end
    end
end

return AnimationController
