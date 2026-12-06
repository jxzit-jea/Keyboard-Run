--!strict
-- Main HUD and menu router. HUD: money, rank, rebirths, equipped animal, Rampage status, navigation.
-- Menus (src/client/UI/Panels) open one at a time through ctx.open(name, arg).
-- Values come from server-written attributes (src/server/Core/Ownership.luau); nothing here grants anything.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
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
		return if u.Price then string.format("Unlock for %d coins", u.Price) else "Coin unlock: price not set yet"
	elseif u.Type == "Gamepass" then
		return "Premium gamepass animal" .. (if u.GamepassId then "" else " (not on sale yet)")
	elseif u.Type == "Undecided" then
		return u.Note or "Unlock method not decided yet"
	end
	return "Not available"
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
local function scaled(f: GuiObject): GuiObject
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

-- top-left: currency, rank, rebirths, equipped animal ----------------------------------------------------
local stats = scaled(Kit.make("Frame", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(12, 12),
	Size = UDim2.fromOffset(240, 250),
}, gui))
Kit.make("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, stats)
local moneyChip, moneyText = Kit.chip(stats, Theme.Icon.Money, C.Gold, UDim2.fromOffset(200, 42))
local rankChip, rankText = Kit.chip(stats, Theme.Icon.Rank, C.Blue, UDim2.fromOffset(200, 42))
local rebirthChip, rebirthText = Kit.chip(stats, Theme.Icon.Rebirth, C.Purple, UDim2.fromOffset(200, 42))
moneyChip.LayoutOrder, rankChip.LayoutOrder, rebirthChip.LayoutOrder = 2, 3, 4

local equipped = Kit.make("TextButton", {
	Name = "Equipped",
	Text = "",
	AutoButtonColor = false,
	BackgroundColor3 = C.PanelDark,
	Size = UDim2.fromOffset(230, 92),
	LayoutOrder = 1,
}, stats)
Kit.round(equipped, 16)
local equippedStroke = Kit.stroke(equipped, C.Gold, 3)
local portrait = Kit.make("Frame", { BackgroundColor3 = C.Card, Size = UDim2.fromOffset(78, 78), Position = UDim2.fromOffset(7, 7) }, equipped)
Kit.round(portrait, 12)
local equippedName = Kit.text(equipped, "CHOOSE A BEAST", {
	Size = UDim2.new(1, -100, 0, 30),
	Position = UDim2.fromOffset(92, 12),
	TextXAlignment = Enum.TextXAlignment.Left,
})
local equippedInfo = Kit.text(equipped, "Tap to open Animals", {
	Font = Theme.BodyFont,
	TextColor3 = C.InkDim,
	Size = UDim2.new(1, -100, 0, 22),
	Position = UDim2.fromOffset(92, 48),
	TextXAlignment = Enum.TextXAlignment.Left,
})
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
	local def = if typeof(id) == "string" then Animals[id] else nil
	if def then
		equippedName.Text = string.upper(def.DisplayName)
		equippedInfo.Text = def.Rarity .. " · " .. def.SizeClass
		equippedStroke.Color = Theme.Rarity[def.Rarity] or C.Gold
		portraitHandle = Preview.new(portrait, def.Id)
	else
		equippedName.Text = "CHOOSE A BEAST"
		equippedInfo.Text = "Tap to open Animals"
		equippedStroke.Color = C.Gold
	end
end

local function refreshStats()
	local money = player:GetAttribute("Money")
	moneyText.Text = if typeof(money) == "number" then string.format("%d", money) else "..."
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

-- top-centre: Rampage status (event design not approved yet, so no fake countdown) ------------------------
local rampage = scaled(Kit.make("Frame", {
	BackgroundTransparency = 1,
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 10),
	Size = UDim2.fromOffset(250, 44),
}, gui))
local rampageChip, rampageText = Kit.chip(rampage, Theme.Icon.Rampage, C.Red, UDim2.fromOffset(250, 44))
rampageText.Text = "RAMPAGE"
Kit.tag(rampageChip, "IN DESIGN", C.GreyDark).Size = UDim2.fromOffset(96, 20)

-- right: navigation (2 columns; the left edge is the touch thumbstick on phones) ------------------------------------------------------------------------------
local nav = scaled(Kit.make("Frame", {
	BackgroundTransparency = 1,
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, -12, 0.5, 0),
	Size = UDim2.fromOffset(168, 330),
}, gui))
Kit.make("UIGridLayout", { CellSize = UDim2.fromOffset(76, 76), CellPadding = UDim2.fromOffset(10, 6), SortOrder = Enum.SortOrder.LayoutOrder }, nav)
local NAV = {
	{ "Animals", Theme.Icon.Animals, C.Gold, C.GoldDark },
	{ "Skins", Theme.Icon.Skins, C.Blue, C.BlueDark },
	{ "Shop", Theme.Icon.Shop, C.Green, C.GreenDark },
	{ "Rebirth", Theme.Icon.Rebirth, C.Purple, C.PurpleDark },
	{ "Ranks", Theme.Icon.Leaderboard, C.Blue, C.BlueDark },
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
	Kit.text(cell, n[1], { Size = UDim2.new(1, 0, 0, 18), Position = UDim2.new(0, 0, 1, -18) })
	navButtons[n[1]] = b
end
Kit.tag(navButtons.Wheel.Frame, "SOON", C.GreyDark)

-- panels ----------------------------------------------------------------------------------------------------
local Panels = script.Parent:WaitForChild("Panels")
panels.Animals = require(Panels:WaitForChild("Animals"))(ctx)
panels.Rebirth = require(Panels:WaitForChild("Rebirth"))(ctx)
local store = require(Panels:WaitForChild("Store"))(ctx)
panels.Skins, panels.Shop = store.Skins, store.Shop
local extras = require(Panels:WaitForChild("Extras"))(ctx)
panels.Ranks, panels.Wheel, panels.Settings = extras.Ranks, extras.Wheel, extras.Settings
for name, p in panels do
	p.OnClose = function()
		if current == name then
			current = nil
		end
	end
end

if workspace.CurrentCamera then
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(rescale)
end
rescale()
refreshStats()
refreshEquipped()

-- first visit: open the collection until the player picks an animal
task.delay(1.5, function()
	if player:GetAttribute("Animal") == nil then
		ctx.open("Animals")
	end
end)
UserInputService.InputBegan:Connect(function(input, processed)
	if not processed and input.KeyCode == Enum.KeyCode.ButtonY then
		ctx.open("Animals") -- gamepad shortcut
	end
end)
