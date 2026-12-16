--!strict
-- Supreme Battlegrounds: adaptive, presentation-only combat HUD.
-- Native health, movement, camera, and avatar controls remain Roblox-owned.
-- Ability slots are intentionally non-interactive until the server ability service exists.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MarketplaceService = game:GetService("MarketplaceService")

local shared = ReplicatedStorage:WaitForChild("Shared")
local MovesetConfig = require(shared:WaitForChild("MovesetConfig"))
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local movesetRequest = remotes:WaitForChild("MovesetRequest") :: RemoteEvent
local movesetState = remotes:WaitForChild("MovesetState") :: RemoteEvent

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local COLORS = {
    Panel = Color3.fromRGB(17, 20, 27),
    PanelRaised = Color3.fromRGB(27, 32, 42),
    Stroke = Color3.fromRGB(76, 86, 103),
    Text = Color3.fromRGB(245, 247, 250),
    Muted = Color3.fromRGB(158, 168, 183),
    Accent = Color3.fromRGB(218, 180, 96),
    Track = Color3.fromRGB(48, 53, 64),
}

local function corner(instance: Instance, radius: number)
    local item = Instance.new("UICorner")
    item.CornerRadius = UDim.new(0, radius)
    item.Parent = instance
end

local function stroke(instance: Instance, color: Color3, transparency: number?)
    local item = Instance.new("UIStroke")
    item.Color = color
    item.Transparency = transparency or 0
    item.Thickness = 1
    item.Parent = instance
end

local function label(parent: Instance, name: string, text: string, size: number, color: Color3): TextLabel
    local item = Instance.new("TextLabel")
    item.Name = name
    item.BackgroundTransparency = 1
    item.Text = text
    item.TextColor3 = color
    item.TextSize = size
    item.Font = Enum.Font.GothamSemibold
    item.TextXAlignment = Enum.TextXAlignment.Left
    item.TextYAlignment = Enum.TextYAlignment.Center
    item.Parent = parent
    return item
end

local gui = Instance.new("ScreenGui")
gui.Name = "SupremeBattlegroundsHUD"
gui.ResetOnSpawn = false
gui.DisplayOrder = 20
gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
gui.Parent = playerGui

local quickBar = Instance.new("Frame")
quickBar.Name = "QuickControls"
quickBar.AnchorPoint = Vector2.new(1, 0)
quickBar.Position = UDim2.new(1, -16, 0, 12)
quickBar.BackgroundTransparency = 1
quickBar.Parent = gui

local quickLayout = Instance.new("UIListLayout")
quickLayout.FillDirection = Enum.FillDirection.Horizontal
quickLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
quickLayout.VerticalAlignment = Enum.VerticalAlignment.Center
quickLayout.Padding = UDim.new(0, 7)
quickLayout.Parent = quickBar

local panel = Instance.new("Frame")
panel.Name = "QuickPanel"
panel.AnchorPoint = Vector2.new(1, 0)
panel.Position = UDim2.new(1, -16, 0, 70)
panel.BackgroundColor3 = COLORS.Panel
panel.BackgroundTransparency = 0.06
panel.Visible = false
panel.Parent = gui
corner(panel, 11)
stroke(panel, COLORS.Stroke, 0.2)

local panelTitle = label(panel, "PanelTitle", "CHARACTER", 13, COLORS.Text)
panelTitle.Position = UDim2.fromOffset(14, 9)
panelTitle.Size = UDim2.new(1, -54, 0, 22)

local closeButton = Instance.new("TextButton")
closeButton.Name = "Close"
closeButton.AnchorPoint = Vector2.new(1, 0)
closeButton.Position = UDim2.new(1, -8, 0, 7)
closeButton.Size = UDim2.fromOffset(28, 28)
closeButton.BackgroundColor3 = COLORS.PanelRaised
closeButton.Text = "×"
closeButton.TextColor3 = COLORS.Text
closeButton.TextSize = 20
closeButton.Font = Enum.Font.Gotham
closeButton.AutoButtonColor = true
closeButton.Parent = panel
corner(closeButton, 7)

local panelBody = label(panel, "PanelBody", "", 11, COLORS.Muted)
panelBody.Position = UDim2.fromOffset(14, 39)
panelBody.Size = UDim2.new(1, -28, 1, -49)
panelBody.TextWrapped = true
panelBody.TextYAlignment = Enum.TextYAlignment.Top

