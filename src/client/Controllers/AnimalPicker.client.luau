--!strict
-- Animal picker: 3D preview, tier, live session stats and gains above the species baseline.
-- "Become" sends ChooseAnimal(species); the server validates and builds the animal character (AnimalService).
-- Opens by itself on join until the player has picked an animal. Works with mouse, touch and gamepad.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local GuiService = game:GetService("GuiService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Animals = require(Shared:WaitForChild("Config"):WaitForChild("Animals"))
local Remotes = require(Shared:WaitForChild("Net"):WaitForChild("Remotes"))
local AnimalFolder = Shared:WaitForChild("Animals")
local StatsView = require(Shared:WaitForChild("UI"):WaitForChild("AnimalStatsView"))
local build = require(AnimalFolder:WaitForChild("AnimalBuild"))

local chooseEvent = Remotes.event("ChooseAnimal")

local FONT = Enum.Font.FredokaOne
local BG = Color3.fromRGB(24, 28, 44)
local CARD = Color3.fromRGB(38, 44, 66)
local INK = Color3.fromRGB(255, 255, 255)
local STAT_COLORS = {
	Speed = Color3.fromRGB(90, 200, 255),
	Force = Color3.fromRGB(255, 120, 90),
	Health = Color3.fromRGB(110, 230, 120),
	Companionship = Color3.fromRGB(255, 150, 220),
}
local STAT_ORDER = { "Speed", "Force", "Health", "Companionship" }

local function corner(parent: Instance, r: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r)
	c.Parent = parent
end

local function stroke(parent: Instance, color: Color3, t: number)
	local s = Instance.new("UIStroke")
	s.Color = color
	s.Thickness = t
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = parent
	return s
end

local function label(parent: Instance, text: string, size: UDim2, pos: UDim2, textSize: number?): TextLabel
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Font = FONT
	l.Text = text
	l.TextColor3 = INK
	l.TextScaled = textSize == nil
	if textSize then
		l.TextSize = textSize
	end
	l.Size = size
	l.Position = pos
	l.Parent = parent
	local ts = Instance.new("UIStroke")
	ts.Thickness = 1.5
	ts.Color = Color3.new(0, 0, 0)
	ts.Parent = l
	return l
end

-- ScreenGui ---------------------------------------------------------------------------------------------
local gui = Instance.new("ScreenGui")
gui.Name = "AnimalPicker"
gui.ResetOnSpawn = false
gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = player:WaitForChild("PlayerGui")

local hudButton = Instance.new("TextButton")
hudButton.Name = "OpenAnimals"
hudButton.AnchorPoint = Vector2.new(0, 1)
hudButton.Position = UDim2.new(0, 16, 1, -16)
hudButton.Size = UDim2.fromOffset(132, 52)
hudButton.BackgroundColor3 = Color3.fromRGB(255, 196, 90)
hudButton.Font = FONT
hudButton.Text = "ANIMALS"
hudButton.TextSize = 24
hudButton.TextColor3 = INK
hudButton.Parent = gui
corner(hudButton, 14)
stroke(hudButton, Color3.fromRGB(120, 70, 20), 3)
do
	local ts = Instance.new("UIStroke")
	ts.Thickness = 2
	ts.Color = Color3.fromRGB(90, 50, 10)
	ts.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
	ts.Parent = hudButton
end

local panel = Instance.new("Frame")
panel.Name = "Panel"
panel.AnchorPoint = Vector2.new(0.5, 0.5)
panel.Position = UDim2.fromScale(0.5, 0.5)
panel.Size = UDim2.fromScale(0.92, 0.78)
panel.BackgroundColor3 = BG
panel.Visible = false
panel.Parent = gui
corner(panel, 20)
stroke(panel, Color3.fromRGB(255, 196, 90), 4)
local sizeLimit = Instance.new("UISizeConstraint")
sizeLimit.MaxSize = Vector2.new(940, 560)
sizeLimit.Parent = panel
local panelScale = Instance.new("UIScale")
panelScale.Parent = panel

label(panel, "CHOOSE YOUR BEAST", UDim2.new(1, -120, 0, 44), UDim2.fromOffset(20, 12))

local close = Instance.new("TextButton")
close.Name = "Close"
close.AnchorPoint = Vector2.new(1, 0)
close.Position = UDim2.new(1, -12, 0, 12)
close.Size = UDim2.fromOffset(44, 44)
close.BackgroundColor3 = Color3.fromRGB(230, 70, 70)
close.Font = FONT
close.Text = "X"
close.TextSize = 26
close.TextColor3 = INK
close.Parent = panel
corner(close, 12)
stroke(close, Color3.fromRGB(110, 20, 20), 3)

local row = Instance.new("Frame")
row.Name = "Cards"
row.BackgroundTransparency = 1
row.Position = UDim2.fromOffset(16, 68)
row.Size = UDim2.new(1, -32, 1, -84)
row.Parent = panel
local layout = Instance.new("UIListLayout")
layout.FillDirection = Enum.FillDirection.Horizontal
layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
layout.Padding = UDim.new(0.015, 0)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = row

-- Cards -------------------------------------------------------------------------------------------------
type Card = { frame: Frame, button: TextButton, strokeObj: UIStroke, model: Model, center: CFrame, id: string }
local cards: { Card } = {}

local ids = {}
for id in Animals do
	table.insert(ids, id)
end
table.sort(ids, function(a, b)
	return Animals[a].Order < Animals[b].Order
end)

for _, id in ids do
	local def = Animals[id]
	local frame = Instance.new("Frame")
	frame.Name = id
	frame.LayoutOrder = def.Order
	frame.Size = UDim2.fromScale(0.32, 1)
	frame.BackgroundColor3 = CARD
	frame.Parent = row
	corner(frame, 16)
	local cardStroke = stroke(frame, def.Accent, 3)

	local vp = Instance.new("ViewportFrame")
	vp.Name = "Preview"
	vp.BackgroundColor3 = def.Accent:Lerp(Color3.new(1, 1, 1), 0.55)
	vp.Position = UDim2.fromScale(0.05, 0.03)
	vp.Size = UDim2.fromScale(0.9, 0.42)
	vp.Ambient = Color3.fromRGB(170, 170, 170)
	vp.LightColor = Color3.fromRGB(255, 250, 240)
	vp.LightDirection = Vector3.new(-1, -2, -1)
	vp.Parent = frame
	corner(vp, 12)
	local model = build(require(AnimalFolder:WaitForChild(id .. "Data") :: ModuleScript), CFrame.identity, id, def.Scale, def.NoStud)
	model.Parent = vp
	local cf, size = model:GetBoundingBox()
	local cam = Instance.new("Camera")
	cam.FieldOfView = 40
	local dist = size.Magnitude * 1.25
	cam.CFrame = CFrame.lookAt(cf.Position + Vector3.new(dist * 0.55, dist * 0.3, -dist * 0.8), cf.Position)
	cam.Parent = vp
	vp.CurrentCamera = cam

	label(frame, def.DisplayName, UDim2.fromScale(0.62, 0.08), UDim2.fromScale(0.05, 0.465))
	local tier = label(frame, "TIER " .. def.Tier, UDim2.fromScale(0.28, 0.06), UDim2.fromScale(0.67, 0.475))
	tier.TextColor3 = def.Accent
	local blurb = label(frame, def.Blurb, UDim2.fromScale(0.9, 0.06), UDim2.fromScale(0.05, 0.55))
	blurb.TextColor3 = Color3.fromRGB(210, 215, 235)
	blurb.TextXAlignment = Enum.TextXAlignment.Left

	local statRows: {[string]: {bonus: TextLabel, value: TextLabel}} = {}
	for i, stat in STAT_ORDER do
		local y = 0.62 + (i - 1) * 0.055
		local name = label(frame, stat, UDim2.fromScale(0.4, 0.045), UDim2.fromScale(0.05, y))
		name.TextXAlignment = Enum.TextXAlignment.Left
		local bonus = label(frame, "", UDim2.fromScale(0.27, 0.04), UDim2.fromScale(0.47, y + 0.003))
		bonus.Name = stat .. "Gain"
		bonus.TextColor3 = Color3.fromRGB(155, 215, 179)
		local value = label(frame, "", UDim2.fromScale(0.2, 0.045), UDim2.fromScale(0.75, y))
		value.Name = stat .. "Value"
		value.TextXAlignment = Enum.TextXAlignment.Right
		value.TextColor3 = STAT_COLORS[stat]
		statRows[stat] = {bonus=bonus, value=value}
	end
	local disconnectStats = StatsView.bind(player, id, function(values)
		local trained = false
		for stat, widgets in statRows do
			local value = values[stat]
			widgets.value.Text = string.format("%.1f", value)
			local gain = value - (def.Stats :: any)[stat]
			widgets.bonus.Text = if gain > 0 then string.format("+%.1f", gain) else "BASE"
			if value > (def.Stats :: any)[stat] then trained = true end
		end
		blurb.Text = if trained then "Session stats • reset when you leave" else def.Blurb
	end)
	gui.Destroying:Connect(disconnectStats)

	local button = Instance.new("TextButton")
	button.Name = "Become"
	button.Position = UDim2.fromScale(0.08, 0.86)
	button.Size = UDim2.fromScale(0.84, 0.11)
	button.BackgroundColor3 = Color3.fromRGB(90, 210, 110)
	button.Font = FONT
	button.Text = "BECOME " .. string.upper(def.DisplayName)
	button.TextScaled = true
	button.TextColor3 = INK
	button.Parent = frame
	corner(button, 12)
	stroke(button, Color3.fromRGB(30, 100, 40), 3)
	local pad = Instance.new("UIPadding")
	pad.PaddingTop, pad.PaddingBottom = UDim.new(0.18, 0), UDim.new(0.18, 0)
	pad.Parent = button

	table.insert(cards, { frame = frame, button = button, strokeObj = cardStroke, model = model, center = cf, id = id })
end

-- Behaviour ---------------------------------------------------------------------------------------------
local spin = 0
local spinConn: RBXScriptConnection? = nil

local function refreshCurrent()
	local current = player:GetAttribute("Animal")
	for _, c in cards do
		local isCurrent = current == c.id
		c.strokeObj.Thickness = if isCurrent then 6 else 3
		c.button.Text = if isCurrent then "YOU ARE THIS" else "BECOME " .. string.upper(Animals[c.id].DisplayName)
		c.button.BackgroundColor3 = if isCurrent then Color3.fromRGB(120, 125, 150) else Color3.fromRGB(90, 210, 110)
	end
end

local function setOpen(open: boolean)
	panel.Visible = open
	player.PlayerGui:SetAttribute("AnimalPickerOpen", open)
	if open then
		refreshCurrent()
		-- narrow phone screens: shrink the whole panel instead of squashing the cards
		local vs = (workspace.CurrentCamera :: Camera).ViewportSize
		panelScale.Scale = if vs.X < 700 then 0.85 else 1
		panel.Position = UDim2.fromScale(0.5, 0.56)
		TweenService:Create(panel, TweenInfo.new(0.25, Enum.EasingStyle.Back), { Position = UDim2.fromScale(0.5, 0.5) }):Play()
		if not spinConn then
			spinConn = RunService.RenderStepped:Connect(function(dt)
				spin += dt * 0.8
				for _, c in cards do
					-- built at the origin, so spinning about the box centre is the whole pivot
					c.model:PivotTo(CFrame.new(c.center.Position) * CFrame.Angles(0, spin, 0) * CFrame.new(-c.center.Position))
				end
			end)
		end
		if UserInputService.GamepadEnabled and #cards > 0 then
			GuiService.SelectedObject = cards[1].button
		end
	else
		if spinConn then
			spinConn:Disconnect()
			spinConn = nil
		end
		if GuiService.SelectedObject and GuiService.SelectedObject:IsDescendantOf(panel) then
			GuiService.SelectedObject = nil
		end
	end
end

for _, c in cards do
	c.button.Activated:Connect(function()
		if player:GetAttribute("Animal") == c.id then
			return
		end
		chooseEvent:FireServer(c.id)
		setOpen(false)
	end)
end
hudButton.Activated:Connect(function()
	setOpen(not panel.Visible)
end)
close.Activated:Connect(function()
	setOpen(false)
end)
player:GetAttributeChangedSignal("Animal"):Connect(refreshCurrent)

if player:GetAttribute("Animal") == nil then
	task.delay(1, function()
		if player:GetAttribute("Animal") == nil then
			setOpen(true)
		end
	end)
end
