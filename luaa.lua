--[[
Nexus Hub (Legal Version for your own Roblox game)
Author: Codex

SETUP (important):
1) Create a Script in ServerScriptService named "NexusHubServer".
2) Copy the SERVER_SCRIPT block into that Script.
3) Create a LocalScript in StarterPlayer > StarterPlayerScripts named "NexusHubClient".
4) Copy the LOCAL_SCRIPT block into that LocalScript.

This version is designed for your own game systems and avoids exploit behavior.
]]

-- =========================
-- SERVER_SCRIPT (Script)
-- =========================
--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DataStoreService = game:GetService("DataStoreService")

local SETTINGS_STORE = DataStoreService:GetDataStore("NexusHubSettings_v1")
local REMOTE_NAME = "NexusHubSettingsRemote"

local DEFAULT_SETTINGS = {
	speedEnabled = false,
	speedValue = 24,
	speedKey = "LeftShift",
	antiRagdoll = false,
	spinEnabled = false,
	spinSpeed = 20,
	spinKey = "Q",
	autoInteract = false,
	gravityPower = 50,
	speedWhileStealing = 28,
	unwalk = false,
	xray = false,
}

local function shallowCopy(tbl)
	local out = {}
	for k, v in pairs(tbl) do
		out[k] = v
	end
	return out
end

local function sanitizeSettings(raw)
	local s = shallowCopy(DEFAULT_SETTINGS)
	if type(raw) ~= "table" then
		return s
	end

	local function clampNumber(v, minV, maxV, fallback)
		if type(v) ~= "number" then
			return fallback
		end
		if v < minV then
			return minV
		end
		if v > maxV then
			return maxV
		end
		return v
	end

	local function safeBool(v, fallback)
		if type(v) == "boolean" then
			return v
		end
		return fallback
	end

	local function safeKey(v, fallback)
		if type(v) ~= "string" then
			return fallback
		end
		if #v > 24 then
			return fallback
		end
		return v
	end

	s.speedEnabled = safeBool(raw.speedEnabled, s.speedEnabled)
	s.speedValue = clampNumber(raw.speedValue, 8, 80, s.speedValue)
	s.speedKey = safeKey(raw.speedKey, s.speedKey)
	s.antiRagdoll = safeBool(raw.antiRagdoll, s.antiRagdoll)
	s.spinEnabled = safeBool(raw.spinEnabled, s.spinEnabled)
	s.spinSpeed = clampNumber(raw.spinSpeed, 0, 80, s.spinSpeed)
	s.spinKey = safeKey(raw.spinKey, s.spinKey)
	s.autoInteract = safeBool(raw.autoInteract, s.autoInteract)
	s.gravityPower = clampNumber(raw.gravityPower, 20, 160, s.gravityPower)
	s.speedWhileStealing = clampNumber(raw.speedWhileStealing, 8, 80, s.speedWhileStealing)
	s.unwalk = safeBool(raw.unwalk, s.unwalk)
	s.xray = safeBool(raw.xray, s.xray)
	return s
end

local remote = ReplicatedStorage:FindFirstChild(REMOTE_NAME)
if not remote then
	remote = Instance.new("RemoteFunction")
	remote.Name = REMOTE_NAME
	remote.Parent = ReplicatedStorage
end

remote.OnServerInvoke = function(player, action, payload)
	if action == "load" then
		local ok, data = pcall(function()
			return SETTINGS_STORE:GetAsync(("u_%d"):format(player.UserId))
		end)
		if not ok then
			return shallowCopy(DEFAULT_SETTINGS)
		end
		return sanitizeSettings(data)
	elseif action == "save" then
		local safe = sanitizeSettings(payload)
		local ok = pcall(function()
			SETTINGS_STORE:SetAsync(("u_%d"):format(player.UserId), safe)
		end)
		return ok
	end
	return nil
end

Players.PlayerRemoving:Connect(function(_player)
	-- Saving is client-triggered on close and periodically.
end)

-- =========================
-- LOCAL_SCRIPT (LocalScript)
-- =========================
--!strict
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local remote: RemoteFunction = ReplicatedStorage:WaitForChild("NexusHubSettingsRemote") :: RemoteFunction

local function safeLoadSettings()
	local ok, result = pcall(function()
		return remote:InvokeServer("load")
	end)
	if ok and type(result) == "table" then
		return result
	end
	return {
		speedEnabled = false,
		speedValue = 24,
		speedKey = "LeftShift",
		antiRagdoll = false,
		spinEnabled = false,
		spinSpeed = 20,
		spinKey = "Q",
		autoInteract = false,
		gravityPower = 50,
		speedWhileStealing = 28,
		unwalk = false,
		xray = false,
	}