local movesetStatus = label(panel, "MovesetStatus", "", 10, COLORS.Muted)
movesetStatus.Position = UDim2.fromOffset(14, 42)
movesetStatus.Size = UDim2.new(1, -28, 0, 30)
movesetStatus.TextWrapped = true
movesetStatus.TextYAlignment = Enum.TextYAlignment.Top
movesetStatus.Visible = false

local function movesetButton(name: string, text: string, y: number): TextButton
    local button = Instance.new("TextButton")
    button.Name = name
    button.Position = UDim2.fromOffset(14, y)
    button.Size = UDim2.new(1, -28, 0, 42)
    button.BackgroundColor3 = COLORS.PanelRaised
    button.Text = text
    button.TextColor3 = COLORS.Text
    button.TextSize = 12
    button.Font = Enum.Font.GothamSemibold
    button.TextXAlignment = Enum.TextXAlignment.Left
    button.AutoButtonColor = true
    button.Parent = panel
    corner(button, 8)
    stroke(button, COLORS.Stroke, 0.28)
    return button
end

local ordinaryButton = movesetButton("TheOrdinaryButton", "  THE ORDINARY  •  FREE", 78)
local earlyAccessButton = movesetButton("EarlyAccessButton", "  EARLY ACCESS  •  LOCKED", 126)
ordinaryButton.Visible = false
earlyAccessButton.Visible = false

local function refreshMovesetPanel()
    local selected = player:GetAttribute("SelectedMoveset")
    local hasEarlyAccess = player:GetAttribute("HasEarlyAccessMoveset") == true
    if typeof(selected) ~= "string" then
        selected = MovesetConfig.DEFAULT_MOVESET
    end

    ordinaryButton.Text = if selected == MovesetConfig.DEFAULT_MOVESET
        then "  THE ORDINARY  •  SELECTED"
        else "  THE ORDINARY  •  FREE"

    if hasEarlyAccess then
        earlyAccessButton.Text = if selected == MovesetConfig.EARLY_ACCESS_MOVESET
            then "  EARLY ACCESS  •  SELECTED"
            else "  EARLY ACCESS  •  UNLOCKED"
    elseif MovesetConfig.EARLY_ACCESS_GAME_PASS_ID > 0 then
        earlyAccessButton.Text = "  EARLY ACCESS  •  GAME PASS"
    else
        earlyAccessButton.Text = "  EARLY ACCESS  •  NOT CONFIGURED"
    end

    movesetStatus.Text = "Your Roblox avatar stays unchanged. Selection is checked by the server."
end

ordinaryButton.Activated:Connect(function()
    movesetStatus.Text = "Requesting The Ordinary..."
    movesetRequest:FireServer(MovesetConfig.DEFAULT_MOVESET)
end)

earlyAccessButton.Activated:Connect(function()
    if player:GetAttribute("HasEarlyAccessMoveset") == true then
        movesetStatus.Text = "Requesting Early Access..."
        movesetRequest:FireServer(MovesetConfig.EARLY_ACCESS_MOVESET)
        return
    end

    local passId = MovesetConfig.EARLY_ACCESS_GAME_PASS_ID
    if typeof(passId) ~= "number" or passId <= 0 or passId % 1 ~= 0 then
        movesetStatus.Text = "Early Access is not available yet. The experience Game Pass ID has not been configured."
        return
    end

    local success, message = pcall(function()
        MarketplaceService:PromptGamePassPurchase(player, passId)
    end)
    if not success then
        movesetStatus.Text = "The Roblox purchase prompt could not be opened. Please try again later."
        warn("[SB][MovesetHUD] Purchase prompt failed: " .. tostring(message))
    end
end)

movesetState.OnClientEvent:Connect(function(success: boolean, reason: string, selected: string?)
    refreshMovesetPanel()
    if success and reason == "SELECTED" then
        movesetStatus.Text = "Selected: " .. tostring(selected) .. ". The server confirmed your choice."
    elseif success and reason == "OWNERSHIP_UPDATED" then
        movesetStatus.Text = "Game Pass ownership verified by the server. Early Access is unlocked."
    elseif reason == "LOCKED" then
        movesetStatus.Text = "Early Access is locked. The server could not verify Game Pass ownership."
    elseif reason == "RATE_LIMITED" then
        movesetStatus.Text = "Please wait a moment before changing movesets again."
    elseif not success then
        movesetStatus.Text = "The server rejected that selection. Your current moveset was kept."
    end
end)

