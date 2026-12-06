--!strict
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local CAS = game:GetService("ContextActionService")
local player = Players.LocalPlayer
local StatsView = require(RS:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("AnimalStatsView"))
local remote = require(RS:WaitForChild("Shared"):WaitForChild("Net"):WaitForChild("Remotes")).event("StopTraining")
local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn = "TrainingHUD", false
gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
gui.DisplayOrder = 5
gui.Parent = player:WaitForChild("PlayerGui")
local toast = Instance.new("TextLabel")
toast.AnchorPoint, toast.Position = Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 16)
toast.Size, toast.BackgroundColor3 = UDim2.new(0.85, 0, 0, 44), Color3.fromRGB(18, 27, 38)
toast.TextColor3, toast.Font, toast.TextSize = Color3.new(1, 1, 1), Enum.Font.GothamBold, 16
toast.Visible, toast.Parent = false, gui
local toastVersion = 0
player:GetAttributeChangedSignal("TrainingMessage"):Connect(function()
	local message = player:GetAttribute("TrainingMessage")
	toastVersion += 1
	local version = toastVersion
	toast.Text = if typeof(message) == "string" then message else ""
	toast.Visible = toast.Text ~= ""
	task.delay(3, function() if version == toastVersion then toast.Visible = false end end)
end)
local panel = Instance.new("Frame")
panel.AnchorPoint = Vector2.new(0.5, 1)
panel.Position = UDim2.new(0.5, 0, 1, -24)
panel.Size = UDim2.new(0.9, 0, 0, 168)
panel.BackgroundColor3 = Color3.fromRGB(18, 27, 38)
panel.BorderSizePixel = 0
panel.Parent = gui
local constraint = Instance.new("UISizeConstraint")
constraint.MaxSize = Vector2.new(460, 168)
constraint.Parent = panel
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 14)
corner.Parent = panel
local function label(y: number, height: number, size: number): TextLabel
	local l = Instance.new("TextLabel")
	l.Position, l.Size = UDim2.new(0, 16, 0, y), UDim2.new(1, -32, 0, height)
	l.BackgroundTransparency = 1
	l.Font, l.TextSize = Enum.Font.GothamBold, size
	l.TextColor3 = Color3.fromRGB(235, 244, 250)
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.Parent = panel
	return l
end
local title, stats, note = label(10, 26, 18), label(40, 38, 14), label(79, 20, 12)
stats.TextWrapped = true
note.TextColor3 = Color3.fromRGB(158, 180, 199)
note.Text = "Practice • stats reset when you leave"
local track = Instance.new("Frame")
track.Position, track.Size = UDim2.new(0, 16, 0, 103), UDim2.new(1, -32, 0, 5)
track.BackgroundColor3, track.BorderSizePixel = Color3.fromRGB(48, 63, 79), 0
track.Parent = panel
local fill = Instance.new("Frame")
fill.Size, fill.BorderSizePixel = UDim2.fromScale(0, 1), 0
fill.BackgroundColor3 = Color3.fromRGB(81, 220, 190)
fill.Parent = track
local stop = Instance.new("TextButton")
stop.Position, stop.Size = UDim2.new(0, 16, 0, 116), UDim2.new(1, -32, 0, 44)
stop.BackgroundColor3 = Color3.fromRGB(50, 73, 91)
stop.TextColor3, stop.Font, stop.TextSize = Color3.new(1, 1, 1), Enum.Font.GothamBold, 14
stop.Text = "Stop training  [Q / B]"
stop.Parent = panel
local function stopTraining()
	if player:GetAttribute("TrainingKind") ~= "Companionship" then remote:FireServer() end
end
stop.Activated:Connect(stopTraining)
local function update()
	local kind = player:GetAttribute("TrainingKind")
	local pickerOpen = player.PlayerGui:GetAttribute("AnimalPickerOpen") == true
	panel.Visible = kind ~= nil and not pickerOpen
	CAS:UnbindAction("StopTraining")
	if not kind or pickerOpen then return end
	title.Text = tostring(player:GetAttribute("TrainingStation") or "Training")
	local grove = kind == "Companionship"
	stop.Text = if grove then "Walk out of the grove to finish" else "Stop training  [Q / B]"
	stop.Active = not grove
	if not grove then
		CAS:BindAction("StopTraining", function(_, state)
			if state == Enum.UserInputState.Begin then stopTraining() end
			return Enum.ContextActionResult.Sink
		end, false, Enum.KeyCode.Q, Enum.KeyCode.ButtonB)
	end
end
player:GetAttributeChangedSignal("TrainingKind"):Connect(update)
player:GetAttributeChangedSignal("TrainingStation"):Connect(update)
player.PlayerGui:GetAttributeChangedSignal("AnimalPickerOpen"):Connect(update)
local disconnectStats: (() -> ())? = nil
local function bindStats()
	if disconnectStats then disconnectStats(); disconnectStats = nil end
	local species = player:GetAttribute("Animal")
	if typeof(species) ~= "string" then stats.Text = "Choose an animal to train"; return end
	disconnectStats = StatsView.bind(player, species, function(values)
		stats.Text = string.format("SPD %.1f   •   PWR %.1f   •   HP %.1f   •   BOND %.1f",
			values.Speed, values.Force, values.Health, values.Companionship)
	end)
end
player:GetAttributeChangedSignal("Animal"):Connect(bindStats)
gui.Destroying:Connect(function()
	if disconnectStats then disconnectStats() end
	CAS:UnbindAction("StopTraining")
end)
player:GetAttributeChangedSignal("TrainingProgress"):Connect(function()
	local progress = player:GetAttribute("TrainingProgress")
	fill.Size = UDim2.fromScale(if typeof(progress) == "number" then progress else 0, 1)
end)
bindStats()
update()
