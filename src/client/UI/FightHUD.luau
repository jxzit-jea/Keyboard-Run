--!strict
-- Fight HUD: versus bar (both animals, names, health), round timer / countdown, agreed reward, attack button with
-- cooldown, CLASH notice, hit feedback, and the victory / defeat / draw result.
-- Everything is driven by attributes the combat server writes on the local Player (contract: docs/API Contracts.md,
-- "Fight HUD attributes", PROPOSED). Nothing here decides damage, clashes, results or rewards.
-- No combat service exists yet (gameplay gate), so in a live game this HUD stays hidden.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local UI = Shared:WaitForChild("UI")
local Theme = require(UI:WaitForChild("Theme"))
local Kit = require(UI:WaitForChild("Kit"))
local Preview = require(UI:WaitForChild("AnimalPreview"))
local Animals = require(Shared:WaitForChild("Config"):WaitForChild("Animals"))
local C = Theme.Color

local HEALTH_HIGH = Color3.fromRGB(90, 220, 110)
local HEALTH_LOW = Color3.fromRGB(255, 80, 80)

type Side = {
	Card: Frame,
	Portrait: Frame,
	Name: TextLabel,
	Animal: TextLabel,
	Fill: Frame,
	Lag: Frame,
	Value: TextLabel,
	Handle: any,
	AnimalId: string?,
	Health: number?,
}

