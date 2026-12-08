--!strict
-- Fight HUD (combat v1, #86). Layout from the brief: upper-left = you (portrait, name, animal, power, HP),
-- upper-centre = timer, phase and agreed reward, upper-right = opponent (BOT badge + difficulty for bots),
-- centre stays clear for CLASH / FIGHT / VICTORY banners, lower-right = big ATTACK + DASH buttons with cooldowns
-- (touch only; keyboard and gamepad get key hints instead), then a result screen with server-settled numbers.
-- Everything reads server-written attributes (docs/API Contracts.md "Fight HUD attributes"); nothing here
-- decides damage, clashes, results or rewards. Buttons only fire BindableEvents that CombatController sends on.
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local UI = Shared:WaitForChild("UI")
local Theme = require(UI:WaitForChild("Theme"))
local Kit = require(UI:WaitForChild("Kit"))
local Preview = require(UI:WaitForChild("AnimalPreview"))
local Animals = require(Shared:WaitForChild("Config"):WaitForChild("Animals"))
local Remotes = require(Shared:WaitForChild("Net"):WaitForChild("Remotes"))
local FightCamera = require(script.Parent.Parent:WaitForChild("Controllers"):WaitForChild("FightCamera"))
local C = Theme.Color

local HEALTH_HIGH = Color3.fromRGB(90, 220, 110)
local HEALTH_LOW = Color3.fromRGB(255, 80, 80)
local DIFFICULTY_COLOR = { Beginner = C.Green, Standard = C.Blue, Advanced = C.Red } :: { [string]: Color3 }

type Side = {
	Card: Frame,
	Portrait: Frame,
	Name: TextLabel,
	Animal: TextLabel,
	Power: TextLabel,
	Badge: TextLabel,
	Fill: Frame,
	Lag: Frame,
	Value: TextLabel,
	Handle: any,
	AnimalId: string?,
	Health: number?,
}

return function(ctx: any)
	local player: Player = ctx.player
	local arena = Remotes.event("ArenaRequest")
	local root = Kit.make("Frame", { Name = "Fight", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = false, ZIndex = 20 }, ctx.gui)
	local attackRequested = Kit.make("BindableEvent", { Name = "AttackRequested" }, ctx.gui) :: BindableEvent
	local dashRequested = Kit.make("BindableEvent", { Name = "DashRequested" }, ctx.gui) :: BindableEvent

	-- fighter cards (upper corners) ---------------------------------------------------------------------------
	local function side(left: boolean): Side
		local holder = Kit.make("Frame", {
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(if left then 0 else 1, 0),
			Position = UDim2.new(if left then 0 else 1, if left then 12 else -12, 0, 10),
			Size = UDim2.fromOffset(340, 104),
		}, root)
		ctx.scaled(holder)
		local card = Kit.make("Frame", { BackgroundColor3 = C.PanelDark, BackgroundTransparency = 0.05, Size = UDim2.fromScale(1, 1) }, holder)
		Kit.round(card, 16)
		Kit.stroke(card, if left then C.Blue else C.Red, 3)
		Kit.texture(card, Theme.Texture.Studs, 40, 0.93, nil, 16)
		local portrait = Kit.make("Frame", {
			BackgroundColor3 = if left then C.BlueDark else C.RedDark,
			AnchorPoint = Vector2.new(if left then 0 else 1, 0.5),
			Position = UDim2.new(if left then 0 else 1, if left then 10 else -10, 0.5, 0),
			Size = UDim2.fromOffset(84, 84),
		}, card)
		Kit.round(portrait, 14)
		Kit.stroke(portrait, C.Outline, 2)
		local align = if left then Enum.TextXAlignment.Left else Enum.TextXAlignment.Right
		local x = if left then 104 else 10
		local name = Kit.text(card, "", { Size = UDim2.new(1, -170, 0, 26), Position = UDim2.fromOffset(if left then x else 66, 6), TextXAlignment = align, MaxText = 22 })
		local animal = Kit.text(card, "", {
			Font = Theme.BodyFont,
			TextColor3 = C.InkDim,
			Size = UDim2.new(1, -114, 0, 16),
			Position = UDim2.fromOffset(x, 34),
			TextXAlignment = align,
			MaxText = 14,
		})
		-- power pill sits in the free corner beside the name (same place for both sides, mirrored)
		local power = Kit.pill(card, "", C.Gold, UDim2.fromOffset(58, 22), UDim2.new(if left then 1 else 0, if left then -8 else 8, 0, 8), Vector2.new(if left then 1 else 0, 0))
		local badge = Kit.pill(holder, "BOT", C.Grey, UDim2.fromOffset(130, 24), UDim2.new(if left then 0 else 1, 0, 1, 6), Vector2.new(if left then 0 else 1, 0))
		badge.Visible = false
		local track = Kit.make("Frame", { BackgroundColor3 = C.Outline, Size = UDim2.new(1, -114, 0, 32), Position = UDim2.fromOffset(x, 58) }, card)
		Kit.round(track, 9)
		Kit.stroke(track, C.Outline, 2)
		local anchor = Vector2.new(if left then 0 else 1, 0)
		local pos = UDim2.fromScale(if left then 0 else 1, 0)
		local lag = Kit.make("Frame", { BackgroundColor3 = Color3.fromRGB(255, 240, 200), AnchorPoint = anchor, Position = pos, Size = UDim2.fromScale(1, 1) }, track)
		Kit.round(lag, 9)
		local fill = Kit.make("Frame", { BackgroundColor3 = HEALTH_HIGH, AnchorPoint = anchor, Position = pos, Size = UDim2.fromScale(1, 1) }, track)
		Kit.round(fill, 9)
		Kit.sheen(fill, 0.35)
		Kit.icon(track, Theme.Icon.Health, UDim2.fromOffset(30, 30), UDim2.new(if left then 0 else 1, if left then -8 else 8, 0.5, 0), Vector2.new(if left then 0 else 1, 0.5)).ZIndex = 4
		local value = Kit.text(track, "", { Size = UDim2.new(1, -40, 0.8, 0), Position = UDim2.new(0, 20, 0.1, 0), ZIndex = 3, MaxText = 18 })
		return { Card = card, Portrait = portrait, Name = name, Animal = animal, Power = power, Badge = badge, Fill = fill, Lag = lag, Value = value, Handle = nil }
	end
	local me, them = side(true), side(false)

	-- centre: timer disc + phase + reward -------------------------------------------------------------------------
	local top = Kit.make("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 8), Size = UDim2.fromOffset(170, 120) }, root)
	ctx.scaled(top)
	local center = Kit.make("Frame", { BackgroundColor3 = C.Panel, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = UDim2.fromOffset(132, 78) }, top)
	Kit.round(center, 18)
	Kit.stroke(center, C.Gold, 3)
	Kit.sheen(center, 0.25)
	local phaseText = Kit.text(center, "VS", { Size = UDim2.new(1, -12, 0, 20), Position = UDim2.fromOffset(6, 5), TextColor3 = C.Gold, MaxText = 18 })
	local timer = Kit.text(center, "", { Size = UDim2.new(1, -12, 0, 42), Position = UDim2.fromOffset(6, 28), MaxText = 38 })
	local reward = Kit.make("Frame", { BackgroundColor3 = C.PanelDark, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 84), Size = UDim2.fromOffset(166, 30) }, top)
	Kit.round(reward, 10)
	Kit.stroke(reward, C.Gold, 2)
	Kit.icon(reward, Theme.Icon.Money, UDim2.fromOffset(32, 32), UDim2.new(0, -6, 0.5, 0), Vector2.new(0, 0.5))
	local rewardText = Kit.text(reward, "", { Size = UDim2.new(1, -36, 0.8, 0), Position = UDim2.new(0, 30, 0.1, 0), MaxText = 18 })

	-- action buttons (lower right, touch) -----------------------------------------------------------------------
	local touch = UserInputService.TouchEnabled
	local pad = Kit.make("Frame", {
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -24, 1, -24),
		Size = UDim2.fromOffset(250, 210),
		Visible = touch,
	}, root)
	ctx.scaled(pad)
	local function roundButton(icon: string, color: Color3, dark: Color3, size: number, pos: UDim2, label: string, fire: BindableEvent)
		local b = Kit.button(pad, { Icon = icon, Color = color, Dark = dark, Size = UDim2.fromOffset(size, size), Position = pos, Anchor = Vector2.new(1, 1), OnClick = function()
			fire:Fire()
		end })
		for _, o in { b.Face, b.Frame } do
			local corner = o:FindFirstChildOfClass("UICorner")
			if corner then
				corner.CornerRadius = UDim.new(0.5, 0)
			end
		end
		Kit.text(b.Frame, label, { Size = UDim2.new(1.2, 0, 0, 20), Position = UDim2.new(-0.1, 0, 1, -2), MaxText = 18, ZIndex = 12 })
		return b, Kit.cooldown(b.Face, size // 2)
	end
	local _, attackCooldown = roundButton(Theme.Icon.Attack, C.Orange, C.OrangeDark, 132, UDim2.new(1, 0, 1, -18), "ATTACK", attackRequested)
	local _, dashCooldown = roundButton(Theme.Icon.Dash, C.Blue, C.BlueDark, 88, UDim2.new(1, -150, 1, -22), "DASH", dashRequested)

	-- key hints (keyboard / gamepad) -----------------------------------------------------------------------------
	local hints = Kit.make("Frame", {
		BackgroundColor3 = C.PanelDark,
		BackgroundTransparency = 0.25,
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -14),
		Size = UDim2.fromOffset(560, 40),
		Visible = not touch or UserInputService.KeyboardEnabled,
	}, root)
	ctx.scaled(hints)
	Kit.round(hints, 12)
	Kit.make("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 14),
	}, hints)
	local function hint(key: string, text: string, icon: string?): (TextLabel, TextLabel, Frame)
		local f = Kit.make("Frame", { BackgroundTransparency = 1, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 30) }, hints)
		Kit.make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 5) }, f)
		local k = Kit.pill(f, key, C.Card, UDim2.fromOffset(0, 26))
		k.AutomaticSize = Enum.AutomaticSize.X
		if icon then
			Kit.icon(f, icon, UDim2.fromOffset(26, 26))
		end
		local t = Kit.text(f, text, { AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 22), MaxText = 18 })
		return k, t, f
	end
	local attackKey = hint("F / CLICK", "ATTACK", Theme.Icon.Attack)
	local dashKey = hint("Q", "DASH", Theme.Icon.Dash)
	local cursorKey = hint("CTRL", "CURSOR")
	local function refreshHints()
		local gamepad = UserInputService:GetLastInputType().Name:find("Gamepad") ~= nil
		attackKey.Text = if gamepad then "RT / X" else "F / CLICK"
		dashKey.Text = if gamepad then "RB / B" else "Q"
		cursorKey.Text = if gamepad then "-" else "CTRL"
		;(cursorKey.Parent :: Frame).Visible = not gamepad
	end
	UserInputService.LastInputTypeChanged:Connect(refreshHints)
	refreshHints()

	-- hit flash (screen edges) -----------------------------------------------------------------------------------
	local flash = Kit.make("ImageLabel", {
		BackgroundTransparency = 1,
		Image = Theme.Texture.Glow,
		ImageColor3 = C.Red,
		ImageTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 1,
	}, root)

	-- result screen ------------------------------------------------------------------------------------------------
	local result = Kit.make("Frame", {
		Name = "FightResult",
		BackgroundColor3 = C.Panel,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.55),
		Size = UDim2.fromOffset(520, 430),
		Visible = false,
		ZIndex = 40,
	}, ctx.gui)
	ctx.scaled(result)
	Kit.round(result, 22)
	local resultStroke = Kit.stroke(result, C.Gold, 4)
	Kit.sheen(result, 0.18)
	Kit.texture(result, Theme.Texture.Studs, 64, 0.94, Color3.new(1, 1, 1), 22)
	local resultIcon = Kit.icon(result, Theme.Icon.Victory, UDim2.fromOffset(110, 110), UDim2.new(0.5, 0, 0, -50), Vector2.new(0.5, 0))
	resultIcon.ZIndex = 42
	local resultTitle = Kit.text(result, "VICTORY", { Size = UDim2.new(1, -40, 0, 54), Position = UDim2.fromOffset(20, 58), MaxText = 52, ZIndex = 41 })
	local resultVs = Kit.text(result, "", { Font = Theme.BodyFont, TextColor3 = C.InkDim, Size = UDim2.new(1, -40, 0, 20), Position = UDim2.fromOffset(20, 112), MaxText = 18, ZIndex = 41 })
	local earnRow = Kit.make("Frame", { BackgroundColor3 = C.PanelDark, Size = UDim2.new(1, -60, 0, 58), Position = UDim2.fromOffset(30, 140), ZIndex = 41 }, result)
	Kit.round(earnRow, 14)
	Kit.stroke(earnRow, C.Gold, 2.5)
	Kit.icon(earnRow, Theme.Icon.Money, UDim2.fromOffset(60, 60), UDim2.new(0, 4, 0.5, 0), Vector2.new(0, 0.5)).ZIndex = 42
	local earnText = Kit.text(earnRow, "+0", { Size = UDim2.new(1, -80, 0, 36), Position = UDim2.fromOffset(70, 4), TextXAlignment = Enum.TextXAlignment.Left, MaxText = 34, ZIndex = 42 })
	local earnNote = Kit.text(earnRow, "", {
		Font = Theme.BodyFont,
		TextColor3 = C.InkDim,
		Size = UDim2.new(1, -80, 0, 16),
		Position = UDim2.fromOffset(70, 38),
		TextXAlignment = Enum.TextXAlignment.Left,
		MaxText = 14,
		ZIndex = 42,
	})
	local statGrid = Kit.make("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -60, 0, 120), Position = UDim2.fromOffset(30, 210), ZIndex = 41 }, result)
	Kit.make("UIGridLayout", { CellSize = UDim2.new(1 / 3, -8, 0, 54), CellPadding = UDim2.fromOffset(12, 10), SortOrder = Enum.SortOrder.LayoutOrder }, statGrid)
	local statCells: { [string]: TextLabel } = {}
	for i, key in { "Hits", "Damage", "Taken", "Clashes", "Dashes", "Time" } do
		local cell = Kit.make("Frame", { BackgroundColor3 = C.CardDark, LayoutOrder = i, ZIndex = 41 }, statGrid)
		Kit.round(cell, 10)
		Kit.stroke(cell, C.Outline, 2)
		Kit.text(cell, string.upper(key), { Font = Theme.BodyFont, TextColor3 = C.InkDim, Size = UDim2.new(1, -8, 0, 16), Position = UDim2.fromOffset(4, 4), MaxText = 13, ZIndex = 42 })
		statCells[key] = Kit.text(cell, "0", { Size = UDim2.new(1, -8, 0, 28), Position = UDim2.fromOffset(4, 22), MaxText = 26, ZIndex = 42 })
	end
	local function closeResult()
		if not result.Visible then
			return
		end
		result.Visible = false
	end
	local rematch = Kit.button(result, {
		Text = "REMATCH",
		Color = C.Orange,
		Dark = C.OrangeDark,
		Size = UDim2.fromOffset(200, 58),
		Position = UDim2.new(0.5, -10, 1, -18),
		Anchor = Vector2.new(1, 1),
		OnClick = function()
			closeResult()
			arena:FireServer("Rematch")
		end,
	})
	local continueButton = Kit.button(result, {
		Text = "CONTINUE",
		Color = C.Green,
		Dark = C.GreenDark,
		Size = UDim2.fromOffset(200, 58),
		Position = UDim2.new(0.5, 10, 1, -18),
		Anchor = Vector2.new(0, 1),
		OnClick = closeResult,
	})
	rematch.Frame.ZIndex, continueButton.Frame.ZIndex = 43, 43

	-- state ------------------------------------------------------------------------------------------------
	local function num(name: string): number?
		local v = player:GetAttribute(name)
		return if typeof(v) == "number" then v else nil
	end

	local function setPortrait(s: Side, id: string?, yaw: number)
		if s.AnimalId == id then
			return
		end
		s.AnimalId = id
		if s.Handle then
			s.Handle:Destroy()
			s.Handle = nil
		end
		local def = if id then Animals[id] else nil
		s.Animal.Text = if def then string.upper(def.DisplayName) .. "  ·  " .. def.SizeClass else ""
		if id then
			s.Handle = Preview.new(s.Portrait, id, { Yaw = yaw, Zoom = 0.85 })
		end
	end

	local function setHealth(s: Side, hp: number?, max: number?, isMe: boolean)
		local m = if max and max > 0 then max else 100
		local h = math.clamp(hp or m, 0, m)
		local frac = h / m
		TweenService:Create(s.Fill, TweenInfo.new(0.15, Enum.EasingStyle.Quad), { Size = UDim2.fromScale(frac, 1) }):Play()
		TweenService:Create(s.Lag, TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, 0.25), { Size = UDim2.fromScale(frac, 1) }):Play()
		s.Fill.BackgroundColor3 = HEALTH_LOW:Lerp(HEALTH_HIGH, math.clamp((frac - 0.2) / 0.5, 0, 1))
		s.Value.Text = string.format("%d / %d", math.ceil(h), math.ceil(m))
		if s.Health and h < s.Health and Kit.effectsOn() then
			local card = s.Card
			task.spawn(function()
				for i = 1, 4 do
					card.Position = UDim2.fromOffset((if i % 2 == 0 then 4 else -4), 0)
					task.wait(0.03)
				end
				card.Position = UDim2.new()
			end)
			if isMe then
				flash.ImageTransparency = 0.55
				TweenService:Create(flash, TweenInfo.new(0.35), { ImageTransparency = 1 }):Play()
			end
		end
		s.Health = h
	end

	local function opponentName(): string
		local label = player:GetAttribute("FightOpponentName")
		if typeof(label) == "string" and label ~= "" then
			return label
		end
		local uid = num("FightOpponentId")
		local p = if uid then Players:GetPlayerByUserId(uid) else nil
		return if p then p.DisplayName else "Opponent"
	end

	local function runCooldown(cd: any, readyAttr: string, localAttr: string, localSeconds: number)
		if not cd:Ready() then
			return
		end
		local t = workspace:GetServerTimeNow()
		local ready = num(readyAttr)
		local wait = if ready then ready - t else 0
		-- local prediction (set by CombatController on press) shows the cooldown before the server attribute lands
		local c = player.Character
		local pressed = c and c:GetAttribute(localAttr)
		if typeof(pressed) == "number" and t - pressed < 0.25 then
			wait = math.max(wait, localSeconds - (t - pressed))
		end
		if wait > 0.08 then
			cd:Run(wait)
		end
	end

	local ticking: RBXScriptConnection? = nil
	local lastCount = -1
	local lastPhase: any = nil
	local function tick()
		local phaseEnd = num("FightPhaseEnd")
		local phase = player:GetAttribute("FightPhase")
		local left = if phaseEnd then math.max(0, phaseEnd - workspace:GetServerTimeNow()) else nil
		if phase ~= lastPhase then
			lastPhase = phase
			phaseText.Text = if phase == "Countdown" then "GET READY" elseif phase == "Live" then "FIGHT" elseif phase == "Ended" then "FINISHED" else "VS"
		end
		if phase == "Countdown" and left then
			local n = math.ceil(left)
			timer.Text = tostring(n)
			if n ~= lastCount and n > 0 then
				lastCount = n
				Kit.banner(ctx.gui, tostring(n), { Color = C.Gold, Duration = 0.55, Y = 0.32 })
			end
		elseif phase == "Live" and left then
			timer.Text = string.format("%d:%02d", math.floor(left / 60), math.floor(left % 60))
			timer.TextColor3 = if left <= 10 then C.Red else C.Ink
		elseif phase == "Ended" then
			timer.Text = "--"
		else
			timer.Text = "--"
		end
		runCooldown(attackCooldown, "AttackReadyAt", "LocalAttackAt", 0.5)
		runCooldown(dashCooldown, "DashReadyAt", "LocalDashAt", 1.3)
	end

	local function sideInfo(s: Side, power: number?, bot: boolean, difficulty: any)
		s.Power.Text = if power then "PWR " .. tostring(math.floor(power + 0.5)) else ""
		s.Power.Visible = power ~= nil
		s.Badge.Visible = bot
		if bot then
			local d = if typeof(difficulty) == "string" then difficulty else "Standard"
			s.Badge.Text = "BOT · " .. string.upper(d)
			s.Badge.BackgroundColor3 = DIFFICULTY_COLOR[d] or C.Grey
		end
	end

	local function refreshAll()
		local inFight = typeof(player:GetAttribute("FightId")) == "string"
		root.Visible = inFight
		ctx.setFightMode(inFight)
		if not inFight then
			if ticking then
				ticking:Disconnect()
				ticking = nil
			end
			setPortrait(me, nil, 200)
			setPortrait(them, nil, 160)
			me.Health, them.Health = nil, nil
			return
		end
		closeResult()
		me.Name.Text = player.DisplayName
		them.Name.Text = opponentName()
		local mine = player:GetAttribute("Animal")
		setPortrait(me, if typeof(mine) == "string" then mine else nil, 200)
		local opp = player:GetAttribute("FightOpponentAnimal")
		setPortrait(them, if typeof(opp) == "string" then opp else nil, 160)
		sideInfo(me, num("FightPower"), false, nil)
		sideInfo(them, num("FightOpponentPower"), player:GetAttribute("FightOpponentBot") == true, player:GetAttribute("FightDifficulty"))
		setHealth(me, num("FightHealth"), num("FightMaxHealth"), true)
		setHealth(them, num("FightOppHealth"), num("FightOppMaxHealth"), false)
		local r = num("FightReward")
		rewardText.Text = if r and r > 0 then "WIN " .. Kit.abbrev(r) else "NO REWARD"
		if not ticking then
			lastCount = -1
			ticking = RunService.Heartbeat:Connect(tick)
		end
	end

	-- result screen: shown once the server has settled (FightSummary written after rewards) -----------------------
	local function showResult()
		local res = player:GetAttribute("FightResult")
		local raw = player:GetAttribute("FightSummary")
		if typeof(res) ~= "string" or typeof(raw) ~= "string" then
			return
		end
		local ok, s = pcall(HttpService.JSONDecode, HttpService, raw)
		if not ok or typeof(s) ~= "table" then
			return
		end
		local summary = s :: any
		local color = if res == "Win" then C.Gold elseif res == "Loss" then C.Red else C.Blue
		resultStroke.Color = color
		resultTitle.Text = if res == "Win" then "VICTORY" elseif res == "Loss" then "DEFEAT" else "DRAW"
		resultTitle.TextColor3 = color
		resultIcon.Image = if res == "Loss" then Theme.Icon.Defeat else Theme.Icon.Victory
		local oppAnimal = Animals[summary.oppAnimal]
		resultVs.Text = string.format("vs %s%s", tostring(summary.opponent or "Opponent"), if oppAnimal then "  ·  " .. oppAnimal.DisplayName else "")
		local earned = num("FightEarned") or 0
		earnText.Text = "+0"
		Kit.countUp(earnText, 0, function(x)
			return "+" .. Kit.abbrev(x)
		end)
		Kit.countUp(earnText, earned, function(x)
			return "+" .. Kit.abbrev(x)
		end)
		local note = player:GetAttribute("FightNote")
		earnNote.Text = if typeof(note) == "string" and note ~= "" then note elseif summary.bot then "Bot fight: reduced reward, not counted for rankings" else "Ranked PvP fight"
		statCells.Hits.Text = tostring(summary.hits or 0)
		statCells.Damage.Text = tostring(math.floor((summary.dealt or 0) + 0.5))
		statCells.Taken.Text = tostring(math.floor((summary.taken or 0) + 0.5))
		statCells.Clashes.Text = tostring(summary.clashes or 0)
		statCells.Dashes.Text = tostring(summary.dashes or 0)
		statCells.Time.Text = ctx.clock(summary.seconds or 0)
		result.Visible = true
		result.Position = UDim2.fromScale(0.5, 0.66) -- slide up into place (the UIScale belongs to the HUD fit)
		TweenService:Create(result, TweenInfo.new(0.3, Enum.EasingStyle.Back), { Position = UDim2.fromScale(0.5, 0.55) }):Play()
		FightCamera.setCursorFree(true) -- buttons must be clickable while the camera is still in fight mode
	end

	local lastClashes = num("FightClashes") or 0
	player.AttributeChanged:Connect(function(name)
		if name == "FightId" or name == "FightOpponentId" or name == "FightOpponentAnimal" or name == "FightOpponentName" or name == "FightReward" or name == "Animal" or name == "FightOpponentPower" or name == "FightPower" then
			refreshAll()
		elseif name == "FightHealth" or name == "FightMaxHealth" then
			setHealth(me, num("FightHealth"), num("FightMaxHealth"), true)
		elseif name == "FightOppHealth" or name == "FightOppMaxHealth" then
			setHealth(them, num("FightOppHealth"), num("FightOppMaxHealth"), false)
		elseif name == "FightClashes" then
			local n = num("FightClashes") or 0
			if n > lastClashes and root.Visible then
				Kit.banner(ctx.gui, "CLASH!", { Color = C.Gold, Burst = true, Icon = Theme.Icon.Clash, Sub = "Both attacks cancelled · no damage", Duration = 0.9, Y = 0.3 })
			end
			lastClashes = n
		elseif name == "FightPhase" then
			if player:GetAttribute("FightPhase") == "Live" then
				Kit.banner(ctx.gui, "FIGHT!", { Color = C.Orange, Burst = true, Duration = 0.7, Y = 0.3 })
			end
		elseif name == "FightResult" then
			local res = player:GetAttribute("FightResult")
			if res == "Win" then
				Kit.banner(ctx.gui, "VICTORY!", { Color = C.Gold, Icon = Theme.Icon.Victory, Burst = true, Duration = 1.6, Y = 0.3 })
			elseif res == "Loss" then
				Kit.banner(ctx.gui, "DEFEAT", { Color = C.Red, Icon = Theme.Icon.Defeat, Duration = 1.6, Y = 0.3 })
			elseif res == "Draw" then
				Kit.banner(ctx.gui, "DRAW", { Color = C.Blue, Duration = 1.6, Y = 0.3 })
			end
		elseif name == "FightSummary" then
			task.delay(1.4, showResult) -- after the banner
		end
	end)
	refreshAll()

	return { Root = root, AttackRequested = attackRequested, DashRequested = dashRequested, Result = result }
end