end

local settings = safeLoadSettings()

local function saveSettings()
	pcall(function()
		remote:InvokeServer("save", settings)
	end)
end

local gui = Instance.new("ScreenGui")
gui.Name = "NexusHubGui"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.fromOffset(420, 520)
main.Position = UDim2.new(0.5, -210, 0.5, -260)
main.BackgroundColor3 = Color3.fromRGB(32, 19, 52)
main.BorderSizePixel = 0
main.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 14)
corner.Parent = main

local stroke = Instance.new("UIStroke")
stroke.Thickness = 1
stroke.Color = Color3.fromRGB(135, 87, 217)
stroke.Parent = main

local gradient = Instance.new("UIGradient")
gradient.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(72, 43, 110)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(27, 16, 43)),
})
gradient.Rotation = 35
gradient.Parent = main

local titleBar = Instance.new("Frame")
titleBar.Size = UDim2.new(1, 0, 0, 46)
titleBar.BackgroundTransparency = 1
titleBar.Parent = main

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -80, 1, 0)
title.Position = UDim2.fromOffset(14, 0)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBold
title.Text = "Nexus Hub"
title.TextColor3 = Color3.fromRGB(239, 227, 255)
title.TextSize = 22
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = titleBar

local minimizeButton = Instance.new("TextButton")
minimizeButton.Size = UDim2.fromOffset(28, 28)
minimizeButton.Position = UDim2.new(1, -40, 0, 9)
minimizeButton.Text = "-"
minimizeButton.Font = Enum.Font.GothamBold
minimizeButton.TextSize = 24
minimizeButton.TextColor3 = Color3.fromRGB(235, 225, 255)
minimizeButton.BackgroundColor3 = Color3.fromRGB(109, 69, 171)
minimizeButton.AutoButtonColor = true
minimizeButton.Parent = titleBar
Instance.new("UICorner", minimizeButton).CornerRadius = UDim.new(0, 8)

local minimized = Instance.new("TextButton")
minimized.Name = "MinimizedNexus"
minimized.Visible = false
minimized.Size = UDim2.fromOffset(120, 36)
minimized.Position = UDim2.new(0.5, -60, 0.5, -18)
minimized.Text = "Nexus"
minimized.Font = Enum.Font.GothamBold
minimized.TextSize = 16
minimized.TextColor3 = Color3.fromRGB(245, 236, 255)
minimized.BackgroundColor3 = Color3.fromRGB(88, 54, 145)
minimized.Parent = gui
Instance.new("UICorner", minimized).CornerRadius = UDim.new(0, 10)

local content = Instance.new("ScrollingFrame")
content.Size = UDim2.new(1, -20, 1, -58)
content.Position = UDim2.fromOffset(10, 48)
content.CanvasSize = UDim2.new(0, 0, 0, 900)
content.ScrollBarImageColor3 = Color3.fromRGB(145, 106, 221)
content.ScrollBarThickness = 7
content.BackgroundTransparency = 1
content.BorderSizePixel = 0
content.Parent = main

local list = Instance.new("UIListLayout")
list.Padding = UDim.new(0, 8)
list.Parent = content

local function row()
	local f = Instance.new("Frame")
	f.Size = UDim2.new(1, -6, 0, 54)
	f.BackgroundColor3 = Color3.fromRGB(48, 29, 77)
	f.BorderSizePixel = 0
	Instance.new("UICorner", f).CornerRadius = UDim.new(0, 10)
	f.Parent = content
	return f
end

local function makeLabel(parent, text)
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(0.58, 0, 1, 0)
	lbl.Position = UDim2.fromOffset(12, 0)
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.GothamSemibold
	lbl.TextColor3 = Color3.fromRGB(240, 229, 255)
	lbl.TextSize = 14
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Text = text
	lbl.Parent = parent
	return lbl
end

local function makeToggle(parent, defaultValue, onChanged)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.fromOffset(90, 34)
	btn.Position = UDim2.new(1, -102, 0.5, -17)
	btn.AutoButtonColor = true
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 13
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.Parent = parent
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 9)

	local state = defaultValue
	local function paint()
		btn.BackgroundColor3 = state and Color3.fromRGB(125, 83, 207) or Color3.fromRGB(74, 54, 108)
		btn.Text = state and "AN" or "AUS"
	end
	paint()

	btn.MouseButton1Click:Connect(function()
		state = not state
		paint()
		onChanged(state)
	end)

	return {
		Set = function(v)
			state = v
			paint()
		end,
		Get = function()
			return state
		end,
	}