return function(ctx: any)
	local player: Player = ctx.player
	local root = Kit.make("Frame", { Name = "Fight", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = false, ZIndex = 20 }, ctx.gui)
	local attackRequested = Kit.make("BindableEvent", { Name = "AttackRequested" }, ctx.gui) :: BindableEvent

	-- versus bar (top centre) ---------------------------------------------------------------------------------
	local bar = Kit.make("Frame", {
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 8),
		Size = UDim2.fromOffset(820, 110),
	}, root)
	ctx.scaled(bar)

	local function side(left: boolean): Side
		local card = Kit.make("Frame", {
			BackgroundColor3 = C.PanelDark,
			BackgroundTransparency = 0.05,
			AnchorPoint = Vector2.new(if left then 0 else 1, 0),
			Position = UDim2.fromScale(if left then 0 else 1, 0),
			Size = UDim2.fromOffset(330, 92),
		}, bar)
		Kit.round(card, 16)
		Kit.stroke(card, if left then C.Blue else C.Red, 3)
		Kit.texture(card, Theme.Texture.Studs, 40, 0.93, nil, 16)
		local portrait = Kit.make("Frame", {
			BackgroundColor3 = if left then C.BlueDark else C.RedDark,
			AnchorPoint = Vector2.new(if left then 0 else 1, 0.5),
			Position = UDim2.new(if left then 0 else 1, if left then 8 else -8, 0.5, 0),
			Size = UDim2.fromOffset(76, 76),
		}, card)
		Kit.round(portrait, 12)
		Kit.stroke(portrait, C.Outline, 2)
		local align = if left then Enum.TextXAlignment.Left else Enum.TextXAlignment.Right
		local x = if left then 92 else 8
		local name = Kit.text(card, "", { Size = UDim2.new(1, -100, 0, 26), Position = UDim2.fromOffset(x, 6), TextXAlignment = align, MaxText = 22 })
		local animal = Kit.text(card, "", {
			Font = Theme.BodyFont,
			TextColor3 = C.InkDim,
			Size = UDim2.new(1, -100, 0, 16),
			Position = UDim2.fromOffset(x, 32),
			TextXAlignment = align,
			MaxText = 14,
		})
		local track = Kit.make("Frame", { BackgroundColor3 = C.Outline, Size = UDim2.new(1, -100, 0, 28), Position = UDim2.fromOffset(x, 54) }, card)
		Kit.round(track, 8)
		Kit.stroke(track, C.Outline, 2)
		local anchor = Vector2.new(if left then 0 else 1, 0)
		local pos = UDim2.fromScale(if left then 0 else 1, 0)
		local lag = Kit.make("Frame", { BackgroundColor3 = Color3.fromRGB(255, 240, 200), AnchorPoint = anchor, Position = pos, Size = UDim2.fromScale(1, 1) }, track)
		Kit.round(lag, 8)
		local fill = Kit.make("Frame", { BackgroundColor3 = HEALTH_HIGH, AnchorPoint = anchor, Position = pos, Size = UDim2.fromScale(1, 1) }, track)
		Kit.round(fill, 8)
		Kit.sheen(fill, 0.35)
		local value = Kit.text(track, "", { Size = UDim2.new(1, -12, 0.8, 0), Position = UDim2.new(0, 6, 0.1, 0), ZIndex = 3, MaxText = 18 })
		return { Card = card, Portrait = portrait, Name = name, Animal = animal, Fill = fill, Lag = lag, Value = value, Handle = nil }
	end
	local me, them = side(true), side(false)

	-- centre: timer disc + reward
	local center = Kit.make("Frame", {
		BackgroundColor3 = C.Panel,
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromScale(0.5, 0),
		Size = UDim2.fromOffset(120, 76),
	}, bar)
	Kit.round(center, 18)
	Kit.stroke(center, C.Gold, 3)
	Kit.sheen(center, 0.25)
	local vs = Kit.text(center, "VS", { Size = UDim2.new(1, 0, 0, 22), Position = UDim2.fromOffset(0, 4), TextColor3 = C.Gold, MaxText = 20 })
	local timer = Kit.text(center, "", { Size = UDim2.new(1, -12, 0, 40), Position = UDim2.fromOffset(6, 28), MaxText = 36 })
	local reward = Kit.make("Frame", {
		BackgroundColor3 = C.PanelDark,
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 80),
		Size = UDim2.fromOffset(150, 28),
	}, bar)
	Kit.round(reward, 10)
	Kit.stroke(reward, C.Gold, 2)
	Kit.icon(reward, Theme.Icon.Money, UDim2.fromOffset(30, 30), UDim2.new(0, -6, 0.5, 0), Vector2.new(0, 0.5))
	local rewardText = Kit.text(reward, "", { Size = UDim2.new(1, -34, 0.8, 0), Position = UDim2.new(0, 28, 0.1, 0), MaxText = 18 })

	-- attack button (bottom right, left of the touch jump button) -----------------------------------------------
	local attackHolder = Kit.make("Frame", {
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -190, 1, -40),
		Size = UDim2.fromOffset(112, 130),
	}, root)
	ctx.scaled(attackHolder)
	local attack = Kit.button(attackHolder, {
		Icon = Theme.Icon.Attack,
		Color = C.Orange,
		Dark = C.OrangeDark,
		Size = UDim2.fromOffset(112, 112),
		OnClick = function()
			attackRequested:Fire()
		end,
	})
	for _, o in { attack.Face, attack.Frame } do
		local corner = o:FindFirstChildOfClass("UICorner")
		if corner then
			corner.CornerRadius = UDim.new(0.5, 0) -- round attack button
		end
	end
	Kit.text(attackHolder, "ATTACK", { Size = UDim2.new(1, 0, 0, 20), Position = UDim2.new(0, 0, 1, -18), MaxText = 18 })
	local cooldown = Kit.cooldown(attack.Face, 56)

	-- hit flash (edges of the screen) -----------------------------------------------------------------------------
	local flash = Kit.make("ImageLabel", {
		BackgroundTransparency = 1,
		Image = Theme.Texture.Glow,
		ImageColor3 = C.Red,
		ImageTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 1,
	}, root)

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
		s.Animal.Text = if def then string.upper(def.DisplayName) .. "  ·  " .. def.Rarity else ""
		if id then
			s.Handle = Preview.new(s.Portrait, id, { Yaw = yaw, Zoom = 0.85 })
		end
	end

	local function setHealth(s: Side, hp: number?, max: number?, isMe: boolean)
		local m = if max and max > 0 then max else 100
		local h = math.clamp(hp or m, 0, m)
		local frac = h / m
		local anchorX = s.Fill.AnchorPoint.X
		TweenService:Create(s.Fill, TweenInfo.new(0.15, Enum.EasingStyle.Quad), { Size = UDim2.fromScale(frac, 1) }):Play()
		TweenService:Create(s.Lag, TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, 0.25), { Size = UDim2.fromScale(frac, 1) }):Play()
		s.Fill.BackgroundColor3 = HEALTH_LOW:Lerp(HEALTH_HIGH, math.clamp((frac - 0.2) / 0.5, 0, 1))
		s.Value.Text = string.format("%d / %d", math.ceil(h), m)
		if s.Health and h < s.Health then
			local lost = s.Health - h
			local p = s.Card.AbsolutePosition - root.AbsolutePosition + s.Card.AbsoluteSize / 2
			Kit.floater(root, "-" .. tostring(math.ceil(lost)), if isMe then C.Red else C.Gold, UDim2.fromOffset(p.X + (if anchorX == 0 then 40 else -40), p.Y + 60))
			if Kit.effectsOn() then
				local card = s.Card
				local base = card.Position
				task.spawn(function()
					for i = 1, 4 do
						card.Position = base + UDim2.fromOffset((if i % 2 == 0 then 4 else -4), 0)
						task.wait(0.03)
					end
					card.Position = base
				end)
				if isMe then
					flash.ImageTransparency = 0.55
					TweenService:Create(flash, TweenInfo.new(0.35), { ImageTransparency = 1 }):Play()
				end
			end
		end
		s.Health = h
	end

	local function opponentName(): string
		local uid = num("FightOpponentId")
		local p = if uid then Players:GetPlayerByUserId(uid) else nil
		return if p then p.DisplayName else "Opponent"
	end

	local ticking: RBXScriptConnection? = nil
	local lastCount = -1
	local function tick()
		local phaseEnd = num("FightPhaseEnd")
		local phase = player:GetAttribute("FightPhase")
		local left = if phaseEnd then math.max(0, phaseEnd - workspace:GetServerTimeNow()) else nil
		if phase == "Countdown" and left then
			local n = math.ceil(left)
			timer.Text = tostring(n)
			if n ~= lastCount and n > 0 then
				lastCount = n
				Kit.banner(ctx.gui, tostring(n), { Color = C.Gold, Duration = 0.55, Y = 0.32 })
			end
		elseif phase == "Live" and left then
			timer.Text = string.format("%d:%02d", math.floor(left / 60), math.floor(left % 60))
		elseif phase == "Ended" then
			timer.Text = "END"
		else
			timer.Text = "--"
		end
		local ready = num("AttackReadyAt")
		if ready and cooldown:Ready() then
			local wait = ready - workspace:GetServerTimeNow()
			if wait > 0.05 then
				cooldown:Run(wait)
			end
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
		me.Name.Text = player.DisplayName
		them.Name.Text = opponentName()
		local mine = player:GetAttribute("Animal")
		setPortrait(me, if typeof(mine) == "string" then mine else nil, 200)
		local opp = player:GetAttribute("FightOpponentAnimal")
		setPortrait(them, if typeof(opp) == "string" then opp else nil, 160)
		setHealth(me, num("FightHealth"), num("FightMaxHealth"), true)
		setHealth(them, num("FightOppHealth"), num("FightOppMaxHealth"), false)
		local r = num("FightReward")
		rewardText.Text = if r then "WIN " .. Kit.abbrev(r) else "NO REWARD"
		if not ticking then
			lastCount = -1
			ticking = RunService.Heartbeat:Connect(tick)
		end
	end

	local lastClashes = num("FightClashes") or 0
	player.AttributeChanged:Connect(function(name)
		if name == "FightId" or name == "FightOpponentId" or name == "FightOpponentAnimal" or name == "FightReward" or name == "Animal" then
			refreshAll()
		elseif name == "FightHealth" or name == "FightMaxHealth" then
			setHealth(me, num("FightHealth"), num("FightMaxHealth"), true)
		elseif name == "FightOppHealth" or name == "FightOppMaxHealth" then
			setHealth(them, num("FightOppHealth"), num("FightOppMaxHealth"), false)
		elseif name == "FightClashes" then
			local n = num("FightClashes") or 0
			if n > lastClashes and root.Visible then
				Kit.banner(ctx.gui, "CLASH!", {
					Color = C.Gold,
					Burst = true,
					Sub = "Both attacks cancelled · no damage",
					Duration = 0.9,
					Y = 0.32, -- above the player's animal
				})
			end
			lastClashes = n
		elseif name == "FightPhase" then
			local phase = player:GetAttribute("FightPhase")
			if phase == "Live" then
				Kit.banner(ctx.gui, "FIGHT!", { Color = C.Orange, Burst = true, Duration = 0.7, Y = 0.32 })
			end
		elseif name == "FightResult" then
			local res = player:GetAttribute("FightResult")
			local r = num("FightReward")
			if res == "Win" then
				Kit.banner(ctx.gui, "VICTORY!", { Color = C.Gold, Icon = Theme.Icon.Victory, Sub = if r then "+" .. Kit.abbrev(r) .. " coins" else nil, Duration = 2.2 })
			elseif res == "Loss" then
				Kit.banner(ctx.gui, "DEFEAT", { Color = C.Red, Icon = Theme.Icon.Defeat, Sub = "Train up and try again", Duration = 2.2 })
			elseif res == "Draw" then
				Kit.banner(ctx.gui, "DRAW", { Color = C.Blue, Duration = 2 })
			end
		end
	end)
	refreshAll()

	return { Root = root, AttackRequested = attackRequested }
end
