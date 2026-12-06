--!strict
-- Ranks (podium + list; this server now, global boards need saved data), Daily wheel (reward table pending owner
-- approval, so no spin yet), Rampage (event design pending: banner, status, honest placeholders) and Settings.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local UI = Shared:WaitForChild("UI")
local Theme = require(UI:WaitForChild("Theme"))
local Kit = require(UI:WaitForChild("Kit"))
local Preview = require(UI:WaitForChild("AnimalPreview"))
local Animals = require(Shared:WaitForChild("Config"):WaitForChild("Animals"))
local C = Theme.Color

local EFFECT_CLASSES = { "ParticleEmitter", "Beam", "Trail" }
local PODIUM = {
	{ Place = 1, Color = Color3.fromRGB(255, 200, 70), Dark = Color3.fromRGB(176, 110, 20), Height = 92, X = 0.5 },
	{ Place = 2, Color = Color3.fromRGB(200, 210, 225), Dark = Color3.fromRGB(110, 120, 140), Height = 64, X = 0.27 },
	{ Place = 3, Color = Color3.fromRGB(225, 140, 80), Dark = Color3.fromRGB(130, 70, 35), Height = 46, X = 0.73 },
}
local CATEGORIES = { "Coins", "Rebirths", "Wins" }

local function num(p: Player, a: string): number
	local v = p:GetAttribute(a)
	return if typeof(v) == "number" then v else 0
end

local function totalWins(p: Player): number
	local w = p:FindFirstChild("Wins")
	local n = 0
	if w then
		for _, v in w:GetAttributes() do
			if typeof(v) == "number" then
				n += v
			end
		end
	end
	return n
end

local function score(p: Player, category: string): number
	if category == "Coins" then
		return num(p, "Money")
	elseif category == "Rebirths" then
		return num(p, "Rebirths")
	end
	return totalWins(p)
end

