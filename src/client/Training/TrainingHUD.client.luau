--!strict
-- Contextual training card (treadmill, weights, pull-up bar, companion grove): station, equipped animal, what the
-- station trains, live stats, progress to the next rep, "+N" gain floaters, and Stop. Server-authoritative:
-- TrainingService writes every value read here (TrainingKind, TrainingStation, TrainingProgress, TrainingMessage,
-- TrainingStats/<Animal>); the client only displays them and can ask to stop (StopTraining).
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local CAS = game:GetService("ContextActionService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local Shared = RS:WaitForChild("Shared")
local UI = Shared:WaitForChild("UI")
local Theme = require(UI:WaitForChild("Theme"))
local Kit = require(UI:WaitForChild("Kit"))
local StatsView = require(UI:WaitForChild("AnimalStatsView"))
local Animals = require(Shared:WaitForChild("Config"):WaitForChild("Animals"))
local Config = require(Shared:WaitForChild("Config"):WaitForChild("Training"))
local remote = require(Shared:WaitForChild("Net"):WaitForChild("Remotes")).event("StopTraining")
local C = Theme.Color

local KIND = {
	Treadmill = { Icon = Theme.Icon.Treadmill, Color = Theme.Stat.Color.Speed },
	Weights = { Icon = Theme.Icon.Weights, Color = Theme.Stat.Color.Force },
	PullupBar = { Icon = Theme.Icon.Weights, Color = Theme.Stat.Color.Health },
	Companionship = { Icon = Theme.Icon.AfkZone, Color = Theme.Stat.Color.Companionship },
}
local SHORT = { Speed = "SPD", Force = "PWR", Health = "HP", Companionship = "BOND" }

local gui = Kit.make("ScreenGui", {
	Name = "TrainingHUD",
	ResetOnSpawn = false,
	ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	DisplayOrder = 5,
}, player:WaitForChild("PlayerGui"))

player:GetAttributeChangedSignal("TrainingMessage"):Connect(function()
	local message = player:GetAttribute("TrainingMessage")
	if typeof(message) == "string" and message ~= "" then
		Kit.toast(gui, message, C.Orange)
	end
end)

local panel = Kit.make("Frame", {
	Name = "Card",
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, -20),
	Size = UDim2.fromOffset(470, 178),
	BackgroundColor3 = C.PanelDark,
	Visible = false,
}, gui)
Kit.round(panel, 18)
Kit.texture(panel, Theme.Texture.Studs, 40, 0.93, nil, 18)
local accent = Kit.stroke(panel, C.Blue, 3)
local uiScale = Kit.make("UIScale", {}, panel) :: UIScale
local function rescale()
	local cam = workspace.CurrentCamera
	local v = if cam then cam.ViewportSize else Vector2.new(1280, 720)
	uiScale.Scale = math.clamp(math.min(v.X / 1280, v.Y / 720), 0.62, 1.1)
end
if workspace.CurrentCamera then
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(rescale)
end
rescale()

local kindIcon = Kit.icon(panel, Theme.Icon.Treadmill, UDim2.fromOffset(58, 58), UDim2.fromOffset(10, 8))
local title = Kit.text(panel, "", { Size = UDim2.new(1, -90, 0, 30), Position = UDim2.fromOffset(76, 8), TextXAlignment = Enum.TextXAlignment.Left, MaxText = 26 })
local sub = Kit.text(panel, "", {
	Font = Theme.BodyFont,
	TextColor3 = C.InkDim,
	Size = UDim2.new(1, -90, 0, 18),
	Position = UDim2.fromOffset(76, 40),
	TextXAlignment = Enum.TextXAlignment.Left,
	MaxText = 14,
})

-- four stat chips; the ones this station trains are lit
local chipRow = Kit.make("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -20, 0, 34), Position = UDim2.fromOffset(10, 72) }, panel)
Kit.make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, chipRow)
local chips: { [string]: { Frame: Frame, Text: TextLabel, Stroke: UIStroke } } = {}
for i, stat in Theme.Stat.Order do
	local f = Kit.make("Frame", { BackgroundColor3 = C.Card, Size = UDim2.new(0.25, -5, 1, 0), LayoutOrder = i }, chipRow)
	Kit.round(f, 10)
	local st = Kit.stroke(f, Theme.Stat.Color[stat], 2)
	Kit.icon(f, Theme.Icon[stat], UDim2.fromOffset(28, 28), UDim2.fromOffset(2, 3))
	local t = Kit.text(f, "", { Size = UDim2.new(1, -34, 0.7, 0), Position = UDim2.new(0, 30, 0.15, 0), TextXAlignment = Enum.TextXAlignment.Left, MaxText = 16 })
	chips[stat] = { Frame = f, Text = t, Stroke = st }
end

