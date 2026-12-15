--!strict
-- One owner for Phase 3 sprint input and touch presentation.
-- Default Roblox camera, movement controls, Humanoid states and Animate stay enabled.

local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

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
local autoRunEnabled = false
local manualSprintHeld = false
local lastRequestedSprint: boolean? = nil
local heartbeatAccumulator = 0
local gamepadForwardActive = false
local AUTO_RUN_SAMPLE_INTERVAL = 0.08
local GAMEPAD_FORWARD_THRESHOLD = 0.65
local GAMEPAD_RELEASE_THRESHOLD = 0.52
local sendDesiredSprint: () -> () = function() end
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

	local gear = Instance.new("TextButton")
	gear.Name = "SettingsButton"
	gear.AnchorPoint = Vector2.new(1, 0)
	gear.Position = UDim2.new(1, -18, 0, 18)
	gear.Size = UDim2.fromOffset(46, 42)
	gear.BackgroundColor3 = Color3.fromRGB(35, 39, 47)
	gear.BorderSizePixel = 0
	gear.Text = "⚙"
	gear.TextColor3 = Color3.fromRGB(247, 248, 250)
	gear.TextSize = 25
	gear.Font = Enum.Font.GothamBold
	gear.Parent = newGui
	local gearCorner = Instance.new("UICorner")
	gearCorner.CornerRadius = UDim.new(0, 10)
	gearCorner.Parent = gear

	local panel = Instance.new("Frame")
	panel.Name = "SettingsPanel"
	panel.AnchorPoint = Vector2.new(1, 0)
	panel.Position = UDim2.new(1, -18, 0, 68)
	panel.Size = UDim2.fromOffset(238, 104)
	panel.BackgroundColor3 = Color3.fromRGB(24, 27, 33)
	panel.BorderSizePixel = 0
	panel.Visible = false
	panel.Parent = newGui
	local panelCorner = Instance.new("UICorner")
	panelCorner.CornerRadius = UDim.new(0, 12)
	panelCorner.Parent = panel
	local title = Instance.new("TextLabel")
	title.Position = UDim2.fromOffset(12, 8)
	title.Size = UDim2.new(1, -24, 0, 24)
	title.BackgroundTransparency = 1
	title.Text = "AYARLAR"
	title.TextColor3 = Color3.fromRGB(235, 238, 243)
	title.TextSize = 13
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.Font = Enum.Font.GothamBold
	title.Parent = panel
	local autoRunToggle = Instance.new("TextButton")
	autoRunToggle.Name = "AutoRunToggle"
	autoRunToggle.Position = UDim2.fromOffset(10, 39)
	autoRunToggle.Size = UDim2.new(1, -20, 0, 52)
	autoRunToggle.BackgroundColor3 = Color3.fromRGB(48, 52, 60)
	autoRunToggle.BorderSizePixel = 0
	autoRunToggle.TextColor3 = Color3.fromRGB(247, 248, 250)
	autoRunToggle.TextSize = 14
	autoRunToggle.Font = Enum.Font.GothamSemibold
	autoRunToggle.Parent = panel
	local toggleCorner = Instance.new("UICorner")
	toggleCorner.CornerRadius = UDim.new(0, 8)
	toggleCorner.Parent = autoRunToggle
	local function refreshAutoRunToggle()
		autoRunToggle.Text = if autoRunEnabled then "Otomatik koşu       AÇIK" else "Otomatik koşu       KAPALI"
		autoRunToggle.BackgroundColor3 = if autoRunEnabled then Color3.fromRGB(39, 91, 72) else Color3.fromRGB(48, 52, 60)
	end
	gear.Activated:Connect(function() panel.Visible = not panel.Visible end)
	autoRunToggle.Activated:Connect(function()
		autoRunEnabled = not autoRunEnabled
		if not autoRunEnabled then gamepadForwardActive = false end
		refreshAutoRunToggle()
		sendDesiredSprint()
	end)
	refreshAutoRunToggle()

	newGui.Parent = playerGui
	gui = newGui
	button = newButton
	return newButton
end

sendDesiredSprint = function()
	local current = dependencies
	if not current then return end
	local desired = manualSprintHeld
	if not desired and autoRunEnabled and not UserInputService:GetFocusedTextBox() then
		if UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse then
			desired = UserInputService:IsKeyDown(Enum.KeyCode.W)
		else
			local character = current.Player.Character
			local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
			local camera = workspace.CurrentCamera
			if humanoid and camera and humanoid.Health > 0 then
				local move = humanoid.MoveDirection
				local look = camera.CFrame.LookVector
				local forward = Vector3.new(look.X, 0, look.Z)
				local planarMove = Vector3.new(move.X, 0, move.Z)
				if forward.Magnitude > 0.001 and planarMove.Magnitude > 0.15 then
					local forwardDot = planarMove.Unit:Dot(forward.Unit)
					gamepadForwardActive = if gamepadForwardActive
						then forwardDot >= GAMEPAD_RELEASE_THRESHOLD
						else forwardDot >= GAMEPAD_FORWARD_THRESHOLD
				else
					gamepadForwardActive = false
				end
				desired = gamepadForwardActive
			else
				gamepadForwardActive = false
			end
		end
	end
	if lastRequestedSprint ~= desired then
		lastRequestedSprint = desired
		current.Request:FireServer(desired)
	end
end

local function sprintPressed()
	if not UserInputService:GetFocusedTextBox() then
		manualSprintHeld = true
		sendDesiredSprint()
	end
end

local function sprintReleased()
	manualSprintHeld = false
	sendDesiredSprint()
end

local function onCharacterAdded()
	local current = dependencies
	if not current then return end
	manualSprintHeld = false
	gamepadForwardActive = false
	lastRequestedSprint = nil
	current.Action.Enabled = false
	showState(false)
	current.Request:FireServer(false)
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
	table.insert(connections, RunService.Heartbeat:Connect(function(deltaTime: number)
		heartbeatAccumulator += deltaTime
		if heartbeatAccumulator >= AUTO_RUN_SAMPLE_INTERVAL then
			heartbeatAccumulator %= AUTO_RUN_SAMPLE_INTERVAL
			sendDesiredSprint()
		end
	end))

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