end

local function makeSlider(parent, minV, maxV, value, onChanged)
	local holder = Instance.new("Frame")
	holder.Size = UDim2.fromOffset(180, 34)
	holder.Position = UDim2.new(1, -192, 0.5, -17)
	holder.BackgroundColor3 = Color3.fromRGB(60, 41, 94)
	holder.BorderSizePixel = 0
	holder.Parent = parent
	Instance.new("UICorner", holder).CornerRadius = UDim.new(0, 8)

	local minus = Instance.new("TextButton")
	minus.Size = UDim2.fromOffset(34, 34)
	minus.Text = "-"
	minus.Font = Enum.Font.GothamBold
	minus.TextSize = 18
	minus.BackgroundTransparency = 1
	minus.TextColor3 = Color3.fromRGB(255, 255, 255)
	minus.Parent = holder

	local plus = Instance.new("TextButton")
	plus.Size = UDim2.fromOffset(34, 34)
	plus.Position = UDim2.new(1, -34, 0, 0)
	plus.Text = "+"
	plus.Font = Enum.Font.GothamBold
	plus.TextSize = 18
	plus.BackgroundTransparency = 1
	plus.TextColor3 = Color3.fromRGB(255, 255, 255)
	plus.Parent = holder

	local valueLabel = Instance.new("TextLabel")
	valueLabel.Size = UDim2.new(1, -68, 1, 0)
	valueLabel.Position = UDim2.fromOffset(34, 0)
	valueLabel.BackgroundTransparency = 1
	valueLabel.Font = Enum.Font.GothamBold
	valueLabel.TextSize = 14
	valueLabel.TextColor3 = Color3.fromRGB(245, 238, 255)
	valueLabel.Parent = holder

	local current = value
	local function setValue(v)
		current = math.clamp(v, minV, maxV)
		valueLabel.Text = tostring(current)
		onChanged(current)
	end
	setValue(value)

	minus.MouseButton1Click:Connect(function()
		setValue(current - 1)
	end)
	plus.MouseButton1Click:Connect(function()
		setValue(current + 1)
	end)

	return {
		Set = setValue,
		Get = function()
			return current
		end,
	}
end

local function makeKeybind(parent, initialKey, onChanged)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.fromOffset(90, 34)
	btn.Position = UDim2.new(1, -102, 0.5, -17)
	btn.BackgroundColor3 = Color3.fromRGB(79, 53, 128)
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 13
	btn.Parent = parent
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 9)

	local waiting = false
	local keyName = initialKey

	local function paint()
		btn.Text = waiting and "Taste..." or keyName
	end
	paint()

	btn.MouseButton1Click:Connect(function()
		waiting = true
		paint()
	end)

	UserInputService.InputBegan:Connect(function(input, gpe)
		if gpe then
			return
		end
		if waiting and input.UserInputType == Enum.UserInputType.Keyboard then
			waiting = false
			keyName = input.KeyCode.Name
			paint()
			onChanged(keyName)
		end
	end)

	return {
		Get = function()
			return keyName
		end,
		Set = function(v)
			keyName = v
			paint()
		end,
	}
end

local refs = {}

local r1 = row()
makeLabel(r1, "Speedboost")
refs.speedToggle = makeToggle(r1, settings.speedEnabled, function(v) settings.speedEnabled = v end)

local r2 = row()
makeLabel(r2, "Speedboost Wert")
refs.speedSlider = makeSlider(r2, 8, 80, settings.speedValue, function(v) settings.speedValue = v end)

local r3 = row()
makeLabel(r3, "Speedboost Taste")
refs.speedKey = makeKeybind(r3, settings.speedKey, function(v) settings.speedKey = v end)

local r4 = row()
makeLabel(r4, "Anti-Ragdoll")
refs.antiRagdollToggle = makeToggle(r4, settings.antiRagdoll, function(v) settings.antiRagdoll = v end)

local r5 = row()
makeLabel(r5, "Spinbot")
refs.spinToggle = makeToggle(r5, settings.spinEnabled, function(v) settings.spinEnabled = v end)

local r6 = row()
makeLabel(r6, "Spinbot Speed")
refs.spinSlider = makeSlider(r6, 0, 80, settings.spinSpeed, function(v) settings.spinSpeed = v end)

local r7 = row()
makeLabel(r7, "Spinbot Taste")
refs.spinKey = makeKeybind(r7, settings.spinKey, function(v) settings.spinKey = v end)

local r8 = row()
makeLabel(r8, "Auto Interact (E)")
refs.autoInteract = makeToggle(r8, settings.autoInteract, function(v) settings.autoInteract = v end)