local bar = Kit.bar(panel, C.Blue, UDim2.new(1, -150, 0, 26), UDim2.new(0, 10, 0, 116))
local stop = Kit.button(panel, {
	Text = "STOP  [Q]",
	Color = C.Red,
	Dark = C.RedDark,
	Size = UDim2.fromOffset(126, 44),
	Position = UDim2.new(1, -136, 0, 108),
})
local grove = Kit.text(panel, "", {
	Font = Theme.BodyFont,
	TextColor3 = C.InkDim,
	Size = UDim2.new(1, -20, 0, 20),
	Position = UDim2.new(0, 10, 1, -26),
	TextXAlignment = Enum.TextXAlignment.Left,
	MaxText = 14,
})

local function stopTraining()
	if player:GetAttribute("TrainingKind") ~= "Companionship" then
		remote:FireServer()
	end
end
stop.Face.Activated:Connect(stopTraining)

local function update()
	local kind = player:GetAttribute("TrainingKind")
	local pickerOpen = player.PlayerGui:GetAttribute("AnimalPickerOpen") == true
	local show = typeof(kind) == "string" and not pickerOpen
	panel.Visible = show
	CAS:UnbindAction("StopTraining")
	if not show then
		return
	end
	local k = KIND[kind :: string] or KIND.Treadmill
	local cfg = Config.Kinds[kind :: string]
	kindIcon.Image = k.Icon
	accent.Color = k.Color
	bar:SetColor(k.Color)
	title.Text = string.upper(tostring(player:GetAttribute("TrainingStation") or (cfg and cfg.Label) or "Training"))
	local species = player:GetAttribute("Animal")
	local def = if typeof(species) == "string" then Animals[species] else nil
	local gains = {}
	for _, stat in Theme.Stat.Order do
		local g = cfg and cfg.Gains[stat]
		chips[stat].Frame.BackgroundTransparency = if g then 0 else 0.6
		chips[stat].Stroke.Transparency = if g then 0 else 0.7
		if g then
			table.insert(gains, string.format("+%g %s", g, stat))
		end
	end
	sub.Text = (if def then def.DisplayName .. "  ·  " else "") .. table.concat(gains, ", ") .. " per rep, before equipment bonus"
	local isGrove = kind == "Companionship"
	stop.Frame.Visible = not isGrove
	grove.Text = if isGrove then "Relax in the grove with your animal. Walk out to finish." else "Practice mode · stats reset when you leave"
	if not isGrove then
		CAS:BindAction("StopTraining", function(_, state)
			if state == Enum.UserInputState.Begin then
				stopTraining()
			end
			return Enum.ContextActionResult.Sink
		end, false, Enum.KeyCode.Q, Enum.KeyCode.ButtonB)
	end
end
player:GetAttributeChangedSignal("TrainingKind"):Connect(update)
player:GetAttributeChangedSignal("TrainingStation"):Connect(update)
player.PlayerGui:GetAttributeChangedSignal("AnimalPickerOpen"):Connect(update)

local disconnectStats: (() -> ())? = nil
local last: { [string]: number }? = nil
local function bindStats()
	if disconnectStats then
		disconnectStats()
		disconnectStats = nil
	end
	last = nil
	local species = player:GetAttribute("Animal")
	if typeof(species) ~= "string" or not Animals[species] then
		for _, stat in Theme.Stat.Order do
			chips[stat].Text.Text = SHORT[stat] .. " -"
		end
		return
	end
	disconnectStats = StatsView.bind(player, species, function(values)
		for _, stat in Theme.Stat.Order do
			local v = values[stat] or 0
			chips[stat].Text.Text = string.format("%s %g", SHORT[stat], math.floor(v * 10 + 0.5) / 10)
			local before = last and last[stat]
			if before and v > before + 1e-6 and panel.Visible then
				local f = chips[stat].Frame
				local p = f.AbsolutePosition - gui.AbsolutePosition
				Kit.floater(gui, string.format("+%g %s", math.floor((v - before) * 100 + 0.5) / 100, stat), Theme.Stat.Color[stat],
					UDim2.fromOffset(p.X + f.AbsoluteSize.X / 2, p.Y - 10))
				local s = Kit.make("UIScale", { Scale = 1.15 }, f)
				local tw = TweenService:Create(s, TweenInfo.new(0.25, Enum.EasingStyle.Back), { Scale = 1 })
				tw:Play()
				tw.Completed:Once(function()
					s:Destroy()
				end)
			end
		end
		last = table.clone(values)
	end)
end
player:GetAttributeChangedSignal("Animal"):Connect(function()
	bindStats()
	update()
end)
gui.Destroying:Connect(function()
	if disconnectStats then
		disconnectStats()
	end
	CAS:UnbindAction("StopTraining")
end)
player:GetAttributeChangedSignal("TrainingProgress"):Connect(function()
	local progress = player:GetAttribute("TrainingProgress")
	local frac = if typeof(progress) == "number" then progress else 0
	bar:Set(frac, if frac >= 0.999 then "REP!" else string.format("%d%%", math.floor(frac * 100)))
end)
bindStats()
update()
