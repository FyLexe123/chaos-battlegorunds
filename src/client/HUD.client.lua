--!strict
-- Responsive, lightweight combat HUD. All values are display-only; server remains authoritative.

local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local CombatFeedback = Remotes:WaitForChild("CombatFeedback")

local COLORS = {
    Panel = Color3.fromRGB(12, 17, 25),
    PanelStroke = Color3.fromRGB(55, 76, 98),
    Text = Color3.fromRGB(235, 244, 255),
    Muted = Color3.fromRGB(142, 160, 180),
    Health = Color3.fromRGB(65, 220, 150),
    HealthLow = Color3.fromRGB(255, 105, 105),
    Accent = Color3.fromRGB(80, 190, 255),
    Gold = Color3.fromRGB(255, 210, 115),
}

local function addCorner(parent: Instance, radius: number)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, radius)
    corner.Parent = parent
end

local function addStroke(parent: Instance, color: Color3, transparency: number)
    local stroke = Instance.new("UIStroke")
    stroke.Color = color
    stroke.Transparency = transparency
    stroke.Thickness = 1
    stroke.Parent = parent
end

local function makeText(
    parent: Instance,
    name: string,
    size: number,
    color: Color3,
    font: Enum.Font,
    alignment: Enum.TextXAlignment
): TextLabel
    local label = Instance.new("TextLabel")
    label.Name = name
    label.BackgroundTransparency = 1
    label.TextColor3 = color
    label.Font = font
    label.TextSize = size
    label.TextXAlignment = alignment
    label.TextYAlignment = Enum.TextYAlignment.Center
    label.Parent = parent
    return label
end

pcall(function()
    StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Health, false)
end)

local gui = Instance.new("ScreenGui")
gui.Name = "ChaosArenaHUD"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = false
gui.DisplayOrder = 20
gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
gui.Parent = playerGui

-- Brand tag.
local brand = Instance.new("Frame")
brand.Name = "Brand"
brand.AnchorPoint = Vector2.new(0, 0)
brand.Position = UDim2.fromScale(0.025, 0.035)
brand.Size = UDim2.fromOffset(if UserInputService.TouchEnabled then 145 else 170, 44)
brand.BackgroundColor3 = COLORS.Panel
brand.BackgroundTransparency = 0.12
brand.Parent = gui
addCorner(brand, 10)
addStroke(brand, COLORS.PanelStroke, 0.25)

local brandTitle = makeText(brand, "Title", 16, COLORS.Text, Enum.Font.GothamBlack, Enum.TextXAlignment.Left)
brandTitle.Position = UDim2.fromOffset(13, 3)
brandTitle.Size = UDim2.new(1, -24, 0, 21)
brandTitle.Text = "CHAOS ARENA"

local brandSub = makeText(brand, "Subtitle", 9, COLORS.Accent, Enum.Font.GothamBold, Enum.TextXAlignment.Left)
brandSub.Position = UDim2.fromOffset(14, 23)
brandSub.Size = UDim2.new(1, -24, 0, 13)
brandSub.Text = "COMBAT PROTOTYPE"

-- Match stats card.
local statsCard = Instance.new("Frame")
statsCard.Name = "MatchStats"
statsCard.AnchorPoint = Vector2.new(1, 0)
statsCard.Position = UDim2.fromScale(0.975, 0.035)
statsCard.Size = UDim2.fromOffset(if UserInputService.TouchEnabled then 145 else 150, 66)
statsCard.BackgroundColor3 = COLORS.Panel
statsCard.BackgroundTransparency = 0.12
statsCard.Parent = gui
addCorner(statsCard, 10)
addStroke(statsCard, COLORS.PanelStroke, 0.25)

local statsTitle = makeText(statsCard, "StatsTitle", 9, COLORS.Muted, Enum.Font.GothamBold, Enum.TextXAlignment.Left)
statsTitle.Position = UDim2.fromOffset(12, 6)
statsTitle.Size = UDim2.new(1, -20, 0, 14)
statsTitle.Text = "MATCH RECORD"

local statsValue = makeText(statsCard, "StatsValue", if UserInputService.TouchEnabled then 12 else 15, COLORS.Text, Enum.Font.GothamBold, Enum.TextXAlignment.Left)
statsValue.Position = UDim2.fromOffset(12, 23)
statsValue.Size = UDim2.new(1, -20, 0, 24)
statsValue.Text = "KO 0   D 0   ST 0"

local boundLeaderstats: Instance? = nil
local statsConnections: {RBXScriptConnection} = {}

local function bindStats()
    local leaderstats = player:FindFirstChild("leaderstats")
    if not leaderstats or leaderstats == boundLeaderstats then return end

    for _, connection in ipairs(statsConnections) do
        connection:Disconnect()
    end
    table.clear(statsConnections)
    boundLeaderstats = leaderstats

    local ko = leaderstats:FindFirstChild("KOs")
    local deaths = leaderstats:FindFirstChild("Deaths")
    local streak = leaderstats:FindFirstChild("Streak")

    local function refresh()
        local koValue = if ko and ko:IsA("IntValue") then ko.Value else 0
        local deathValue = if deaths and deaths:IsA("IntValue") then deaths.Value else 0
        local streakValue = if streak and streak:IsA("IntValue") then streak.Value else 0
        statsValue.Text = string.format("KO %d   D %d   ST %d", koValue, deathValue, streakValue)
    end

    if ko and ko:IsA("IntValue") then table.insert(statsConnections, ko.Changed:Connect(refresh)) end
    if deaths and deaths:IsA("IntValue") then table.insert(statsConnections, deaths.Changed:Connect(refresh)) end
    if streak and streak:IsA("IntValue") then table.insert(statsConnections, streak.Changed:Connect(refresh)) end
    refresh()