local headshots: { [number]: string } = {}
local function headshot(image: ImageLabel, userId: number)
	if headshots[userId] then
		image.Image = headshots[userId]
		return
	end
	task.spawn(function()
		local ok, url = pcall(Players.GetUserThumbnailAsync, Players, userId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
		if ok and typeof(url) == "string" then
			headshots[userId] = url
			if image.Parent then
				image.Image = url
			end
		end
	end)
end

return function(ctx: any)
	-- Ranks ------------------------------------------------------------------------------------------------
	local ranks = Kit.panel(ctx.gui, "Ranks", Theme.Icon.Leaderboard, C.Cyan)
	local scope, category = "This server", "Coins"
	local content = Kit.make("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, -100), Position = UDim2.fromOffset(0, 100) }, ranks.Body)
	local refreshRanks: () -> ()
	local selectScope = Kit.tabs(ranks.Body, { "This server", "Global" }, function(name)
		scope = name
		if refreshRanks then
			refreshRanks()
		end
	end, UDim2.new(0.5, 0, 0, 42))
	local selectCategory = Kit.tabs(ranks.Body, CATEGORIES, function(name)
		category = name
		if refreshRanks then
			refreshRanks()
		end
	end, UDim2.new(1, 0, 0, 40), UDim2.fromOffset(0, 50))
	local scopeNote = Kit.text(ranks.Body, "", {
		Font = Theme.BodyFont,
		TextColor3 = C.InkDim,
		Size = UDim2.new(0.48, 0, 0, 20),
		Position = UDim2.new(0.52, 0, 0, 11),
		TextXAlignment = Enum.TextXAlignment.Right,
		MaxText = 14,
	})

	local function value(p: Player): string
		local v = score(p, category)
		return if category == "Coins" then Kit.abbrev(v) else tostring(v)
	end

	refreshRanks = function()
		content:ClearAllChildren()
		if scope == "Global" then
			scopeNote.Text = "All servers"
			Kit.empty(content, Theme.Icon.GlobalRanking, "Global boards are not live yet",
				"They need saved player data (DataStores), which is not built yet. Planned boards: coins, lifetime coins, wins, rebirths, rank. Nothing shown here is made up.",
				UDim2.new(0.7, 0, 0.92, 0), UDim2.fromScale(0.15, 0.02))
			return
		end
		scopeNote.Text = "Players in this server right now"
		local players = Players:GetPlayers()
		table.sort(players, function(a, b)
			local sa, sb = score(a, category), score(b, category)
			if sa ~= sb then
				return sa > sb
			end
			return a.UserId < b.UserId
		end)
		-- podium
		local podium = Kit.make("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 208) }, content)
		for _, spot in PODIUM do
			local p = players[spot.Place]
			local col = Kit.make("Frame", {
				BackgroundTransparency = 1,
				AnchorPoint = Vector2.new(0.5, 1),
				Position = UDim2.fromScale(spot.X, 1),
				Size = UDim2.fromOffset(170, 208),
			}, podium)
			local plinth = Kit.make("Frame", {
				BackgroundColor3 = spot.Color,
				AnchorPoint = Vector2.new(0.5, 1),
				Position = UDim2.fromScale(0.5, 1),
				Size = UDim2.new(1, 0, 0, spot.Height),
			}, col)
			Kit.round(plinth, 12)
			Kit.stroke(plinth, C.Outline, 3)
			Kit.make("UIGradient", { Rotation = 90, Color = ColorSequence.new(spot.Color, spot.Dark) }, plinth)
			Kit.texture(plinth, Theme.Texture.Studs, 34, 0.8, nil, 12)
			Kit.text(plinth, tostring(spot.Place), { Size = UDim2.new(1, 0, 0, math.min(spot.Height - 8, 56)), Position = UDim2.fromOffset(0, 4), MaxText = 52 })
			local avatarY = 208 - spot.Height - 84
			local frame = Kit.make("Frame", {
				BackgroundColor3 = C.PanelDark,
				AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.new(0.5, 0, 0, avatarY),
				Size = UDim2.fromOffset(64, 64),
			}, col)
			Kit.round(frame, 32)
			Kit.stroke(frame, spot.Color, 3)
			local img = Kit.make("ImageLabel", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, frame)
			Kit.round(img, 32)
			if spot.Place == 1 then
				Kit.icon(col, Theme.Icon.Victory, UDim2.fromOffset(34, 34), UDim2.new(0.5, 26, 0, avatarY - 10), Vector2.new(0.5, 0)).ZIndex = 3
			end
			if p then
				headshot(img, p.UserId)
				Kit.text(col, p.DisplayName, {
					Size = UDim2.new(1, 0, 0, 18),
					Position = UDim2.fromOffset(0, avatarY + 64),
					TextColor3 = if p == ctx.player then C.Cyan else C.Ink,
					MaxText = 16,
				})
				Kit.text(plinth, value(p), { Font = Theme.BodyFont, Size = UDim2.new(1, -8, 0, 18), Position = UDim2.new(0, 4, 1, -22), MaxText = 16 })
			else
				Kit.text(frame, "?", { TextColor3 = C.InkDim, MaxText = 30 })
				Kit.text(col, "Open spot", { Font = Theme.BodyFont, TextColor3 = C.InkDim, Size = UDim2.new(1, 0, 0, 16), Position = UDim2.fromOffset(0, avatarY + 66), MaxText = 14 })
			end
		end
		-- list from 4th place; your row is highlighted
		local list = Kit.make("ScrollingFrame", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 1, -216),
			Position = UDim2.fromOffset(0, 216),
			ScrollBarThickness = 6,
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			CanvasSize = UDim2.new(),
		}, content)
		Kit.make("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, list)
		for i, p in players do
			local mine = p == ctx.player
			if i <= 3 and not mine then
				continue
			end
			local row = Kit.make("Frame", { BackgroundColor3 = if mine then C.CyanDark else C.Card, Size = UDim2.new(1, -10, 0, 44), LayoutOrder = if mine then 0 else i }, list)
			Kit.round(row, 10)
			Kit.stroke(row, if mine then C.Cyan else C.Outline, 2)
			Kit.text(row, "#" .. tostring(i), { Size = UDim2.new(0, 60, 0.7, 0), Position = UDim2.new(0, 8, 0.15, 0), TextXAlignment = Enum.TextXAlignment.Left, MaxText = 22 })
			local img = Kit.make("ImageLabel", { BackgroundColor3 = C.PanelDark, Size = UDim2.fromOffset(34, 34), Position = UDim2.new(0, 70, 0.5, -17) }, row)
			Kit.round(img, 17)
			headshot(img, p.UserId)
			Kit.text(row, p.DisplayName .. (if mine then "  (you)" else ""), { Size = UDim2.new(0.5, 0, 0.6, 0), Position = UDim2.new(0, 114, 0.2, 0), TextXAlignment = Enum.TextXAlignment.Left, MaxText = 20 })
			Kit.text(row, value(p), { Size = UDim2.new(0.3, 0, 0.6, 0), Position = UDim2.new(0.68, 0, 0.2, 0), TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = C.Gold, MaxText = 20 })
		end
	end
	local rp = ranks :: any
	function rp.Show()
		selectScope(scope)
		selectCategory(category)
	end

	-- Daily wheel ------------------------------------------------------------------------------------------
	-- Server contract (PROPOSED): player attribute WheelReadyAt = server time of the next free spin. The server picks
	-- the reward; the client only animates to the segment it is told. No wheel service exists yet.
	local wheel = Kit.panel(ctx.gui, "Wheel", Theme.Icon.DailyWheel, C.Red)
	local wbody = wheel.Body
	local stage = Kit.make("Frame", {
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.32, 0, 0, 0),
		Size = UDim2.fromScale(0.9, 0.98),
		SizeConstraint = Enum.SizeConstraint.RelativeYY,
	}, wbody)
	local glow = Kit.make("ImageLabel", {
		BackgroundTransparency = 1,
		Image = Theme.Texture.Glow,
		ImageColor3 = C.Gold,
		ImageTransparency = 0.5,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1.25, 1.25),
		ZIndex = 0,
	}, stage)
	local disc = Kit.icon(stage, Theme.Texture.Wheel, UDim2.fromScale(0.94, 0.94), UDim2.fromScale(0.5, 0.53), Vector2.new(0.5, 0.5))
	for i = 1, 8 do
		-- segment labels: rewards are not approved, so every segment shows "?"
		local a = math.rad((i - 1) * 45)
		local l = Kit.text(disc, "?", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5 + 0.3 * math.sin(a), 0.5 - 0.3 * math.cos(a)),
			Size = UDim2.fromScale(0.14, 0.14),
			Rotation = (i - 1) * 45,
			MaxText = 40,
		})
		l.ZIndex = 2
	end
	Kit.icon(stage, Theme.Texture.Pointer, UDim2.fromScale(0.13, 0.13), UDim2.fromScale(0.5, 0.02), Vector2.new(0.5, 0)).ZIndex = 3
	local side = Kit.make("Frame", { BackgroundTransparency = 1, Size = UDim2.new(0.36, 0, 1, 0), Position = UDim2.fromScale(0.64, 0) }, wbody)
	Kit.text(side, "DAILY SPIN", { Size = UDim2.new(1, 0, 0, 40), TextXAlignment = Enum.TextXAlignment.Left, MaxText = 34 })
	local wheelStatus = Kit.pill(side, "", C.GreyDark, UDim2.new(1, 0, 0, 30), UDim2.fromOffset(0, 48))
	Kit.text(side, "One free spin every day. Missing a day costs you nothing. Every reward on the wheel is shown before you spin.\n\nThe reward table is waiting for owner approval, so the segments show ? and spinning is off.", {
		Font = Theme.BodyFont,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		Size = UDim2.new(1, 0, 1, -170),
		Position = UDim2.fromOffset(0, 90),
		MaxText = 16,
	})
	local spin = Kit.button(side, {
		Text = "SPIN",
		Icon = Theme.Icon.DailyWheel,
		Color = C.Red,
		Dark = C.RedDark,
		Size = UDim2.new(1, 0, 0, 60),
		Position = UDim2.new(0, 0, 1, -64),
	})
	local wp = wheel :: any
	function wp.Show()
		local left = ctx.secondsUntil(ctx.attr("WheelReadyAt"))
		if not left then
			wheelStatus.Text, wheelStatus.BackgroundColor3 = "REWARDS PENDING APPROVAL", C.GreyDark
		elseif left <= 0 then
			wheelStatus.Text, wheelStatus.BackgroundColor3 = "FREE SPIN READY", C.GreenDark
		else
			wheelStatus.Text, wheelStatus.BackgroundColor3 = "NEXT FREE SPIN IN " .. ctx.clock(left), C.PanelDark
		end
		spin:SetEnabled(false, "COMING SOON") -- no wheel service yet: never a fake spin
		glow.Visible = Kit.effectsOn()
		disc.Rotation = 0
		TweenService:Create(disc, TweenInfo.new(0.9, Enum.EasingStyle.Quint), { Rotation = 45 }):Play() -- idle wiggle only
	end

	-- Rampage ----------------------------------------------------------------------------------------------
	-- Server contract (PROPOSED): workspace attributes RampageActive (bool) and RampageNextAt (server time).
	local rampage = Kit.panel(ctx.gui, "Rampage", Theme.Icon.Rampage, C.Red)
	local rbody = rampage.Body
	local hero = Kit.make("Frame", { BackgroundColor3 = C.RedDark, Size = UDim2.new(1, 0, 0.56, 0) }, rbody)
	Kit.round(hero, 18)
	Kit.stroke(hero, C.Orange, 3)
	Kit.make("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(200, 50, 40), Color3.fromRGB(60, 10, 20)) }, hero)
	Kit.texture(hero, Theme.Texture.Stripes, 90, 0.88, nil, 18)
	local heroRays = Kit.make("ImageLabel", {
		BackgroundTransparency = 1,
		Image = Theme.Texture.Rays,
		ImageColor3 = C.Orange,
		ImageTransparency = 0.5,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.55),
		Size = UDim2.fromScale(0.9, 1.6),
		SizeConstraint = Enum.SizeConstraint.RelativeXX,
		ZIndex = 0,
	}, hero)
	local leftStage = Kit.make("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(0.36, 1.06), Position = UDim2.fromScale(0, -0.06) }, hero)
	local rightStage = Kit.make("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(0.36, 1.06), Position = UDim2.fromScale(0.64, -0.06) }, hero)
	local title = Kit.text(hero, "RAMPAGE", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.42), Size = UDim2.fromScale(0.42, 0.42), MaxText = 80, Rotation = -3 })
	Kit.make("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(255, 240, 160), Color3.fromRGB(255, 120, 40)) }, title)
	local tst = title:FindFirstChildOfClass("UIStroke")
	if tst then
		tst.Thickness = 4
	end
	local rampageStatus = Kit.pill(hero, "", C.GreyDark, UDim2.fromScale(0.3, 0.14), UDim2.fromScale(0.35, 0.72))
	local info = Kit.make("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0.42, -6), Position = UDim2.new(0, 0, 0.58, 6) }, rbody)
	local boxes = {
		{ Theme.Icon.Countdown, "EVERY 15 MINUTES", "A server-wide event with a visible countdown and a clear announcement." },
		{ Theme.Icon.Fight, "OPTIONAL", "Join if you want. Nothing is lost by skipping it." },
		{ Theme.Icon.EventRewards, "REWARDS", "Controlled server rewards. The event and its rewards are being designed." },
	}
	for i, b in boxes do
		local f = Kit.make("Frame", { BackgroundColor3 = C.PanelDark, Size = UDim2.new(1 / 3, -8, 1, 0), Position = UDim2.new((i - 1) / 3, 4, 0, 0) }, info)
		Kit.round(f, 14)
		Kit.stroke(f, C.Orange, 2)
		Kit.icon(f, b[1], UDim2.fromOffset(46, 46), UDim2.fromOffset(8, 8))
		Kit.text(f, b[2], { Size = UDim2.new(1, -66, 0, 24), Position = UDim2.fromOffset(60, 18), TextXAlignment = Enum.TextXAlignment.Left, MaxText = 18 })
		Kit.text(f, b[3], {
			Font = Theme.BodyFont,
			TextWrapped = true,
			TextColor3 = C.InkDim,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			Size = UDim2.new(1, -20, 1, -64),
			Position = UDim2.fromOffset(10, 58),
			MaxText = 15,
		})
	end
	local rampHandles: { any } = {}
	local rayTween: Tween? = nil
	local rap = rampage :: any
	function rap.Show()
		for _, h in rampHandles do
			h:Destroy()
		end
		table.clear(rampHandles)
		for _, pair in { { leftStage, "Dragon", 300 }, { rightStage, "TRex", 60 } } do
			local h = Preview.new(pair[1], pair[2], { Yaw = pair[3], Zoom = 0.8 })
			if h then
				table.insert(rampHandles, h)
			end
		end
		local active = workspace:GetAttribute("RampageActive") == true
		local left = ctx.secondsUntil(workspace:GetAttribute("RampageNextAt"))
		rampageStatus.Text = if active then "LIVE NOW" elseif left then "STARTS IN " .. ctx.clock(left) else "EVENT IN DESIGN"
		rampageStatus.BackgroundColor3 = if active then C.GreenDark elseif left then C.PanelDark else C.GreyDark
		heroRays.Visible = Kit.effectsOn()
		if not rayTween and Kit.effectsOn() then
			rayTween = TweenService:Create(heroRays, TweenInfo.new(18, Enum.EasingStyle.Linear, Enum.EasingDirection.In, -1), { Rotation = 360 })
			;(rayTween :: Tween):Play()
		end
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
		ctx.player:SetAttribute("ReducedEffects", reduced) -- local only; Kit.effectsOn() and other client scripts read it
	end
	local row = Kit.make("Frame", { BackgroundColor3 = C.Card, Size = UDim2.new(1, 0, 0, 86) }, settings.Body)
	Kit.round(row, 14)
	Kit.stroke(row, C.Outline, 2)
	Kit.icon(row, Theme.Icon.ReducedEffects, UDim2.fromOffset(56, 56), UDim2.fromOffset(12, 15))
	Kit.text(row, "Reduced effects", { Size = UDim2.new(0.5, 0, 0, 30), Position = UDim2.fromOffset(80, 10), TextXAlignment = Enum.TextXAlignment.Left, MaxText = 24 })
	Kit.text(row, "Turns off particles, beams, trails, menu shines, glows and rays for smoother play and clearer fights.", {
		Font = Theme.BodyFont,
		TextColor3 = C.InkDim,
		TextWrapped = true,
		Size = UDim2.new(1, -250, 0, 36),
		Position = UDim2.fromOffset(80, 42),
		TextXAlignment = Enum.TextXAlignment.Left,
		MaxText = 15,
	})
	local toggle: any
	toggle = Kit.button(row, {
		Text = "OFF",
		Color = C.Card,
		Dark = C.CardDark,
		Size = UDim2.fromOffset(140, 56),
		Position = UDim2.new(1, -152, 0, 14),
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
		MaxText = 15,
	})

	return { Ranks = ranks, Wheel = wheel, Settings = settings, Rampage = rampage }
end
