--!strict
-- Session-only combat statistics. Persistent saving is intentionally a later milestone.

local Players = game:GetService("Players")
local Debris = game:GetService("Debris")

local PlayerStats = {}

type StatSet = {
    KOs: IntValue,
    Deaths: IntValue,
    Streak: IntValue,
}

local statsByPlayer: {[Player]: StatSet} = {}
local deathConnections: {[Player]: RBXScriptConnection} = {}

function PlayerStats.Initialize(player: Player)
    if statsByPlayer[player] then
        return
    end

    local leaderstats = Instance.new("Folder")
    leaderstats.Name = "leaderstats"
    leaderstats.Parent = player

    local function makeStat(name: string): IntValue
        local value = Instance.new("IntValue")
        value.Name = name
        value.Value = 0
        value.Parent = leaderstats
        return value
    end

    statsByPlayer[player] = {
        KOs = makeStat("KOs"),
        Deaths = makeStat("Deaths"),
        Streak = makeStat("Streak"),
    }
end

function PlayerStats.TagDamage(attacker: Player, targetHumanoid: Humanoid)
    if not attacker or not targetHumanoid or targetHumanoid.Health <= 0 then
        return
    end

    local targetCharacter = targetHumanoid.Parent
    local targetPlayer = if targetCharacter and targetCharacter:IsA("Model")
        then Players:GetPlayerFromCharacter(targetCharacter)
        else nil

    if targetPlayer == attacker then
        return
    end

    local oldTag = targetHumanoid:FindFirstChild("creator")
    if oldTag then
        oldTag:Destroy()
    end

    local tag = Instance.new("ObjectValue")
    tag.Name = "creator"
    tag.Value = attacker
    tag.Parent = targetHumanoid
    Debris:AddItem(tag, 8)
end

function PlayerStats.AttachCharacter(player: Player, character: Model)
    if deathConnections[player] then
        deathConnections[player]:Disconnect()
        deathConnections[player] = nil
    end

    local humanoid = character:WaitForChild("Humanoid", 10)
    if not humanoid or not humanoid:IsA("Humanoid") then
        return
    end

    deathConnections[player] = humanoid.Died:Connect(function()
        local victimStats = statsByPlayer[player]
        if not victimStats then return end

        victimStats.Deaths.Value += 1
        victimStats.Streak.Value = 0

        local creator = humanoid:FindFirstChild("creator")
        local killer = if creator and creator:IsA("ObjectValue")
            then creator.Value
            else nil

        if killer and killer:IsA("Player") and killer ~= player then
            local killerStats = statsByPlayer[killer]
            if killerStats then
                killerStats.KOs.Value += 1
                killerStats.Streak.Value += 1
            end
        end
    end)
end

function PlayerStats.Remove(player: Player)
    local connection = deathConnections[player]
    if connection then
        connection:Disconnect()
        deathConnections[player] = nil
    end

    statsByPlayer[player] = nil
end

return PlayerStats
