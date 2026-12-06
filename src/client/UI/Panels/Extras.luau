--!strict
-- Ranks (this server's players now; global boards need saved data), Daily wheel (reward table pending owner
-- approval, so no spin yet) and Settings (reduced effects, which works now).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local UI = Shared:WaitForChild("UI")
local Theme = require(UI:WaitForChild("Theme"))
local Kit = require(UI:WaitForChild("Kit"))
local Animals = require(Shared:WaitForChild("Config"):WaitForChild("Animals"))
local C = Theme.Color

local EFFECT_CLASSES = { "ParticleEmitter", "Beam", "Trail" }

return function(ctx: any)
	-- Ranks ------------------------------------------------------------------------------------------------
	local ranks = Kit.panel(ctx.gui, "Ranks", Theme.Icon.Leaderboard, C.Blue)
	local list = Kit.make("ScrollingFrame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 1, -56),
		Position = UDim2.fromOffset(0, 52),
		ScrollBarThickness = 6,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
	}, ranks.Body)
	Kit.make("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, list)
	local function clearList()
		for _, c in list:GetChildren() do
			if c:IsA("GuiObject") then
				c:Destroy()
			end
		end
	end
	local function row(order: number, cols: { string }, color: Color3)
		local f = Kit.make("Frame", { BackgroundColor3 = color, Size = UDim2.new(1, -10, 0, 44), LayoutOrder = order }, list)
		Kit.round(f, 10)
		local widths = { 0.1, 0.4, 0.25, 0.25 }
		local x = 0
		for i, s in cols do
			Kit.text(f, s, { Size = UDim2.new(widths[i], -8, 0.7, 0), Position = UDim2.new(x, 6, 0.15, 0), TextXAlignment = Enum.TextXAlignment.Left })
			x += widths[i]
		end
	end
	local view = "This server"
	local function refreshRanks()
		clearList()
		if view == "Global" then
			row(1, { "", "Global boards go live with saved data", "", "" }, C.Card)
			row(2, { "", "Categories: money, wins, rebirths, rank", "", "" }, C.CardDark)
			return
		end
		row(0, { "#", "Player", "Rebirths", "Coins" }, C.PanelDark)
		local players = Players:GetPlayers()
		local function num(p: Player, a: string): number
			local v = p:GetAttribute(a)
			return if typeof(v) == "number" then v else 0
		end
		table.sort(players, function(a, b)
			if num(a, "Rebirths") ~= num(b, "Rebirths") then
				return num(a, "Rebirths") > num(b, "Rebirths")
			end
			return num(a, "Money") > num(b, "Money")
		end)
		for i, p in players do
			row(i, { tostring(i), p.DisplayName, tostring(num(p, "Rebirths")), tostring(num(p, "Money")) },
				if p == ctx.player then C.BlueDark else C.Card)
		end
	end
	local selectRanks = Kit.tabs(ranks.Body, { "This server", "Global" }, function(name)
		view = name
		refreshRanks()
	end, UDim2.new(0.6, 0, 0, 42))
	local rp = ranks :: any
	function rp.Show()
		selectRanks(view)
	end

	-- Daily wheel ------------------------------------------------------------------------------------------
	local wheel = Kit.panel(ctx.gui, "Wheel", Theme.Icon.DailyWheel, C.Red)
	local disc = Kit.icon(wheel.Body, Theme.Icon.DailyWheel, UDim2.fromScale(0.5, 0.75), UDim2.fromScale(0.25, 0))
	disc.SizeConstraint = Enum.SizeConstraint.RelativeYY
	disc.Position = UDim2.new(0.5, 0, 0, 0)
	disc.AnchorPoint = Vector2.new(0.5, 0)
	Kit.text(wheel.Body, "One free spin every day, no streak penalties. The reward table is waiting for owner approval.", {
		Font = Theme.BodyFont,
		TextWrapped = true,
		Size = UDim2.new(0.9, 0, 0, 44),
		Position = UDim2.new(0.05, 0, 0.76, 0),
	})
	local spin = Kit.button(wheel.Body, {
		Text = "SPIN",
		Color = C.Red,
		Dark = C.RedDark,
		Size = UDim2.new(0.4, 0, 0, 50),
		Position = UDim2.new(0.3, 0, 1, -52),
	})
	spin:SetEnabled(false, "COMING SOON")
	local wp = wheel :: any
	function wp.Show()
		disc.Rotation = 0
		TweenService:Create(disc, TweenInfo.new(1.2, Enum.EasingStyle.Quint), { Rotation = 360 }):Play()
	end

	-- Settings ---------------------------------------------------------------------------------------------
	local settings = Kit.panel(ctx.gui, "Settings", Theme.Icon.Settings, C.Grey)
	local saved: { [Instance]: boolean } = {}
	local reduced = false
	local function applyEffects()
		if reduced then
			for _, d in workspace:GetDescendants() do
				for _, cls in EFFECT_CLASSES do
					if d:IsA(cls) and saved[d] == nil then
						saved[d] = (d :: any).Enabled
						;(d :: any).Enabled = false
					end
				end
			end
		else
			for d, was in saved do
				if d.Parent then
					(d :: any).Enabled = was
				end
			end
			table.clear(saved)
		end
		ctx.player:SetAttribute("ReducedEffects", reduced) -- local only; other client scripts may read it
	end
	Kit.icon(settings.Body, Theme.Icon.ReducedEffects, UDim2.fromOffset(56, 56), UDim2.fromOffset(0, 4))
	Kit.text(settings.Body, "Reduced effects", { Size = UDim2.new(0.5, 0, 0, 34), Position = UDim2.fromOffset(66, 6), TextXAlignment = Enum.TextXAlignment.Left })
	Kit.text(settings.Body, "Turns off particles, beams and trails for smoother play and clearer fights.", {
		Font = Theme.BodyFont,
		TextColor3 = C.InkDim,
		TextWrapped = true,
		Size = UDim2.new(0.6, 0, 0, 40),
		Position = UDim2.fromOffset(66, 40),
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	local toggle: any
	toggle = Kit.button(settings.Body, {
		Text = "OFF",
		Color = C.Card,
		Dark = C.CardDark,
		Size = UDim2.fromOffset(140, 50),
		Position = UDim2.new(1, -150, 0, 10),
		OnClick = function()
			reduced = not reduced
			toggle.Face.BackgroundColor3 = if reduced then C.Green else C.Card
			toggle:SetText(if reduced then "ON" else "OFF")
			applyEffects()
		end,
	})
	local count = 0
	for _, def in Animals do
		if def.Model and not def.Legacy then
			count += 1
		end
	end
	Kit.text(settings.Body, string.format("Beast Evolution prototype · %d of 14 animals modelled · progress is not saved yet", count), {
		Font = Theme.BodyFont,
		TextColor3 = C.InkDim,
		Size = UDim2.new(1, 0, 0, 22),
		Position = UDim2.new(0, 0, 1, -24),
	})

	return { Ranks = ranks, Wheel = wheel, Settings = settings }
end
