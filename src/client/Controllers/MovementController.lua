--!strict
-- One owner for Phase 3 sprint input and touch presentation.
-- Default Roblox camera, movement controls, Humanoid states and Animate stay enabled.

local UserInputService = game:GetService("UserInputService")

type Dependencies = {
	Player: Player,
	Context: InputContext,
	Action: InputAction,
	Request: RemoteEvent,
	State: RemoteEvent,
}

local MovementController = {}
local dependencies: Dependencies? = nil
local connections: { RBXScriptConnection } = {}
local gui: ScreenGui? = nil
local button: TextButton? = nil
local touchBinding: InputBinding? = nil
local started = false

local function showState(sprinting: boolean)
	if not button then return end
	button.Text = if sprinting then "SPRINTING" else "SPRINT"
	button.BackgroundColor3 = if sprinting
		then Color3.fromRGB(46, 91, 122)
		else Color3.fromRGB(35, 39, 47)
end

local function refreshPreferredInput()
	if button then
		button.Visible = UserInputService.PreferredInput == Enum.PreferredInput.Touch
	end
end

local function makeTouchButton(player: Player): TextButton
	local playerGui = player:WaitForChild("PlayerGui") :: PlayerGui
	local oldGui = playerGui:FindFirstChild("SupremeMovementControls")
	if oldGui then oldGui:Destroy() end

	local newGui = Instance.new("ScreenGui")
	newGui.Name = "SupremeMovementControls"
	newGui.ResetOnSpawn = false
	newGui.IgnoreGuiInset = false
	newGui.DisplayOrder = 10
	newGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

	local newButton = Instance.new("TextButton")
	newButton.Name = "SprintButton"
	newButton.AnchorPoint = Vector2.new(0.5, 0.5)
	newButton.Position = UDim2.new(1, -108, 1, -238)
	newButton.Size = UDim2.fromOffset(82, 82)
	newButton.BackgroundColor3 = Color3.fromRGB(35, 39, 47)
	newButton.BackgroundTransparency = 0.12
	newButton.BorderSizePixel = 0
	newButton.AutoButtonColor = true
	newButton.Text = "SPRINT"
	newButton.TextColor3 = Color3.fromRGB(247, 248, 250)
	newButton.TextScaled = true
	newButton.TextWrapped = true
	newButton.Font = Enum.Font.GothamBold
	newButton.Visible = UserInputService.PreferredInput == Enum.PreferredInput.Touch
	newButton.Parent = newGui

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(1, 0)
	corner.Parent = newButton
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 2
	stroke.Color = Color3.fromRGB(115, 128, 145)
	stroke.Transparency = 0.18
	stroke.Parent = newButton

	newGui.Parent = playerGui
	gui = newGui
	button = newButton
	return newButton
end

local function sprintPressed()
	local current = dependencies
	if current and not UserInputService:GetFocusedTextBox() then
		current.Request:FireServer(true)
	end
end

local function sprintReleased()
	local current = dependencies
	if current then
		current.Request:FireServer(false)
		showState(false)
	end
end

local function onCharacterAdded()
	local current = dependencies
	if not current then return end
	current.Action.Enabled = false
	showState(false)
	task.defer(function()
		local latest = dependencies
		if latest and latest.Action.Parent then
			latest.Action.Enabled = true
		end
	end)
end

function MovementController.Init(newDependencies: Dependencies)
	assert(not dependencies, "MovementController.Init may only run once.")
	dependencies = newDependencies
end

function MovementController.Start()
	local current = dependencies
	assert(current, "MovementController.Init must run before Start.")
	if started then return end
	started = true

	current.Context.Enabled = true
	current.Action.Enabled = true

	local touchButton = makeTouchButton(current.Player)
	local previous = current.Action:FindFirstChild("RuntimeTouchBinding")
	if previous then previous:Destroy() end

	local binding = Instance.new("InputBinding")
	binding.Name = "RuntimeTouchBinding"
	binding.UIButton = touchButton
	binding.Parent = current.Action
	touchBinding = binding

	table.insert(connections, current.Action.Pressed:Connect(sprintPressed))
	table.insert(connections, current.Action.Released:Connect(sprintReleased))
	table.insert(connections, current.State.OnClientEvent:Connect(function(accepted: any)
		if typeof(accepted) == "boolean" then showState(accepted) end
	end))
	table.insert(connections, current.Player.CharacterAdded:Connect(onCharacterAdded))
	table.insert(connections, UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(refreshPreferredInput))
	table.insert(connections, UserInputService.TextBoxFocused:Connect(sprintReleased))

	refreshPreferredInput()
	print("[Supreme Battlegrounds] Phase 3 MovementController started.")
end

function MovementController.Destroy()
	for _, connection in ipairs(connections) do connection:Disconnect() end
	table.clear(connections)
	if touchBinding then touchBinding:Destroy(); touchBinding = nil end
	if gui then gui:Destroy(); gui = nil end
	button = nil
	dependencies = nil
	started = false
end

return MovementController