player:GetAttributeChangedSignal("SelectedMoveset"):Connect(refreshMovesetPanel)
player:GetAttributeChangedSignal("HasEarlyAccessMoveset"):Connect(refreshMovesetPanel)

local panelCopy = {
    Character = {
        Title = "MOVESET",
        Body = "Choose a moveset, not a body or avatar. Your Roblox avatar stays equipped. Moveset selection will be connected to the server selection service.",
    },
    Settings = {
        Title = "SETTINGS",
        Body = "Graphics, audio, camera and control options. AutoRun is available in the isolated movement test; full settings integration is a later step.",
    },
    Emotes = {
        Title = "EMOTES",
        Body = "Emote playback will be connected here. Emotes must not interrupt normal movement or combat input.",
    },
}

local function showPanel(kind: string)
    local content = panelCopy[kind]
    if not content then
        return
    end
    if panel.Visible and panelTitle.Text == content.Title then
        panel.Visible = false
        return
    end
    panelTitle.Text = content.Title
    panelBody.Text = content.Body
    local isMovesetPanel = kind == "Character"
    panelBody.Visible = not isMovesetPanel
    movesetStatus.Visible = isMovesetPanel
    ordinaryButton.Visible = isMovesetPanel
    earlyAccessButton.Visible = isMovesetPanel
    panel.Size = UDim2.fromOffset(panel.Size.X.Offset, if isMovesetPanel then 224 else 142)
    if isMovesetPanel then
        refreshMovesetPanel()
    end
    panel.Visible = true
end

closeButton.Activated:Connect(function()
    panel.Visible = false
end)

local function quickButton(name: string, glyph: string, kind: string)
    local button = Instance.new("TextButton")
    button.Name = name
    button.BackgroundColor3 = COLORS.Panel
    button.BackgroundTransparency = 0.1
    button.Text = glyph
    button.TextColor3 = COLORS.Text
    button.Font = Enum.Font.GothamSemibold
    button.AutoButtonColor = true
    button.Parent = quickBar
    corner(button, 9)
    stroke(button, COLORS.Stroke, 0.28)
    button.Activated:Connect(function()
        showPanel(kind)
    end)
    return button
end

quickButton("CharacterButton", "◇", "Character")
quickButton("SettingsButton", "⚙", "Settings")
quickButton("EmotesButton", "☺", "Emotes")

local abilityContainer = Instance.new("Frame")
abilityContainer.Name = "AbilitySlots"
abilityContainer.AnchorPoint = Vector2.new(1, 1)
abilityContainer.BackgroundTransparency = 1
abilityContainer.Parent = gui

local abilityGrid = Instance.new("UIGridLayout")
abilityGrid.SortOrder = Enum.SortOrder.LayoutOrder
abilityGrid.Parent = abilityContainer

local abilityNames = { "PASSING BY", "LOOSE CHANGE", "NOT NOW", "JUST A STEP" }
local abilitySlots = {}

for index, abilityName in ipairs(abilityNames) do
    local slot = Instance.new("Frame")
    slot.Name = "Ability" .. tostring(index)
    slot.BackgroundColor3 = COLORS.Panel
    slot.BackgroundTransparency = 0.08
    slot.LayoutOrder = index
    slot.Parent = abilityContainer
    corner(slot, 10)
    stroke(slot, COLORS.Stroke, 0.24)

    local key = label(slot, "Key", tostring(index), 17, COLORS.Text)
    key.TextXAlignment = Enum.TextXAlignment.Center
    key.Position = UDim2.fromOffset(0, 4)
    key.Size = UDim2.new(1, 0, 0, 23)

    local caption = label(slot, "Caption", abilityName, 8, COLORS.Muted)
    caption.TextXAlignment = Enum.TextXAlignment.Center
    caption.TextTruncate = Enum.TextTruncate.AtEnd
    caption.Position = UDim2.new(0, 3, 1, -19)
    caption.Size = UDim2.new(1, -6, 0, 13)
    table.insert(abilitySlots, slot)
end

local ultimate = Instance.new("Frame")
ultimate.Name = "UltimateMeter"
ultimate.AnchorPoint = Vector2.new(1, 1)
ultimate.BackgroundTransparency = 1
ultimate.Parent = gui