end

player.ChildAdded:Connect(function(child)
    if child.Name == "leaderstats" then
        task.defer(bindStats)
    end
end)
task.defer(bindStats)

-- Health card.
local healthCard = Instance.new("Frame")
healthCard.Name = "Health"
healthCard.AnchorPoint = Vector2.new(0, 0)
healthCard.Position = UDim2.new(0.025, 0, 0.105, 0)
healthCard.Size = UDim2.fromOffset(if UserInputService.TouchEnabled then 205 else 250, 60)
healthCard.BackgroundColor3 = COLORS.Panel
healthCard.BackgroundTransparency = 0.08
healthCard.Parent = gui
addCorner(healthCard, 10)
addStroke(healthCard, COLORS.PanelStroke, 0.2)

local healthTitle = makeText(healthCard, "HealthTitle", 10, COLORS.Muted, Enum.Font.GothamBold, Enum.TextXAlignment.Left)
healthTitle.Position = UDim2.fromOffset(13, 7)
healthTitle.Size = UDim2.new(0.5, -10, 0, 15)
healthTitle.Text = "VITALS"

local healthText = makeText(healthCard, "HealthValue", 11, COLORS.Text, Enum.Font.GothamBold, Enum.TextXAlignment.Right)
healthText.Position = UDim2.new(0.5, 0, 0, 7)
healthText.Size = UDim2.new(0.5, -13, 0, 15)
healthText.Text = "100 / 100"

local healthTrack = Instance.new("Frame")
healthTrack.Name = "Track"
healthTrack.Position = UDim2.fromOffset(13, 31)
healthTrack.Size = UDim2.new(1, -26, 0, 15)
healthTrack.BackgroundColor3 = Color3.fromRGB(35, 45, 58)
healthTrack.BorderSizePixel = 0
healthTrack.Parent = healthCard
addCorner(healthTrack, 7)

local healthFill = Instance.new("Frame")
healthFill.Name = "Fill"
healthFill.Size = UDim2.fromScale(1, 1)
healthFill.BackgroundColor3 = COLORS.Health
healthFill.BorderSizePixel = 0
healthFill.Parent = healthTrack
addCorner(healthFill, 7)

local healthGradient = Instance.new("UIGradient")
healthGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(65, 220, 150)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(80, 190, 255)),
})
healthGradient.Parent = healthFill

local function bindCharacter(character: Model)
    local humanoid = character:WaitForChild("Humanoid", 10)
    if not humanoid or not humanoid:IsA("Humanoid") then return end

    local function updateHealth()
        local maxHealth = math.max(1, humanoid.MaxHealth)
        local ratio = math.clamp(humanoid.Health / maxHealth, 0, 1)
        healthText.Text = string.format("%d / %d", math.ceil(humanoid.Health), math.ceil(maxHealth))

        TweenService:Create(
            healthFill,
            TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
            {
                Size = UDim2.fromScale(ratio, 1),
                BackgroundColor3 = if ratio <= 0.25 then COLORS.HealthLow else COLORS.Health,
            }
        ):Play()
    end

    humanoid.HealthChanged:Connect(updateHealth)
    humanoid:GetPropertyChangedSignal("MaxHealth"):Connect(updateHealth)
    updateHealth()
end

player.CharacterAdded:Connect(bindCharacter)
if player.Character then
    task.spawn(bindCharacter, player.Character)
end

-- Combo feedback is concise and does not cover the centre of the screen.
local comboLabel = makeText(gui, "ComboFeedback", 13, COLORS.Gold, Enum.Font.GothamBlack, Enum.TextXAlignment.Left)
comboLabel.AnchorPoint = Vector2.new(0, 1)
comboLabel.Position = UDim2.new(0.025, 0, 0.25, 0)
comboLabel.Size = UDim2.fromOffset(180, 25)
comboLabel.Text = ""
comboLabel.Visible = false

local blockLabel = makeText(gui, "BlockStatus", 11, COLORS.Accent, Enum.Font.GothamBold, Enum.TextXAlignment.Left)
blockLabel.AnchorPoint = Vector2.new(0, 1)
blockLabel.Position = UDim2.new(0.025, 0, 0.29, 0)
blockLabel.Size = UDim2.fromOffset(180, 18)
blockLabel.Text = ""
blockLabel.Visible = false

local comboToken = 0
CombatFeedback.OnClientEvent:Connect(function(
    kind: string,
    _position: Vector3?,
    combo: number,
    status: any?,
    _arg5: any?,
    _arg6: any?,
    _arg7: any?
)
    if kind == "State" then
        comboToken += 1
        local token = comboToken

        if status == "Accepted" and combo > 0 then
            comboLabel.Text = string.format("COMBO  %d / 4", combo)
            comboLabel.Visible = true
            task.delay(1.0, function()
                if comboToken == token then
                    comboLabel.Visible = false
                end
            end)
        elseif combo == 0 then
            comboLabel.Visible = false
        end
    elseif kind == "BlockState" then
        local active = status == true
        blockLabel.Text = if active then "GUARD ACTIVE" else ""
        blockLabel.Visible = active
    end
end)

print("[CHAOS ARENA] Responsive combat HUD initialized.")
