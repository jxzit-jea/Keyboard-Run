--!strict
-- Main HUD and menu router. HUD: equipped animal, money, rank, rebirths, Rampage status, navigation, fight HUD.
-- Menus (src/client/UI/Panels) open one at a time through ctx.open(name, arg).
-- Values come from server-written attributes (Ownership, TrainingService; future combat/wheel/Rampage services,
-- contracts in docs/API Contracts.md); nothing here grants anything.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local Shared = ReplicatedStorage:WaitForChild("Shared")
local UI = Shared:WaitForChild("UI")
local Theme = require(UI:WaitForChild("Theme"))
local Kit = require(UI:WaitForChild("Kit"))
local Preview = require(UI:WaitForChild("AnimalPreview"))
local Animals = require(Shared:WaitForChild("Config"):WaitForChild("Animals"))
local C = Theme.Color

local gui = Kit.make("ScreenGui", {
	Name = "BeastUI",
	ResetOnSpawn = false,
	ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	DisplayOrder = 10,
}, player:WaitForChild("PlayerGui"))

-- shared context for every panel module ----------------------------------------------------------------
local ctx = {} :: any
ctx.gui = gui
ctx.player = player
function ctx.attr(name: string): any
	return player:GetAttribute(name)
end
function ctx.owns(id: string): boolean
	local owned = player:FindFirstChild("Owned")
	return owned ~= nil and owned:GetAttribute(id) == true
end
-- mirrors Ownership.canEquip on the server (the server decides; this only greys out buttons)
function ctx.canEquip(id: string): (boolean, string)
	local def = Animals[id]
	if not def or not def.Model then
		return false, "Model in production"
	end
	if ctx.owns(id) then
		return true, "Owned"
	end
	if player:GetAttribute("DevUnlock") == true then
		return true, "Dev unlock (Studio)"
	end
	return false, "Locked"
end
function ctx.wins(id: string): number
	local w = player:FindFirstChild("Wins")
	local v = w and w:GetAttribute(id)
	return if typeof(v) == "number" then v else 0
end
function ctx.roster(): { any }
	local r = {}
	for _, def in Animals do
		if not def.Legacy then
			table.insert(r, def)
		end
	end
	table.sort(r, function(a, b) return a.Order < b.Order end)
	return r
end
function ctx.unlockText(def: any): string
	local u = def.Unlock
	if u.Type == "Starter" then
		return "Starter animal: free"
	elseif u.Type == "Coins" then
		return if u.Price then string.format("Unlock for %s coins", Kit.abbrev(u.Price)) else "Coin unlock: price not set yet"
	elseif u.Type == "Gamepass" then
		return "Premium gamepass animal" .. (if u.GamepassId then "" else " (not on sale yet)")
	elseif u.Type == "Undecided" then
		return u.Note or "Unlock method not decided yet"
	end
	return "Not available"
end
-- seconds until a server timestamp (workspace:GetServerTimeNow() based), nil when the value is missing
function ctx.secondsUntil(t: any): number?
	return if typeof(t) == "number" then t - workspace:GetServerTimeNow() else nil