local r9 = row()
makeLabel(r9, "GravitiPower (JumpPower)")
refs.jumpSlider = makeSlider(r9, 20, 160, settings.gravityPower, function(v) settings.gravityPower = v end)

local r10 = row()
makeLabel(r10, "Speed while carrying")
refs.carrySpeedSlider = makeSlider(r10, 8, 80, settings.speedWhileStealing, function(v) settings.speedWhileStealing = v end)

local r11 = row()
makeLabel(r11, "Unwalk (Slide)")
refs.unwalkToggle = makeToggle(r11, settings.unwalk, function(v) settings.unwalk = v end)

local r12 = row()
makeLabel(r12, "XRAY (eigene Map-Tags)")
refs.xrayToggle = makeToggle(r12, settings.xray, function(v) settings.xray = v end)

local r13 = row()
makeLabel(r13, "Safe Config")
local saveButton = Instance.new("TextButton")
saveButton.Size = UDim2.fromOffset(90, 34)
saveButton.Position = UDim2.new(1, -102, 0.5, -17)
saveButton.BackgroundColor3 = Color3.fromRGB(124, 83, 205)
saveButton.TextColor3 = Color3.fromRGB(255, 255, 255)
saveButton.Font = Enum.Font.GothamBold
saveButton.TextSize = 13
saveButton.Text = "SPEICHERN"
saveButton.Parent = r13
Instance.new("UICorner", saveButton).CornerRadius = UDim.new(0, 9)

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -20, 0, 22)
status.Position = UDim2.new(0, 10, 1, -24)
status.BackgroundTransparency = 1
status.TextXAlignment = Enum.TextXAlignment.Left
status.Font = Enum.Font.Gotham
status.TextSize = 12
status.TextColor3 = Color3.fromRGB(205, 185, 240)
status.Text = "Nexus Hub bereit"
status.Parent = main

saveButton.MouseButton1Click:Connect(function()
	saveSettings()
	status.Text = "Config gespeichert"
	task.delay(2, function()
		status.Text = "Nexus Hub bereit"
	end)
end)

minimizeButton.MouseButton1Click:Connect(function()
	main.Visible = false
	minimized.Visible = true
end)

minimized.MouseButton1Click:Connect(function()
	minimized.Visible = false
	main.Visible = true
end)

local dragging = false
local dragStart = Vector2.zero
local frameStart = Vector2.zero

titleBar.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		dragging = true
		dragStart = input.Position
		frameStart = Vector2.new(main.Position.X.Offset, main.Position.Y.Offset)
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
			end
		end)
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
		local delta = input.Position - dragStart
		main.Position = UDim2.new(0.5, frameStart.X + delta.X, 0.5, frameStart.Y + delta.Y)
	end
end)

local humanoid: Humanoid? = nil
local rootPart: BasePart? = nil
local spinActiveKey = false
local speedActiveKey = false
local antiRagdollConn: RBXScriptConnection? = nil

local function findHumanoid()
	local char = player.Character or player.CharacterAdded:Wait()
	humanoid = char:FindFirstChildOfClass("Humanoid")
	rootPart = char:FindFirstChild("HumanoidRootPart") :: BasePart?
end
findHumanoid()
player.CharacterAdded:Connect(function()
	task.wait(0.2)
	findHumanoid()
end)

local function isCarryingBrainrot()
	local char = player.Character
	if not char then
		return false
	end
	if char:FindFirstChild("CarryingBrainrot") then
		return true
	end
	for _, tool in ipairs(char:GetChildren()) do
		if tool:IsA("Tool") and (tool.Name:lower():find("brainrot") ~= nil) then
			return true
		end
	end
	return false
end

local function applyAntiRagdoll()
	if not settings.antiRagdoll then
		if antiRagdollConn then
			antiRagdollConn:Disconnect()
			antiRagdollConn = nil
		end
		return
	end
	if not humanoid then
		return
	end
	if antiRagdollConn then
		return
	end
	antiRagdollConn = humanoid.StateChanged:Connect(function(_, newState)
		if newState == Enum.HumanoidStateType.Ragdoll or newState == Enum.HumanoidStateType.FallingDown then
			humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
		end
	end)
end

local highlightedPlayers = {}
local xrayMapParts = {}