local ultimateTitle = label(ultimate, "Title", "ULTIMATE", 9, COLORS.Text)
ultimateTitle.Position = UDim2.fromOffset(1, 0)
ultimateTitle.Size = UDim2.new(0.6, 0, 0, 12)

local ultimatePercent = label(ultimate, "Percent", "0%", 9, COLORS.Muted)
ultimatePercent.TextXAlignment = Enum.TextXAlignment.Right
ultimatePercent.Position = UDim2.new(0.6, 0, 0, 0)
ultimatePercent.Size = UDim2.new(0.4, 0, 0, 12)

local track = Instance.new("Frame")
track.Name = "Track"
track.Position = UDim2.fromOffset(0, 15)
track.BackgroundColor3 = COLORS.Track
track.BorderSizePixel = 0
track.Parent = ultimate
corner(track, 5)

local fill = Instance.new("Frame")
fill.Name = "Fill"
fill.Size = UDim2.fromScale(0, 1)
fill.BackgroundColor3 = COLORS.Accent
fill.BorderSizePixel = 0
fill.Parent = track
corner(fill, 5)

local function updateUltimate()
    local rawValue = player:GetAttribute("UltimateCharge")
    local charge = if typeof(rawValue) == "number" then math.clamp(rawValue, 0, 100) else 0
    ultimatePercent.Text = string.format("%d%%", math.floor(charge + 0.5))
    TweenService:Create(
        fill,
        TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        { Size = UDim2.fromScale(charge / 100, 1) }
    ):Play()
end

player:GetAttributeChangedSignal("UltimateCharge"):Connect(updateUltimate)

local function applyResponsiveLayout()
    local camera = workspace.CurrentCamera
    if not camera then
        return
    end

    local viewport = camera.ViewportSize
    local isPortrait = viewport.Y > viewport.X
    local isNarrow = viewport.X < 760
    local compact = isPortrait or isNarrow
    local touchPreferred = UserInputService.PreferredInput == Enum.PreferredInput.Touch
    local buttonSize = if touchPreferred then 46 else 50
    local abilitySize = if touchPreferred then 58 else 62
    local gap = if touchPreferred then 6 else 8

    quickBar.Size = UDim2.fromOffset(buttonSize * 3 + 14, buttonSize)
    for _, child in ipairs(quickBar:GetChildren()) do
        if child:IsA("TextButton") then
            child.Size = UDim2.fromOffset(buttonSize, buttonSize)
            child.TextSize = if touchPreferred then 21 else 23
        end
    end

    panel.Position = UDim2.new(1, -16, 0, buttonSize + 22)
    local panelHeight = if panelTitle.Text == "MOVESET" then 224 else 142
    panel.Size = UDim2.fromOffset(if compact then 236 else 276, panelHeight)

    local columns = if compact then 2 else 4
    local rows = if compact then 2 else 1
    local slotGap = gap
    local clusterWidth = columns * abilitySize + (columns - 1) * slotGap
    local clusterHeight = rows * abilitySize + (rows - 1) * slotGap

    abilityContainer.Position = UDim2.new(1, -16, 1, -18)
    abilityContainer.Size = UDim2.fromOffset(clusterWidth, clusterHeight)
    abilityGrid.CellSize = UDim2.fromOffset(abilitySize, abilitySize)
    abilityGrid.CellPadding = UDim2.fromOffset(slotGap, slotGap)
    abilityGrid.FillDirectionMaxCells = columns

    ultimate.Position = UDim2.new(1, -16, 1, -(18 + clusterHeight + 8))
    ultimate.Size = UDim2.fromOffset(clusterWidth, 27)
    track.Size = UDim2.new(1, 0, 0, 8)

    for _, slot in ipairs(abilitySlots) do
        slot.Size = UDim2.fromOffset(abilitySize, abilitySize)
    end
end

local viewportConnection: RBXScriptConnection? = nil

local function bindCamera()
    if viewportConnection then
        viewportConnection:Disconnect()
        viewportConnection = nil
    end

    local camera = workspace.CurrentCamera
    if camera then
        viewportConnection = camera:GetPropertyChangedSignal("ViewportSize"):Connect(applyResponsiveLayout)
    end
    applyResponsiveLayout()
end

workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(bindCamera)
UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(applyResponsiveLayout)
bindCamera()
updateUltimate()

print("[SUPREME BATTLEGROUNDS] Adaptive presentation HUD initialized.")