end
function ctx.clock(s: number): string
	s = math.max(0, math.floor(s))
	if s >= 3600 then
		return string.format("%d:%02d:%02d", s // 3600, (s % 3600) // 60, s % 60)
	end
	return string.format("%d:%02d", s // 60, s % 60)
end

local panels: { [string]: any } = {}
local current: string? = nil
function ctx.open(name: string, arg: any?)
	if current and current ~= name and panels[current] then
		panels[current]:Close()
	end
	local p = panels[name]
	if p then
		current = name
		if p.Show then
			p.Show(arg)
		end
		p:Open()
	end
end
function ctx.toast(s: string, color: Color3?)
	Kit.toast(gui, s, color)
end

-- HUD scale: offsets are designed for 1280x720 and shrink on phones -------------------------------------
local scales: { UIScale } = {}
function ctx.scaled(f: GuiObject): GuiObject
	table.insert(scales, Kit.make("UIScale", {}, f))
	return f
end
local function rescale()
	local cam = workspace.CurrentCamera
	local v = if cam then cam.ViewportSize else Vector2.new(1280, 720)
	local s = math.clamp(math.min(v.X / 1280, v.Y / 720), 0.62, 1.15)
	for _, u in scales do
		u.Scale = s
	end
end

-- top-left: equipped animal, currency, rank, rebirths ----------------------------------------------------
local stats = ctx.scaled(Kit.make("Frame", {
	Name = "Stats",
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(12, 12),
	Size = UDim2.fromOffset(250, 260),
}, gui))
Kit.make("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, stats)
local moneyChip, moneyText = Kit.chip(stats, Theme.Icon.Money, C.Gold, UDim2.fromOffset(210, 44))
local rankChip, rankText = Kit.chip(stats, Theme.Icon.Rank, C.Blue, UDim2.fromOffset(210, 44))
local rebirthChip, rebirthText = Kit.chip(stats, Theme.Icon.Rebirth, C.Purple, UDim2.fromOffset(210, 44))
moneyChip.LayoutOrder, rankChip.LayoutOrder, rebirthChip.LayoutOrder = 2, 3, 4
for _, chip in { moneyChip, rankChip, rebirthChip } do
	Kit.sheen(chip, 0.3)
end

local equipped = Kit.make("TextButton", {
	Name = "Equipped",
	Text = "",
	AutoButtonColor = false,
	BackgroundColor3 = C.PanelDark,
	Size = UDim2.fromOffset(240, 96),
	LayoutOrder = 1,
}, stats)
Kit.round(equipped, 16)
Kit.texture(equipped, Theme.Texture.Studs, 40, 0.93, nil, 16)
local equippedStroke = Kit.stroke(equipped, C.Gold, 3)
local portrait = Kit.make("Frame", { BackgroundColor3 = C.Card, Size = UDim2.fromOffset(82, 82), Position = UDim2.fromOffset(7, 7) }, equipped)
Kit.round(portrait, 12)
local portraitGlow = Kit.make("ImageLabel", {
	BackgroundTransparency = 1,
	Image = Theme.Texture.Glow,
	ImageTransparency = 0.45,
	Size = UDim2.fromScale(1.2, 1.2),
	Position = UDim2.fromScale(0.5, 0.5),
	AnchorPoint = Vector2.new(0.5, 0.5),
	ZIndex = 0,
}, portrait)
local equippedName = Kit.text(equipped, "CHOOSE A BEAST", {
	Size = UDim2.new(1, -104, 0, 30),
	Position = UDim2.fromOffset(96, 10),
	TextXAlignment = Enum.TextXAlignment.Left,
	MaxText = 24,
})
local equippedInfo = Kit.text(equipped, "Tap to open Animals", {
	Font = Theme.BodyFont,
	TextColor3 = C.InkDim,
	Size = UDim2.new(1, -104, 0, 18),
	Position = UDim2.fromOffset(96, 44),
	TextXAlignment = Enum.TextXAlignment.Left,
	MaxText = 14,
})
local pipsHolder = Kit.make("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -104, 0, 16), Position = UDim2.fromOffset(96, 68) }, equipped)
local portraitHandle: any = nil
equipped.Activated:Connect(function()
	local id = player:GetAttribute("Animal")
	ctx.open("Animals", if typeof(id) == "string" then id else nil)
end)

local function refreshEquipped()
	local id = player:GetAttribute("Animal")
	if portraitHandle then
		portraitHandle:Destroy()
		portraitHandle = nil
	end
	pipsHolder:ClearAllChildren()
	local def = if typeof(id) == "string" then Animals[id] else nil
	if def then
		local rc = Theme.Rarity[def.Rarity] or C.Gold
		equippedName.Text = string.upper(def.DisplayName)
		equippedInfo.Text = string.upper(def.Rarity) .. "  ·  " .. def.SizeClass
		equippedInfo.TextColor3 = rc
		equippedStroke.Color = rc
		portraitGlow.ImageColor3 = rc
		portraitGlow.Visible = true
		Kit.pips(pipsHolder, def.Rarity, 12)
		portraitHandle = Preview.new(portrait, def.Id, { Zoom = 0.9 })
	else
		equippedName.Text = "CHOOSE A BEAST"
		equippedInfo.Text = "Tap to open Animals"
		equippedInfo.TextColor3 = C.InkDim
		equippedStroke.Color = C.Gold
		portraitGlow.Visible = false
	end
end

local lastMoney: number? = nil
local function refreshStats()
	local money = player:GetAttribute("Money")
	if typeof(money) == "number" then
		Kit.countUp(moneyText, money)
		if lastMoney and money > lastMoney then
			local p = moneyChip.AbsolutePosition - gui.AbsolutePosition
			Kit.floater(gui, "+" .. Kit.abbrev(money - lastMoney), C.Gold, UDim2.fromOffset(p.X + moneyChip.AbsoluteSize.X + 40, p.Y + 20))
		end
		lastMoney = money
	else
		moneyText.Text = "..."
	end
	local rank = player:GetAttribute("Rank")
	rankText.Text = if typeof(rank) == "string" then rank else "..."
	local rb = player:GetAttribute("Rebirths")
	rebirthText.Text = if typeof(rb) == "number" then string.format("Rebirth %d", rb) else "..."
end
player.AttributeChanged:Connect(function(name)
	if name == "Animal" then
		refreshEquipped()
		local def = Animals[player:GetAttribute("Animal") :: any]
		if def then
			ctx.toast("You are now a " .. def.DisplayName .. "!", Theme.Rarity[def.Rarity])
		end
	elseif name == "Money" or name == "Rank" or name == "Rebirths" then
		refreshStats()
	end
end)

-- top-centre: Rampage status. Server attributes on workspace: RampageActive (bool), RampageNextAt (server time).
-- Neither exists until the Rampage design is approved, so the chip says IN DESIGN instead of a fake countdown.
local rampage = ctx.scaled(Kit.make("Frame", {
	Name = "Rampage",
	BackgroundTransparency = 1,
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 10),
	Size = UDim2.fromOffset(270, 46),
}, gui))
local rampageChip, rampageText = Kit.chip(rampage, Theme.Icon.Rampage, C.Red, UDim2.fromOffset(270, 46))
Kit.sheen(rampageChip, 0.3)
local rampageTag = Kit.tag(rampageChip, "IN DESIGN", C.GreyDark)
rampageTag.Size = UDim2.fromOffset(96, 20)
local rampageButton = Kit.make("TextButton", { Text = "", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 6 }, rampageChip)
rampageButton.Activated:Connect(function()
	ctx.open("Rampage")
end)
local rampagePulse: Tween? = nil
local function refreshRampage()
	local active = workspace:GetAttribute("RampageActive") == true
	local left = ctx.secondsUntil(workspace:GetAttribute("RampageNextAt"))
	if active then
		rampageText.Text = "RAMPAGE LIVE!"
		rampageTag.Visible = false
		if not rampagePulse and Kit.effectsOn() then
			local s = rampageChip:FindFirstChildOfClass("UIStroke")
			if s then
				rampagePulse = TweenService:Create(s, TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Thickness = 6 })
				;(rampagePulse :: Tween):Play()
			end
		end
	else
		if rampagePulse then
			rampagePulse:Cancel()
			rampagePulse = nil
		end
		if left then
			rampageText.Text = "RAMPAGE IN " .. ctx.clock(left)
			rampageTag.Visible = false
		else
			rampageText.Text = "RAMPAGE"
			rampageTag.Visible = true
		end
	end
end

-- right: navigation (2 columns; the left edge is the touch thumbstick on phones) -----------------------------
local nav = ctx.scaled(Kit.make("Frame", {
	Name = "Nav",
	BackgroundTransparency = 1,
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, -12, 0.5, 0),
	Size = UDim2.fromOffset(176, 344),
}, gui))
Kit.make("UIGridLayout", { CellSize = UDim2.fromOffset(80, 80), CellPadding = UDim2.fromOffset(10, 6), SortOrder = Enum.SortOrder.LayoutOrder }, nav)
local NAV = {
	{ "Animals", Theme.Icon.Animals, C.Gold, C.GoldDark },
	{ "Skins", Theme.Icon.Skins, C.Blue, C.BlueDark },
	{ "Shop", Theme.Icon.Shop, C.Green, C.GreenDark },
	{ "Rebirth", Theme.Icon.Rebirth, C.Purple, C.PurpleDark },
	{ "Ranks", Theme.Icon.Leaderboard, C.Cyan, C.CyanDark },
	{ "Wheel", Theme.Icon.DailyWheel, C.Red, C.RedDark },
	{ "Settings", Theme.Icon.Settings, C.Grey, C.GreyDark },
}
local navButtons: { [string]: any } = {}
for i, n in NAV do
	local cell = Kit.make("Frame", { BackgroundTransparency = 1, LayoutOrder = i }, nav)
	local b = Kit.button(cell, {
		Icon = n[2],
		Color = n[3],
		Dark = n[4],
		Size = UDim2.new(1, 0, 1, -16),
		OnClick = function()
			local name = n[1]
			if current == name and panels[name] and panels[name]:IsOpen() then
				panels[name]:Close()
			else
				ctx.open(name)
			end
		end,
	})
	Kit.texture(b.Face, Theme.Texture.Studs, 26, 0.9, nil, 12)
	Kit.text(cell, n[1], { Size = UDim2.new(1, 0, 0, 18), Position = UDim2.new(0, 0, 1, -18), MaxText = 16 })
	navButtons[n[1]] = b
end
-- Wheel availability: server attribute WheelReadyAt (server time of the next free spin). Missing = no wheel service.
local wheelTag = Kit.tag(navButtons.Wheel.Frame, "SOON", C.GreyDark)
local function refreshWheel()
	local left = ctx.secondsUntil(player:GetAttribute("WheelReadyAt"))
	if not left then
		wheelTag.Text, wheelTag.BackgroundColor3 = "SOON", C.GreyDark
	elseif left <= 0 then
		wheelTag.Text, wheelTag.BackgroundColor3 = "FREE!", C.Green
	else
		wheelTag.Text, wheelTag.BackgroundColor3 = ctx.clock(left), C.PanelDark
	end
end

-- fight mode: the fight HUD replaces menus and the stat column so nothing covers the ring ----------------------
local fightMode = false
function ctx.setFightMode(on: boolean)
	if on == fightMode then
		return
	end
	fightMode = on
	if on and current and panels[current] then
		panels[current]:Close()
	end
	stats.Visible = not on
	nav.Visible = not on
	rampage.Visible = not on
end

-- panels ----------------------------------------------------------------------------------------------------
local Panels = script.Parent:WaitForChild("Panels")
panels.Animals = require(Panels:WaitForChild("Animals"))(ctx)
local rebirth = require(Panels:WaitForChild("Rebirth"))(ctx)
panels.Rebirth, panels.RebirthReward = rebirth.Rebirth, rebirth.Reward
local store = require(Panels:WaitForChild("Store"))(ctx)
panels.Skins, panels.Shop = store.Skins, store.Shop
local extras = require(Panels:WaitForChild("Extras"))(ctx)
panels.Ranks, panels.Wheel, panels.Settings, panels.Rampage = extras.Ranks, extras.Wheel, extras.Settings, extras.Rampage
for name, p in panels do
	p.OnClose = function()
		if current == name then
			current = nil
		end
	end
end
local fight = require(script.Parent:WaitForChild("FightHUD"))(ctx)

if workspace.CurrentCamera then
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(rescale)
end
rescale()
refreshStats()
refreshEquipped()
refreshRampage()
refreshWheel()
task.spawn(function()
	while gui.Parent do
		refreshRampage()
		refreshWheel()
		task.wait(1)
	end
end)

-- first visit: open the collection until the player picks an animal
task.delay(1.5, function()
	if player:GetAttribute("Animal") == nil and not fightMode then
		ctx.open("Animals")
	end
end)
UserInputService.InputBegan:Connect(function(input, processed)
	if not processed and input.KeyCode == Enum.KeyCode.ButtonY and not fightMode then
		ctx.open("Animals") -- gamepad shortcut
	end
end)

-- Studio-only QA hook: open any screen and preview the fight HUD with local (non-replicated) attributes, so every
-- screen can be screenshotted before its backend exists. Never created in a live server.
if RunService:IsStudio() then
	local hook = Kit.make("BindableFunction", { Name = "QA" }, gui) :: BindableFunction
	hook.OnInvoke = function(cmd: string, arg: any): any
		if cmd == "open" then
			ctx.open(arg)
		elseif cmd == "close" then
			if current and panels[current] then
				panels[current]:Close()
			end
		elseif cmd == "attrs" then
			for k, v in arg do
				player:SetAttribute(k, v)
			end
		elseif cmd == "banner" then
			Kit.banner(gui, arg.Text, arg) -- arg: Kit.BannerOpts + Text
		end
		return fight ~= nil
	end
end