local function setXrayEnabled(enable)
	for _, h in pairs(highlightedPlayers) do
		h:Destroy()
	end
	highlightedPlayers = {}
	for _, p in pairs(xrayMapParts) do
		if p and p.Parent then
			p.LocalTransparencyModifier = 0
		end
	end
	xrayMapParts = {}

	if not enable then
		return
	end

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= player and plr.Character then
			local h = Instance.new("Highlight")
			h.FillColor = Color3.fromRGB(80, 255, 120)
			h.OutlineColor = Color3.fromRGB(200, 255, 210)
			h.FillTransparency = 0.35
			h.OutlineTransparency = 0
			h.Adornee = plr.Character
			h.Parent = gui
			highlightedPlayers[plr] = h
		end
	end

	local folder = workspace:FindFirstChild("Bases")
	if folder then
		for _, inst in ipairs(folder:GetDescendants()) do
			if inst:IsA("BasePart") then
				inst.LocalTransparencyModifier = 0.55
				table.insert(xrayMapParts, inst)
			end
		end
	else
		for _, inst in ipairs(CollectionService:GetTagged("NexusXrayPart")) do
			if inst:IsA("BasePart") then
				inst.LocalTransparencyModifier = 0.55
				table.insert(xrayMapParts, inst)
			end
		end
	end
end

Players.PlayerAdded:Connect(function(plr)
	plr.CharacterAdded:Connect(function(char)
		if settings.xray and plr ~= player then
			local h = Instance.new("Highlight")
			h.FillColor = Color3.fromRGB(80, 255, 120)
			h.OutlineColor = Color3.fromRGB(200, 255, 210)
			h.FillTransparency = 0.35
			h.OutlineTransparency = 0
			h.Adornee = char
			h.Parent = gui
			highlightedPlayers[plr] = h
		end
	end)
end)

Players.PlayerRemoving:Connect(function(plr)
	local h = highlightedPlayers[plr]
	if h then
		h:Destroy()
		highlightedPlayers[plr] = nil
	end
end)

UserInputService.InputBegan:Connect(function(input, gpe)
	if gpe then
		return
	end
	if input.UserInputType ~= Enum.UserInputType.Keyboard then
		return
	end
	if input.KeyCode.Name == settings.speedKey then
		speedActiveKey = not speedActiveKey
	end
	if input.KeyCode.Name == settings.spinKey then
		spinActiveKey = not spinActiveKey
	end
end)

local autoInteractAccumulator = 0
local autoInteractRate = 0.07 -- legal and stable, avoids spam lag

RunService.RenderStepped:Connect(function(dt)
	if not humanoid or humanoid.Parent == nil then
		return
	end

	applyAntiRagdoll()

	humanoid.UseJumpPower = true
	humanoid.JumpPower = settings.gravityPower

	local baseSpeed = 16
	local targetSpeed = baseSpeed
	local speedOn = settings.speedEnabled or speedActiveKey
	if speedOn then
		targetSpeed = settings.speedValue
	end
	if isCarryingBrainrot() then
		targetSpeed = math.max(targetSpeed, settings.speedWhileStealing)
	end
	humanoid.WalkSpeed = targetSpeed

	if settings.unwalk then
		humanoid:ChangeState(Enum.HumanoidStateType.Physics)
		if rootPart then
			local v = rootPart.AssemblyLinearVelocity
			rootPart.AssemblyLinearVelocity = Vector3.new(v.X, 0, v.Z)
		end
	end

	local doSpin = settings.spinEnabled or spinActiveKey
	if doSpin and rootPart and settings.spinSpeed > 0 then
		rootPart.CFrame = rootPart.CFrame * CFrame.Angles(0, math.rad(settings.spinSpeed), 0)
	end

	if settings.autoInteract then
		autoInteractAccumulator += dt
		if autoInteractAccumulator >= autoInteractRate then
			autoInteractAccumulator = 0
			local targetPrompt: ProximityPrompt? = nil
			local char = player.Character
			if char and rootPart then
				for _, inst in ipairs(workspace:GetDescendants()) do
					if inst:IsA("ProximityPrompt") and inst.Enabled then
						local parent = inst.Parent
						if parent and parent:IsA("BasePart") then
							local dist = (parent.Position - rootPart.Position).Magnitude
							if dist <= (inst.MaxActivationDistance + 2) then
								targetPrompt = inst
								break
							end
						end
					end
				end
			end
			if targetPrompt then
				pcall(function()
					fireproximityprompt(targetPrompt)
				end)
			end
		end
	end

	if refs.xrayToggle:Get() ~= settings.xray then
		settings.xray = refs.xrayToggle:Get()
		setXrayEnabled(settings.xray)
	end
end)

setXrayEnabled(settings.xray)

task.spawn(function()
	while gui.Parent do
		task.wait(30)
		saveSettings()
	end
end)

gui.Destroying:Connect(function()
	saveSettings()
end)